// updates the Zero, Negative, Carry and Overflow bits in the Status Register.
module FlagsUpdate(
    input  [3:0] flags_in,
    input        update_enable,
    input  [3:0] sr_in,
    output reg [3:0] sr_out
);
    always @(*) begin
        if (update_enable)
            sr_out = flags_in;
        else
            sr_out = sr_in;
    end
endmodule
