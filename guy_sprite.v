module guy_sprite (
    input  wire [2:0]  x,
    input  wire [2:0]  y,
    input  wire        frame_sel,
    output reg  [23:0] rgb,
    output wire        transparent
);

    // ---- palette indices -------------------------------------------------
    localparam [3:0] C_TRANS = 4'd0;  // transparent
    localparam [3:0] C_HAIR    = 4'd1;  // #4A2E21
    localparam [3:0] C_SKIN    = 4'd2;  // #EDCA8C
    localparam [3:0] C_YELLOW  = 4'd3;  // #C0B604
    localparam [3:0] C_EYE     = 4'd4;  // #000000
    localparam [3:0] C_GRAY    = 4'd5;  // #646464
    localparam [3:0] C_DKGRAY  = 4'd6;  // #464544
    localparam [3:0] C_RED     = 4'd7;  // #C00404
    localparam [3:0] C_BLUE    = 4'd8;  // #21429B

    // ---- pixel ROM: {frame_sel, y, x} -> palette index ---------------------
    reg [3:0] idx;
    always @(*) begin
        case ({frame_sel, y, x})
            7'd0  : idx = C_TRANS;  // f0 y0 x0
            7'd1  : idx = C_TRANS;  // f0 y0 x1
            7'd2  : idx = C_HAIR;  // f0 y0 x2
            7'd3  : idx = C_HAIR;  // f0 y0 x3
            7'd4  : idx = C_HAIR;  // f0 y0 x4
            7'd5  : idx = C_HAIR;  // f0 y0 x5
            7'd6  : idx = C_TRANS;  // f0 y0 x6
            7'd7  : idx = C_TRANS;  // f0 y0 x7
            7'd8  : idx = C_TRANS;  // f0 y1 x0
            7'd9  : idx = C_TRANS;  // f0 y1 x1
            7'd10 : idx = C_HAIR;  // f0 y1 x2
            7'd11 : idx = C_SKIN;  // f0 y1 x3
            7'd12 : idx = C_SKIN;  // f0 y1 x4
            7'd13 : idx = C_SKIN;  // f0 y1 x5
            7'd14 : idx = C_TRANS;  // f0 y1 x6
            7'd15 : idx = C_TRANS;  // f0 y1 x7
            7'd16 : idx = C_TRANS;  // f0 y2 x0
            7'd17 : idx = C_YELLOW;  // f0 y2 x1
            7'd18 : idx = C_HAIR;  // f0 y2 x2
            7'd19 : idx = C_EYE;  // f0 y2 x3
            7'd20 : idx = C_SKIN;  // f0 y2 x4
            7'd21 : idx = C_EYE;  // f0 y2 x5
            7'd22 : idx = C_TRANS;  // f0 y2 x6
            7'd23 : idx = C_TRANS;  // f0 y2 x7
            7'd24 : idx = C_GRAY;  // f0 y3 x0
            7'd25 : idx = C_YELLOW;  // f0 y3 x1
            7'd26 : idx = C_HAIR;  // f0 y3 x2
            7'd27 : idx = C_SKIN;  // f0 y3 x3
            7'd28 : idx = C_SKIN;  // f0 y3 x4
            7'd29 : idx = C_SKIN;  // f0 y3 x5
            7'd30 : idx = C_TRANS;  // f0 y3 x6
            7'd31 : idx = C_TRANS;  // f0 y3 x7
            7'd32 : idx = C_GRAY;  // f0 y4 x0
            7'd33 : idx = C_DKGRAY;  // f0 y4 x1
            7'd34 : idx = C_RED;  // f0 y4 x2
            7'd35 : idx = C_BLUE;  // f0 y4 x3
            7'd36 : idx = C_SKIN;  // f0 y4 x4
            7'd37 : idx = C_BLUE;  // f0 y4 x5
            7'd38 : idx = C_RED;  // f0 y4 x6
            7'd39 : idx = C_TRANS;  // f0 y4 x7
            7'd40 : idx = C_GRAY;  // f0 y5 x0
            7'd41 : idx = C_YELLOW;  // f0 y5 x1
            7'd42 : idx = C_SKIN;  // f0 y5 x2
            7'd43 : idx = C_BLUE;  // f0 y5 x3
            7'd44 : idx = C_BLUE;  // f0 y5 x4
            7'd45 : idx = C_BLUE;  // f0 y5 x5
            7'd46 : idx = C_SKIN;  // f0 y5 x6
            7'd47 : idx = C_TRANS;  // f0 y5 x7
            7'd48 : idx = C_TRANS;  // f0 y6 x0
            7'd49 : idx = C_DKGRAY;  // f0 y6 x1
            7'd50 : idx = C_DKGRAY;  // f0 y6 x2
            7'd51 : idx = C_BLUE;  // f0 y6 x3
            7'd52 : idx = C_BLUE;  // f0 y6 x4
            7'd53 : idx = C_BLUE;  // f0 y6 x5
            7'd54 : idx = C_TRANS;  // f0 y6 x6
            7'd55 : idx = C_TRANS;  // f0 y6 x7
            7'd56 : idx = C_TRANS;  // f0 y7 x0
            7'd57 : idx = C_TRANS;  // f0 y7 x1
            7'd58 : idx = C_TRANS;  // f0 y7 x2
            7'd59 : idx = C_HAIR;  // f0 y7 x3
            7'd60 : idx = C_TRANS;  // f0 y7 x4
            7'd61 : idx = C_HAIR;  // f0 y7 x5
            7'd62 : idx = C_TRANS;  // f0 y7 x6
            7'd63 : idx = C_TRANS;  // f0 y7 x7
            7'd64 : idx = C_TRANS;  // f1 y0 x0
            7'd65 : idx = C_TRANS;  // f1 y0 x1
            7'd66 : idx = C_HAIR;  // f1 y0 x2
            7'd67 : idx = C_HAIR;  // f1 y0 x3
            7'd68 : idx = C_HAIR;  // f1 y0 x4
            7'd69 : idx = C_HAIR;  // f1 y0 x5
            7'd70 : idx = C_TRANS;  // f1 y0 x6
            7'd71 : idx = C_TRANS;  // f1 y0 x7
            7'd72 : idx = C_TRANS;  // f1 y1 x0
            7'd73 : idx = C_TRANS;  // f1 y1 x1
            7'd74 : idx = C_HAIR;  // f1 y1 x2
            7'd75 : idx = C_SKIN;  // f1 y1 x3
            7'd76 : idx = C_SKIN;  // f1 y1 x4
            7'd77 : idx = C_SKIN;  // f1 y1 x5
            7'd78 : idx = C_TRANS;  // f1 y1 x6
            7'd79 : idx = C_TRANS;  // f1 y1 x7
            7'd80 : idx = C_YELLOW;  // f1 y2 x0
            7'd81 : idx = C_YELLOW;  // f1 y2 x1
            7'd82 : idx = C_HAIR;  // f1 y2 x2
            7'd83 : idx = C_SKIN;  // f1 y2 x3
            7'd84 : idx = C_EYE;  // f1 y2 x4
            7'd85 : idx = C_SKIN;  // f1 y2 x5
            7'd86 : idx = C_TRANS;  // f1 y2 x6
            7'd87 : idx = C_TRANS;  // f1 y2 x7
            7'd88 : idx = C_YELLOW;  // f1 y3 x0
            7'd89 : idx = C_YELLOW;  // f1 y3 x1
            7'd90 : idx = C_HAIR;  // f1 y3 x2
            7'd91 : idx = C_SKIN;  // f1 y3 x3
            7'd92 : idx = C_SKIN;  // f1 y3 x4
            7'd93 : idx = C_SKIN;  // f1 y3 x5
            7'd94 : idx = C_TRANS;  // f1 y3 x6
            7'd95 : idx = C_TRANS;  // f1 y3 x7
            7'd96 : idx = C_DKGRAY;                                                                                                                                                                                                                                                                  // f1 y4 x0
            7'd97 : idx = C_GRAY;  // f1 y4 x1
            7'd98 : idx = C_DKGRAY;  // f1 y4 x2
            7'd99 : idx = C_BLUE;  // f1 y4 x3
            7'd100: idx = C_SKIN;  // f1 y4 x4
            7'd101: idx = C_BLUE;  // f1 y4 x5
            7'd102: idx = C_RED;  // f1 y4 x6
            7'd103: idx = C_TRANS;  // f1 y4 x7
            7'd104: idx = C_DKGRAY;  // f1 y5 x0
            7'd105: idx = C_DKGRAY;  // f1 y5 x1
            7'd106: idx = C_GRAY;  // f1 y5 x2
            7'd107: idx = C_BLUE;  // f1 y5 x3
            7'd108: idx = C_BLUE;  // f1 y5 x4
            7'd109: idx = C_GRAY;  // f1 y5 x5
            7'd110: idx = C_SKIN;  // f1 y5 x6
            7'd111: idx = C_TRANS;  // f1 y5 x7
            7'd112: idx = C_DKGRAY;  // f1 y6 x0
            7'd113: idx = C_DKGRAY;  // f1 y6 x1
            7'd114: idx = C_DKGRAY;  // f1 y6 x2
            7'd115: idx = C_GRAY;  // f1 y6 x3
            7'd116: idx = C_GRAY;  // f1 y6 x4
            7'd117: idx = C_BLUE;  // f1 y6 x5
            7'd118: idx = C_TRANS;  // f1 y6 x6
            7'd119: idx = C_TRANS;  // f1 y6 x7
            7'd120: idx = C_TRANS;  // f1 y7 x0
            7'd121: idx = C_TRANS;  // f1 y7 x1
            7'd122: idx = C_TRANS;  // f1 y7 x2
            7'd123: idx = C_TRANS;  // f1 y7 x3
            7'd124: idx = C_HAIR;  // f1 y7 x4
            7'd125: idx = C_HAIR;  // f1 y7 x5
            7'd126: idx = C_TRANS;  // f1 y7 x6
            7'd127: idx = C_TRANS;  // f1 y7 x7
            default: idx = C_TRANS;
        endcase
    end

    assign transparent = (idx == C_TRANS);

    // ---- palette: index -> 24-bit colour -----------------------------------
    always @(*) begin
        case (idx)
            C_HAIR   : rgb = 24'h4A2E21;
            C_SKIN   : rgb = 24'hEDCA8C;
            C_YELLOW : rgb = 24'hC0B604;
            C_EYE    : rgb = 24'h000000;
            C_GRAY   : rgb = 24'h646464;
            C_DKGRAY : rgb = 24'h464544;
            C_RED    : rgb = 24'hC00404;
            C_BLUE   : rgb = 24'h21429B;
            default  : rgb = 24'h000000;  // transparent (ignored)
        endcase
    end

endmodule

