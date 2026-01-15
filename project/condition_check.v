// evaluates beqz and beq branch conditions.
module ConditionCheck(
    input  [63:0] reg_a,
    input  [63:0] reg_b,
    input         beqz_enable,
    input         beq_enable,
    output        branch_taken
);
    wire is_zero = (reg_a == 64'b0);
    wire is_equal = (reg_a == reg_b);

    assign branch_taken = (beqz_enable && is_zero) || (beq_enable && is_equal);
endmodule
