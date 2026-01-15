// selects between ALU result and load/immediate value for register writes.
module WritebackMux(
    input  [63:0] alu_result,
    input  [63:0] load_data,
    input  [63:0] immediate_data,
    input  [63:0] spr_data,
    input  [1:0]  select,
    output reg [63:0] write_data
);
    always @(*) begin
        case (select)
            2'd0: write_data = alu_result;
            2'd1: write_data = load_data;
            2'd2: write_data = immediate_data;
            2'd3: write_data = spr_data;
            default: write_data = alu_result;
        endcase
    end
endmodule
