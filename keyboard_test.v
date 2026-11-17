module keyboard_test(
	input CLOCK_50,
	input [3:0] KEY,
	
	inout PS2_CLK,
	inout PS2_DAT,
	
	output [9:0] LEDR,
	output [6:0] HEX0,HEX1,HEX2,HEX3,HEX4,HEX5
	);
	
	wire w_down, a_down, s_down, d_down, j_down, k_down, l_down, shoot, x_negative, y_negative;
	wire [9:0] player_x,puck_x;
	wire [8:0] player_y,aim,puck_y;
	wire [2:0] shot_power;
	wire [15:0] vx,vy;
	
	keyboardinput keyboard(
		.CLOCK_50(CLOCK_50),
		.reset(~KEY[0]),
		
		.PS2_CLK(PS2_CLK),
		.PS2_DAT(PS2_DAT),
		
		.w_down(w_down),
		.a_down(a_down),
		.s_down(s_down),
		.d_down(d_down),
		.j_down(j_down),
		.k_down(k_down),
		.l_down(l_down),
	);
	
	shooting s(
		.CLOCK_50(CLOCK_50), 
		.KEY(KEY[0]),
		.LEDR(LEDR[9:0]),
		//.HEX0(HEX0[6:0]),
		.j(j_down),
		.k(k_down),
		.l(l_down),
		.shoot(shoot),
		.shot_power(shot_power),
		.aim(aim)
	);
	
	playermovement u_move (
	  .w(w_down),
	  .a(a_down),
	  .s(s_down),
	  .d(d_down),
	  .CLOCK_50(CLOCK_50),
	  .resetn(KEY[0]),
	  .player_x(player_x),
	  .player_y(player_y)
    );
	 
	trajectory t(
		.angle(aim),
		.power(shot_power),
		.vx(vx),
		.vy(vy),
		.x_negative(x_negative),
		.y_negative(y_negative)
	 );
	 
	puckpossession p(
		.player_x(player_x),
		.player_y(player_y),
		.CLOCK_50(CLOCK_50),
		.shoot(shoot),
		.vx(vx),
		.vy(vy),
		.xnegative(x_negative),
		.ynegative(y_negative),
		.puck_x(puck_x),
		.puck_y(puck_y),
		.resetn(KEY[0])
	);	

    // 2. Split X and Y into decimal digits
    wire [3:0] x_hund = puck_x / 10'd100;
    wire [3:0] x_tens = (puck_x % 10'd100) / 10'd10;
    wire [3:0] x_ones = puck_x % 10'd10;

    wire [3:0] y_hund = puck_y / 9'd100;
    wire [3:0] y_tens = (puck_y % 9'd100) / 9'd10;
    wire [3:0] y_ones = puck_y % 9'd10;

    // 3. Combinational 7-segment decoder function inside top
    function [6:0] bcd_to_7seg;
        input [3:0] bcd;
        begin
            case (bcd)
                4'd0: bcd_to_7seg = 7'b1000000;
                4'd1: bcd_to_7seg = 7'b1111001;
                4'd2: bcd_to_7seg = 7'b0100100;
                4'd3: bcd_to_7seg = 7'b0110000;
                4'd4: bcd_to_7seg = 7'b0011001;
                4'd5: bcd_to_7seg = 7'b0010010;
                4'd6: bcd_to_7seg = 7'b0000010;
                4'd7: bcd_to_7seg = 7'b1111000;
                4'd8: bcd_to_7seg = 7'b0000000;
                4'd9: bcd_to_7seg = 7'b0010000;
                default: bcd_to_7seg = 7'b1111111;
            endcase
        end
    endfunction

    // 4. Drive all six HEX displays
    assign HEX5 = bcd_to_7seg(x_hund);
    assign HEX4 = bcd_to_7seg(x_tens);
    assign HEX3 = bcd_to_7seg(x_ones);
    assign HEX2 = bcd_to_7seg(y_hund);
    assign HEX1 = bcd_to_7seg(y_tens);
    assign HEX0 = bcd_to_7seg(y_ones);

endmodule
