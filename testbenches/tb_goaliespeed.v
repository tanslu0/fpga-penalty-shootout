`timescale 1ns/1ps

module tb_goalieSpeed;
    reg CLOCK_50 = 0;
    reg resetn;
    wire [2:0] goalieSpeed;

    always #10 CLOCK_50 = ~CLOCK_50;

    goalieSpeed dut (
        .CLOCK_50(CLOCK_50),
        .resetn(resetn),
        .goalieSpeed(goalieSpeed)
    );

    initial begin
        resetn = 0;
        #40;

        resetn = 1;       // Watch the LFSR and speed change each clock.
        #400;

        resetn = 0;       // Reset the sequence.
        #40;

        resetn = 1;       // Watch the same sequence start again.
        #400;

        $stop;
    end
endmodule
