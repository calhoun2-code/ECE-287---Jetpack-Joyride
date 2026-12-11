module coin_draw (
    input [9:0] x,
    input [9:0] y,
    input [999:0] coin_x,
    input [999:0] coin_y,
    output wire coin_on,
    output wire [23:0] coin_rgb
);
    wire [99:0] box_on;
    wire [3:0] local_x [0:99];
    wire [3:0] local_y [0:99];
    genvar i;
    generate
        for (i = 0; i < 100; i = i + 1) begin: DRAW_COINS
            wire [9:0] cx = coin_x[i*10 +: 10];
            wire [9:0] cy = coin_y[i*10 +: 10];
            // Use widened arithmetic to avoid 10-bit wraparound.
            assign box_on[i] =
                (x >= cx && {1'b0,x} < {1'b0,cx} + 11'd16) &&
                (y >= cy && {1'b0,y} < {1'b0,cy} + 11'd16);
            assign local_x[i] = x - cx;
            assign local_y[i] = y - cy;
        end
    endgenerate

    reg candidate_on;
    reg [3:0] selected_x, selected_y;
    integer k;
    always @(*) begin
        candidate_on = 1'b0;
        selected_x = 4'd0;
        selected_y = 4'd0;
        for (k = 0; k < 100; k = k + 1) begin
            if (box_on[k]) begin
                candidate_on = 1'b1;
                selected_x = local_x[k];
                selected_y = local_y[k];
            end
        end
    end

    wire [23:0] sprite_rgb;
    wire sprite_transparent;
    coin_sprite draw_coin (
        .x(selected_x),
        .y(selected_y),
        .rgb(sprite_rgb),
        .transparent(sprite_transparent)
    );

    // A transparent sprite pixel must not claim the foreground.
    assign coin_on = candidate_on && !sprite_transparent;
    assign coin_rgb = coin_on ? sprite_rgb : 24'd0;
	 
endmodule