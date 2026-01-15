// adds 1 to the PC to obtain the next sequential address.
module PCIncrementer(
    input  [8:0] pc_in,
    output [8:0] pc_plus_one
);
    assign pc_plus_one = pc_in + 9'd1;
endmodule
