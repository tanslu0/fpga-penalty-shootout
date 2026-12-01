module scoreboard (
    input clock, match_resetn,
    input goal, miss, save, boundary_hit, shot_timeout,
    output reg [2:0] goals, attempts,
    output reg [1:0] round_message,
    output reg round_done, game_over, won,
    output reg round_reset
);

    parameter BEGIN_CYCLES = 50000000;
    parameter MESSAGE_CYCLES = 75000000;
    parameter MISS_DELAY_CYCLES = 10000000;

    // 0 = nothing, 1 = GOAL, 2 = MISS, 3 = BEGIN
    reg [26:0] message_timer;
    reg miss_pending;

    always @(posedge clock) begin
        if (!match_resetn) begin
            goals <= 0;
            attempts <= 0;
            round_message <= 3;
            round_done <= 1;
            game_over <= 0;
            won <= 0;
            round_reset <= 0;
            message_timer <= 0;
            miss_pending <= 0;
        end
        else begin
            round_reset <= 0;

            // Start next round
            if (round_reset) begin
                round_message <= 3;
                round_done <= 1;
                message_timer <= 0;
                miss_pending <= 0;
            end

            // Wait 0.2 seconds before showing MISS
            else if (miss_pending) begin
                if (message_timer >= MISS_DELAY_CYCLES - 1) begin
                    message_timer <= 0;
                    miss_pending <= 0;
                    round_message <= 2;

                    // Fifth attempt without 3 goals = LOSE
                    if (attempts == 5) begin
                        game_over <= 1;
                        won <= 0;
                    end
                end
                else
                    message_timer <= message_timer + 1'b1;
            end

            // Display BEGIN for 1 second
            else if (round_done && !game_over &&
                     round_message == 3) begin
                if (message_timer >= BEGIN_CYCLES - 1) begin
                    message_timer <= 0;
                    round_message <= 0;
                    round_done <= 0;
                end
                else
                    message_timer <= message_timer + 1'b1;
            end

            // Display GOAL/MISS for 1.5 seconds
            else if (round_done && !game_over) begin
                if (message_timer >= MESSAGE_CYCLES - 1) begin
                    message_timer <= 0;
                    round_message <= 0;
                    round_reset <= 1;
                end
                else
                    message_timer <= message_timer + 1'b1;
            end

            // Count completed shots
            else if (!round_done && !game_over) begin

                // Goalie save
                if (save) begin
                    attempts <= attempts + 1'b1;
                    round_message <= 0;
                    round_done <= 1;
                    miss_pending <= 1;
                    message_timer <= 0;
                end

                // Successful goal
                else if (goal) begin
                    goals <= goals + 1'b1;
                    attempts <= attempts + 1'b1;
                    round_message <= 1;
                    round_done <= 1;
                    message_timer <= 0;

                    if (goals == 2) begin
                        game_over <= 1;
                        won <= 1;
                    end
                    else if (attempts == 4) begin
                        game_over <= 1;
                        won <= 0;
                    end
                end

                // Other misses
                else if (miss || boundary_hit || shot_timeout) begin
                    attempts <= attempts + 1'b1;
                    round_message <= 0;
                    round_done <= 1;
                    miss_pending <= 1;
                    message_timer <= 0;
                end
            end
        end
    end

endmodule
