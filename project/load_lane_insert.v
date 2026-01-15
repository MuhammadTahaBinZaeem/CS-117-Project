// inserts a 16-bit load/immediate into the specified lane of a 64-bit register.
module LoadLaneInsert(
    input  [63:0] original,
    input  [1:0]  lane_select,
    input  [15:0] lane_value,
    output reg [63:0] merged
);
    always @(*) begin
        merged = original;
        case (lane_select)
            2'd0: merged[15:0] = lane_value;
            2'd1: merged[31:16] = lane_value;
            2'd2: merged[47:32] = lane_value;
            2'd3: merged[63:48] = lane_value;
            default: merged = original;
        endcase
    end
endmodule
