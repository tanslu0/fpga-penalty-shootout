
module puckpossession(player_x, player_y, CLOCK_50, shoot, vx, vy, xnegative, ynegative, puck_x, puck_y, resetn);

    input [9:0] player_x;
    input [8:0] player_y;
    input CLOCK_50, shoot, xnegative, ynegative, resetn;
    input [15:0] vx, vy;

    output reg [9:0] puck_x;
    output reg [8:0] puck_y;

    reg [19:0] slow_count;
    reg puck_active;
    reg [9:0] dx, dy;
    reg left, up;

    wire enable60;
    assign enable60 = (slow_count == 833332);

    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            slow_count <= 0;
            puck_active <= 0;
            puck_x <= 320;
            puck_y <= 400;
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

            // Puck follows player
            if (!puck_active) begin
                puck_x <= player_x;
                puck_y <= player_y;

                if (shoot) begin
                    puck_active <= 1;
                    dx <= vx >> 8;
                    dy <= vy >> 8;
                    left <= xnegative;
                    up <= ynegative;
                end
            end

            // Puck moves after shooting
            else if (enable60) begin
                if (dx != 0) begin
                    if (left) begin
                        if (puck_x <= dx)
                            puck_x <= 0;
                        else
                            puck_x <= puck_x - dx;
                    end
                    else if (puck_x + {1'b0, dx} >= 639)
                        puck_x <= 639;
                    else
                        puck_x <= puck_x + dx;
                end

                if (dy != 0) begin
                    if (up) begin
                        if (puck_y <= dy)
                            puck_y <= 0;
                        else
                            puck_y <= puck_y - dy;
                    end
                    else if ({1'b0, puck_y} + {1'b0, dy} >= 479)
                        puck_y <= 479;
                    else
                        puck_y <= puck_y + dy;
                end
            end
        end
    end

endmodule
