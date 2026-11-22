
module puckpossession(player_x, player_y, CLOCK_50, shoot, vx, vy, xnegative, ynegative, puck_x, puck_y, resetn, puck_active, stop_puck);

    input [9:0] player_x;
    input [8:0] player_y;
    input CLOCK_50, shoot, xnegative, ynegative, resetn, stop_puck;
    input [15:0] vx, vy;

    output reg [9:0] puck_x;
    output reg [8:0] puck_y;
    output reg puck_active;

    reg [19:0] slow_count;
    reg [9:0] dx, dy;
    reg left, up;

    parameter [9:0] PUCK_LEFT = 196, PUCK_RIGHT = 444;
    parameter [8:0] PUCK_TOP = 36, PUCK_BOTTOM = 444;

    wire enable60;
    assign enable60 = (slow_count == 833332);


    always @(posedge CLOCK_50) begin

        if (!resetn) begin
            slow_count <= 0;
            puck_active <= 0;
            puck_x <= 320;
            puck_y <= 368;
            dx <= 0;
            dy <= 0;
            left <= 0;
            up <= 0;
        end

        else begin

            if (enable60)
                slow_count <= 0;
            else
                slow_count <= slow_count + 1;


            // Puck follows player before shooting
            if (!puck_active) begin

                puck_x <= player_x;

                if (player_y > 32)
                    puck_y <= player_y - 32;
                else
                    puck_y <= 0;


                // Store shooting velocity and direction
                if (shoot) begin
                    puck_active <= 1;

                    if (vx >> 8 != 0)
                        dx <= vx >> 8;
                    else if (vx != 0)
                        dx <= 1;
                    else
                        dx <= 0;

                    if (vy >> 8 != 0)
                        dy <= vy >> 8;
                    else if (vy != 0)
                        dy <= 1;
                    else
                        dy <= 0;

                    left <= xnegative;
                    up <= ynegative;
                end
            end


            // Puck moves after shooting
            else if (enable60 && !stop_puck) begin

                // Horizontal puck movement
                if (dx != 0) begin

                    if (left) begin
                        if (puck_x <= PUCK_LEFT + dx)
                            puck_x <= PUCK_LEFT;
                        else
                            puck_x <= puck_x - dx;
                    end

                    else begin
                        if ({1'b0, puck_x} + {1'b0, dx} >= PUCK_RIGHT)
                            puck_x <= PUCK_RIGHT;
                        else
                            puck_x <= puck_x + dx;
                    end
                end


                // Vertical puck movement
                if (dy != 0) begin

                    if (up) begin
                        if (puck_y <= PUCK_TOP + dy)
                            puck_y <= PUCK_TOP;
                        else
                            puck_y <= puck_y - dy;
                    end

                    else begin
                        if ({1'b0, puck_y} + {1'b0, dy} >= PUCK_BOTTOM)
                            puck_y <= PUCK_BOTTOM;
                        else
                            puck_y <= puck_y + dy;
                    end
                end

            end
        end
    end

endmodule
