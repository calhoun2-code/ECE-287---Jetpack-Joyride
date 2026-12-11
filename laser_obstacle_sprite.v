// Four obstacle appearances: 0=red laser, 1=blue laser,
// 2=yellow laser, 3=rocket with transparent unused pixels in a 40x24 area.
// Transparent pixels are encoded as FF00FF in the .mem files.
module laser_obstacle_sprite (
    input wire [5:0] x,
    input wire [6:0] y,
    input wire [1:0] variant,
    output reg [23:0] rgb,
    output reg transparent
);
    reg [23:0] red_rom [0:2699];
    reg [23:0] blue_rom [0:2699];
    reg [23:0] yellow_rom [0:2699];
    reg [23:0] rocket_rom [0:539];
    initial begin
        $readmemh("red_laser.mem", red_rom);
        $readmemh("blue_laser.mem", blue_rom);
        $readmemh("yellow_laser.mem", yellow_rom);
        $readmemh("rocket_obstacle.mem", rocket_rom);
    end
    reg [23:0] pixel;
    integer address;
    always @(*) begin
        pixel = 24'hFF00FF;
        address = 0;
        if (variant == 2'd3) begin
            // Rocket at (2,4); all unused pixels remain transparent.
            if (x >= 6'd2 && x < 6'd38 && y >= 7'd4 && y < 7'd19) begin
                address = (y - 7'd4)*36 + (x - 6'd2);
                pixel = rocket_rom[address];
            end
        end else if (x < 6'd30 && y < 7'd90) begin
            address = y*30 + x;
            case (variant)
                2'd0: pixel = red_rom[address];
                2'd1: pixel = blue_rom[address];
                default: pixel = yellow_rom[address];
            endcase
        end
        transparent = (pixel == 24'hFF00FF);
        rgb = transparent ? 24'h000000 : pixel;
    end
endmodule
