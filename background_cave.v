module background_cave (
    input clk,
    input [7:0] x,
    input [6:0] y,
    output reg [23:0] rgb
);
    // 160 x 120, indexed RGB palette; one-clock ROM read.
    reg [5:0] pixel_rom [0:19199];
    reg [5:0] pixel_index;
    wire [14:0] address = (15'd160 * y) + x;
    initial $readmemh("background_cave.mem", pixel_rom);
    always @(posedge clk) begin
        if (x < 8'd160 && y < 7'd120)
            pixel_index <= pixel_rom[address];
        else
            pixel_index <= 6'd0;
    end
    always @(*) begin
        case (pixel_index)
            6'h0: rgb = 24'h2F1E1E;
            6'h1: rgb = 24'h312020;
            6'h2: rgb = 24'h53251F;
            6'h3: rgb = 24'h6E3023;
            6'h4: rgb = 24'h9A391D;
            6'h5: rgb = 24'h23191A;
            6'h6: rgb = 24'h221313;
            6'h7: rgb = 24'h261B1B;
            6'h8: rgb = 24'h833826;
            6'h9: rgb = 24'h792F1F;
            6'hA: rgb = 24'hC6682A;
            6'hB: rgb = 24'h592921;
            6'hC: rgb = 24'h221919;
            6'hD: rgb = 24'h251717;
            6'hE: rgb = 24'h321311;
            6'hF: rgb = 24'h3E1E1B;
            6'h10: rgb = 24'h441812;
            6'h11: rgb = 24'h382626;
            6'h12: rgb = 24'h311B1B;
            6'h13: rgb = 24'h4A211C;
            6'h14: rgb = 24'h60251B;
            6'h15: rgb = 24'h481C17;
            6'h16: rgb = 24'h391714;
            6'h17: rgb = 24'h231011;
            6'h18: rgb = 24'h321715;
            6'h19: rgb = 24'h2E1312;
            6'h1A: rgb = 24'h381310;
            6'h1B: rgb = 24'h6E2718;
            6'h1C: rgb = 24'h2C1211;
            6'h1D: rgb = 24'h532119;
            6'h1E: rgb = 24'h2A1312;
            6'h1F: rgb = 24'h3C1A17;
            6'h20: rgb = 24'h3E2828;
            6'h21: rgb = 24'h642B21;
            6'h22: rgb = 24'h581C12;
            6'h23: rgb = 24'h612014;
            6'h24: rgb = 24'h3C1B19;
            6'h25: rgb = 24'h261312;
            6'h26: rgb = 24'hCB4612;
            6'h27: rgb = 24'h872C15;
            6'h28: rgb = 24'h792815;
            6'h29: rgb = 24'h952D10;
            6'h2A: rgb = 24'h41140F;
            6'h2B: rgb = 24'hB8390C;
            6'h2C: rgb = 24'h6F2111;
            6'h2D: rgb = 24'h59170C;
            6'h2E: rgb = 24'hB42A05;
            6'h2F: rgb = 24'hA92002;
            6'h30: rgb = 24'h8D1A03;
            6'h31: rgb = 24'hE73B03;
            6'h32: rgb = 24'hFC8F02;
            6'h33: rgb = 24'hE2530C;
            6'h34: rgb = 24'h741604;
            6'h35: rgb = 24'hD62D01;
            6'h36: rgb = 24'h422D2D;
            6'h37: rgb = 24'h47312F;
            6'h38: rgb = 24'h4E3634;
            6'h39: rgb = 24'h513A37;
            6'h3A: rgb = 24'h533B39;
            6'h3B: rgb = 24'h5D3C37;
            6'h3C: rgb = 24'h5F4440;
            6'h3D: rgb = 24'h614742;
            6'h3E: rgb = 24'h674742;
            6'h3F: rgb = 24'h76534A;
            default: rgb = 24'h000000;
        endcase
    end
endmodule
