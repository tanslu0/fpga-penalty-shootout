// Read-only background lookup used to restore original rink pixels.
// Uses the SAME checkers_160_9.mif as the VGA adapter's framebuffer.
// This ROM stores exactly 160*120 = 19200 pixels of 9-bit RGB data.
module background_rom (address, clock, q);
    input wire [14:0] address;
    input wire clock;
    output wire [8:0] q;

    altsyncram rom (
        .address_a(address),
        .clock0(clock),
        .q_a(q),
        .wren_a(1'b0),
        .data_a(9'b000000000),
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
        rom.init_file = "//VSRV2/D.Homes$/zhukev22/Downloads/re/rink.mif",
        rom.intended_device_family = "Cyclone V",
        rom.lpm_hint = "ENABLE_RUNTIME_MOD=NO",
        rom.lpm_type = "altsyncram",
        rom.numwords_a = 19200,
        rom.operation_mode = "ROM",
        rom.outdata_aclr_a = "NONE",
        rom.outdata_reg_a = "UNREGISTERED",
        rom.widthad_a = 15,
        rom.width_a = 9,
        rom.width_byteena_a = 1;
endmodule
