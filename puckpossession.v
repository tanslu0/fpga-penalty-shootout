
module puckpossession(player_x, player_y, CLOCK_50, shoot, vx, vy, xnegative, ynegative, puck_x, puck_y, resetn);

    input [9:0] player_x;
    input [8:0] player_y;
    input CLOCK_50, shoot, xnegative, ynegative, resetn;
    input [15:0] vx, vy;

    output [9:0] puck_x;
    output [8:0] puck_y;

    reg [19:0] slow_count;
    reg puck_active;

    reg [17:0] x_fixed;
    reg [16:0] y_fixed;

    reg [15:0] vx_saved, vy_saved;
    reg xneg_saved, yneg_saved;

    wire enable60;

    assign enable60 = (slow_count == 20'd833332);

    assign puck_x = x_fixed[17:8];
    assign puck_y = y_fixed[16:8];

    // Generate 60 Hz update enable
    always @(posedge CLOCK_50) begin
        if (!resetn || enable60)
            slow_count <= 0;
        else
            slow_count <= slow_count + 1'b1;
    end

    // Puck movement
    always @(posedge CLOCK_50) begin
        if (!resetn) begin
            puck_active <= 0;

            x_fixed <= {10'd320, 8'b0};
            y_fixed <= {9'd400, 8'b0};

            vx_saved <= 0;
            vy_saved <= 0;
            xneg_saved <= 0;
            yneg_saved <= 0;
        end

        // Start shooting
        else if (shoot && !puck_active) begin
            puck_active <= 1;

            x_fixed <= {player_x, 8'b0};
            y_fixed <= {player_y, 8'b0};

            vx_saved <= vx;
            vy_saved <= vy;
            xneg_saved <= xnegative;
            yneg_saved <= ynegative;
        end

        // Puck follows player before shooting
        else if (!puck_active) begin
            x_fixed <= {player_x, 8'b0};
            y_fixed <= {player_y, 8'b0};
        end

        // Move puck after shooting
        else if (enable60) begin

            // Horizontal movement
            if (xneg_saved) begin
                if (x_fixed <= vx_saved)
                    x_fixed <= 0;
                else
                    x_fixed <= x_fixed - vx_saved;
            end
            else begin
                if (x_fixed + vx_saved >= 18'd163584)
                    x_fixed <= 18'd163584;
                else
                    x_fixed <= x_fixed + vx_saved;
            end

            // Vertical movement
            if (yneg_saved) begin
                if (y_fixed <= vy_saved)
                    y_fixed <= 0;
                else
                    y_fixed <= y_fixed - vy_saved;
            end
            else begin
                if (y_fixed + vy_saved >= 17'd122624)
                    y_fixed <= 17'd122624;
                else
                    y_fixed <= y_fixed + vy_saved;
            end
        end
    end

endmodule
