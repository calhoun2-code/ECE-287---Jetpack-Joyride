
module heart_lives (
    input clk,
    input rst_n,
    input frame_tick,
    input [9:0] player_x,
    input [9:0] player_y,
    input [9:0] obstacle_x,
    input [9:0] obstacle_y,
    output reg [1:0] hearts
);

    reg [8:0] hit_cooldown;
    reg hit_previous;

    wire hit_obstacle =
        (player_x < obstacle_x + 10'd30) &&
        (player_x + 10'd32 > obstacle_x) &&
        (player_y < obstacle_y + 10'd90) &&
        (player_y + 10'd32 > obstacle_y);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hearts <= 2'd3;
            hit_cooldown <= 9'd0;
            hit_previous <= 1'b0;
        end
        else if (frame_tick) begin

            hit_previous <= hit_obstacle;

            if (hit_cooldown != 9'd0)
                hit_cooldown <= hit_cooldown - 1'b1;

            if (hit_obstacle &&
                !hit_previous &&
                hit_cooldown == 9'd0 &&
                hearts != 2'd0) begin

                hearts <= hearts - 1'b1;
                hit_cooldown <= 9'd120;

            end
        end
    end
endmodule
