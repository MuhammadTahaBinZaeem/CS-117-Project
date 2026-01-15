// holds and updates the 9-bit program counter.
module ProgramCounter(
    input        clk,
    input        reset,
    input  [8:0] pc_in,
    input        pc_write,
    output reg [8:0] pc_out
);
    reg [8:0] pc_reg;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_reg <= 9'h000;
        end else if (pc_write) begin
            pc_reg <= pc_in;
        end
    end

    always @(*) begin
        pc_out = pc_reg;
    end
endmodule
