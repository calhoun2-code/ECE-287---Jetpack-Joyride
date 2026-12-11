 // Seamless horizontal background scroll and one-time rocket insertion.
 // 0: lab with door, 1: lab without door, 2: fish/shark,
 // 3: fish/turtle, 4 & 5: cave twice, 6: escape rocket.
 // Once rocket_request becomes true, the next tile AFTER lab without door
 // becomes the rocket. The controller stops when the rocket fully fills VGA.
 module background_scroll_rocket #(
     parameter [9:0] SPEED_PX_PER_FRAME = 10'd3
 )(
     input clk,
     input rst_n,
     input frame_tick,
     input enable,
     input rocket_request,
     input [2:0] speed_boost,
     input [9:0] x,
     output [9:0] scroll_x,
     output [2:0] bg_select,
     output reg rocket_ready
 );
     reg [2:0] current_tile;
     reg [9:0] offset_px;
     reg rocket_pending;
     wire request_now = rocket_pending || rocket_request;

     // Decide which scene follows the current scene.
     wire [2:0] next_tile =
         current_tile == 3'd0 ? 3'd1 :
         current_tile == 3'd1 ? (request_now ? 3'd6 : 3'd2) :
         current_tile == 3'd2 ? 3'd3 :
         current_tile == 3'd3 ? 3'd4 :
         current_tile == 3'd4 ? 3'd5 :
         current_tile == 3'd5 ? 3'd0 : 3'd6;

     // The right side of the screen reads the incoming next tile,
     // while the left side reads the outgoing current tile.
     wire [10:0] pixel_sum =
         {1'b0, x} + {1'b0, offset_px};

     wire incoming = pixel_sum >= 11'd640;

     // FIX: Explicitly handle the 11-bit subtraction.
     wire [10:0] wrapped_pixel =
         pixel_sum - 11'd640;

     assign scroll_x = incoming ?
         wrapped_pixel[9:0] : pixel_sum[9:0];

     assign bg_select = incoming ? next_tile : current_tile;

     wire [10:0] frame_advance =
         {1'b0, offset_px} +
         {1'b0, SPEED_PX_PER_FRAME} +
         {8'd0, speed_boost};

     // FIX: Explicitly handle the 11-bit subtraction.
     wire [10:0] wrapped_advance =
         frame_advance - 11'd640;

     always @(posedge clk or negedge rst_n) begin
         if (!rst_n) begin
             current_tile   <= 3'd0;
             offset_px      <= 10'd0;
             rocket_pending <= 1'b0;
             rocket_ready   <= 1'b0;
         end else begin
             if (rocket_request)
                 rocket_pending <= 1'b1;

             if (frame_tick && enable && !rocket_ready) begin
                 if (frame_advance >= 11'd640) begin
                     current_tile <= next_tile;

                     if (next_tile == 3'd6) begin
                         // Freeze at the exact start of the rocket tile:
                         // the full 640x480 rocket picture is visible.
                         offset_px <= 10'd0;
                         rocket_ready <= 1'b1;
                     end else begin
                         offset_px <= wrapped_advance[9:0];
                     end
                 end else begin
                     offset_px <= frame_advance[9:0];
                 end
             end
         end
     end
 endmodule