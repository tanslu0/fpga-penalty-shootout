`timescale 1ns/1ps

module tb_trajectory;

    reg [8:0] angle = 0;
    reg [2:0] power = 3;
    wire [15:0] vx, vy;
    wire x_negative, y_negative;

    trajectory dut(angle, power, vx, vy, x_negative, y_negative);

    initial begin
        angle = 0; 
        #20;
        $display("0 deg:   vx=%0d vy=%0d left=%b up=%b  expect 3072,0,0,1", vx, vy, x_negative, y_negative);

        angle = 90; #20;
        $display("90 deg:  vx=%0d vy=%0d left=%b up=%b  expect 0,3072,1,1", vx, vy, x_negative, y_negative);

        angle = 135; #20;
        $display("135 deg: vx=%0d vy=%0d left=%b up=%b  expect 2172,2172,1,1", vx, vy, x_negative, y_negative);

        angle = 180; #20;
        $display("180 deg: vx=%0d vy=%0d left=%b up=%b  expect 3072,0,1,0", vx, vy, x_negative, y_negative);

        angle = 270; #20;
        $display("270 deg: vx=%0d vy=%0d left=%b up=%b  expect 0,3072,0,0", vx, vy, x_negative, y_negative);

        power = 0; #20;
        $display("power 0: vx=%0d vy=%0d  expect 0,0", vx, vy);

        $stop;
    end

endmodule
