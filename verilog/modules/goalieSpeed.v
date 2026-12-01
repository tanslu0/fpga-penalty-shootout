module goalieSpeed(CLOCK_50, resetn, goalieSpeed);
    input CLOCK_50, resetn;
    output reg [2:0] goalieSpeed;
    reg [15:0] lfsr;

    always @ (posedge CLOCK_50)
        if (!resetn)
            lfsr <= 16'h1909;
        else
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};

    always @ (posedge CLOCK_50)
        if (!resetn)
            goalieSpeed <= 3'd1;
        else
            goalieSpeed <= 3'd0 + {1'b0,lfsr[1:0]};
endmodule
