module vga_driver_to_frame_buf (
    //////////// CLOCK //////////
    input CLOCK_50,

    //////////// SEG7 //////////
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3,

    //////////// KEY //////////
    input [3:0] KEY,

    //////////// LED //////////
    output [9:0] LEDR,

    //////////// SW //////////
    input [9:0] SW,

    //////////// VGA //////////
    output VGA_BLANK_N,
    output [7:0] VGA_B,
    output VGA_CLK,
    output [7:0] VGA_G,
    output VGA_HS,
    output [7:0] VGA_R,
    output VGA_SYNC_N,
    output VGA_VS
);

wire clk;
wire rst;

assign clk = CLOCK_50;
assign rst = SW[0];

wire [9:0] SW_db;

debounce_switches db(
    .clk(clk),
    .rst(rst),
    .SW(SW),
    .SW_db(SW_db)
);

// VGA DRIVER
wire active_pixels;
wire frame_done;
wire [9:0] x;
wire [9:0] y;

// Sprite signals
wire [14:0] sprite_address;
wire [23:0] sprite_color;
wire sprite_on;

wire [9:0] player_x;
wire [9:0] player_y;
wire [1:0] hearts;

// Three heart squares (16x16 pixels each)
wire block1 =
    (x >= 10'd10 && x < 10'd26) &&
    (y >= 10'd10 && y < 10'd26);

wire block2 =
    (x >= 10'd30 && x < 10'd46) &&
    (y >= 10'd10 && y < 10'd26);

wire block3 =
    (x >= 10'd50 && x < 10'd66) &&
    (y >= 10'd10 && y < 10'd26);

wire blocks_on =
    (block1 && hearts >= 1) ||
    (block2 && hearts >= 2) ||
    (block3 && hearts >= 3);

