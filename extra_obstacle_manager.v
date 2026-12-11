// Four randomly spawned scrolling obstacles. All spawned objects move left on each
// enabled frame; after the 8000-pixel limit, no new obstacles are created.
// Types: red laser, blue laser, yellow laser, rocket in white outlined block.
module extra_obstacle_manager (
    input wire clk, rst_n, frame_tick, move_enable, spawn_enable,
    input wire [13:0] coin_count,
    input wire [2:0] speed_boost,
    input wire [9:0] pixel_x, pixel_y, player_x, player_y,
    output reg pixel_on,
    output reg [23:0] pixel_rgb,
    output reg collision
);

    // Number of obstacles allowed at each difficulty level
    wire [2:0] allowed_slots =
        (coin_count >= 14'd150) ? 3'd4 :
        (coin_count >= 14'd100) ? 3'd3 :
        (coin_count >= 14'd50)  ? 3'd2 : 3'd1;

    // Randomized spacing between obstacle spawns
    wire [9:0] spawn_gap =
        (coin_count >= 14'd150) ? 10'd26 :
        (coin_count >= 14'd100) ? 10'd38 :
        (coin_count >= 14'd50)  ? 10'd52 : 10'd68;

    // Preserve existing game speed
    wire signed [11:0] travel_per_frame =
        12'sd3 + $signed({9'd0, speed_boost});

    // Independent speed by obstacle type, including the existing difficulty boost.
    function signed [11:0] obstacle_step;
        input [1:0] variant;
        begin
            case (variant)
                2'd0: obstacle_step = travel_per_frame + 12'sd2;
                2'd1: obstacle_step = travel_per_frame + 12'sd3;
                2'd2: obstacle_step = travel_per_frame + 12'sd1;
                default: obstacle_step = travel_per_frame + 12'sd6;
            endcase
        end
    endfunction

    // Independent obstacle positions
    reg signed [11:0] pos_x [0:3];
    reg [9:0] pos_y [0:3];
    reg [1:0] kind [0:3];
    reg active [0:3];

    reg [9:0] spawn_timer;
    reg [15:0] rng;

    integer i, j, k;

    reg found_free_slot;
    reg [1:0] free_slot;

    wire [5:0] object_width [0:3];
    wire [6:0] object_height [0:3];

    wire [3:0] inside_object;
    wire [23:0] obj_rgb [0:3];
    wire [3:0] transparent;

    // Random obstacle type
    // 0 = Red laser
    // 1 = Blue laser
    // 2 = Yellow laser
    // 3 = Rocket
    wire [1:0] next_kind = {
        rng[13] ^ rng[7],
        rng[10] ^ rng[3]
    };

    // -----------------------------------------
    // FIND AN AVAILABLE OBSTACLE SLOT
    // -----------------------------------------

    always @(*) begin
        found_free_slot = 1'b0;
        free_slot = 2'd0;

        for (k = 0; k < 4; k = k + 1) begin
            if (!found_free_slot &&
                k < allowed_slots &&
                !active[k]) begin

                found_free_slot = 1'b1;
                free_slot = k[1:0];

            end
        end
    end

    // -----------------------------------------
    // OBSTACLE DRAWING
    // -----------------------------------------

    genvar g;

    generate
        for (g = 0; g < 4; g = g + 1) begin : DRAW

            // Preserve original obstacle dimensions
            assign object_width[g] =
                (kind[g] == 2'd3) ? 6'd40 : 6'd30;

            assign object_height[g] =
                (kind[g] == 2'd3) ? 7'd24 : 7'd90;

            assign inside_object[g] =
                active[g] &&
                ($signed({2'b00, pixel_x}) >= pos_x[g]) &&
                ($signed({2'b00, pixel_x}) <
                 pos_x[g] +
                 $signed({6'b0, object_width[g]})) &&
                (pixel_y >= pos_y[g]) &&
                (pixel_y <
                 pos_y[g] + {3'b000, object_height[g]});

            wire [5:0] dx =
                inside_object[g] ?
                ($signed({2'b00, pixel_x}) - pos_x[g]) :
                6'd0;

            wire [6:0] dy =
                inside_object[g] ?
                (pixel_y - pos_y[g]) :
                7'd0;

            // Preserve original laser and rocket sprites
            laser_obstacle_sprite obj_sprite (
                .x(dx),
                .y(dy),
                .variant(kind[g]),
                .rgb(obj_rgb[g]),
                .transparent(transparent[g])
            );

        end
    endgenerate

    // -----------------------------------------
    // PIXEL OUTPUT AND COLLISION DETECTION
    // -----------------------------------------

    always @(*) begin

        pixel_on = 1'b0;
        pixel_rgb = 24'h000000;
        collision = 1'b0;

        for (j = 0; j < 4; j = j + 1) begin

            if (inside_object[j] &&
                !transparent[j] &&
                !pixel_on) begin

                pixel_on = 1'b1;
                pixel_rgb = obj_rgb[j];

            end

            // Preserve existing collision detection
            if (active[j] &&
                ($signed({2'b00, player_x}) <
                 pos_x[j] +
                 $signed({6'b0, object_width[j]})) &&

                ($signed({2'b00, player_x}) +
                 12'sd32 > pos_x[j]) &&

                (player_y <
                 pos_y[j] + {3'b000, object_height[j]}) &&

                ({1'b0, player_y} + 11'd32 >
                 {1'b0, pos_y[j]}))

                collision = 1'b1;

        end
    end

    // -----------------------------------------
    // RANDOM SPAWNING AND OBSTACLE MOVEMENT
    // -----------------------------------------

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            rng <= 16'hACE1;
            spawn_timer <= 10'd35;

            for (i = 0; i < 4; i = i + 1) begin

                pos_x[i] <= 12'sd700;
                pos_y[i] <= 10'd80;
                kind[i] <= 2'd0;
                active[i] <= 1'b0;

            end

        end else if (frame_tick && move_enable) begin

            // Update pseudorandom number
            rng <= {
                rng[14:0],
                rng[15] ^ rng[13] ^
                rng[12] ^ rng[10]
            };

            // ---------------------------------
            // MOVE EVERY ACTIVE OBSTACLE
            // ---------------------------------

            for (i = 0; i < 4; i = i + 1) begin

                if (active[i]) begin

                    // Determine whether the next movement
                    // will take the entire obstacle off-screen
                    if ((pos_x[i] - obstacle_step(kind[i]) +
                         $signed({6'b0, object_width[i]}))
                         <= 12'sd0) begin

                        active[i] <= 1'b0;
                        pos_x[i] <= 12'sd700;

                    end else begin

                        // Always move from right to left
                        pos_x[i] <=
                            pos_x[i] - obstacle_step(kind[i]);

                    end
                end
            end

            // ---------------------------------
            // RANDOM OBSTACLE SPAWNING
            // ---------------------------------

            if (spawn_enable) begin

                if (spawn_timer != 10'd0) begin

                    spawn_timer <= spawn_timer - 10'd1;

                end else if (found_free_slot) begin

                    // Activate an unused obstacle
                    active[free_slot] <= 1'b1;

                    // Spawn outside the right edge
                    pos_x[free_slot] <= 12'sd640;

                    // About one in four spawns passes along the playable floor.
                    // Player bottom at rest is y=440 (408 + 32).
                    // Lasers end at y=440; rockets end at y=436.
                    if (rng[1:0] == 2'b00)
                        pos_y[free_slot] <= (next_kind == 2'd3) ?
                                            10'd412 : 10'd350;
                    else
                        pos_y[free_slot] <= 10'd40 + {2'b00, rng[12:5]};

                    // Randomly select laser or rocket
                    kind[free_slot] <= next_kind;

                    // Wait before spawning another obstacle
                    spawn_timer <=
                        spawn_gap + {4'd0, rng[9:4]};

                end
            end
        end
    end

endmodule