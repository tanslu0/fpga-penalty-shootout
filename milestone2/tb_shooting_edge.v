
`timescale 1ns/1ps

module tb_shooting_edge;

    reg CLOCK_50 = 0;
    reg [0:0] KEY = 1;
    reg j = 0, k = 0, l = 0;

    wire [8:0] aim;
    wire [2:0] shot_power;
    wire shoot;

    integer tests = 0;
    integer failures = 0;

    shooting dut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .LEDR(),
        .HEX0(),
        .j(j),
        .k(k),
        .l(l),
        .shoot(shoot),
        .shot_power(shot_power),
        .aim(aim)
    );

    always #10 CLOCK_50 = ~CLOCK_50;

    // Check aiming angle
    task check_aim;
        input [8:0] expected;
        begin
            tests = tests + 1;
            if (aim !== expected) begin
                failures = failures + 1;
                $display("FAIL aim=%0d expected=%0d", aim, expected);
            end
            else
                $display("PASS aim=%0d", aim);
        end
    endtask

    // Test shot charging and release
    task test_charge;
        input [25:0] charge_count;
        input [2:0] expected_power;
        begin
            // Press K
            k = 1;
            @(negedge CLOCK_50);
            #1;

            tests = tests + 1;
            //using !== for case inequality
            if (dut.count !== 0 || shoot !== 0) begin
                failures = failures + 1;
                $display("FAIL charge did not reset on K press");
            end

            // Check that charging increases while K is held
            repeat (2) @(negedge CLOCK_50);
            #1;

            tests = tests + 1;
            if (dut.count !== 2 || shoot !== 0) begin
                failures = failures + 1;
                $display("FAIL charging counter or premature shoot");
            end

            // Skip the long charging time
            dut.count = charge_count;

            // Release K
            k = 0;
            @(negedge CLOCK_50);
            #1;

            tests = tests + 1;
            if (shot_power !== expected_power || shoot !== 1) begin
                failures = failures + 1;
                $display("FAIL count=%0d power=%0d expected=%0d shoot=%b",
                         charge_count, shot_power, expected_power, shoot);
            end
            else
                $display("PASS count=%0d power=%0d shoot=1",
                         charge_count, shot_power);

            // Shoot must return to zero
            @(negedge CLOCK_50);
            #1;

            tests = tests + 1;
            if (shoot !== 0 || shot_power !== expected_power) begin
                failures = failures + 1;
                $display("FAIL shoot pulse or power retention");
            end

            // Keeping K released must not shoot again
            repeat (2) @(negedge CLOCK_50);
            #1;

            tests = tests + 1;
            if (shoot !== 0) begin
                failures = failures + 1;
                $display("FAIL repeated shoot without another K press");
            end
        end
    endtask

    initial begin

        // Reset
        KEY[0] = 0;
        repeat (3) @(negedge CLOCK_50);
        KEY[0] = 1;
        @(negedge CLOCK_50);
        #1;

        $display("TEST 1: RESET");
        check_aim(90);

        tests = tests + 1;
        if (shot_power !== 0 || shoot !== 0) begin
            failures = failures + 1;
            $display("FAIL initial power or shoot");
        end

        // Speed up aiming for simulation
        force dut.enable60 = 1;

        $display("TEST 2: J INCREASES AIM");
        j = 1;
        repeat (3) @(negedge CLOCK_50);
        #1;
        j = 0;
        check_aim(93);

        $display("TEST 3: L DECREASES AIM");
        l = 1;
        repeat (3) @(negedge CLOCK_50);
        #1;
        l = 0;
        check_aim(90);

        $display("TEST 4: WRAP 359 TO 0");
        dut.aim = 359;
        j = 1;
        @(negedge CLOCK_50);
        #1;
        j = 0;
        check_aim(0);

        $display("TEST 5: WRAP 0 TO 359");
        l = 1;
        @(negedge CLOCK_50);
        #1;
        l = 0;
        check_aim(359);

        $display("TEST 6: J AND L TOGETHER");
        j = 1;
        l = 1;
        repeat (4) @(negedge CLOCK_50);
        #1;
        j = 0;
        l = 0;
        check_aim(359);

        $display("TEST 7: NO KEYS PRESSED");
        repeat (4) @(negedge CLOCK_50);
        #1;
        check_aim(359);

        release dut.enable60;

        // Test the actual 60 Hz enable condition
        $display("TEST 8: MOVEMENT ENABLE");
        dut.slow_count = 833332;
        j = 1;
        @(negedge CLOCK_50);
        #1;
        j = 0;
        check_aim(0);

        tests = tests + 1;
        if (dut.slow_count !== 0) begin
            failures = failures + 1;
            $display("FAIL slow counter did not reset");
        end

        // Test all power boundaries
        $display("TEST 9: SHOT POWER THRESHOLDS");

        test_charge(0,        0);
        test_charge(1,        1);
        test_charge(9999999,  1);
        test_charge(10000000, 1);
        test_charge(19999999, 1);
        test_charge(20000000, 2);
        test_charge(29999999, 2);
        test_charge(30000000, 3);
        test_charge(39999999, 3);
        test_charge(40000000, 4);
        test_charge(49999999, 4);
        test_charge(50000000, 5);

        // Check maximum charging limit
        $display("TEST 10: MAXIMUM CHARGE LIMIT");

        k = 1;
        @(negedge CLOCK_50);
        #1;

        dut.count = 50000000;
        repeat (4) @(negedge CLOCK_50);
        #1;

        tests = tests + 1;
        if (dut.count !== 50000000) begin
            failures = failures + 1;
            $display("FAIL charging exceeded maximum");
        end
        else
            $display("PASS charging stops at 50000000");

        k = 0;
        @(negedge CLOCK_50);
        #1;

        tests = tests + 1;
        if (shot_power !== 5 || shoot !== 1) begin
            failures = failures + 1;
            $display("FAIL max-power shot");
        end

        @(negedge CLOCK_50);
        #1;

        // Reset after charging and shooting
        $display("TEST 11: RESET AFTER SHOOTING");

        KEY[0] = 0;
        repeat (3) @(negedge CLOCK_50);
        #1;

        tests = tests + 1;
        if (aim !== 90 || shot_power !== 0 ||
            shoot !== 0 || dut.count !== 0) begin
            failures = failures + 1;
            $display("FAIL reset");
        end
        else
            $display("PASS reset");

        $display("TOTAL TESTS: %0d", tests);
        $display("FAILURES: %0d", failures);

        if (failures == 0)
            $display("ALL SHOOTING TESTS PASSED");
        else
            $display("SHOOTING TESTS FAILED");

        $stop;
    end

endmodule
