// contains the Hi, Lo and Status registers.
module SpecialRegisters(
    input         clk,
    input         reset,
    input         write_hi,
    input         write_lo,
    input         write_sr,
    input  [63:0] hi_in,
    input  [63:0] lo_in,
    input  [3:0]  sr_in,
    output reg [63:0] hi_out,
    output reg [63:0] lo_out,
    output reg [3:0]  sr_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            hi_out <= 64'b0;
            lo_out <= 64'b0;
            sr_out <= 4'b0;
        end else begin
            if (write_hi) begin
                hi_out <= hi_in;
            end
            if (write_lo) begin
                lo_out <= lo_in;
            end
            if (write_sr) begin
                sr_out <= sr_in;
            end
        end
    end
endmodule
