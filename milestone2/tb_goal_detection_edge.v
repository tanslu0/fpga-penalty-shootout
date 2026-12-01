`timescale 1ns/1ps

module tb_goal_detection_edge;

    reg CLOCK_50;
    reg resetn;
    reg [9:0] puck_x, puck_y;
    reg puck_active;
    wire goal, miss;

    integer tests, failures;

    goal_detection dut(puck_x, puck_y, puck_active, goal, miss, CLOCK_50, resetn);

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        CLOCK_50 = 0;
        resetn = 0;
        puck_x = 320;
        puck_y = 100;
        puck_active = 0;
        tests = 0;
        failures = 0;

        #41;
        resetn = 1;
        #20;

        // Test 1: Reset
        tests = tests + 1;
        if (goal !== 0 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Reset");
        end
        else
            $display("PASS: Reset");

        // Test 2: Inactive puck
        puck_y = 50;
        #20;

        tests = tests + 1;
        if (goal !== 0 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Inactive puck");
        end
        else
            $display("PASS: Inactive puck");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 3: Partial goal entry
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;

        tests = tests + 1;
        if (goal !== 0 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Partial entry");
        end
        else
            $display("PASS: Partial entry");

        // Test 4: Complete goal entry
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 1 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Complete entry");
        end
        else
            $display("PASS: Complete entry");

        // Test 5: Goal stays latched
        puck_x = 400;
        puck_y = 200;
        #20;

        tests = tests + 1;
        if (goal !== 1 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Latched goal");
        end
        else
            $display("PASS: Latched goal");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 6: Left boundary
        puck_x = 284;
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 1 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Left boundary");
        end
        else
            $display("PASS: Left boundary");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 7: Outside left boundary
        puck_x = 283;
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 0 || miss !== 1) begin
            failures = failures + 1;
            $display("FAIL: Outside left boundary");
        end
        else
            $display("PASS: Outside left boundary");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 8: Right boundary
        puck_x = 356;
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 1 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Right boundary");
        end
        else
            $display("PASS: Right boundary");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 9: Outside right boundary
        puck_x = 357;
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 0 || miss !== 1) begin
            failures = failures + 1;
            $display("FAIL: Outside right boundary");
        end
        else
            $display("PASS: Outside right boundary");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 10: Fast puck crossing
        puck_active = 1;
        #20;
        puck_y = 50;
        #20;

        tests = tests + 1;
        if (goal !== 1 || miss !== 0) begin
            failures = failures + 1;
            $display("FAIL: Fast crossing");
        end
        else
            $display("PASS: Fast crossing");

        // Reset
        resetn = 0;
        puck_active = 0;
        puck_x = 320;
        puck_y = 100;
        #40;
        resetn = 1;
        #20;

        // Test 11: Puck leaves posts after partial entry
        puck_active = 1;
        #20;
        puck_y = 76;
        #20;
        puck_x = 400;
        puck_y = 60;
        #20;

        tests = tests + 1;
        if (goal !== 0 || miss !== 1) begin
            failures = failures + 1;
            $display("FAIL: Puck leaves posts");
        end
        else
            $display("PASS: Puck leaves posts");

        $display("GOAL: %0d tests, %0d failures", tests, failures);
        $stop;
    end

endmodule
