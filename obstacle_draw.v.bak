module obstacle_draw(
    input [9:0] x,
    input [9:0] y,
    input [9:0] obstacle_x,
    input [9:0] obstacle_y,
    output obstacle_on
);

    assign obstacle_on =
        (x >= obstacle_x) &&
        (x < obstacle_x + 10'd30) &&
        (y >= obstacle_y) &&
        (y < obstacle_y + 10'd90);

endmodule
