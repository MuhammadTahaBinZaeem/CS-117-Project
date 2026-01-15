// selects the 16-bit store data from a specific lane.
module StoreDataSelect(
    input  [63:0] reg_data,
    input  [1:0]  lane_select,
    output reg [15:0] store_data
);
    always @(*) begin
        case (lane_select)
            2'b00: store_data = reg_data[15:0];
            2'b01: store_data = reg_data[31:16];
            2'b10: store_data = reg_data[47:32];
            2'b11: store_data = reg_data[63:48];
            default: store_data = reg_data[15:0];
        endcase
    end
endmodule
