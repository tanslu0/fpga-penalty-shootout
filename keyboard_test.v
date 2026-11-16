module keyboard_test(
	input CLOCK_50,
	input [3:0] KEY,
	
	inout PS2_CLK,
	inout PS2_DAT,
	
	output [9:0] LEDR,
	output [6:0] HEX0
	);
	
	wire w_down, a_down, s_down, d_down, j_down, k_down, l_down;
	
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
		.HEX0(HEX0[6:0]),
		.j(j_down),
		.k(k_down),
		.l(l_down),
	);
	
endmodule
