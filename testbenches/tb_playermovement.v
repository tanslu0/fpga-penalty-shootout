`timescale 1ns/1ps

module playermovement_tb;
    reg w, a, s, d, CLOCK_50, resetn;
    wire [9:0] player_x;
    wire [8:0] player_y;

    playermovement dut(w,a,s,d,CLOCK_50,player_x,player_y,resetn);

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        CLOCK_50 = 0;
        w = 0; a = 0; s = 0; d = 0;
        resetn = 0;
        force dut.enable60 = 1'b1;
        #40;
        resetn = 1;

        // Left boundary: (204,400)
        a = 1;
        #2600;
        if (player_x !== 204 || player_y !== 400) $display("FAIL: left boundary");
        else $display("PASS: left boundary");
        a = 0;

        // Right boundary: (436,400)
        d = 1;
        #5000;
        if (player_x !== 436 || player_y !== 400) $display("FAIL: right boundary");
        else $display("PASS: right boundary");
        d = 0;

        // Top boundary: (436,92)
        w = 1;
        #6400;
        if (player_x !== 436 || player_y !== 92) $display("FAIL: top boundary");
        else $display("PASS: top boundary");
        w = 0;

        // Bottom boundary: (436,420)
        s = 1;
        #6800;
        if (player_x !== 436 || player_y !== 420) $display("FAIL: bottom boundary");
        else $display("PASS: bottom boundary");
        s = 0;

        // Diagonal movement against right wall: (436,410)
        w = 1; d = 1;
        #200;
        if (player_x !== 436 || player_y !== 410) $display("FAIL: diagonal at wall");
        else $display("PASS: diagonal at wall");
        w = 0; d = 0;

        // Return to centre before testing opposing keys
        resetn = 0;
        #40;
        resetn = 1;

        // Opposing vertical keys: (320,400)
        w = 1; s = 1;
        #200;
        if (player_x !== 320 || player_y !== 400) $display("FAIL: W + S");
        else $display("PASS: W + S");
        w = 0; s = 0;

        // Opposing horizontal keys: (320,400)
        a = 1; d = 1;
        #200;
        if (player_x !== 320 || player_y !== 400) $display("FAIL: A + D");
        else $display("PASS: A + D");
        a = 0; d = 0;

        // All keys: (320,400)
        w = 1; a = 1; s = 1; d = 1;
        #200;
        if (player_x !== 320 || player_y !== 400) $display("FAIL: all keys");
        else $display("PASS: all keys");
        w = 0; a = 0; s = 0; d = 0;

        // No keys: (320,400)
        #200;
        if (player_x !== 320 || player_y !== 400) $display("FAIL: no keys");
        else $display("PASS: no keys");

        // Reset while moving
        a = 1;
        #200;
        resetn = 0;
        #40;
        if (player_x !== 320 || player_y !== 400) $display("FAIL: reset while moving");
        else $display("PASS: reset while moving");
        $stop;
    end
endmodule
