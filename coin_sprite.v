module coin_sprite (
    input  wire [3:0] x,
    input  wire [3:0] y,
    output reg  [23:0] rgb,
    output wire        transparent
);

    // Exact 16 x 16 pixel coin image.
    // Palette index 0 is transparent.
    localparam [2:0] C0 = 3'd0;
    localparam [2:0] C1 = 3'd1; // dark gold
    localparam [2:0] C2 = 3'd2; // gold
    localparam [2:0] C3 = 3'd3; // bright yellow
    localparam [2:0] C4 = 3'd4; // shadow gold

    reg [47:0] row_data;
    reg [2:0] idx;

    always @(*) begin
        row_data = 48'd0;

        case (y)
            4'd0: row_data = {C0, C0, C0, C0, C1, C1, C1, C1, C1, C1, C1, C1, C0, C0, C0, C0};
            4'd1: row_data = {C0, C0, C0, C1, C2, C2, C2, C2, C2, C2, C2, C2, C1, C0, C0, C0};
            4'd2: row_data = {C0, C0, C1, C2, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1, C0, C0};
            4'd3: row_data = {C0, C1, C2, C3, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1, C0};
            4'd4: row_data = {C1, C2, C3, C3, C3, C3, C4, C4, C4, C4, C4, C3, C3, C3, C2, C1};
            4'd5: row_data = {C1, C2, C3, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd6: row_data = {C1, C2, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd7: row_data = {C1, C2, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd8: row_data = {C1, C2, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd9: row_data = {C1, C2, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd10: row_data = {C1, C2, C3, C3, C3, C4, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1};
            4'd11: row_data = {C1, C2, C3, C3, C3, C3, C4, C4, C4, C4, C4, C3, C3, C3, C2, C1};
            4'd12: row_data = {C0, C1, C2, C3, C3, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1, C0};
            4'd13: row_data = {C0, C0, C1, C2, C3, C3, C3, C3, C3, C3, C3, C3, C2, C1, C0, C0};
            4'd14: row_data = {C0, C0, C0, C1, C2, C2, C2, C2, C2, C2, C2, C2, C1, C0, C0, C0};
            4'd15: row_data = {C0, C0, C0, C0, C1, C1, C1, C1, C1, C1, C1, C1, C0, C0, C0, C0};
            default: row_data = 48'd0;
        endcase

        idx = row_data[(15 - x) * 3 +: 3];
    end

    assign transparent = (idx == C0);

    always @(*) begin
        case (idx)
            C1: rgb = 24'hBEA300;
            C2: rgb = 24'hFFDB00;
            C3: rgb = 24'hFFE33E;
            C4: rgb = 24'hA89002;
            default: rgb = 24'h000000;
        endcase
    end

endmodule
