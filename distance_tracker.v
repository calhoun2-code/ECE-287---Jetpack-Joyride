
 // Distance units are scrolling pixels, not real-world meters.
 // Set SPEED_PX_PER_FRAME to match the background's effective speed.
module distance_tracker #(
    parameter [13:0] SPEED_PX_PER_FRAME = 14'd3
)(
    input clk,
    input rst_n,
    input frame_tick,
    input enable,
    output reg [13:0] distance,
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3
);
    // Clamp at 9999 rather than wrapping the score back to zero.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            distance <= 14'd0;
        else if (frame_tick && enable) begin
            if (distance >= 14'd9999 - SPEED_PX_PER_FRAME)
                distance <= 14'd9999;
            else
                distance <= distance + SPEED_PX_PER_FRAME;
        end
    end

    function [6:0] seg7;
        input [3:0] n;
        begin
            case (n)
                4'd0: seg7=7'b1000000;
                4'd1: seg7=7'b1111001;
                4'd2: seg7=7'b0100100;
                4'd3: seg7=7'b0110000;
                4'd4: seg7=7'b0011001;
                4'd5: seg7=7'b0010010;
                4'd6: seg7=7'b0000010;
                4'd7: seg7=7'b1111000;
                4'd8: seg7=7'b0000000;
                4'd9: seg7=7'b0010000;
                default: seg7=7'b1111111;
            endcase
        end
    endfunction

    assign HEX0 = seg7(distance % 14'd10);
    assign HEX1 = seg7((distance / 14'd10) % 14'd10);
    assign HEX2 = seg7((distance / 14'd100) % 14'd10);
    assign HEX3 = seg7((distance / 14'd1000) % 14'd10);
endmodule