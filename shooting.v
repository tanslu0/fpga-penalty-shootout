module shooting(CLOCK_50, KEY, LEDR, HEX0, j,k,l, shoot, shot_power, aim);


	input CLOCK_50,j,k,l;
	input [0:0] KEY;
	output[9:0] LEDR;
	output reg [6:0] HEX0;
	
	output reg [8:0] aim;
	reg [4:0] aim_leds;
	reg[25:0] count;
	reg prevleft, prevright, prevshoot;
	output reg shoot;
	output reg [2:0] shot_power;
	
	reg [4:0] charge_leds;
	
	
	reg [19:0] slow_count;
	
	assign enable60 = (slow_count == 20'd833332);
	
	always @ (posedge CLOCK_50) begin
		if (!KEY[0] || enable60)
			slow_count <= 20'd0;
		else
			slow_count <= slow_count + 1;
	end
	
	always@(posedge CLOCK_50) begin
		if (!KEY[0]) begin
			aim <= 90;
		end
		else if (enable60) begin
			if (j && !l) begin
				if (aim == 359)
					aim <= 0;
				else
					aim <= aim + 1;
			end
			else if (!j && l) begin
				if (aim == 0)
					aim <= 359;
				else
					aim <= aim - 1;
			end
		end
	end
	
	always@(*) begin
		if (aim < 72)
			aim_leds = 5'b00001;
		else if (aim < 144)
			aim_leds = 5'b00010;
		else if (aim < 216)
			aim_leds = 5'b00100;
		else if (aim < 288)
			aim_leds = 5'b01000;
		else
			aim_leds = 5'b10000;
	end
	
	assign LEDR[9:5] = aim_leds;
	
	always@(posedge CLOCK_50) begin
		if (!KEY[0]) begin
			count <= 0;
			prevshoot <= 1'b1;
			shoot <=0;
			shot_power <= 0;
		end
		
		else begin
			prevshoot <= ~k;
			shoot<= 0;
			//count while holding KEY[2]
			if (k && prevshoot)
				count <= 0;
			else if(k && count < 50000000)
				count <= count + 1;
				
				
			if (!prevshoot && !k) begin
				shoot <= 1'b1;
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
