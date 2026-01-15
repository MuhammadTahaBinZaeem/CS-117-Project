// decodes the opcode and generates control signals.
module ControlUnit(
    input  [4:0] opcode,
    input  [1:0] mode_select,
    output reg [4:0] alu_op,
    output reg       reg_write,
    output reg       mem_read,
    output reg       mem_write,
    output reg [1:0] wb_select,
    output reg       use_immediate,
    output reg       use_shamt,
    output reg       vector_enable,
    output reg       branch_eqz,
    output reg       branch_eq,
    output reg       jump,
    output reg       update_flags,
    output reg       write_hi,
    output reg       write_lo,
    output reg       read_hi,
    output reg       read_lo
);
    // Opcode map (can be overridden by parameters if needed)
    wire [4:0] OP_ADD;
    wire [4:0] OP_SUB;
    wire [4:0] OP_AND;
    wire [4:0] OP_OR;
    wire [4:0] OP_XOR;
    wire [4:0] OP_SLL;
    wire [4:0] OP_SRL;
    wire [4:0] OP_MUL;
    wire [4:0] OP_VADD;
    wire [4:0] OP_VMUL;
    wire [4:0] OP_ADDI;
    wire [4:0] OP_VADDI;
    wire [4:0] OP_LW;
    wire [4:0] OP_SW;
    wire [4:0] OP_LI;
    wire [4:0] OP_VLI;
    wire [4:0] OP_BEQZ;
    wire [4:0] OP_BEQ;
    wire [4:0] OP_J;
    wire [4:0] OP_MFHI;
    wire [4:0] OP_MFLO;
    wire [4:0] OP_VMIN;
    wire [4:0] OP_VMAX;
    wire [4:0] OP_VABS;
    wire [4:0] OP_VEQ;
    wire [4:0] OP_VSEL;
    wire [4:0] OP_VPASSA;
    wire [4:0] OP_VZERO;
    wire [4:0] OP_VREV;
    wire [4:0] OP_MIN;
    wire [4:0] OP_MAX;
    wire [4:0] OP_EQ;

    assign OP_ADD   = 5'd0;
    assign OP_SUB   = 5'd1;
    assign OP_AND   = 5'd2;
    assign OP_OR    = 5'd3;
    assign OP_XOR   = 5'd4;
    assign OP_SLL   = 5'd5;
    assign OP_SRL   = 5'd6;
    assign OP_MUL   = 5'd7;
    assign OP_VADD  = 5'd8;
    assign OP_VMUL  = 5'd9;
    assign OP_ADDI  = 5'd10;
    assign OP_VADDI = 5'd11;
    assign OP_LW    = 5'd12;
    assign OP_SW    = 5'd13;
    assign OP_LI    = 5'd14;
    assign OP_VLI   = 5'd15;
    assign OP_BEQZ  = 5'd16;
    assign OP_BEQ   = 5'd17;
    assign OP_J     = 5'd18;
    assign OP_MFHI  = 5'd19;
    assign OP_MFLO  = 5'd20;
    assign OP_VMIN  = 5'd21;
    assign OP_VMAX  = 5'd22;
    assign OP_VABS  = 5'd23;
    assign OP_VEQ   = 5'd24;
    assign OP_VSEL  = 5'd25;
    assign OP_VPASSA = 5'd26;
    assign OP_VZERO = 5'd27;
    assign OP_VREV  = 5'd28;
    assign OP_MIN   = 5'd29;
    assign OP_MAX   = 5'd30;
    assign OP_EQ    = 5'd31;

    wire mode_immediate;
    wire mode_vector;
    assign mode_immediate = mode_select[0];
    assign mode_vector = mode_select[1];

    // ALU operation codes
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

    always @(*) begin
        alu_op = ALU_ADD;
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        wb_select = 2'b00; // 00: ALU, 01: load, 10: immediate, 11: SPR
        use_immediate = 1'b0;
        use_shamt = 1'b0;
        vector_enable = 1'b0;
        branch_eqz = 1'b0;
        branch_eq = 1'b0;
        jump = 1'b0;
        update_flags = 1'b0;
        write_hi = 1'b0;
        write_lo = 1'b0;
        read_hi = 1'b0;
        read_lo = 1'b0;

        case (opcode)
            OP_ADD: begin
                alu_op = ALU_ADD;
                reg_write = 1'b1;
                update_flags = 1'b1;
            end
            OP_SUB: begin
                alu_op = ALU_SUB;
                reg_write = 1'b1;
                update_flags = 1'b1;
            end
            OP_AND: begin
                alu_op = ALU_AND;
                reg_write = 1'b1;
                update_flags = 1'b1;
            end
            OP_OR: begin
                alu_op = ALU_OR;
                reg_write = 1'b1;
                update_flags = 1'b1;
            end
            OP_XOR: begin
                alu_op = ALU_XOR;
                reg_write = 1'b1;
                update_flags = 1'b1;
            end
            OP_SLL: begin
                alu_op = ALU_SLL;
                reg_write = 1'b1;
                use_shamt = 1'b1;
                update_flags = 1'b1;
            end
            OP_SRL: begin
                alu_op = ALU_SRL;
                reg_write = 1'b1;
                use_shamt = 1'b1;
                update_flags = 1'b1;
            end
            OP_MUL: begin
                alu_op = ALU_MUL;
                write_hi = 1'b1;
                write_lo = 1'b1;
                update_flags = 1'b1;
            end
            OP_VADD: begin
                alu_op = ALU_ADD;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VMUL: begin
                alu_op = ALU_MUL;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_ADDI: begin
                alu_op = ALU_ADD;
                reg_write = 1'b1;
                use_immediate = 1'b1;
                update_flags = 1'b1;
            end
            OP_VADDI: begin
                alu_op = ALU_ADD;
                reg_write = 1'b1;
                use_immediate = 1'b1;
                vector_enable = 1'b1;
            end
            OP_LW: begin
                alu_op = ALU_ADD;
                mem_read = 1'b1;
                reg_write = 1'b1;
                use_immediate = 1'b1;
                wb_select = 2'b01;
            end
            OP_SW: begin
                alu_op = ALU_ADD;
                mem_write = 1'b1;
                use_immediate = 1'b1;
            end
            OP_LI: begin
                reg_write = 1'b1;
                wb_select = 2'b10;
            end
            OP_VLI: begin
                reg_write = 1'b1;
                wb_select = 2'b10;
                vector_enable = 1'b1;
            end
            OP_BEQZ: begin
                branch_eqz = 1'b1;
            end
            OP_BEQ: begin
                branch_eq = 1'b1;
            end
            OP_J: begin
                jump = 1'b1;
            end
            OP_MFHI: begin
                reg_write = 1'b1;
                wb_select = 2'b11;
                read_hi = 1'b1;
            end
            OP_MFLO: begin
                reg_write = 1'b1;
                wb_select = 2'b11;
                read_lo = 1'b1;
            end
            OP_VMIN: begin
                alu_op = ALU_VMIN;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VMAX: begin
                alu_op = ALU_VMAX;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VABS: begin
                alu_op = ALU_VABS;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VEQ: begin
                alu_op = ALU_VEQ;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VSEL: begin
                alu_op = ALU_VSEL;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VPASSA: begin
                alu_op = ALU_VPASSA;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VZERO: begin
                alu_op = ALU_VZERO;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_VREV: begin
                alu_op = ALU_VREV;
                reg_write = 1'b1;
                vector_enable = 1'b1;
            end
            OP_MIN: begin
                alu_op = ALU_VMIN;
                reg_write = 1'b1;
                use_immediate = mode_immediate;
                vector_enable = mode_vector;
            end
            OP_MAX: begin
                alu_op = ALU_VMAX;
                reg_write = 1'b1;
                use_immediate = mode_immediate;
                vector_enable = mode_vector;
            end
            OP_EQ: begin
                alu_op = ALU_VEQ;
                reg_write = 1'b1;
                use_immediate = mode_immediate;
                vector_enable = mode_vector;
            end
            default: begin
                // no-op
            end
        endcase
    end
endmodule
