module playermovement(w,a,s,d,CLOCK_50,player_x,player_y,resetn);
	input w,a,s,d,CLOCK_50, resetn;
	output reg [9:0] player_x; 
	output reg [8:0] player_y;
	
	reg [19:0] slow_count;
	wire enable60;
	assign enable60 = (slow_count == 20'd833332);
	
	always @ (posedge CLOCK_50) begin
		if (!resetn || enable60)
			slow_count <= 20'd0;
		else
			slow_count <= slow_count + 1;
	end
	
	always @ (posedge CLOCK_50) begin
		if (!resetn) begin
			player_x <= 320;
			player_y <= 400;
		end
		else if (enable60) begin
			if (w && player_y > 0 && !s)
				player_y <= player_y - 1;
			if(a && player_x > 0 && !d)
				player_x <= player_x -1;
			if(s && player_y < 479 && !w)
				player_y <= player_y + 1;
			if(d && player_x < 639 && !a)
				player_x <= player_x + 1;
		end
	end
endmodule
