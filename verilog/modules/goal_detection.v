module goal_detection (puck_x, puck_y, puck_active, goal, miss, CLOCK_50, resetn);

    
    input CLOCK_50, resetn;
    input [9:0] puck_x, puck_y;
    input puck_active;

    output reg goal, miss;

    // Goal coordinates in 640x480
    parameter GOAL_LEFT = 276;
    parameter GOAL_RIGHT = 364;
    parameter GOAL_Y = 68;
    parameter PUCK_RADIUS = 8;

    // FSM states
    parameter WAITING = 2'b00;
    parameter ENTERED = 2'b01;
    parameter SCORED = 2'b10;
    parameter MISSED = 2'b11;

    reg [1:0] state;

    // Previous puck position
    reg [9:0] previous_x;
    reg [9:0] previous_y;
    reg previous_active;

    // Puck must fit between the posts
    wire inside_now;
    wire inside_previous;

    assign inside_now =
        puck_x >= GOAL_LEFT + PUCK_RADIUS &&
        puck_x <= GOAL_RIGHT - PUCK_RADIUS;

    assign inside_previous =
        previous_x >= GOAL_LEFT + PUCK_RADIUS &&
        previous_x <= GOAL_RIGHT - PUCK_RADIUS;

    // Detect when front of puck reaches goal line
    wire front_crossed;

    assign front_crossed =
        previous_active &&
        previous_y > GOAL_Y + PUCK_RADIUS &&
        puck_y <= GOAL_Y + PUCK_RADIUS;

    // Detect when back of puck crosses goal line
    wire back_crossed;

    assign back_crossed =
        previous_active &&
        previous_y > GOAL_Y - PUCK_RADIUS &&
        puck_y <= GOAL_Y - PUCK_RADIUS;

    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            previous_x <= 10'd0;
            previous_y <= 10'd0;
            previous_active <= 1'b0;

            state <= WAITING;
            goal <= 1'b0;
            miss <= 1'b0;
        end
        else begin

            // Save previous puck position
            previous_x <= puck_x;
            previous_y <= puck_y;
            previous_active <= puck_active;

            case (state)

                WAITING: begin

                    // First active position is already
                    // touching the goal line
                    if (puck_active && !previous_active &&
                        puck_y <= GOAL_Y + PUCK_RADIUS) begin

                        if (inside_now) begin
                            if (puck_y <= GOAL_Y - PUCK_RADIUS) begin
                                goal <= 1'b1;
                                state <= SCORED;
                            end
                            else
                                state <= ENTERED;
                        end
                        else begin
                            miss <= 1'b1;
                            state <= MISSED;
                        end
                    end

                    // Puck approaches the goal from below
                    else if (puck_active && front_crossed) begin

                        // Reject a shot that may have
                        // crossed through a post
                        if (!inside_previous || !inside_now) begin
                            miss <= 1'b1;
                            state <= MISSED;
                        end

                        // Back also crossed in this update
                        else if (puck_y <= GOAL_Y - PUCK_RADIUS) begin
                            goal <= 1'b1;
                            state <= SCORED;
                        end

                        // Legal entry, waiting for back
                        else
                            state <= ENTERED;
                    end
                end

                ENTERED: begin
                        if (puck_active) begin
                            if (!inside_now) begin
                                miss <= 1'b1;
                                state <= MISSED;
                            end
                            else if (back_crossed ||
                                     puck_y <= GOAL_Y - PUCK_RADIUS) begin
                                goal <= 1'b1;
                                state <= SCORED;
                            end
                        end
                    end

                SCORED: begin
                    // Goal remains until reset
                    goal <= 1'b1;
                end

                MISSED: begin
                    // Miss remains until reset
                    miss <= 1'b1;
                end

                default: state <= WAITING;

            endcase
        end
    end

endmodule
