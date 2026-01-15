// splits a 20-bit instruction into opcode and fields.
module InstructionReader(
    input  [19:0] instr,
    output [4:0]  opcode,
    output [2:0]  rd,          // destination register index (Rd)
    output [2:0]  rs,          // first source register index (Rs)
    output [2:0]  rt,          // second source register index (Rt, for R-type instructions)
    output [5:0]  shamt,       // shift amount (for shift instructions)
    output [8:0]  immediate,   // immediate value or address offset
    output [1:0]  lane_select  // lane selector for I-Modified instructions (e.g., load/store lane)
);
    // [4:0]   Opcode
    // [7:5]   Destination register (Rd)
    // [10:8]  Source register (Rs)
    // [13:11] Second source register (Rt)
    // [19:14] Shift amount (shamt)
    // [19:11] Immediate value field (I-type) / Jump address field (J-type)
    // [19:18] Lane select (I-Modified)
    assign opcode = instr[4:0];
    assign rd = instr[7:5];
    assign rs = instr[10:8];
    assign rt = instr[13:11];
    assign shamt = instr[19:14];
    assign immediate = instr[19:11];
    assign lane_select = instr[19:18];
endmodule
