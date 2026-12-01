`timescale 1ns/1ps
module tb_trajectory_edge;
    reg [8:0] angle = 0;
    reg [2:0] power = 3;
    wire [15:0] vx, vy;
    wire x_negative, y_negative;
    integer tests = 0, failures = 0;

    trajectory dut(angle, power, vx, vy, x_negative, y_negative);

    task check;
        input [8:0] a;
        input [2:0] p;
        input [15:0] want_x, want_y;
        input want_left, want_up;
        begin
            angle = a;
            power = p;
            #10;
            tests = tests + 1;
            if (vx !== want_x || vy !== want_y ||
                x_negative !== want_left || y_negative !== want_up) begin
                failures = failures + 1;
                $display("FAIL angle=%0d power=%0d  vx=%0d vy=%0d left=%b up=%b", angle, power, vx, vy, x_negative, y_negative);
            end
            else
                $display("PASS angle=%0d power=%0d", angle, power);
        end
    endtask

    initial begin
        // Four cardinal directions
        check(0,   3, 3072, 0,    0, 1);
        check(90,  3, 0,    3072, 1, 1);
        check(180, 3, 3072, 0,    1, 0);
        check(270, 3, 0,    3072, 0, 0);

        // One diagonal in each quadrant
        check(45,  3, 2172, 2172, 0, 1);
        check(135, 3, 2172, 2172, 1, 1);
        check(225, 3, 2172, 2172, 1, 0);
        check(315, 3, 2172, 2172, 0, 0);

        // Just before/after a quadrant boundary
        check(89,  3, 48,   3072, 0, 1);
        check(91,  3, 48,   3072, 1, 1);
        check(359, 3, 3072, 48,   0, 0);

        // No power and maximum power
        check(90,  0, 0,    0,    1, 1);
        check(90,  5, 0,    5120, 1, 1);

        $display("TRAJECTORY: %0d tests, %0d failures", tests, failures);
        $stop;
    end
endmodule
