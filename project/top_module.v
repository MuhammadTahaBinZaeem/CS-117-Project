// top-level module that wires together instruction fetch, decode, execute, and writeback.
module TopModule(
    input         clk,
    input         reset,
    output [19:0] current_instruction,
    output [63:0] instruction_result
);
    // Opcode map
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

    wire [8:0] pc_out;
    wire [8:0] pc_plus_one;
    wire [8:0] pc_branch_target;
    wire [8:0] pc_next_base;
    reg  [8:0] pc_next;

    wire [19:0] instr_fetch;
    wire [19:0] instr_reg;

    wire [4:0] opcode;
    wire [2:0] rd;
    wire [2:0] rs;
    wire [2:0] rt;
    wire [5:0] shamt;
    wire [8:0] immediate;
    wire [1:0] lane_select;

    wire [4:0] alu_op;
    wire       reg_write;
    wire       mem_read;
    wire       mem_write;
    wire [1:0] wb_select;
    wire       use_immediate;
    wire       use_shamt;
    wire       vector_enable;
    wire       branch_eqz;
    wire       branch_eq;
    wire       jump;
    wire       update_flags;
    wire       write_hi;
    wire       write_lo;
    wire       read_hi;
    wire       read_lo;

    wire [63:0] reg_data1;
    wire [63:0] reg_data2;

    reg  [8:0] immediate_selected;
    wire [63:0] immediate_ext;

    reg  [2:0] operand_select;
    wire [63:0] operand_b;

    wire [63:0] alu_result;
    wire [63:0] mul_hi;
    wire [63:0] mul_lo;
    wire        zero;
    wire        negative;
    wire        carry;
    wire        overflow;

    wire [3:0] flags_in;
    wire [3:0] status_next;
    wire [63:0] hi_out;
    wire [63:0] lo_out;
    wire [3:0]  sr_out;

    wire [15:0] data_mem_read;
    wire [15:0] store_data;
    wire [63:0] load_data;
    wire [63:0] immediate_data;
    reg  [63:0] spr_data;
    wire [63:0] writeback_data;

    wire        branch_taken;

    assign flags_in = {zero, negative, carry, overflow};

    ProgramCounter pc(
        .clk(clk),
        .reset(reset),
        .pc_in(pc_next),
        .pc_write(1'b1),
        .pc_out(pc_out)
    );

    PCIncrementer pc_inc(
        .pc_in(pc_out),
        .pc_plus_one(pc_plus_one)
    );

    PCOffsetAdder pc_offset(
        .pc_current(pc_out),
        .offset(immediate[8:0]),
        .pc_target(pc_branch_target)
    );

    PCSelectMux pc_select(
        .pc_next_seq(pc_plus_one),
        .pc_branch_target(pc_branch_target),
        .branch_taken(branch_taken),
        .pc_next(pc_next_base)
    );

    always @(*) begin
        if (jump)
            pc_next = immediate[8:0];
        else
            pc_next = pc_next_base;
    end

    InstructionMemory instr_mem(
        .address(pc_out),
        .instruction(instr_fetch)
    );

    InstructionRegister instr_reg_inst(
        .clk(clk),
        .IR_load(1'b1),
        .instr_in(instr_fetch),
        .instr_out(instr_reg)
    );

    InstructionReader instr_reader(
        .instr(instr_reg),
        .opcode(opcode),
        .rd(rd),
        .rs(rs),
        .rt(rt),
        .shamt(shamt),
        .immediate(immediate),
        .lane_select(lane_select)
    );

    ControlUnit control(
        .opcode(opcode),
        .mode_select(lane_select),
        .alu_op(alu_op),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .wb_select(wb_select),
        .use_immediate(use_immediate),
        .use_shamt(use_shamt),
        .vector_enable(vector_enable),
        .branch_eqz(branch_eqz),
        .branch_eq(branch_eq),
        .jump(jump),
        .update_flags(update_flags),
        .write_hi(write_hi),
        .write_lo(write_lo),
        .read_hi(read_hi),
        .read_lo(read_lo)
    );

    RegisterFile reg_file(
        .clk(clk),
        .reset(reset),
        .read_reg1(rs),
        .read_reg2(rt),
        .write_reg(rd),
        .write_data(writeback_data),
        .reg_write(reg_write),
        .read_data1(reg_data1),
        .read_data2(reg_data2)
    );

    always @(*) begin
        immediate_selected = immediate;
        if (opcode == OP_MIN || opcode == OP_MAX || opcode == OP_EQ)
            immediate_selected = {{2{immediate[6]}}, immediate[6:0]};
    end

    ImmediateExtend imm_ext(
        .imm_in(immediate_selected),
        .vector_enable(vector_enable),
        .imm_out(immediate_ext)
    );

    always @(*) begin
        operand_select = 3'd0;
        if (use_immediate)
            operand_select = 3'd1;
        if (use_shamt)
            operand_select = 3'd2;
        if (read_hi)
            operand_select = 3'd3;
        if (read_lo)
            operand_select = 3'd4;
    end

    OperandSelectMux operand_mux(
        .reg_rt(reg_data2),
        .immediate(immediate_ext),
        .shamt(shamt),
        .hi_value(hi_out),
        .lo_value(lo_out),
        .select(operand_select),
        .operand_b(operand_b)
    );

    ALU alu(
        .operand_a(reg_data1),
        .operand_b(operand_b),
        .alu_op(alu_op),
        .vector_enable(vector_enable),
        .shamt(shamt),
        .result(alu_result),
        .mul_hi(mul_hi),
        .mul_lo(mul_lo),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    FlagsUpdate flags(
        .flags_in(flags_in),
        .update_enable(update_flags),
        .sr_in(sr_out),
        .sr_out(status_next)
    );

    SpecialRegisters spr(
        .clk(clk),
        .reset(reset),
        .write_hi(write_hi),
        .write_lo(write_lo),
        .write_sr(update_flags),
        .hi_in(mul_hi),
        .lo_in(mul_lo),
        .sr_in(status_next),
        .hi_out(hi_out),
        .lo_out(lo_out),
        .sr_out(sr_out)
    );

    DataMemory data_mem(
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(alu_result[7:0]),
        .write_data(store_data),
        .read_data(data_mem_read)
    );

    StoreDataSelect store_sel(
        .reg_data(reg_data2),
        .lane_select(lane_select),
        .store_data(store_data)
    );

    LoadLaneInsert load_insert(
        .original(64'b0),
        .lane_select(lane_select),
        .lane_value(data_mem_read),
        .merged(load_data)
    );

    assign immediate_data = immediate_ext;
    always @(*) begin
        if (read_hi)
            spr_data = hi_out;
        else if (read_lo)
            spr_data = lo_out;
        else
            spr_data = 64'b0;
    end

    WritebackMux wb_mux(
        .alu_result(alu_result),
        .load_data(load_data),
        .immediate_data(immediate_data),
        .spr_data(spr_data),
        .select(wb_select),
        .write_data(writeback_data)
    );

    ConditionCheck branch_check(
        .reg_a(reg_data1),
        .reg_b(reg_data2),
        .beqz_enable(branch_eqz),
        .beq_enable(branch_eq),
        .branch_taken(branch_taken)
    );

    assign current_instruction = instr_reg;

    reg [63:0] result_mux;
    always @(*) begin
        if (jump) begin
            result_mux = {55'b0, immediate[8:0]};
        end else if (mem_read) begin
            result_mux = {48'b0, data_mem_read};
        end else if (mem_write) begin
            result_mux = {48'b0, store_data};
        end else if (opcode == OP_LI || opcode == OP_VLI) begin
            result_mux = immediate_data;
        end else begin
            result_mux = alu_result;
        end
    end

    assign instruction_result = result_mux;
endmodule
