`timescale 1ns/1ps
module tb_goal_detection_edge;
    reg CLOCK_50 = 0;
    reg resetn = 1;
    reg [9:0] puck_x = 320, puck_y = 100;
    reg puck_active = 0;
    wire goal, miss;
    integer tests = 0, failures = 0;

    goal_detection dut(puck_x, puck_y, puck_active, goal, miss, CLOCK_50, resetn);

    always #10 CLOCK_50 = ~CLOCK_50;

    task tick;
        begin @(negedge CLOCK_50); #1; end
    endtask

    task reset_game;
        begin
            resetn = 0;
            puck_active = 0;
            puck_x = 320; puck_y = 100;
            repeat (2) tick;
            resetn = 1;
            tick;
        end
    endtask

    task check;
        input want_goal, want_miss;
        begin
            tests = tests + 1;
            if (goal !== want_goal || miss !== want_miss) begin
                failures = failures + 1;
                $display("FAIL x=%0d y=%0d state=%b goal=%b miss=%b expected=%b,%b",
                         puck_x, puck_y, dut.state, goal, miss, want_goal, want_miss);
            end
            else
                $display("PASS x=%0d y=%0d goal=%b miss=%b", puck_x, puck_y, goal, miss);
        end
    endtask

    task test_cross;
        input [9:0] x;
        input expect_goal;
        begin
            reset_game();
            puck_x = x; puck_y = 100; puck_active = 1;
            tick;
            puck_y = 76; tick;  // front of puck crosses the goal line
            puck_y = 60; tick;  // back of puck crosses the goal line
            if (expect_goal) check(1,0);
            else check(0,1);
        end
    endtask

    initial begin
        reset_game();
        check(0,0);

        // Inactive puck must not score, even beyond the line
        puck_y = 50;
        tick; check(0,0);

        // Legal shot: partial entry is not yet a goal
        reset_game();
        puck_active = 1; tick;
        puck_y = 76; tick;
        check(0,0);
        puck_y = 60; tick;
        check(1,0);

        // Result stays latched until reset
        puck_x = 400; puck_y = 200;
        tick; check(1,0);

        // Exactly at goalpost clearance edges, and 1 pixel outside
        test_cross(284,1);
        test_cross(283,0);
        test_cross(356,1);
        test_cross(357,0);

        // Fast puck crossing front and back in one update
        reset_game();
        puck_active = 1; tick;
        puck_y = 50; tick;
        check(1,0);

        // Move outside the posts AFTER the front crossed.
        // This should not count as a goal, but the current FSM may fail.
        reset_game();
        puck_active = 1; tick;
        puck_y = 76; tick;
        puck_x = 400; puck_y = 60; tick;
        check(0,1);

        $display("GOAL: %0d tests, %0d failures", tests, failures);
        $stop;
    end
endmodule
