
module goal_detection (puck_x, puck_y, puck_active, goal, miss);

    input [9:0] puck_x, puck_y;
    input puck_active;
    output goal, miss;

    parameter GOAL_LEFT = 260;
    parameter GOAL_RIGHT = 380;
    parameter GOAL_Y = 40;

    // Goal detection
    assign goal = puck_active && (puck_x >= GOAL_LEFT) &&
                  (puck_x <= GOAL_RIGHT) && (puck_y <= GOAL_Y);

    // Miss detection
    assign miss = puck_active && ((puck_x < GOAL_LEFT) ||
                  (puck_x > GOAL_RIGHT)) && (puck_y <= GOAL_Y);

endmodule
