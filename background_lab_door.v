module background_lab_door (
    input clk,
    input [7:0] x,
    input [6:0] y,
    output reg [23:0] rgb
);
    // 160 x 120, indexed RGB palette; one-clock ROM read.
    reg [6:0] pixel_rom [0:19199];
    reg [6:0] pixel_index;
    wire [14:0] address = (15'd160 * y) + x;
    initial $readmemh("background_lab_door.mem", pixel_rom);
    always @(posedge clk) begin
        if (x < 8'd160 && y < 7'd120)
            pixel_index <= pixel_rom[address];
        else
            pixel_index <= 7'd0;
    end
    always @(*) begin
        case (pixel_index)
            7'h0: rgb = 24'h393939;
            7'h1: rgb = 24'h5B5B5B;
            7'h2: rgb = 24'h707070;
            7'h3: rgb = 24'h484848;
            7'h4: rgb = 24'h6A4444;
            7'h5: rgb = 24'h5D5852;
            7'h6: rgb = 24'h5F554A;
            7'h7: rgb = 24'h990000;
            7'h8: rgb = 24'hAD5555;
            7'h9: rgb = 24'hFF4F4F;
            7'hA: rgb = 24'h7A2D2D;
            7'hB: rgb = 24'hA32A2A;
            7'hC: rgb = 24'hB21414;
            7'hD: rgb = 24'h845858;
            7'hE: rgb = 24'h5E564E;
            7'hF: rgb = 24'hD61717;
            7'h10: rgb = 24'hFF2424;
            7'h11: rgb = 24'hFF0000;
            7'h12: rgb = 24'h844444;
            7'h13: rgb = 24'hE53B3B;
            7'h14: rgb = 24'hCC2727;
            7'h15: rgb = 24'h67625D;
            7'h16: rgb = 24'h8E4F4F;
            7'h17: rgb = 24'hFF4848;
            7'h18: rgb = 24'h414141;
            7'h19: rgb = 24'h535353;
            7'h1A: rgb = 24'hB73838;
            7'h1B: rgb = 24'h7F7F7F;
            7'h1C: rgb = 24'h891717;
            7'h1D: rgb = 24'h514A41;
            7'h1E: rgb = 24'hAD2D2D;
            7'h1F: rgb = 24'h777777;
            7'h20: rgb = 24'hD65252;
            7'h21: rgb = 24'hBC3E3E;
            7'h22: rgb = 24'h282828;
            7'h23: rgb = 24'h3E3E3E;
            7'h24: rgb = 24'h4C4C4C;
            7'h25: rgb = 24'h747474;
            7'h26: rgb = 24'h7B7B7B;
            7'h27: rgb = 24'hFFDB00;
            7'h28: rgb = 24'h847B44;
            7'h29: rgb = 24'hAD9B2D;
            7'h2A: rgb = 24'h4E4E4E;
            7'h2B: rgb = 24'hD6BB17;
            7'h2C: rgb = 24'hA39124;
            7'h2D: rgb = 24'h353535;
            7'h2E: rgb = 24'h515151;
            7'h2F: rgb = 24'h343434;
            7'h30: rgb = 24'h2B2B2B;
            7'h31: rgb = 24'h5E5E5E;
            7'h32: rgb = 24'h474747;
            7'h33: rgb = 24'h3A3A3A;
            7'h34: rgb = 24'h938714;
            7'h35: rgb = 24'h2E2E2E;
            7'h36: rgb = 24'hFFE700;
            7'h37: rgb = 24'h706A31;
            7'h38: rgb = 24'h3B3B3B;
            7'h39: rgb = 24'h464646;
            7'h3A: rgb = 24'h444444;
            7'h3B: rgb = 24'h646464;
            7'h3C: rgb = 24'hA09420;
            7'h3D: rgb = 24'h585858;
            7'h3E: rgb = 24'h616161;
            7'h3F: rgb = 24'h323232;
            7'h40: rgb = 24'hCFBD10;
            7'h41: rgb = 24'h525252;
            7'h42: rgb = 24'h3D3D3D;
            7'h43: rgb = 24'h4D4D4D;
            7'h44: rgb = 24'h555555;
            7'h45: rgb = 24'h383838;
            7'h46: rgb = 24'hA49C00;
            7'h47: rgb = 24'hD1C100;
            7'h48: rgb = 24'hE8D400;
            7'h49: rgb = 24'hBBAF00;
            7'h4A: rgb = 24'h666214;
            7'h4B: rgb = 24'h47451E;
            7'h4C: rgb = 24'h9D975F;
            7'h4D: rgb = 24'hCBBF4E;
            default: rgb = 24'h000000;
        endcase
    end
endmodule
