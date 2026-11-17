
module puckpossession(player_x, player_y, CLOCK_50, shoot, vx, vy, xnegative, ynegative, puck_x, puck_y, resetn);

    input [9:0] player_x;
    input [8:0] player_y;
    input CLOCK_50, shoot, xnegative, ynegative, resetn;
    input [15:0] vx, vy;

    output reg [9:0] puck_x;
    output reg [8:0] puck_y;

    reg [19:0] count;
    reg puck_active;
    reg [9:0] dx, dy;
    reg xneg, yneg;

    always @(posedge CLOCK_50) begin
        if (!resetn || count == 833332)
            count <= 0;
        else
            count <= count + 1;
    end

    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            puck_active <= 0;
            puck_x <= 320;
            puck_y <= 400;
            dx <= 0;
            dy <= 0;
            xneg <= 0;
            yneg <= 0;
        end

        else if (!puck_active) begin
            puck_x <= player_x;
            puck_y <= player_y;

            if (shoot) begin
                puck_active <= 1;
                dx <= vx / 256;
                dy <= vy / 256;
                xneg <= xnegative;
                yneg <= ynegative;
            end
        end

        else if (count == 833332) begin
            if (xneg) begin
                if (puck_x < dx)
                    puck_x <= 0;
                else
                    puck_x <= puck_x - dx;
            end
            else begin
                if (puck_x + {1'b0, dx} > 639)
                    puck_x <= 639;
                else
                    puck_x <= puck_x + dx;
            end

            if (yneg) begin
                if (puck_y < dy)
                    puck_y <= 0;
                else
                    puck_y <= puck_y - dy;
            end
            else begin
                if (puck_y + {1'b0, dy} > 479)
                    puck_y <= 479;
                else
                    puck_y <= puck_y + dy;
            end
        end
    end

endmodule
