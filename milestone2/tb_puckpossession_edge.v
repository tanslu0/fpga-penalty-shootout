`timescale 1ns/1ps

module tb_puckpossession_edge;

    reg CLOCK_50;
    reg resetn, shoot, stop_puck;
    reg [9:0] player_x;
    reg [8:0] player_y;
    reg [15:0] vx, vy;
    reg xnegative, ynegative;

    wire [9:0] puck_x;
    wire [8:0] puck_y;
    wire puck_active;

    integer tests, failures;

    parameter MOVE_DELAY = 16666660; //lets us test hardware without overriding internal signals

    puckpossession dut(player_x, player_y, CLOCK_50, shoot, vx, vy,
                       xnegative, ynegative, puck_x, puck_y,
                       resetn, puck_active, stop_puck);

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        CLOCK_50 = 0;
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        player_x = 320;
        player_y = 400;
        vx = 0;
        vy = 0;
        xnegative = 0;
        ynegative = 0;
        tests = 0;
        failures = 0;

        #41;
        resetn = 1;
        #20;

        // Test 1: Initial puck position
        tests = tests + 1;
        if (puck_x !== 320 || puck_y !== 368 || puck_active !== 0) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(320,368) active=0",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 2: Follow player
        player_x = 330;
        player_y = 390;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 358 || puck_active !== 0) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,358) active=0",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 3: Shoot upward
        vx = 0;
        vy = 3072;
        xnegative = 0;
        ynegative = 1;

        shoot = 1;
        #20;
        shoot = 0;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 358 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,358) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 4: Puck retains original velocity
        vx = 0;
        vy = 0;
        ynegative = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 346 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,346) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 5: Stop puck
        stop_puck = 1;
        #MOVE_DELAY;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 346 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,346) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 6: Resume puck movement
        stop_puck = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 334 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,334) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Test 7: Shooting again while active
        vx = 3072;
        vy = 0;
        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 330 || puck_y !== 310 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(330,310) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Reset
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        #40;
        resetn = 1;
        #20;

        // Test 8: Zero velocity
        player_x = 320;
        player_y = 400;
        #MOVE_DELAY;

        vx = 0;
        vy = 0;
        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 320 || puck_y !== 368 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(320,368) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Reset
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        #40;
        resetn = 1;
        #20;

        // Test 9: Left boundary
        player_x = 200;
        player_y = 300;
        #MOVE_DELAY;

        vx = 3072;
        vy = 0;
        xnegative = 1;

        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 196 || puck_y !== 268 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(196,268) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Reset
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        #40;
        resetn = 1;
        #20;

        // Test 10: Right boundary
        player_x = 440;
        player_y = 300;
        #MOVE_DELAY;

        xnegative = 0;
        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 444 || puck_y !== 268 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(444,268) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Reset
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        #40;
        resetn = 1;
        #20;

        // Test 11: Top boundary
        player_x = 320;
        player_y = 75;
        #MOVE_DELAY;

        vx = 0;
        vy = 3072;
        ynegative = 1;

        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 320 || puck_y !== 36 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(320,36) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        // Reset
        resetn = 0;
        shoot = 0;
        stop_puck = 0;
        #40;
        resetn = 1;
        #20;

        // Test 12: Bottom boundary
        player_x = 320;
        player_y = 474;
        #MOVE_DELAY;

        ynegative = 0;
        shoot = 1;
        #20;
        shoot = 0;
        #MOVE_DELAY;

        tests = tests + 1;
        if (puck_x !== 320 || puck_y !== 444 || puck_active !== 1) begin
            failures = failures + 1;
            $display("FAIL puck=(%0d,%0d) active=%b expected=(320,444) active=1",
                     puck_x, puck_y, puck_active);
        end
        else
            $display("PASS puck=(%0d,%0d) active=%b", puck_x, puck_y, puck_active);

        $display("PUCK: %0d tests, %0d failures", tests, failures);
        $stop;
    end

endmodule
