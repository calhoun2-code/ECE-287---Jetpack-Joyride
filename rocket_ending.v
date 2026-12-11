// Schedules the rocket at END_DISTANCE, but allows its existing
// moving background to scroll in before enabling rocket collision.
module rocket_ending #(
    parameter [13:0] END_DISTANCE = 14'd8000
)(
    input clk,
    input rst_n,
    input frame_tick,
    input [13:0] distance,
    input [9:0] player_x,
    input [9:0] player_y,
    input rocket_ready,
    output reg ending_active,
    output reg ending_complete
);
    // Keep existing rocket hitbox: x 424..591, y 200..443.
    wire rocket_collision =
        (player_x < 10'd592) &&
        ({1'b0, player_x} + 11'd32 > 11'd424) &&
        (player_y < 10'd444) &&
        ({1'b0, player_y} + 11'd32 > 11'd200);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ending_active <= 1'b0;
            ending_complete <= 1'b0;
        end else if (frame_tick) begin
            if (!ending_active && distance >= END_DISTANCE)
                ending_active <= 1'b1;
            if (ending_active && rocket_ready && rocket_collision)
                ending_complete <= 1'b1;
        end
    end
endmodule
