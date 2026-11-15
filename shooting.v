module shooting(CLOCK_50, KEY, LEDR, HEX0);


	input CLOCK_50;
	input [3:0] KEY;
	output[9:0] LEDR;
	output reg [6:0] HEX0;
	
	reg [2:0] aim;
	reg[25:0] count;
	reg prevleft, prevright, prevshoot;
	reg shoot;
	reg [2:0] shot_direction, shot_power;
	
	reg [4:0] charge_leds;
	
	
	always@(posedge CLOCK_50) begin
		if (!KEY[0]) begin
			aim <= 3'd2;
			prevleft <= 1'b1;
			prevright <= 1'b1;
			
		end
		else begin
		prevleft <=KEY[3];
		prevright <=KEY[1];
		if (prevleft && !KEY[3] && aim > 0)
			aim <= aim - 1'b1;
		else if (prevright && !KEY[1] && aim < 4)
			aim <= aim + 1;
		end
		
	end
	
	
	always@(posedge CLOCK_50) begin
		if (!KEY[0]) begin
			count <= 0;
			prevshoot <= 1'b1;
			shoot <=0;
			shot_direction <= 3'd2;
			shot_power <= 0;
		end
		
		else begin
			prevshoot <= KEY[2];
			shoot<= 0;
			//count while holding KEY[2]
			if (!KEY[2] && prevshoot)
				count <= 0;
			else if(!KEY[2] && count < 50000000)
				count <= count + 1;
				
				
			if (!prevshoot && KEY[2]) begin
				shoot <= 1'b1;
				shot_direction <= aim;
				if (count >= 50000000)
					shot_power <= 3'd5;
				else if (count >= 40000000)
					shot_power <= 3'd4;
				else if (count >= 30000000)
					shot_power <= 3'd3;
				else if (count >= 20000000)
					shot_power <= 3'd2;
				else if (count >= 1)
					shot_power <= 3'd1;
				else
					shot_power <= 3'd0;
			end
		end
		
	end
	
	
	always@(*) begin
		if(count >= 50000000)
			charge_leds = 5'b11111;
		else if(count >= 40000000)
			charge_leds = 5'b01111;
		else if(count >= 30000000)
			charge_leds = 5'b00111;
		else if(count >= 20000000)
			charge_leds = 5'b00011;
		else if(count >= 10000000)
			charge_leds = 5'b00001;
		else
			charge_leds = 5'b00000;
	end
	
	assign LEDR[9:5] = 5'b10000 >> aim;
	
	assign LEDR[4:0] = charge_leds;
	
	always@(*) begin
		if (shot_power == 1)
			HEX0 = 7'b1111001;
		else if (shot_power == 2)
			HEX0 = 7'b0100100;
		else if (shot_power == 3)
			HEX0 = 7'b0110000;
		else if (shot_power == 4)
			HEX0 = 7'b0011001;
		else if (shot_power == 5)
			HEX0 = 7'b0010010;
		else 
			HEX0 = 7'b1000000;
	end
	
endmodule
