module scoreboard_mif (
    input clock,
    input [7:0] px,
    input [6:0] py,
    input [2:0] goals, attempts,
    input [1:0] round_message,
    input game_over, won,
    output reg overlay_on,
    output [8:0] overlay_color
);

    reg [14:0] address;
    reg [2:0] message_index;
    reg message_visible;

    always @(*) begin
        message_visible = game_over || (round_message != 2'd0);
        message_index = 3'd0;

        if (game_over) begin
            if (won)
                message_index = 3'd3; // WIN
            else
                message_index = 3'd4; // LOSE
        end
        else begin
            case (round_message)
                2'd3: message_index = 3'd0; // BEGIN
                2'd1: message_index = 3'd1; // GOAL
                2'd2: message_index = 3'd2; // MISS
                default: message_index = 3'd0;
            endcase
        end

        address = 15'd0;
        overlay_on = 1'b0;

        // GOALS counter: left stands
        // 36 x 24 pixels, top-left corner (4,8)
        if (px >= 8'd4 && px < 8'd40 &&
            py >= 7'd8 && py < 7'd32) begin

            overlay_on = 1'b1;

            address = 15'd11520 + goals * 15'd864 +
                      (py - 7'd8) * 15'd36 +
                      (px - 8'd4);
        end

        // SHOTS counter: right stands
        // 36 x 24 pixels, top-left corner (120,8)
        else if (px >= 8'd120 && px < 8'd156 &&
                 py >= 7'd8 && py < 7'd32) begin

            overlay_on = 1'b1;

            address = 15'd14976 + attempts * 15'd864 +
                      (py - 7'd8) * 15'd36 +
                      (px - 8'd120);
        end

        // Large center message
        // 96 x 24 pixels, top-left corner (32,48)
        else if (message_visible &&
                 px >= 8'd32 && px < 8'd128 &&
                 py >= 7'd48 && py < 7'd72) begin

            overlay_on = 1'b1;
            //calculating address
            address = message_index * 15'd2304 +
                      (py - 7'd48) * 15'd96 +
                      (px - 8'd32);
        end
    end

    // ROM containing all scoreboard graphics
    altsyncram rom (
        .address_a(address),
        .clock0(clock),
        .q_a(overlay_color),
        .wren_a(1'b0),
        .data_a(9'b0),
        .clocken0(1'b1),
        .rden_a(1'b1),
        .aclr0(1'b0),
        .aclr1(1'b0),
        .address_b(1'b0),
        .addressstall_a(1'b0),
        .addressstall_b(1'b0),
        .byteena_a(1'b1),
        .byteena_b(1'b1),
        .clock1(1'b1),
        .clocken1(1'b1),
        .clocken2(1'b1),
        .clocken3(1'b1),
        .data_b(1'b0),
        .eccstatus(),
        .q_b(),
        .rden_b(1'b1),
        .wren_b(1'b0)
    );

    defparam
        rom.address_reg_a = "CLOCK0",
        rom.address_aclr_a = "NONE",
        rom.clock_enable_input_a = "BYPASS",
        rom.clock_enable_output_a = "BYPASS",
        rom.init_file = "scoreboard_art.mif",
        rom.intended_device_family = "Cyclone V",
        rom.lpm_hint = "ENABLE_RUNTIME_MOD=NO",
        rom.lpm_type = "altsyncram",
        rom.numwords_a = 20160,
        rom.operation_mode = "ROM",
        rom.outdata_aclr_a = "NONE",
        rom.outdata_reg_a = "UNREGISTERED",
        rom.widthad_a = 15,
        rom.width_a = 9,
        rom.width_byteena_a = 1;

endmodule
