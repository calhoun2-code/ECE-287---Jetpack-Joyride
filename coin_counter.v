module coin_counter (
    input [9:0] pixel_x,
    input [9:0] pixel_y,
    input [13:0] coin_count,
    output coin_on,
    output [23:0] coin_rgb
);
    // HUD hearts occupy y=10..25. Coin icon and digits share that row.
    // Icon x=536..551, digit glyphs x=562..621.
    function [14:0] font3x5;
        input [3:0] n;
        begin
            case(n)
                0: font3x5=15'b111101101101111;
                1: font3x5=15'b010110010010111;
                2: font3x5=15'b111001111100111;
                3: font3x5=15'b111001111001111;
                4: font3x5=15'b101101111001001;
                5: font3x5=15'b111100111001111;
                6: font3x5=15'b111100111101111;
                7: font3x5=15'b111001001001001;
                8: font3x5=15'b111101111101111;
                9: font3x5=15'b111101111001111;
                default: font3x5=15'd0;
            endcase
        end
    endfunction

    wire digits_box = pixel_x >= 10'd562 && pixel_x < 10'd622 &&
                      pixel_y >= 10'd10 && pixel_y < 10'd25;
    wire [5:0] digit_offset = pixel_x - 10'd562;
    wire [1:0] digit_index = digit_offset / 6'd16;
    wire [3:0] local_x = digit_offset % 6'd16;
    wire [3:0] local_y = pixel_y - 10'd10;
    wire [3:0] n =
        (digit_index==0) ? (coin_count/1000)%10 :
        (digit_index==1) ? (coin_count/100)%10 :
        (digit_index==2) ? (coin_count/10)%10 : coin_count%10;
    wire [14:0] glyph = font3x5(n);
    wire digit_pixel = digits_box && local_x < 4'd12 &&
        glyph[14 - ((local_y/3)*3) - (local_x/4)];

    wire icon_box = pixel_x >= 10'd536 && pixel_x < 10'd552 &&
                    pixel_y >= 10'd10 && pixel_y < 10'd26;
    wire [23:0] icon_rgb;
    wire icon_transparent;
    coin_sprite icon (
        .x(pixel_x - 10'd536),
        .y(pixel_y - 10'd10),
        .rgb(icon_rgb),
        .transparent(icon_transparent)
    );
    wire icon_pixel = icon_box && !icon_transparent;
    assign coin_on = digit_pixel || icon_pixel;
    assign coin_rgb = icon_pixel ? icon_rgb : 24'hFFD21E;
	 
endmodule