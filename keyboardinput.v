module keyboardinput (CLOCK_50, reset, PS2_CLK, PS2_DAT, w_down, a_down, s_down, d_down, j_down, k_down, l_down, r_down);
    input CLOCK_50, reset;

    inout PS2_CLK, PS2_DAT;

    output reg w_down, a_down, s_down, d_down, j_down, k_down, l_down, r_down;

    wire [7:0] received_data;
    wire received_data_en;

    reg release_pending, extended_pending;

    PS2_Controller #(.INITIALIZE_MOUSE(0)) 
    keyboard (
        .CLOCK_50(CLOCK_50),
        .reset(reset),

        // No commands needed for basic keyboard reception
        .the_command(8'h00),
        .send_command(1'b0),

        .PS2_CLK(PS2_CLK),
        .PS2_DAT(PS2_DAT),

        .command_was_sent(),
        .error_communication_timed_out(),

        .received_data(received_data),
        .received_data_en(received_data_en)
    );

    always @(posedge CLOCK_50) begin
        if (reset) begin
            w_down <= 1'b0;
            a_down <= 1'b0;
            s_down <= 1'b0;
            d_down <= 1'b0;
				j_down <= 1'b0;
				k_down <= 1'b0;
				l_down <= 1'b0;
				r_down <= 1'b0;

            release_pending <= 1'b0;
            extended_pending <= 1'b0;
        end
        else if (received_data_en) begin
            if (received_data == 8'hE0) begin
                // Prefix for extended keys, such as arrow keys
                extended_pending <= 1'b1;
            end
            else if (received_data == 8'hF0) begin
                // The next key code represents a release
                release_pending <= 1'b1;
            end
            else begin
                // WASD are ordinary, non-extended keys
                if (!extended_pending) begin
                    case (received_data)
                        8'h1D: w_down <= !release_pending;
                        8'h1C: a_down <= !release_pending;
                        8'h1B: s_down <= !release_pending;
                        8'h23: d_down <= !release_pending;
								8'h3B: j_down <= !release_pending;
								8'h42: k_down <= !release_pending;
								8'h4B: l_down <= !release_pending;
								8'h2D: r_down <= !release_pending;
                        default: begin end
                    endcase
                end

                release_pending <= 1'b0;
                extended_pending <= 1'b0;
            end
        end
    end

endmodule
