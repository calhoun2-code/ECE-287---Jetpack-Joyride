module background_fish_turtle (
    input clk,
    input [7:0] x,
    input [6:0] y,
    output reg [23:0] rgb
);
    // 160 x 120, indexed RGB palette; one-clock ROM read.
    reg [4:0] pixel_rom [0:19199];
    reg [4:0] pixel_index;
    wire [14:0] address = (15'd160 * y) + x;
    initial $readmemh("background_fish_turtle.mem", pixel_rom);
    always @(posedge clk) begin
        if (x < 8'd160 && y < 7'd120)
            pixel_index <= pixel_rom[address];
        else
            pixel_index <= 5'd0;
    end
    always @(*) begin
        case (pixel_index)
            5'h0: rgb = 24'h393939;
            5'h1: rgb = 24'h3EB6F1;
            5'h2: rgb = 24'h484848;
            5'h3: rgb = 24'hA7E6FF;
            5'h4: rgb = 24'h237D3B;
            5'h5: rgb = 24'h000000;
            5'h6: rgb = 24'h534412;
            5'h7: rgb = 24'h413304;
            5'h8: rgb = 24'h286E32;
            5'h9: rgb = 24'h165B0D;
            5'hA: rgb = 24'h365232;
            5'hB: rgb = 24'h005F09;
            5'hC: rgb = 24'h00860D;
            5'hD: rgb = 24'hCFC500;
            5'hE: rgb = 24'hFFF200;
            5'hF: rgb = 24'h5100AA;
            5'h10: rgb = 24'h9400AA;
            5'h11: rgb = 24'hB1793F;
            5'h12: rgb = 24'hFFA300;
            5'h13: rgb = 24'h620000;
            5'h14: rgb = 24'hC20000;
            5'h15: rgb = 24'hB71400;
            5'h16: rgb = 24'hE900AA;
            5'h17: rgb = 24'h99006F;
            5'h18: rgb = 24'hFFF87C;
            5'h19: rgb = 24'h707070;
            5'h1A: rgb = 24'h9D975F;
            5'h1B: rgb = 24'hCBBF4E;
            default: rgb = 24'h000000;
        endcase
    end
endmodule
