`timescale 1ns/1ps
module tb_puckpossession_edge;
    reg CLOCK_50 = 0;
    reg resetn = 1, shoot = 0, stop_puck = 0;
    reg [9:0] player_x = 320;
    reg [8:0] player_y = 400;
    reg [15:0] vx = 0, vy = 0;
    reg xnegative = 0, ynegative = 0;
    wire [9:0] puck_x;
    wire [8:0] puck_y;
    wire puck_active;
    integer tests = 0, failures = 0;

    puckpossession dut(player_x, player_y, CLOCK_50, shoot, vx, vy,
                       xnegative, ynegative, puck_x, puck_y,
                       resetn, puck_active, stop_puck);

    always #10 CLOCK_50 = ~CLOCK_50;

    task tick;
        begin @(negedge CLOCK_50); #1; end
    endtask

    task reset_game;
        begin
            resetn = 0; shoot = 0; stop_puck = 0;
            repeat (2) tick;
            resetn = 1;
            tick;
        end
    endtask

    task fire;
        begin
            shoot = 1;
            tick;
            shoot = 0;
        end
    endtask

    task check;
        input [9:0] want_x;
        input [8:0] want_y;
        input want_active;
        begin
            tests = tests + 1;
            if (puck_x !== want_x || puck_y !== want_y ||
                puck_active !== want_active) begin
                failures = failures + 1;
                $display("FAIL puck=(%0d,%0d) active=%b expected=(%0d,%0d) active=%b",
                         puck_x, puck_y, puck_active, want_x, want_y, want_active);
            end
            else
                $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);
        end
    endtask

    initial begin
        reset_game();
        check(320,368,0);  // puck sits 32 pixels above player
        force dut.enable60 = 1; // make every simulated clock a movement tick

        // Follow player before shooting
        player_x = 330; player_y = 390;
        tick; check(330,358,0);

        // Shoot upward, save the velocity, and continue after input changes
        vx = 0; vy = 3072; xnegative = 0; ynegative = 1;
        fire(); check(330,358,1);
        vx = 0; vy = 0; ynegative = 0;
        tick; check(330,346,1);

        // Stop the puck, then resume
        stop_puck = 1;
        repeat (2) tick;
        check(330,346,1);
        stop_puck = 0;
        tick; check(330,334,1);

        // Shooting again while active must not change its direction
        vx = 3072; vy = 0;
        fire(); tick;
        check(330,310,1);

        // Zero velocity does not move
        reset_game();
        player_x = 320; player_y = 400;
        tick; vx = 0; vy = 0;
        fire(); tick; tick;
        check(320,368,1);

        // Left boundary = 196
        reset_game();
        player_x = 200; player_y = 300;
        tick; vx = 3072; vy = 0; xnegative = 1;
        fire(); tick;
        check(196,268,1);

        // Right boundary = 444
        reset_game();
        player_x = 440; player_y = 300;
        tick; xnegative = 0;
        fire(); tick;
        check(444,268,1);

        // Top boundary = 36
        reset_game();
        player_x = 320; player_y = 75;
        tick; vx = 0; vy = 3072; ynegative = 1;
        fire(); tick;
        check(320,36,1);

        // Bottom boundary = 444
        reset_game();
        player_x = 320; player_y = 474;
        tick; ynegative = 0;
        fire(); tick;
        check(320,444,1);

        release dut.enable60;
        $display("PUCK: %0d tests, %0d failures", tests, failures);
        $stop;
    end
endmodule
