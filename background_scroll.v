module background_scroll (
    input clk,
    input rst_n,
    input frame_tick,
    input enable,
    input [9:0] x,

    output reg [9:0] scroll_x,
    output reg [2:0] bg_select
);

    parameter [11:0] BG_SPEED = 12'd2;

    reg [11:0] bg_offset;

    wire [12:0] next_offset =
        {1'b0, bg_offset} + {1'b0, BG_SPEED};

    wire [12:0] shifted_x =
        {1'b0, bg_offset} + {3'b000, x};

    wire [12:0] wrapped_x =
        (shifted_x >= 13'd3840) ?
        shifted_x - 13'd3840 : shifted_x;

    // Move background every frame
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)
            bg_offset <= 12'd0;

        else if (frame_tick && enable) begin

            if (next_offset >= 13'd3840)
                bg_offset <= next_offset - 13'd3840;
            else
                bg_offset <= next_offset;

        end
    end

    // Select one of the six background panels
    always @(*) begin

        // LAB WITH DOOR
        if (wrapped_x < 13'd640) begin
            bg_select = 3'd0;
            scroll_x = wrapped_x;
        end

        // LAB WITHOUT DOOR
        else if (wrapped_x < 13'd1280) begin
            bg_select = 3'd1;
            scroll_x = wrapped_x - 13'd640;
        end

        // FISH WITH SHARK
        else if (wrapped_x < 13'd1920) begin
            bg_select = 3'd2;
            scroll_x = wrapped_x - 13'd1280;
        end

        // FISH WITH TURTLE
        else if (wrapped_x < 13'd2560) begin
            bg_select = 3'd3;
            scroll_x = wrapped_x - 13'd1920;
        end

        // FIRST CAVE
        else if (wrapped_x < 13'd3200) begin
            bg_select = 3'd4;
            scroll_x = wrapped_x - 13'd2560;
        end

        // SECOND CAVE
        else begin
            bg_select = 3'd5;
            scroll_x = wrapped_x - 13'd3200;
        end

    end

endmodule
