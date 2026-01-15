// adds an offset to the current PC for branch/jump targets.
module PCOffsetAdder(
    input  [8:0] pc_current,
    input  [8:0] offset,
    output [8:0] pc_target
);
    wire signed [8:0] pc_signed = pc_current;
    wire signed [8:0] offset_signed = offset;

    assign pc_target = pc_signed + offset_signed;
endmodule
