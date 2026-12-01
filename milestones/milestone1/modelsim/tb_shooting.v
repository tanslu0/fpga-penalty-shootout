`timescale 1ns/1ps

module tb_shooting;

    reg CLOCK_50 = 0;
    reg [0:0] KEY = 1'b1;
    reg j = 0, k = 0, l = 0;
    wire [9:0] LEDR;
    wire [6:0] HEX0;
    wire shoot;
    wire [2:0] shot_power;
    wire [8:0] aim;

    shooting dut(CLOCK_50, KEY, LEDR, HEX0, j, k, l, shoot, shot_power, aim);

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        KEY[0] = 0;
        #100;
        KEY[0] = 1;
        @(negedge CLOCK_50);
        $display("reset: aim=%0d  expect 90", aim);

        // Speed up aiming: one degree every clock
        force dut.enable60 = 1;
        j = 1; repeat (3) @(negedge CLOCK_50); j = 0;
        $display("after J: aim=%0d  expect 93", aim);

        l = 1; repeat (3) @(negedge CLOCK_50); l = 0;
        $display("after L: aim=%0d  expect 90", aim);

        // Start charging, then skip the long wait to power level 3
        k = 1;
        repeat (3) @(negedge CLOCK_50);
        force dut.count = 30000000;
        @(negedge CLOCK_50);
        $display("charging: LEDR[4:0]=%b  expect 00111", LEDR[4:0]);

        k = 0; // release K to shoot
        @(negedge CLOCK_50);
        $display("release K: shoot=%b power=%0d  expect 1,3", shoot, shot_power);
        release dut.count;
        @(negedge CLOCK_50);
        $display("next clock: shoot=%b  expect 0", shoot);

        $stop;
    end

endmodule
