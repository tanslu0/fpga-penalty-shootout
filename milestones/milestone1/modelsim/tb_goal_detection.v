`timescale 1ns/1ps

module tb_goal_detection;

    reg [9:0] puck_x = 320, puck_y = 100;
    reg puck_active = 0;
    wire goal, miss;

    goal_detection dut(puck_x, puck_y, puck_active, goal, miss);

    initial begin
        #20;
        $display("not shot: goal=%b miss=%b  expect 0,0", goal, miss);

        puck_active = 1;
        #20;
        $display("before line: goal=%b miss=%b  expect 0,0", goal, miss);

        puck_y = 40;  // between goalposts
        #20;
        $display("in goal: goal=%b miss=%b  expect 1,0", goal, miss);

        puck_x = 200; // left of goalposts
        #20;
        $display("left miss: goal=%b miss=%b  expect 0,1", goal, miss);

        puck_x = 400; // right of goalposts
        #20;
        $display("right miss: goal=%b miss=%b  expect 0,1", goal, miss);

        puck_active = 0;
        #20;
        $display("inactive: goal=%b miss=%b  expect 0,0", goal, miss);

        $stop;
    end

endmodule
