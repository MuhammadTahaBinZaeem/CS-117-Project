// latches the fetched instruction for decoding.
module InstructionRegister(
    input         clk,
    input         IR_load,
    input  [19:0] instr_in,
    output reg [19:0] instr_out
);
    always @(posedge clk) begin
        if (IR_load) begin
            instr_out <= instr_in;
        end
    end
endmodule
