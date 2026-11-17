module puckpossession(player_x,player_y,CLOCK_50,shoot,vx,vy,xnegative,ynegative, puck_x, puck_y, resetn);
	input [9:0] player_x;
	input [8:0] player_y;
	input CLOCK_50,shoot,xnegative,ynegative,resetn;
	input [15:0] vx,vy;
	reg [19:0] slow_count;
	
	assign enable60 = (slow_count == 20'd833332);
	
	output reg [9:0] puck_x;
	output reg [8:0] puck_y;
	
	always @ (posedge CLOCK_50) begin
		if (!resetn || enable60)
			slow_count <= 20'd0;
		else
			slow_count <= slow_count + 1;
	end
	
	always @ (posedge CLOCK_50) begin
		if (!resetn || !shoot) begin
			puck_x <= player_x;
			puck_y <= player_y;
		end
		
		else if (enable60 && shoot && puck_x > 0 && puck_x < 639 && puck_y > 0 && puck_y < 479) begin
			if (xnegative == 0)
				puck_x <= puck_x + vx;
			else
				puck_x <= puck_x - vx;
				
			if (ynegative == 0)
				puck_y <= puck_y + vy;
			else
				puck_y <= puck_y - vy;
		end
	end
endmodule
