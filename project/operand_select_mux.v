// selects the ALU's second operand (reg, immediate, Hi/Lo or zero).
module OperandSelectMux(
    input  [63:0] reg_rt,
    input  [63:0] immediate,
    input  [5:0]  shamt,
    input  [63:0] hi_value,
    input  [63:0] lo_value,
    input  [2:0]  select,
    output reg [63:0] operand_b
);
    always @(*) begin
        case (select)
            3'd0: operand_b = reg_rt;
            3'd1: operand_b = immediate;
            3'd2: operand_b = {58'b0, shamt};
            3'd3: operand_b = hi_value;
            3'd4: operand_b = lo_value;
            default: operand_b = reg_rt;
        endcase
    end
endmodule
