`timescale 1ns/1ps

module tb_keyboardinput;

    reg CLOCK_50 = 0;
    reg reset = 0;
    wire PS2_CLK = 1'b1, PS2_DAT = 1'b1;
    wire w_down, a_down, s_down, d_down, j_down, k_down, l_down;

    keyboardinput dut(CLOCK_50, reset, PS2_CLK, PS2_DAT,
                      w_down, a_down, s_down, d_down, j_down, k_down, l_down);

    always #10 CLOCK_50 = ~CLOCK_50;

    // Give one decoded PS/2 scan-code byte to keyboardinput
    task send_byte;
        input [7:0] code;
        begin
            force dut.received_data = code;
            force dut.received_data_en = 1'b1;
            @(negedge CLOCK_50);
            release dut.received_data_en;
            release dut.received_data;
            @(negedge CLOCK_50);
        end
    endtask

    initial begin
        reset = 1;
        #100;
        reset = 0;
        @(negedge CLOCK_50);
        $display("reset: WASD=%b%b%b%b  expect 0000", w_down, a_down, s_down, d_down);

        send_byte(8'h1D); // W pressed
        $display("W press: w=%b expect 1", w_down);

        send_byte(8'hF0); // release prefix
        send_byte(8'h1D); // W released
        $display("W release: w=%b expect 0", w_down);

        send_byte(8'h1C); // A pressed
        send_byte(8'h1B); // S pressed
        send_byte(8'h23); // D pressed
        $display("ASD pressed: a=%b s=%b d=%b expect 1,1,1", a_down, s_down, d_down);

        send_byte(8'h3B); // J pressed
        send_byte(8'h42); // K pressed
        send_byte(8'h4B); // L pressed
        $display("JKL pressed: j=%b k=%b l=%b expect 1,1,1", j_down, k_down, l_down);

        send_byte(8'hF0); send_byte(8'h42); // K released
        $display("K release: k=%b expect 0", k_down);

        send_byte(8'hE0); send_byte(8'h1D); // extended code must not press W
        $display("E0 + W code: w=%b expect 0", w_down);

        $stop;
    end

endmodule
