// 100x60 ROM sprite, displayed at 4x to fill the 400x240 win popup.
// Local input x: 0..399, local input y: 0..239.
// One-clock-cycle latency, matching game_over_sprite synchronous ROM.
module success_screen (
    input clk,
    input [8:0] x,
    input [7:0] y,
    output reg [23:0] rgb
);
    reg [23:0] pixels [0:5999];
    wire [6:0] sx = x[8:2];
    wire [5:0] sy = y[7:2];
    wire [12:0] addr = sy * 13'd100 + sx;

    initial $readmemh("you_win.mem", pixels);

    always @(posedge clk) begin
        if (x < 9'd400 && y < 8'd240) begin
            if (x < 9'd12 || x >= 9'd388 ||
                y < 8'd8 || y >= 8'd232)
                rgb <= 24'h000000;
            else
                rgb <= pixels[addr];
        end else
            rgb <= 24'hFFFFFF;
    end
endmodule
