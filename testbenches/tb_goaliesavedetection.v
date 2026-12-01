`timescale 1ns/1ps

module tb_goalieSaveDetection;
    reg CLOCK_50 = 0;
    reg resetn, puck_active;
    reg [9:0] puck_x, goalie_x;
    reg [8:0] puck_y, goalie_y;
    wire goalie_save;

    always #10 CLOCK_50 = ~CLOCK_50;

    goalieSaveDetection dut (
        .CLOCK_50(CLOCK_50), .resetn(resetn),
        .puck_active(puck_active),
        .puck_x(puck_x), .puck_y(puck_y),
        .goalie_x(goalie_x), .goalie_y(goalie_y),
        .goalie_save(goalie_save)
    );

    initial begin
        resetn = 0;
        puck_active = 0;
        goalie_x = 320;
        goalie_y = 100;
        puck_x = 320;
        puck_y = 100;
        #40;

        resetn = 1;       // Overlap, but puck inactive: no save.
        #60;

        puck_active = 1;
        puck_x = 341;    // X distance 21: just outside horizontal reach.
        #60;

        puck_x = 320;
        puck_y = 117;    // Y distance 17: just outside vertical reach.
        #60;

        puck_x = 340;
        puck_y = 116;    // Exact contact on both axes: save on next clock.
        #60;

        puck_x = 400;
        puck_y = 200;
        puck_active = 0; // Save remains latched after separation.
        #60;

        resetn = 0;      // Clear the save.
        #40;

        resetn = 1;
        puck_x = 320;
        puck_y = 100;    // Overlap again, but still inactive.
        #60;

        puck_active = 1; // A second save.
        #60;

        $stop;
    end
endmodule