wire [3:0] heart_dx =
    block1 ? (x - 10'd10) :
    block2 ? (x - 10'd30) :
             (x - 10'd50);

wire [3:0] heart_dy = y - 10'd10;

// Other variables
wire [9:0] obstacle_x;
wire [9:0] obstacle_y;
wire game_over;
wire game_paused;
wire obstacle_on;
wire frame_tick;

reg last_frame;

assign frame_tick = frame_done && !last_frame;

always @(posedge CLOCK_50 or negedge rst) begin
    if (!rst)
        last_frame <= 1'b0;
    else
        last_frame <= frame_done;
end

// At 8000 distance, schedule the rocket after the next lab sequence.
wire [13:0] distance_travelled;
wire ending_active, ending_complete;
wire rocket_ready; // True when the rocket scene has finished scrolling into view
// After reaching 8000, do not create any NEW coins or obstacles.
// Existing objects can continue to update until the rocket is fully visible.
wire spawn_new_objects = (distance_travelled < 14'd9000) &&
                         !ending_complete && !rocket_ready;
wire objects_keep_moving = !game_paused && !game_over &&
                           hearts != 2'd0 && !rocket_ready && !ending_complete;

// +0.5 pixel/frame for every 50 coins collected.
// Alternate an extra pixel on successive frames for the half step.
// Cap at +7 pixels/frame (700+ coins), retaining the 3-bit ports.
reg half_pixel_phase;
always @(posedge clk or negedge rst) begin
    if (!rst)
        half_pixel_phase <= 1'b0;
    else if (frame_tick)
        half_pixel_phase <= ~half_pixel_phase;
end

wire [3:0] half_speed_steps =
    (coin_count >= 14'd700) ? 4'd14 :
    (coin_count / 14'd50);
wire [2:0] difficulty_boost =
    half_speed_steps[3:1] +
    (half_speed_steps[0] && half_pixel_phase ? 3'd1 : 3'd0);

wire normal_play = !game_paused && !game_over &&
                   hearts != 2'd0 && !ending_active && !ending_complete;

distance_tracker #(.SPEED_PX_PER_FRAME(14'd3)) my_distance (
    .clk(clk), .rst_n(rst), .frame_tick(frame_tick),
    .enable(normal_play), .distance(distance_travelled),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3)
);
rocket_ending #(.END_DISTANCE(14'd8000)) my_ending (
    .clk(clk), .rst_n(rst), .frame_tick(frame_tick),
    .distance(distance_travelled),
    .player_x(player_x), .player_y(player_y),
    .rocket_ready(rocket_ready),
    .ending_active(ending_active), .ending_complete(ending_complete)
);

// Instantiate player sprite
character_draw my_player_sprite(
    .x(x),
    .y(y),
    .player_x(player_x),
    .player_y(player_y),
    .sprite_on(sprite_on)
);

// Instantiate game control
game_control my_game(
    .clk(CLOCK_50),
    .rst_n(rst),
    .frame_tick(frame_tick),
    .move_n(KEY),
    .spawn_enable(spawn_new_objects), // NEW game_control port
    .player_x(player_x),
    .player_y(player_y),
    .obstacle_x(obstacle_x),
    .obstacle_y(obstacle_y),
    .hearts(hearts),
    .game_over(game_over),
    .game_paused(game_paused)
);

// Instantiate obstacle draw
obstacle_draw my_obstacle(
    .x(x),
    .y(y),
    .obstacle_x(obstacle_x),
    .obstacle_y(obstacle_y),
    .obstacle_on(obstacle_on)
);

// Independently spawned colored laser and white rocket hazards.
wire extra_pixel_on;
wire [23:0] extra_pixel_rgb;
wire extra_obstacle_collision;
extra_obstacle_manager my_extra_obstacles (
    .clk(clk), .rst_n(rst), .frame_tick(frame_tick),
    .move_enable(objects_keep_moving), // freeze during heart-loss pause and game over
    .spawn_enable(spawn_new_objects && objects_keep_moving),
    .coin_count(coin_count),
    .speed_boost(difficulty_boost),
    .pixel_x(x), .pixel_y(y),
    .player_x(player_x), .player_y(player_y),
    .pixel_on(extra_pixel_on),
    .pixel_rgb(extra_pixel_rgb),
    .collision(extra_obstacle_collision)
);

// Feed a hit from any extra obstacle into the existing heart_lives
// collision detector, without modifying heart_lives itself.
// Only independently spawned random hazards cause obstacle damage.
// Park the legacy obstacle's collision box outside the playable area.
wire [9:0] damage_obstacle_x = extra_obstacle_collision ? player_x : 10'd700;
wire [9:0] damage_obstacle_y = extra_obstacle_collision ? player_y : 10'd470;

// Laser bounding box and local coordinates (30 x 90 pixels)
wire laser_box =
    (x >= obstacle_x && x < obstacle_x + 10'd30) &&
    (y >= obstacle_y && y < obstacle_y + 10'd90);

wire [5:0] laser_dx = laser_box ? (x - obstacle_x) : 6'd0;
wire [6:0] laser_dy = laser_box ? (y - obstacle_y) : 7'd0;

wire [23:0] laser_rgb;
wire laser_transparent;

laser_obstacle_sprite my_laser_sprite (
    .variant(obstacle_y[1:0] == 2'd3 ? 2'd2 : obstacle_y[1:0]),
    .x(laser_dx),
    .y(laser_dy),
    .rgb(laser_rgb),
    .transparent(laser_transparent)
);

// Old fixed obstacle is no longer drawn: the random manager draws all
// red/blue/yellow lasers and rocket blocks instead.
wire laser_pixel_on = 1'b0;

// Heart sprite
wire [23:0] heart_rgb;
wire heart_transparent;

//Instantiate heart lives
heart_lives my_hearts (
    .clk(clk),
    .rst_n(rst),
    .frame_tick(frame_tick && !game_paused && !game_over && !rocket_ready),
    .player_x(player_x),
    .player_y(player_y),
    .obstacle_x(damage_obstacle_x),
    .obstacle_y(damage_obstacle_y),
    .hearts(hearts)
);

//Instantiate heart sprite
heart_sprite my_heart (
    .x(heart_dx),
    .y(heart_dy),
    .rgb(heart_rgb),
    .transparent(heart_transparent)
);

wire heart_pixel_on =
    active_pixels &&
    blocks_on &&
    !heart_transparent;

// Internal VGA color signals
wire [7:0] frame_R;
wire [7:0] frame_G;
wire [7:0] frame_B;

reg [14:0] the_vga_draw_frame_write_mem_address;
reg [23:0] the_vga_draw_frame_write_mem_data;
reg the_vga_draw_frame_write_a_pixel;

vga_frame_driver my_frame_driver(
    .clk(clk),
    .rst(rst),

    .active_pixels(active_pixels),
    .frame_done(frame_done),

    .x(x),
    .y(y),

    .VGA_BLANK_N(VGA_BLANK_N),
    .VGA_CLK(VGA_CLK),
    .VGA_HS(VGA_HS),
    .VGA_SYNC_N(VGA_SYNC_N),
    .VGA_VS(VGA_VS),
    .VGA_B(frame_B),
    .VGA_G(frame_G),
    .VGA_R(frame_R),

    .the_vga_draw_frame_write_mem_address(the_vga_draw_frame_write_mem_address),
    .the_vga_draw_frame_write_mem_data(the_vga_draw_frame_write_mem_data),
    .the_vga_draw_frame_write_a_pixel(the_vga_draw_frame_write_a_pixel)
);

assign LEDR = player_y;

// Spawn 100-coin formations; hidden during the rocket ending.
wire [999:0] coin_x, coin_y;
wire [13:0] coin_count;
coin_spawn_counter my_coin_logic (
    .clk(clk), .rst_n(rst), .frame_tick(frame_tick),
    .enable(objects_keep_moving), // existing coins move and can be collected
    .speed_boost(difficulty_boost), // match background scroll speed
    .spawn_enable(spawn_new_objects), // NEW coin_spawn_counter port
    .player_x(player_x), .player_y(player_y),
    .coin_x(coin_x), .coin_y(coin_y), .coin_count(coin_count)
);
wire spawned_coin_on;
wire [23:0] spawned_coin_rgb;
coin_draw my_spawned_coins (
    .x(x), .y(y), .coin_x(coin_x), .coin_y(coin_y),
    .coin_on(spawned_coin_on), .coin_rgb(spawned_coin_rgb)
);

// ---------------- Coin counter on VGA ----------------
wire counter_on;
wire [23:0] counter_rgb;
coin_counter my_coin_counter (
  .pixel_x(x), .pixel_y(y),
  .coin_count(coin_count),
  .coin_on(counter_on),
  .coin_rgb(counter_rgb)
);



// ---- Instantiate Game Background Module ----------------------------------

// ------------------------------------------
// SCROLLING BACKGROUND SIGNALS
// ------------------------------------------

wire [9:0] scroll_x;
wire [2:0] bg_select;

wire [23:0] bg_rgb;

wire [23:0] lab_door_rgb;
wire [23:0] lab_no_door_rgb;
wire [23:0] fish_shark_rgb;
wire [23:0] fish_turtle_rgb;
wire [23:0] cave_rgb;

// Scale 160x120 images up to 640x480
wire [7:0] bg_x = scroll_x[9:2];
wire [6:0] bg_y = y[8:2];

// ------------------------------------------
// INSTANTIATE SCROLLING CONTROLLER
// ------------------------------------------

background_scroll_rocket my_scroll (
    .clk(clk),
    .rst_n(rst),
    .frame_tick(frame_tick),
    .enable(!game_paused && !game_over && hearts != 2'd0 && !rocket_ready && !ending_complete),
    .rocket_request(ending_active),
    .speed_boost(difficulty_boost),
    .rocket_ready(rocket_ready),
    .x(x),
    .scroll_x(scroll_x),
    .bg_select(bg_select)
);

// ------------------------------------------
// BACKGROUND 1A: LAB WITH DOOR
// ------------------------------------------

background_lab_door my_lab_door (
    .clk(clk),
    .x(bg_x),
    .y(bg_y),
    .rgb(lab_door_rgb)
);

// ------------------------------------------
// BACKGROUND 1B: LAB WITHOUT DOOR
// ------------------------------------------

background_lab_no_door my_lab_no_door (
    .clk(clk),
    .x(bg_x),
    .y(bg_y),
    .rgb(lab_no_door_rgb)
);

// ------------------------------------------
// BACKGROUND 2A: FISH WITH SHARK
// ------------------------------------------

background_fish_shark my_fish_shark (
    .clk(clk),
    .x(bg_x),
    .y(bg_y),
    .rgb(fish_shark_rgb)
);

// ------------------------------------------
// BACKGROUND 2B: FISH WITH TURTLE
// ------------------------------------------

background_fish_turtle my_fish_turtle (
    .clk(clk),
    .x(bg_x),
    .y(bg_y),
    .rgb(fish_turtle_rgb)
);

// ------------------------------------------
// BACKGROUND 3: CAVE
// ------------------------------------------

background_cave my_cave (
    .clk(clk),
    .x(bg_x),
    .y(bg_y),
    .rgb(cave_rgb)
);

// Final rocket scene ROM: full 160x120 image, 4x display scaling.
wire [23:0] rocket_bg_rgb;
background_escape_rocket my_rocket_bg (
    .clk(clk), .x(bg_x), .y(bg_y), .rgb(rocket_bg_rgb)
);

// Delay selection to match ROM read timing
reg [2:0] bg_select_d;

always @(posedge clk) begin
    bg_select_d <= bg_select;
end

// ------------------------------------------
// SELECT BACKGROUND COLOR
// ------------------------------------------

assign bg_rgb =
    (bg_select_d == 3'd6) ? rocket_bg_rgb :
    (bg_select_d == 3'd0) ? lab_door_rgb :
    (bg_select_d == 3'd1) ? lab_no_door_rgb :
    (bg_select_d == 3'd2) ? fish_shark_rgb :
    (bg_select_d == 3'd3) ? fish_turtle_rgb :
                            cave_rgb;

// VGA pixel coordinates
wire [9:0] pixel_x = x;
wire [9:0] pixel_y = y;

// Character position
wire [9:0] cube_x = player_x;
wire [9:0] cube_y = player_y;

wire [9:0] dx = pixel_x - cube_x;
wire [9:0] dy = pixel_y - cube_y;

wire in_cube =
    (pixel_x >= cube_x) &&
    (pixel_x < cube_x + 32) &&
    (pixel_y >= cube_y) &&
    (pixel_y < cube_y + 32);

wire walk_frame = 1'b0;

wire [23:0] guy_rgb;
wire guy_transparent;

guy_sprite guy0 (
    .x(dx[4:2]),
    .y(dy[4:2]),
    .frame_sel(walk_frame),
    .rgb(guy_rgb),
    .transparent(guy_transparent)
);

// Coin code
wire [23:0] coin_rgb;
wire coin_transparent;
wire coin_on;

wire [3:0] coin_dx = x - 10'd576;
wire [3:0] coin_dy = y - 10'd10;

coin_sprite coin_icon (
    .x(coin_dx),
    .y(coin_dy),
    .rgb(coin_rgb),
    .transparent(coin_transparent)
);

assign coin_on =
    (x >= 10'd576 && x < 10'd592) &&
    (y >= 10'd10 && y < 10'd26);

// Red border only when game_over is active
// Red border when a heart is lost or game ends
wire game_over_border =
    (game_paused || game_over || hearts == 0) &&
    (x < 10'd8 || x > 10'd631 ||
     y < 10'd8 || y > 10'd471);
	  
// Large red rectangle for final game-over image
wire game_over_rectangle =
    (hearts == 2'd0) &&
    (x >= 10'd120 && x < 10'd520) &&
    (y >= 10'd120 && y < 10'd360);
	 
// Game over image local coordinates
wire [8:0] game_over_dx =
    game_over_rectangle ? (x - 10'd120) : 9'd0;

wire [7:0] game_over_dy =
    game_over_rectangle ? (y - 10'd120) : 8'd0;

// Game over image color
wire [23:0] game_over_rgb;

// Instantiate game over sprite
game_over_sprite my_game_over_image (
    .clk(clk),
    .x(game_over_dx),
    .y(game_over_dy),
    .rgb(game_over_rgb)
);

//Success image color 
wire [23:0] win_rgb;

wire win_rectangle =
    ending_complete &&
    (x >= 10'd120 && x < 10'd520) &&
    (y >= 10'd120 && y < 10'd360);

wire [8:0] win_dx =
    win_rectangle ? (x - 10'd120) : 9'd0;

wire [7:0] win_dy =
    win_rectangle ? (y - 10'd120) : 8'd0;

success_screen my_win_image (
    .clk(clk),
    .x(win_dx),
    .y(win_dy),
    .rgb(win_rgb)
);


wire win_border =
    ending_complete &&
    (x < 10'd8 || x > 10'd631 ||
     y < 10'd8 || y > 10'd471);

// Foreground pixel detection (background ROM already has one clock delay)
wire player_pixel_on = active_pixels && in_cube && !guy_transparent;
wire spawned_pixel_on = active_pixels && spawned_coin_on && !rocket_ready;
wire obstacle_fallback_on = 1'b0; // Disable legacy fixed obstacle drawing

wire foreground_on =
    (rocket_ready ? (player_pixel_on || heart_pixel_on || counter_on) :
    (game_over_border || heart_pixel_on || counter_on ||
     player_pixel_on || laser_pixel_on || extra_pixel_on ||
     spawned_pixel_on || obstacle_fallback_on));

// Preserve original foreground color priority
wire [23:0] foreground_rgb =
    (game_over_border && !rocket_ready) ? 24'hFF0000 :
    heart_pixel_on ? heart_rgb :
    counter_on ? counter_rgb :
    player_pixel_on ? guy_rgb :
    (laser_pixel_on && !rocket_ready) ? laser_rgb :
    (extra_pixel_on && !rocket_ready) ? extra_pixel_rgb :
    spawned_pixel_on ? spawned_coin_rgb :
    24'hE62832;

// Align foreground and game-over selection with synchronous image ROMs
reg game_over_image_on;
reg win_rectangle_d;
reg win_border_d;
reg [9:0] x_d, y_d;
reg foreground_on_d;
reg [23:0] foreground_rgb_d;

always @(posedge clk) begin
    x_d <= x;
    y_d <= y;
    game_over_image_on <= active_pixels && game_over_rectangle && !rocket_ready;
    win_rectangle_d <= active_pixels && win_rectangle;
    win_border_d <= active_pixels && win_border;
    foreground_on_d <= foreground_on;
    foreground_rgb_d <= foreground_rgb;
end

// Final color priority: game-over image, foreground, then background

wire [23:0] out_rgb =
    win_rectangle_d ? win_rgb :
    win_border_d ? 24'h00FF00 :
    game_over_image_on ? game_over_rgb :
    foreground_on_d ? foreground_rgb_d :
    bg_rgb;


// VGA outputs
assign VGA_R = out_rgb[23:16];
assign VGA_G = out_rgb[15:8];
assign VGA_B = out_rgb[7:0];

endmodule