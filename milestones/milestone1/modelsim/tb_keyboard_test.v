`timescale 1ns/1ps

module tb_keyboard_test;

    reg CLOCK_50 = 0;
    reg [3:0] KEY = 4'b1111;
    wire PS2_CLK = 1, PS2_DAT = 1;   // keyboard idle; keys are forced below

    keyboard_test dut (
        .CLOCK_50(CLOCK_50), .KEY(KEY),
        .PS2_CLK(PS2_CLK), .PS2_DAT(PS2_DAT),
        .LEDR(), .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5()
    );

    always #10 CLOCK_50 = ~CLOCK_50;   // 50 MHz

    initial begin
        // Reset
        KEY[0] = 0;
        #100;
        KEY[0] = 1;
        @(negedge CLOCK_50);
        $display("start:   (%0d,%0d)  expect (320,400)", dut.player_x, dut.player_y);

        // Make the player move every clock instead of every 1/60 s
        force dut.u_move.enable60 = 1;

        // Hold each key for 5 clocks (= 5 moves)
        force dut.w_down = 1; repeat (5) @(negedge CLOCK_50); release dut.w_down;
        $display("after W: (%0d,%0d)  expect (320,395)", dut.player_x, dut.player_y);

        force dut.a_down = 1; repeat (5) @(negedge CLOCK_50); release dut.a_down;
        $display("after A: (%0d,%0d)  expect (315,395)", dut.player_x, dut.player_y);

        force dut.s_down = 1; repeat (5) @(negedge CLOCK_50); release dut.s_down;
        $display("after S: (%0d,%0d)  expect (315,400)", dut.player_x, dut.player_y);

        force dut.d_down = 1; repeat (5) @(negedge CLOCK_50); release dut.d_down;
        $display("after D: (%0d,%0d)  expect (320,400)", dut.player_x, dut.player_y);

        $stop;
    end

endmodule

