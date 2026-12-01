module trajectory (angle, power, vx, vy, x_negative, y_negative);




   input [8:0] angle;
   input [2:0] power;




   output reg [15:0] vx, vy;
   output reg x_negative, y_negative;




   reg [6:0] a;
   reg [8:0] sin_value, cos_value;
   reg [8:0] sin_table [0:90]; // 9 bit to represent the corresponding sine value




   // Sine lookup table scaled by 256
   initial begin
       sin_table[0] = 0;
       sin_table[1] = 4;
       sin_table[2] = 9;
       sin_table[3] = 13;
       sin_table[4] = 18;
       sin_table[5] = 22;
       sin_table[6] = 27;
       sin_table[7] = 31;
       sin_table[8] = 36;
       sin_table[9] = 40;
       sin_table[10] = 44;
       sin_table[11] = 49;
       sin_table[12] = 53;
       sin_table[13] = 58;
       sin_table[14] = 62;
       sin_table[15] = 66;
       sin_table[16] = 71;
       sin_table[17] = 75;
       sin_table[18] = 79;
       sin_table[19] = 83;
       sin_table[20] = 88;
       sin_table[21] = 92;
       sin_table[22] = 96;
       sin_table[23] = 100;
       sin_table[24] = 104;
       sin_table[25] = 108;
       sin_table[26] = 112;
       sin_table[27] = 116;
       sin_table[28] = 120;
       sin_table[29] = 124;
       sin_table[30] = 128;
       sin_table[31] = 132;
       sin_table[32] = 136;
       sin_table[33] = 139;
       sin_table[34] = 143;
       sin_table[35] = 147;
       sin_table[36] = 150;
       sin_table[37] = 154;
       sin_table[38] = 158;
       sin_table[39] = 161;
       sin_table[40] = 165;
       sin_table[41] = 168;
       sin_table[42] = 171;
       sin_table[43] = 175;
       sin_table[44] = 178;
       sin_table[45] = 181;
       sin_table[46] = 184;
       sin_table[47] = 187;
       sin_table[48] = 190;
       sin_table[49] = 193;
       sin_table[50] = 196;
       sin_table[51] = 199;
       sin_table[52] = 202;
       sin_table[53] = 204;
       sin_table[54] = 207;
       sin_table[55] = 210;
       sin_table[56] = 212;
       sin_table[57] = 215;
       sin_table[58] = 217;
       sin_table[59] = 219;
       sin_table[60] = 222;
       sin_table[61] = 224;
       sin_table[62] = 226;
       sin_table[63] = 228;
       sin_table[64] = 230;
       sin_table[65] = 232;
       sin_table[66] = 234;
       sin_table[67] = 236;
       sin_table[68] = 237;
       sin_table[69] = 239;
       sin_table[70] = 241;
       sin_table[71] = 242;
       sin_table[72] = 243;
       sin_table[73] = 245;
       sin_table[74] = 246;
       sin_table[75] = 247;
       sin_table[76] = 248;
       sin_table[77] = 249;
       sin_table[78] = 250;
       sin_table[79] = 251;
       sin_table[80] = 252;
       sin_table[81] = 253;
       sin_table[82] = 254;
       sin_table[83] = 254;
       sin_table[84] = 255;
       sin_table[85] = 255;
       sin_table[86] = 255;
       sin_table[87] = 256;
       sin_table[88] = 256;
       sin_table[89] = 256;
       sin_table[90] = 256;
   end




   always @(*) begin


		 // x to the right is positive, y to the bottom is positive
       // Determine quadrant and reference angle
		 //first quad
       if (angle < 90) begin
           a = angle;
           x_negative = 0;
           y_negative = 1;
       end
		 
		 //second quad
       else if (angle < 180) begin
           a = angle - 90;
           x_negative = 1;
           y_negative = 1;
       end
		 
		 //third quad
       else if (angle < 270) begin
           a = angle - 180;
           x_negative = 1;
           y_negative = 0;
       end
		 
		 //fourth quad
       else if (angle < 360) begin
           a = angle - 270;
           x_negative = 0;
           y_negative = 0;
       end
       else begin
           a = 0;
           x_negative = 0;
           y_negative = 0;
       end




       // Calculate sine and cosine magnitudes
       if (angle < 90 || (angle >= 180 && angle < 270)) begin
           sin_value = sin_table[a];
           cos_value = sin_table[90 - a];
       end
       else if (angle < 360) begin
           sin_value = sin_table[90 - a];
           cos_value = sin_table[a];
       end
       else begin
           sin_value = 0;
           cos_value = 0;
       end




       // Calculate velocity magnitudes
       vx = cos_value * power * 4;
       vy = sin_value * power * 4;




   end




endmodule


