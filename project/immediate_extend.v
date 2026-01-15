// extends a 9-bit immediate to 16-bit and replicates across lanes when needed.
module ImmediateExtend(
    input  [8:0]  imm_in,
    input         vector_enable,
    output reg [63:0] imm_out
);
    wire [15:0] imm16 = {{7{imm_in[8]}}, imm_in};

    always @(*) begin
        if (vector_enable)
            imm_out = {imm16, imm16, imm16, imm16};
        else
            imm_out = {48'b0, imm16};
    end
endmodule
