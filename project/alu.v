// performs scalar and vector arithmetic/logic, shifts and multiply.
module ALU(
    input  [63:0] operand_a,
    input  [63:0] operand_b,
    input  [4:0]  alu_op,
    input         vector_enable,
    input  [5:0]  shamt,
    output reg [63:0] result,
    output reg [63:0] mul_hi,
    output reg [63:0] mul_lo,
    output reg        zero,
    output reg        negative,
    output reg        carry,
    output reg        overflow
);
    wire [4:0] ALU_ADD;
    wire [4:0] ALU_SUB;
    wire [4:0] ALU_AND;
    wire [4:0] ALU_OR;
    wire [4:0] ALU_XOR;
    wire [4:0] ALU_SLL;
    wire [4:0] ALU_SRL;
    wire [4:0] ALU_MUL;
    wire [4:0] ALU_PASS;
    wire [4:0] ALU_VMIN;
    wire [4:0] ALU_VMAX;
    wire [4:0] ALU_VABS;
    wire [4:0] ALU_VEQ;
    wire [4:0] ALU_VSEL;
    wire [4:0] ALU_VZERO;
    wire [4:0] ALU_VREV;
    wire [4:0] ALU_VPASSA;

    assign ALU_ADD = 5'd0;
    assign ALU_SUB = 5'd1;
    assign ALU_AND = 5'd2;
    assign ALU_OR  = 5'd3;
    assign ALU_XOR = 5'd4;
    assign ALU_SLL = 5'd5;
    assign ALU_SRL = 5'd6;
    assign ALU_MUL = 5'd7;
    assign ALU_PASS = 5'd8;
    assign ALU_VMIN = 5'd9;
    assign ALU_VMAX = 5'd10;
    assign ALU_VABS = 5'd11;
    assign ALU_VEQ = 5'd12;
    assign ALU_VSEL = 5'd13;
    assign ALU_VZERO = 5'd14;
    assign ALU_VREV = 5'd15;
    assign ALU_VPASSA = 5'd16;

    wire [15:0] a_lane [0:3];
    wire [15:0] b_lane [0:3];
    assign a_lane[0] = operand_a[15:0];
    assign a_lane[1] = operand_a[31:16];
    assign a_lane[2] = operand_a[47:32];
    assign a_lane[3] = operand_a[63:48];
    assign b_lane[0] = operand_b[15:0];
    assign b_lane[1] = operand_b[31:16];
    assign b_lane[2] = operand_b[47:32];
    assign b_lane[3] = operand_b[63:48];

    wire signed [15:0] a_signed0 = a_lane[0];
    wire signed [15:0] a_signed1 = a_lane[1];
    wire signed [15:0] a_signed2 = a_lane[2];
    wire signed [15:0] a_signed3 = a_lane[3];

    wire signed [15:0] b_signed0 = b_lane[0];
    wire signed [15:0] b_signed1 = b_lane[1];
    wire signed [15:0] b_signed2 = b_lane[2];
    wire signed [15:0] b_signed3 = b_lane[3];

    reg [15:0] res_lane [0:3];

    reg [16:0] scalar_sum;
    reg [16:0] scalar_diff;
    reg [31:0] scalar_mul;

    always @(*) begin
        result = 64'b0;
        mul_hi = 64'b0;
        mul_lo = 64'b0;
        zero = 1'b0;
        negative = 1'b0;
        carry = 1'b0;
        overflow = 1'b0;

        res_lane[0] = 16'b0;
        res_lane[1] = 16'b0;
        res_lane[2] = 16'b0;
        res_lane[3] = 16'b0;

        case (alu_op)
            ALU_ADD: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] + b_lane[0];
                    res_lane[1] = a_lane[1] + b_lane[1];
                    res_lane[2] = a_lane[2] + b_lane[2];
                    res_lane[3] = a_lane[3] + b_lane[3];
                end else begin
                    res_lane[0] = a_lane[0] + b_lane[0];
                end
            end
            ALU_SUB: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] - b_lane[0];
                    res_lane[1] = a_lane[1] - b_lane[1];
                    res_lane[2] = a_lane[2] - b_lane[2];
                    res_lane[3] = a_lane[3] - b_lane[3];
                end else begin
                    res_lane[0] = a_lane[0] - b_lane[0];
                end
            end
            ALU_AND: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] & b_lane[0];
                    res_lane[1] = a_lane[1] & b_lane[1];
                    res_lane[2] = a_lane[2] & b_lane[2];
                    res_lane[3] = a_lane[3] & b_lane[3];
                end else begin
                    res_lane[0] = a_lane[0] & b_lane[0];
                end
            end
            ALU_OR: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] | b_lane[0];
                    res_lane[1] = a_lane[1] | b_lane[1];
                    res_lane[2] = a_lane[2] | b_lane[2];
                    res_lane[3] = a_lane[3] | b_lane[3];
                end else begin
                    res_lane[0] = a_lane[0] | b_lane[0];
                end
            end
            ALU_XOR: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] ^ b_lane[0];
                    res_lane[1] = a_lane[1] ^ b_lane[1];
                    res_lane[2] = a_lane[2] ^ b_lane[2];
                    res_lane[3] = a_lane[3] ^ b_lane[3];
                end else begin
                    res_lane[0] = a_lane[0] ^ b_lane[0];
                end
            end
            ALU_SLL: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] << shamt;
                    res_lane[1] = a_lane[1] << shamt;
                    res_lane[2] = a_lane[2] << shamt;
                    res_lane[3] = a_lane[3] << shamt;
                end else begin
                    res_lane[0] = a_lane[0] << shamt;
                end
            end
            ALU_SRL: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] >> shamt;
                    res_lane[1] = a_lane[1] >> shamt;
                    res_lane[2] = a_lane[2] >> shamt;
                    res_lane[3] = a_lane[3] >> shamt;
                end else begin
                    res_lane[0] = a_lane[0] >> shamt;
                end
            end
            ALU_MUL: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0] * b_lane[0];
                    res_lane[1] = a_lane[1] * b_lane[1];
                    res_lane[2] = a_lane[2] * b_lane[2];
                    res_lane[3] = a_lane[3] * b_lane[3];
                end else begin
                    scalar_mul = a_lane[0] * b_lane[0];
                    res_lane[0] = scalar_mul[15:0];
                    mul_lo = {32'b0, scalar_mul};
                    mul_hi = 64'b0;
                end
            end
            ALU_PASS: begin
                if (vector_enable) begin
                    res_lane[0] = b_lane[0];
                    res_lane[1] = b_lane[1];
                    res_lane[2] = b_lane[2];
                    res_lane[3] = b_lane[3];
                end else begin
                    res_lane[0] = b_lane[0];
                end
            end
            ALU_VMIN: begin
                if (vector_enable) begin
                    if (a_signed0 < b_signed0) res_lane[0] = a_lane[0];
                    else                       res_lane[0] = b_lane[0];

                    if (a_signed1 < b_signed1) res_lane[1] = a_lane[1];
                    else                       res_lane[1] = b_lane[1];

                    if (a_signed2 < b_signed2) res_lane[2] = a_lane[2];
                    else                       res_lane[2] = b_lane[2];

                    if (a_signed3 < b_signed3) res_lane[3] = a_lane[3];
                    else                       res_lane[3] = b_lane[3];
                end else begin
                    if (a_signed0 < b_signed0) res_lane[0] = a_lane[0];
                    else                       res_lane[0] = b_lane[0];
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VMAX: begin
                if (vector_enable) begin
                    if (a_signed0 > b_signed0) res_lane[0] = a_lane[0];
                    else                       res_lane[0] = b_lane[0];

                    if (a_signed1 > b_signed1) res_lane[1] = a_lane[1];
                    else                       res_lane[1] = b_lane[1];

                    if (a_signed2 > b_signed2) res_lane[2] = a_lane[2];
                    else                       res_lane[2] = b_lane[2];

                    if (a_signed3 > b_signed3) res_lane[3] = a_lane[3];
                    else                       res_lane[3] = b_lane[3];
                end else begin
                    if (a_signed0 > b_signed0) res_lane[0] = a_lane[0];
                    else                       res_lane[0] = b_lane[0];
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VABS: begin
                if (vector_enable) begin
                    if (a_signed0 < 0) res_lane[0] = -a_signed0;
                    else               res_lane[0] = a_lane[0];

                    if (a_signed1 < 0) res_lane[1] = -a_signed1;
                    else               res_lane[1] = a_lane[1];

                    if (a_signed2 < 0) res_lane[2] = -a_signed2;
                    else               res_lane[2] = a_lane[2];

                    if (a_signed3 < 0) res_lane[3] = -a_signed3;
                    else               res_lane[3] = a_lane[3];
                end else begin
                    if (a_signed0 < 0) res_lane[0] = -a_signed0;
                    else               res_lane[0] = a_lane[0];
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VEQ: begin
                if (vector_enable) begin
                    if (a_lane[0] == b_lane[0]) res_lane[0] = 16'hFFFF;
                    else                        res_lane[0] = 16'h0000;

                    if (a_lane[1] == b_lane[1]) res_lane[1] = 16'hFFFF;
                    else                        res_lane[1] = 16'h0000;

                    if (a_lane[2] == b_lane[2]) res_lane[2] = 16'hFFFF;
                    else                        res_lane[2] = 16'h0000;

                    if (a_lane[3] == b_lane[3]) res_lane[3] = 16'hFFFF;
                    else                        res_lane[3] = 16'h0000;
                end else begin
                    if (a_lane[0] == b_lane[0]) res_lane[0] = 16'hFFFF;
                    else                        res_lane[0] = 16'h0000;
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VSEL: begin
                if (vector_enable) begin
                    if (b_lane[0] != 16'b0) res_lane[0] = a_lane[0];
                    else                    res_lane[0] = 16'b0;

                    if (b_lane[1] != 16'b0) res_lane[1] = a_lane[1];
                    else                    res_lane[1] = 16'b0;

                    if (b_lane[2] != 16'b0) res_lane[2] = a_lane[2];
                    else                    res_lane[2] = 16'b0;

                    if (b_lane[3] != 16'b0) res_lane[3] = a_lane[3];
                    else                    res_lane[3] = 16'b0;
                end else begin
                    if (b_lane[0] != 16'b0) res_lane[0] = a_lane[0];
                    else                    res_lane[0] = 16'b0;
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VZERO: begin
                res_lane[0] = 16'b0;
                res_lane[1] = 16'b0;
                res_lane[2] = 16'b0;
                res_lane[3] = 16'b0;
            end
            ALU_VREV: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[3];
                    res_lane[1] = a_lane[2];
                    res_lane[2] = a_lane[1];
                    res_lane[3] = a_lane[0];
                end else begin
                    res_lane[0] = a_lane[0];
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            ALU_VPASSA: begin
                if (vector_enable) begin
                    res_lane[0] = a_lane[0];
                    res_lane[1] = a_lane[1];
                    res_lane[2] = a_lane[2];
                    res_lane[3] = a_lane[3];
                end else begin
                    res_lane[0] = a_lane[0];
                    res_lane[1] = 16'b0;
                    res_lane[2] = 16'b0;
                    res_lane[3] = 16'b0;
                end
            end
            default: begin
                // no-op
            end
        endcase

        result = {res_lane[3], res_lane[2], res_lane[1], res_lane[0]};

        scalar_sum = {1'b0, a_lane[0]} + {1'b0, b_lane[0]};
        scalar_diff = {1'b0, a_lane[0]} - {1'b0, b_lane[0]};

        if (!vector_enable) begin
            zero = (res_lane[0] == 16'b0);
            negative = res_lane[0][15];
            case (alu_op)
                ALU_ADD: begin
                    carry = scalar_sum[16];
                    overflow = (~(a_lane[0][15] ^ b_lane[0][15])) & (a_lane[0][15] ^ res_lane[0][15]);
                end
                ALU_SUB: begin
                    carry = ~scalar_diff[16];
                    overflow = (a_lane[0][15] ^ b_lane[0][15]) & (a_lane[0][15] ^ res_lane[0][15]);
                end
                default: begin
                    carry = 1'b0;
                    overflow = 1'b0;
                end
            endcase
        end else begin
            zero = (result == 64'b0);
            negative = result[63];
            carry = 1'b0;
            overflow = 1'b0;
        end
    end
endmodule
