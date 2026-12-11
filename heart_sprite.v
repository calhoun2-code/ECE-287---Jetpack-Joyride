module heart_sprite (
    input  wire [3:0]  x,
    input  wire [3:0]  y,
    output reg  [23:0] rgb,
    output wire        transparent
);

    // ---- palette indices -------------------------------------------------
    localparam [1:0] C_TRANS = 2'd0;  // transparent
    localparam [1:0] C_RED   = 2'd1;  // #FF2B2B
    localparam [1:0] C_DARK  = 2'd2;  // #B10000
    localparam [1:0] C_LIGHT = 2'd3;  // #FF5C5C

    // ---- pixel ROM: {y, x} -> palette index -------------------------------
    reg [1:0] idx;

    always @(*) begin
        case ({y, x})

            // C_RED pixels
            8'd18  : idx = C_RED;  // y1 x2
            8'd19  : idx = C_RED;  // y1 x3
            8'd28  : idx = C_RED;  // y1 x12
            8'd29  : idx = C_RED;  // y1 x13
            8'd33  : idx = C_RED;  // y2 x1
            8'd34  : idx = C_RED;  // y2 x2
            8'd35  : idx = C_RED;  // y2 x3
            8'd36  : idx = C_RED;  // y2 x4
            8'd43  : idx = C_RED;  // y2 x11
            8'd44  : idx = C_RED;  // y2 x12
            8'd45  : idx = C_RED;  // y2 x13
            8'd46  : idx = C_RED;  // y2 x14
            8'd49  : idx = C_RED;  // y3 x1
            8'd52  : idx = C_RED;  // y3 x4
            8'd53  : idx = C_RED;  // y3 x5
            8'd58  : idx = C_RED;  // y3 x10
            8'd59  : idx = C_RED;  // y3 x11
            8'd60  : idx = C_RED;  // y3 x12
            8'd61  : idx = C_RED;  // y3 x13
            8'd62  : idx = C_RED;  // y3 x14
            8'd65  : idx = C_RED;  // y4 x1
            8'd66  : idx = C_RED;  // y4 x2
            8'd67  : idx = C_RED;  // y4 x3
            8'd68  : idx = C_RED;  // y4 x4
            8'd69  : idx = C_RED;  // y4 x5
            8'd70  : idx = C_RED;  // y4 x6
            8'd73  : idx = C_RED;  // y4 x9
            8'd74  : idx = C_RED;  // y4 x10
            8'd75  : idx = C_RED;  // y4 x11
            8'd76  : idx = C_RED;  // y4 x12
            8'd77  : idx = C_RED;  // y4 x13
            8'd78  : idx = C_RED;  // y4 x14
            8'd81  : idx = C_RED;  // y5 x1
            8'd82  : idx = C_RED;  // y5 x2
            8'd83  : idx = C_RED;  // y5 x3
            8'd84  : idx = C_RED;  // y5 x4
            8'd86  : idx = C_RED;  // y5 x6
            8'd87  : idx = C_RED;  // y5 x7
            8'd88  : idx = C_RED;  // y5 x8
            8'd89  : idx = C_RED;  // y5 x9
            8'd90  : idx = C_RED;  // y5 x10
            8'd91  : idx = C_RED;  // y5 x11
            8'd92  : idx = C_RED;  // y5 x12
            8'd93  : idx = C_RED;  // y5 x13
            8'd94  : idx = C_RED;  // y5 x14
            8'd97  : idx = C_RED;  // y6 x1
            8'd98  : idx = C_RED;  // y6 x2
            8'd99  : idx = C_RED;  // y6 x3
            8'd100 : idx = C_RED;  // y6 x4
            8'd101 : idx = C_RED;  // y6 x5
            8'd103 : idx = C_RED;  // y6 x7
            8'd104 : idx = C_RED;  // y6 x8
            8'd105 : idx = C_RED;  // y6 x9
            8'd106 : idx = C_RED;  // y6 x10
            8'd107 : idx = C_RED;  // y6 x11
            8'd108 : idx = C_RED;  // y6 x12
            8'd109 : idx = C_RED;  // y6 x13
            8'd110 : idx = C_RED;  // y6 x14
            8'd113 : idx = C_RED;  // y7 x1
            8'd114 : idx = C_RED;  // y7 x2
            8'd115 : idx = C_RED;  // y7 x3
            8'd116 : idx = C_RED;  // y7 x4
            8'd117 : idx = C_RED;  // y7 x5
            8'd118 : idx = C_RED;  // y7 x6
            8'd120 : idx = C_RED;  // y7 x8
            8'd121 : idx = C_RED;  // y7 x9
            8'd122 : idx = C_RED;  // y7 x10
            8'd123 : idx = C_RED;  // y7 x11
            8'd124 : idx = C_RED;  // y7 x12
            8'd125 : idx = C_RED;  // y7 x13
            8'd126 : idx = C_RED;  // y7 x14
            8'd129 : idx = C_RED;  // y8 x1
            8'd130 : idx = C_RED;  // y8 x2
            8'd131 : idx = C_RED;  // y8 x3
            8'd132 : idx = C_RED;  // y8 x4
            8'd133 : idx = C_RED;  // y8 x5
            8'd134 : idx = C_RED;  // y8 x6
            8'd135 : idx = C_RED;  // y8 x7
            8'd136 : idx = C_RED;  // y8 x8
            8'd137 : idx = C_RED;  // y8 x9
            8'd138 : idx = C_RED;  // y8 x10
            8'd139 : idx = C_RED;  // y8 x11
            8'd140 : idx = C_RED;  // y8 x12
            8'd141 : idx = C_RED;  // y8 x13
            8'd142 : idx = C_RED;  // y8 x14
            8'd146 : idx = C_RED;  // y9 x2
            8'd147 : idx = C_RED;  // y9 x3
            8'd148 : idx = C_RED;  // y9 x4
            8'd149 : idx = C_RED;  // y9 x5
            8'd150 : idx = C_RED;  // y9 x6
            8'd151 : idx = C_RED;  // y9 x7
            8'd152 : idx = C_RED;  // y9 x8
            8'd153 : idx = C_RED;  // y9 x9
            8'd154 : idx = C_RED;  // y9 x10
            8'd155 : idx = C_RED;  // y9 x11
            8'd156 : idx = C_RED;  // y9 x12
            8'd157 : idx = C_RED;  // y9 x13
            8'd163 : idx = C_RED;  // y10 x3
            8'd164 : idx = C_RED;  // y10 x4
            8'd165 : idx = C_RED;  // y10 x5
            8'd166 : idx = C_RED;  // y10 x6
            8'd167 : idx = C_RED;  // y10 x7
            8'd168 : idx = C_RED;  // y10 x8
            8'd169 : idx = C_RED;  // y10 x9
            8'd170 : idx = C_RED;  // y10 x10
            8'd171 : idx = C_RED;  // y10 x11
            8'd172 : idx = C_RED;  // y10 x12
            8'd180 : idx = C_RED;  // y11 x4
            8'd181 : idx = C_RED;  // y11 x5
            8'd182 : idx = C_RED;  // y11 x6
            8'd183 : idx = C_RED;  // y11 x7
            8'd184 : idx = C_RED;  // y11 x8
            8'd185 : idx = C_RED;  // y11 x9
            8'd186 : idx = C_RED;  // y11 x10
            8'd187 : idx = C_RED;  // y11 x11
            8'd197 : idx = C_RED;  // y12 x5
            8'd198 : idx = C_RED;  // y12 x6
            8'd199 : idx = C_RED;  // y12 x7
            8'd200 : idx = C_RED;  // y12 x8
            8'd201 : idx = C_RED;  // y12 x9
            8'd202 : idx = C_RED;  // y12 x10
            8'd214 : idx = C_RED;  // y13 x6
            8'd215 : idx = C_RED;  // y13 x7
            8'd216 : idx = C_RED;  // y13 x8
            8'd217 : idx = C_RED;  // y13 x9
            8'd231 : idx = C_RED;  // y14 x7
            8'd232 : idx = C_RED;  // y14 x8

            // C_DARK pixels
            8'd2   : idx = C_DARK;  // y0 x2
            8'd3   : idx = C_DARK;  // y0 x3
            8'd12  : idx = C_DARK;  // y0 x12
            8'd13  : idx = C_DARK;  // y0 x13
            8'd17  : idx = C_DARK;  // y1 x1
            8'd20  : idx = C_DARK;  // y1 x4
            8'd27  : idx = C_DARK;  // y1 x11
            8'd30  : idx = C_DARK;  // y1 x14
            8'd32  : idx = C_DARK;  // y2 x0
            8'd37  : idx = C_DARK;  // y2 x5
            8'd42  : idx = C_DARK;  // y2 x10
            8'd47  : idx = C_DARK;  // y2 x15
            8'd48  : idx = C_DARK;  // y3 x0
            8'd54  : idx = C_DARK;  // y3 x6
            8'd57  : idx = C_DARK;  // y3 x9
            8'd63  : idx = C_DARK;  // y3 x15
            8'd64  : idx = C_DARK;  // y4 x0
            8'd71  : idx = C_DARK;  // y4 x7
            8'd72  : idx = C_DARK;  // y4 x8
            8'd79  : idx = C_DARK;  // y4 x15
            8'd80  : idx = C_DARK;  // y5 x0
            8'd95  : idx = C_DARK;  // y5 x15
            8'd96  : idx = C_DARK;  // y6 x0
            8'd111 : idx = C_DARK;  // y6 x15
            8'd112 : idx = C_DARK;  // y7 x0
            8'd127 : idx = C_DARK;  // y7 x15
            8'd128 : idx = C_DARK;  // y8 x0
            8'd143 : idx = C_DARK;  // y8 x15
            8'd145 : idx = C_DARK;  // y9 x1
            8'd158 : idx = C_DARK;  // y9 x14
            8'd162 : idx = C_DARK;  // y10 x2
            8'd173 : idx = C_DARK;  // y10 x13
            8'd179 : idx = C_DARK;  // y11 x3
            8'd188 : idx = C_DARK;  // y11 x12
            8'd196 : idx = C_DARK;  // y12 x4
            8'd203 : idx = C_DARK;  // y12 x11
            8'd213 : idx = C_DARK;  // y13 x5
            8'd218 : idx = C_DARK;  // y13 x10
            8'd230 : idx = C_DARK;  // y14 x6
            8'd233 : idx = C_DARK;  // y14 x9
            8'd247 : idx = C_DARK;  // y15 x7
            8'd248 : idx = C_DARK;  // y15 x8

            // C_LIGHT pixels
            8'd50  : idx = C_LIGHT;  // y3 x2
            8'd51  : idx = C_LIGHT;  // y3 x3
            8'd85  : idx = C_LIGHT;  // y5 x5
            8'd102 : idx = C_LIGHT;  // y6 x6
            8'd119 : idx = C_LIGHT;  // y7 x7

            default: idx = C_TRANS;
        endcase
    end

    assign transparent = (idx == C_TRANS);

    // ---- palette: index -> 24-bit colour ---------------------------------
    always @(*) begin
        case (idx)
            C_RED   : rgb = 24'hFF2B2B;
            C_DARK  : rgb = 24'hB10000;
            C_LIGHT : rgb = 24'hFF5C5C;
            default : rgb = 24'h000000;  // transparent (ignored)
        endcase
    end

endmodule