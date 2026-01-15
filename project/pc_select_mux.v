// chooses between PC+1 and PC+offset based on branch control.
module PCSelectMux(
    input  [8:0] pc_next_seq,
    input  [8:0] pc_branch_target,
    input        branch_taken,
    output reg [8:0] pc_next
);
    always @(*) begin
        if (branch_taken)
            pc_next = pc_branch_target;
        else
            pc_next = pc_next_seq;
    end
endmodule
