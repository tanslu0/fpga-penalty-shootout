// Simple 50 MHz -> 25 MHz clock divider for first VGA hardware test.
// For a final timing-closed design, replace this module with a Quartus
// Cyclone V PLL IP generating a 25 MHz clock from CLOCK_50.
module vga_pll(clock_in, clock_out);
    input wire clock_in;
    output wire clock_out;
    reg clk_25 = 1'b0;
    always @(posedge clock_in)
        clk_25 <= ~clk_25;
    assign clock_out = clk_25;
endmodule
