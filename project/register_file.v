// eight 64-bit general-purpose registers with two read ports.
module RegisterFile(
    input         clk,
    input         reset,
    input  [2:0]  read_reg1,
    input  [2:0]  read_reg2,
    input  [2:0]  write_reg,
    input  [63:0] write_data,
    input         reg_write,
    output [63:0] read_data1,
    output [63:0] read_data2
);
    reg [63:0] regs [0:7];

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            regs[0] <= 64'b0;
            regs[1] <= 64'b0;
            regs[2] <= 64'b0;
            regs[3] <= 64'b0;
            regs[4] <= 64'b0;
            regs[5] <= 64'b0;
            regs[6] <= 64'b0;
            regs[7] <= 64'b0;
        end else if (reg_write) begin
            regs[write_reg] <= write_data;
        end
    end

    assign read_data1 = regs[read_reg1];
    assign read_data2 = regs[read_reg2];
endmodule
