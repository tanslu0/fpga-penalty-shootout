`timescale 1ns/1ps

module tb_goalieMovement;
    reg CLOCK_50 = 0;
    reg resetn, shoot;
    reg [9:0] player_x, puck_x;
    reg [2:0] goalieSpeed;
    wire [9:0] goalie_x;
    wire [8:0] goalie_y;

    always #10 CLOCK_50 = ~CLOCK_50;

    goalieMovement dut (
        .CLOCK_50(CLOCK_50), .resetn(resetn), .shoot(shoot),
        .player_x(player_x), .puck_x(puck_x),
        .goalieSpeed(goalieSpeed),
        .goalie_x(goalie_x), .goalie_y(goalie_y)
    );

    initial begin
        force dut.enable60 = 1'b1;

        resetn = 0;
        shoot = 0;
        player_x = 320;
        puck_x = 320;
        goalieSpeed = 2;
        #40;

        resetn = 1;
        player_x = 330;   // Track the player to the right.
        #120;

        player_x = 310;   // Track the player to the left.
        #220;

        player_x = 400;   // Stop at the right limit, 348.
        #420;

        player_x = 200;   // Stop at the left limit, 292.
        #600;

        resetn = 0;       // Start a new round at x = 320.
        player_x = 300;
        puck_x = 340;
        #40;

        resetn = 1;
        shoot = 1;        // Capture shot; wait six movement updates.
        #20;
        shoot = 0;
        #200;            // Then track puck_x, rather than player_x.

        goalieSpeed = 4;  // Compare live goalieSpeed with captured shot_speed.
        #120;

        puck_x = 300;     // Move the puck to the left.
        #240;

        $stop;
    end
endmodule
