module coin_spawn_counter (
    input clk,
    input rst_n,
    input frame_tick,
    input enable,
    input [9:0] player_x,
    input [9:0] player_y,
    input spawn_enable,
    input [2:0] speed_boost, // Same shared movement boost as background
    output reg [999:0] coin_x,
    output reg [999:0] coin_y,
    output reg [13:0] coin_count
);
    parameter [9:0] COIN_SPEED = 10'd3;
    reg [1:0] pattern;
    reg [7:0] random_number;
    reg signed [11:0] scroll_x;
    reg [9:0] top_y;
    reg [99:0] collected;
    reg [99:0] hit;
    reg [6:0] picked_coins;

    integer i, row_num, col_num, px, py;
    reg [23:0] row_bits;

    // Heart/square: 8x8, star: 9x9, ECE 287: 24x5.
    // Every visible coin sprite remains 16x16; smaller shapes use fewer coins.
    function [23:0] pattern_row;
        input [1:0] p;
        input [3:0] r;
        begin
            pattern_row = 24'd0;
            case (p)
                2'd0: begin // HEART
                    case (r)
                        4'd0: pattern_row = 24'b000000000000000110011000;
                        4'd1: pattern_row = 24'b000000000000001111111100;
                        4'd2: pattern_row = 24'b000000000000001111111100;
                        4'd3: pattern_row = 24'b000000000000001111111100;
                        4'd4: pattern_row = 24'b000000000000000111111000;
                        4'd5: pattern_row = 24'b000000000000000011110000;
                        4'd6: pattern_row = 24'b000000000000000001100000;
                        4'd7: pattern_row = 24'b000000000000000001100000;
                        default: pattern_row = 24'd0;
                    endcase
                end
                2'd1: begin // FILLED SQUARE
                    case (r)
                        4'd0: pattern_row = 24'b000000000000001111111100;
                        4'd1: pattern_row = 24'b000000000000001111111100;
                        4'd2: pattern_row = 24'b000000000000001111111100;
                        4'd3: pattern_row = 24'b000000000000001111111100;
                        4'd4: pattern_row = 24'b000000000000001111111100;
                        4'd5: pattern_row = 24'b000000000000001111111100;
                        4'd6: pattern_row = 24'b000000000000001111111100;
                        4'd7: pattern_row = 24'b000000000000001111111100;
                        default: pattern_row = 24'd0;
                    endcase
                end
                2'd2: begin // STAR
                    case (r)
                        4'd0: pattern_row = 24'b000000000000000000100000;
                        4'd1: pattern_row = 24'b000000000000000001110000;
                        4'd2: pattern_row = 24'b000000000000001111111110;
                        4'd3: pattern_row = 24'b000000000000000111111100;
                        4'd4: pattern_row = 24'b000000000000000011111000;
                        4'd5: pattern_row = 24'b000000000000000011111000;
                        4'd6: pattern_row = 24'b000000000000000111011100;
                        4'd7: pattern_row = 24'b000000000000001100000110;
                        4'd8: pattern_row = 24'b000000000000001000000010;
                        default: pattern_row = 24'd0;
                    endcase
                end
                2'd3: begin // ECE 287
                    case (r)
                        4'd0: pattern_row = 24'b111011101110011101110111;
                        4'd1: pattern_row = 24'b100010001000000101010001;
                        4'd2: pattern_row = 24'b110010001100011101110010;
                        4'd3: pattern_row = 24'b100010001000010001010010;
                        4'd4: pattern_row = 24'b111011101110011101110010;
                        default: pattern_row = 24'd0;
                    endcase
                end
                default: pattern_row = 24'd0;
            endcase
        end
    endfunction

    always @(*) begin
        coin_x = {100{10'd900}};
        coin_y = {100{10'd900}};
        hit = 100'd0;
        picked_coins = 7'd0;
        row_num = 0;
        col_num = 0;
        px = 0;
        py = 0;
        row_bits = 24'd0;

        for (i = 0; i < 100; i = i + 1) begin
            // ECE uses 20 allocated positions/row (18 glyph columns
            // plus two unused slots); shapes use 10 allocated/row.
            if (pattern == 2'd3) begin
                row_num = i / 20;
                col_num = i % 20;
            end else begin
                row_num = i / 10;
                col_num = i % 10;
            end
            row_bits = pattern_row(pattern, row_num[3:0]);

            if (((pattern == 2'd0 || pattern == 2'd1) &&
                  row_num < 8 && col_num < 8 && row_bits[9-col_num]) ||
                ((pattern == 2'd2) &&
                  row_num < 9 && col_num < 9 && row_bits[9-col_num]) ||
                ((pattern == 2'd3) &&
                  row_num < 5 && col_num < 18 &&
                  row_bits[23-(col_num + (col_num/3) + ((col_num>=9) ? 1 : 0))])) begin
                if (!collected[i]) begin
                    if (pattern == 2'd3)
                        px = scroll_x +
                             (col_num + col_num/3 + ((col_num>=9) ? 1 : 0))*16;
                    else
                        px = scroll_x + col_num*16;
                    py = top_y + row_num*16;
                    if (px >= 0 && px <= 624 && py >= 0 && py <= 464) begin
                        coin_x[i*10 +: 10] = px[9:0];
                        coin_y[i*10 +: 10] = py[9:0];
                        if ((player_x < px + 16) &&
                            (player_x + 32 > px) &&
                            (player_y < py + 16) &&
                            (player_y + 32 > py)) begin
                            hit[i] = 1'b1;
                            picked_coins = picked_coins + 7'd1;
                        end
                    end
                end
            end
        end
    end

    // Shuffle bag: all four patterns appear exactly once per round.
    // The 4-bit mask marks patterns not yet shown this round.
    reg [3:0] unused_patterns;

    wire [3:0] available_patterns =
        (unused_patterns == 4'b0000) ? 4'b1111 : unused_patterns;

    // Random starting point; scan cyclically for an unused pattern.
    function [1:0] choose_pattern;
        input [3:0] available;
        input [1:0] start_index;
        reg [1:0] candidate;
        reg found;
        integer j;
        begin
            choose_pattern = 2'd0;
            found = 1'b0;
            for (j = 0; j < 4; j = j + 1) begin
                candidate = start_index + j;
                if (!found && available[candidate]) begin
                    choose_pattern = candidate;
                    found = 1'b1;
                end
            end
        end
    endfunction

    wire [1:0] next_pattern = choose_pattern(
        available_patterns, random_number[7:6] ^ random_number[3:2]
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pattern <= 2'd0;
            unused_patterns <= 4'b1110; // Heart starts the first round.
            random_number <= 8'd73;
            scroll_x <= 12'sd650;
            top_y <= 10'd120;
            collected <= 100'd0;
            coin_count <= 14'd0;
        end else if (frame_tick && enable) begin
            random_number <= {random_number[6:0],
                random_number[7] ^ random_number[5] ^
                random_number[4] ^ random_number[3]};
            coin_count <= coin_count + {7'd0, picked_coins};
            collected <= collected | hit;
            if ((pattern == 2'd3 && scroll_x < -12'sd384) ||
                (pattern == 2'd2 && scroll_x < -12'sd144) ||
                (pattern != 2'd3 && pattern != 2'd2 &&
                 scroll_x < -12'sd128)) begin
                if (spawn_enable) begin
                    scroll_x <= 12'sd650;
                    pattern <= next_pattern;
                    unused_patterns <= available_patterns &
                                       ~(4'b0001 << next_pattern);
                    top_y <= 10'd60 + {3'b000, random_number[7:1]};
                    collected <= 100'd0;
                end
                // spawn_enable=0: keep finished pattern off-screen.
            end else begin
                // Already spawned coins keep moving until off-screen.
                scroll_x <= scroll_x - $signed({1'b0, COIN_SPEED})
                             - $signed({9'd0, speed_boost});
            end
        end
    end
endmodule
