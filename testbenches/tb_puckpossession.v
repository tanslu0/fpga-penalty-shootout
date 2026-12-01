`timescale 1ns/1ps

module tb_puckpossession;

    reg CLOCK_50 = 0;
    reg resetn = 1;
    reg shoot = 0;
    reg [9:0] player_x = 320;
    reg [8:0] player_y = 400;
    reg [15:0] vx = 0, vy = 0;
    reg xnegative = 0, ynegative = 0;
    wire [9:0] puck_x;
    wire [8:0] puck_y;

    puckpossession dut(player_x, player_y, CLOCK_50, shoot,
                       vx, vy, xnegative, ynegative, puck_x, puck_y, resetn);

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        resetn = 0;
        #100;
        resetn = 1;
        @(negedge CLOCK_50);
        $display("reset:  (%0d,%0d) expect (320,400)", puck_x, puck_y);

        // Puck follows player before shooting
        player_x = 325; player_y = 398;
        @(negedge CLOCK_50);
        $display("follow: (%0d,%0d) expect (325,398)", puck_x, puck_y);

        // Force the 60 Hz enable high so each clock is one movement tick
        force dut.enable60 = 1;

        // Shoot straight up: 3072 / 256 = 12 pixels per tick
        vx = 0; vy = 3072; ynegative = 1;
        shoot = 1;
        @(negedge CLOCK_50);
        shoot = 0;
        $display("shot:   (%0d,%0d) expect (325,398)", puck_x, puck_y);

        // Changing the input velocity does not change the shot in flight
        vy = 0;
        repeat (3) @(negedge CLOCK_50);
        $display("move:   (%0d,%0d) expect (325,362)", puck_x, puck_y);

        $stop;
    end

endmodule
