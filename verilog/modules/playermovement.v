// Player coordinates in 640x480 gameplay space, bounded to the ice.
module playermovement(w,a,s,d,CLOCK_50,player_x,player_y,resetn);
    input w,a,s,d,CLOCK_50,resetn;
    output reg [9:0] player_x;
    output reg [8:0] player_y;
    reg [19:0] slow_count;
    wire enable60 = (slow_count == 20'd833332);
    // Sprite radius 5 at 160x120 = 20 physical pixels.
    // Rink is approximately logical x=44..115, y=4..115.
    parameter [9:0] PLAYER_LEFT = 10'd204, PLAYER_RIGHT = 10'd436;
    parameter [8:0] PLAYER_TOP = 9'd92, PLAYER_BOTTOM = 9'd420;
    always @(posedge CLOCK_50) begin
        if (!resetn) slow_count <= 0;
        else if (enable60) slow_count <= 0;
        else slow_count <= slow_count + 1'b1;
    end
    always @(posedge CLOCK_50) begin
        if (!resetn) begin player_x <= 10'd320; player_y <= 9'd400; end
        else if (enable60) begin
            if (w && !s && player_y > PLAYER_TOP) player_y <= player_y - 1'b1;
            else if (s && !w && player_y < PLAYER_BOTTOM) player_y <= player_y + 1'b1;
            if (a && !d && player_x > PLAYER_LEFT) player_x <= player_x - 1'b1;
            else if (d && !a && player_x < PLAYER_RIGHT) player_x <= player_x + 1'b1;
        end
    end
endmodule
