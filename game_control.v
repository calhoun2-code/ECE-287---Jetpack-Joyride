module game_control(
    input clk,
    input rst_n,
    input frame_tick,
    input [3:0] move_n,
    input [1:0] hearts,
    input spawn_enable,
    output reg [9:0] player_x,
    output reg [9:0] player_y,
    output reg [9:0] obstacle_x,
    output reg [9:0] obstacle_y,
    output reg game_over,
    output reg game_paused
);
    reg [7:0] random_number;
    reg [3:0] speed;
    reg signed [9:0] velocity_y;

    // Restart variables
    reg [27:0] restart_timer;
    reg [1:0] previous_hearts;

    parameter PLAYER_SIZE = 10'd32;
    parameter GRAVITY = 10'sd1;
    parameter JUMP_STRENGTH = -10'sd10;

    // Five seconds using the 50 MHz clock
    parameter RESTART_DELAY = 28'd50000000;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            player_x <= 10'd10;
            player_y <= 10'd220;
            obstacle_x <= 10'd600;
            obstacle_y <= 10'd200;
            random_number <= 8'd73;
            speed <= 4'd4;
            game_over <= 1'b0;
            game_paused <= 1'b0;
            velocity_y <= 10'sd0;
            restart_timer <= 28'd0;
            previous_hearts <= 2'd3;
        end else begin
            // Keep track of remaining hearts
            previous_hearts <= hearts;

            // PERMANENT GAME OVER
            if (hearts == 2'd0) begin
                game_over <= 1'b1;
                game_paused <= 1'b0;
                restart_timer <= 28'd0;
            end
            // DETECT WHEN A HEART IS LOST
            else if (hearts < previous_hearts) begin
                game_paused <= 1'b1;
                restart_timer <= 28'd0;
            end
            // FIVE-SECOND RESTART DELAY
            else if (game_paused) begin
                // Hold legacy obstacle position throughout the pause.

                if (restart_timer < RESTART_DELAY - 1) begin
                    restart_timer <= restart_timer + 1'b1;
                end else begin
                    // Reset player position
                    player_x <= 10'd10;
                    player_y <= 10'd220;
                    // Reset obstacle position only if spawning is allowed.
                    if (spawn_enable) begin
                        obstacle_x <= 10'd600;
                        obstacle_y <= 10'd200;
                    end
                    velocity_y <= 10'sd0;
                    speed <= 4'd4;
                    // Resume the game
                    game_paused <= 1'b0;
                    restart_timer <= 28'd0;
                end
            end
            // NORMAL GAME MOVEMENT
            else if (frame_tick && !game_over) begin
                // Random number generator
                random_number <= {
                    random_number[6:0],
                    random_number[7] ^ random_number[5] ^
                    random_number[4] ^ random_number[3]
                };
                // LEFT MOVEMENT - KEY[3]
                if (!move_n[3] && move_n[2]) begin
                    if (player_x > 10'd4)
                        player_x <= player_x - 10'd4;
                end
                // RIGHT MOVEMENT - KEY[2]
                else if (!move_n[2] && move_n[3]) begin
                    if (player_x < 10'd604)
                        player_x <= player_x + 10'd4;
                end
                // FLY UP - KEY[0]
                if (!move_n[0]) begin
                    if (player_y > 10'd40)
                        player_y <= player_y - 10'd4;
                    else
                        player_y <= 10'd40;
                    velocity_y <= 10'sd0;
                end
                // GRAVITY
                else if (player_y < 10'd408) begin
                    if (velocity_y < 10'sd4)
                        velocity_y <= velocity_y + GRAVITY;
                    if (player_y + velocity_y >= 10'd408) begin
                        player_y <= 10'd408;
                        velocity_y <= 10'sd0;
                    end else begin
                        player_y <= player_y + velocity_y;
                    end
                end else begin
                    player_y <= 10'd408;
                    velocity_y <= 10'sd0;
                end
                // OBSTACLE MOVEMENT
                if (obstacle_x > 10'd30 && obstacle_x <= 10'd640) begin
                    obstacle_x <= obstacle_x - speed;
                end else begin
                    if (spawn_enable) begin
                        obstacle_x <= 10'd640;
                        obstacle_y <= 10'd40 + random_number;
                        if (speed < 4'd9)
                            speed <= speed + 1'b1;
                    end else begin
                        // Do not spawn again once spawning is disabled.
                        obstacle_x <= 10'd1023;
                    end
                end
            end
        end
    end
endmodule
