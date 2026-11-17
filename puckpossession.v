
module puckpossession(player_x, player_y, CLOCK_50, shoot, vx, vy, xnegative, ynegative, puck_x, puck_y, resetn);

    input [9:0] player_x;
    input [8:0] player_y;
    input CLOCK_50, shoot, resetn, xnegative, ynegative;
    input [15:0] vx, vy;

    output [9:0] puck_x;
    output [8:0] puck_y;

    reg [19:0] count;
    reg puck_active;
    reg [19:0] x, y;
    reg [15:0] dx, dy;
    reg xneg, yneg;

    assign puck_x = x >> 8;
    assign puck_y = y >> 8;

    // Update 60 times per second
    always @(posedge CLOCK_50) begin
        if (!resetn || count == 833332)
            count <= 0;
        else
            count <= count + 1;
    end

    // Puck movement
    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            puck_active <= 0;
            x <= 320 * 256;
            y <= 400 * 256;
            dx <= 0;
            dy <= 0;
            xneg <= 0;
            yneg <= 0;
        end

        else if (!puck_active) begin
            x <= player_x * 256;
            y <= player_y * 256;

            if (shoot) begin
                puck_active <= 1;
                dx <= vx;
                dy <= vy;
                xneg <= xnegative;
                yneg <= ynegative;
            end
        end

        else if (count == 833332) begin
            if (xneg)
                x <= x - dx;
            else
                x <= x + dx;

            if (yneg)
                y <= y - dy;
            else
                y <= y + dy;
        end
    end

endmodule
