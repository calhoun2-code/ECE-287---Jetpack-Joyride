module background_lab_no_door (
    input clk,
    input [7:0] x,
    input [6:0] y,
    output reg [23:0] rgb
);
    // 160 x 120, indexed RGB palette; one-clock ROM read.
    reg [5:0] pixel_rom [0:19199];
    reg [5:0] pixel_index;
    wire [14:0] address = (15'd160 * y) + x;
    initial $readmemh("background_lab_no_door.mem", pixel_rom);
    always @(posedge clk) begin
        if (x < 8'd160 && y < 7'd120)
            pixel_index <= pixel_rom[address];
        else
            pixel_index <= 6'd0;
    end
    always @(*) begin
        case (pixel_index)
            6'h0: rgb = 24'h393939;
            6'h1: rgb = 24'h484848;
            6'h2: rgb = 24'h5B5B5B;
            6'h3: rgb = 24'h6A4444;
            6'h4: rgb = 24'h5D5852;
            6'h5: rgb = 24'h5F554A;
            6'h6: rgb = 24'h990000;
            6'h7: rgb = 24'hAD5555;
            6'h8: rgb = 24'hFF4F4F;
            6'h9: rgb = 24'h7A2D2D;
            6'hA: rgb = 24'hA32A2A;
            6'hB: rgb = 24'hB21414;
            6'hC: rgb = 24'h845858;
            6'hD: rgb = 24'h5E564E;
            6'hE: rgb = 24'hD61717;
            6'hF: rgb = 24'hFF2424;
            6'h10: rgb = 24'hFF0000;
            6'h11: rgb = 24'h844444;
            6'h12: rgb = 24'hE53B3B;
            6'h13: rgb = 24'hCC2727;
            6'h14: rgb = 24'h67625D;
            6'h15: rgb = 24'h8E4F4F;
            6'h16: rgb = 24'hFF4848;
            6'h17: rgb = 24'h535353;
            6'h18: rgb = 24'hB73838;
            6'h19: rgb = 24'h7F7F7F;
            6'h1A: rgb = 24'h891717;
            6'h1B: rgb = 24'h514A41;
            6'h1C: rgb = 24'hAD2D2D;
            6'h1D: rgb = 24'h777777;
            6'h1E: rgb = 24'hD65252;
            6'h1F: rgb = 24'hBC3E3E;
            6'h20: rgb = 24'h3E3E3E;
            6'h21: rgb = 24'h747474;
            6'h22: rgb = 24'h7B7B7B;
            6'h23: rgb = 24'hFFDB00;
            6'h24: rgb = 24'h847B44;
            6'h25: rgb = 24'hAD9B2D;
            6'h26: rgb = 24'hD6BB17;
            6'h27: rgb = 24'hA39124;
            6'h28: rgb = 24'h000000;
            6'h29: rgb = 24'h9D975F;
            6'h2A: rgb = 24'hCBBF4E;
            default: rgb = 24'h000000;
        endcase
    end
endmodule
