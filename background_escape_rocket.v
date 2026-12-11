// Exact 160x120 RGB24 artwork extracted from escape rocket(1).gif.
// Synchronous 1-clock ROM output; connect like existing background_* modules.
// x = VGA x >> 2; y = VGA y >> 2 for 4x scaling to 640x480.
module background_escape_rocket (
    input clk,
    input [7:0] x,
    input [6:0] y,
    output reg [23:0] rgb
);
    reg [23:0] rom [0:19199];
    wire [14:0] address = ({7'd0, y} * 15'd160) + {7'd0, x};
    initial begin
        $readmemh("background_escape_rocket.hex", rom);
    end

    always @(posedge clk) begin
        if (x < 8'd160 && y < 7'd120)
            rgb <= rom[address];
        else
            rgb <= 24'h000000;
    end
endmodule
