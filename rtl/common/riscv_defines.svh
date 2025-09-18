`ifndef RISCV_DEFINES_SVH
`define RISCV_DEFINES_SVH

// =============================================================================
// RISC-V CPU Core Defines
// =============================================================================

// CPU Configuration
`define XLEN                32
`define PC_WIDTH            32
`define ADDR_WIDTH          32
`define DATA_WIDTH          32
`define REG_ADDR_WIDTH      5
`define NUM_REGS            32

// Memory Configuration
`define IMEM_ADDR_WIDTH     14  // 16KB instruction memory
`define DMEM_ADDR_WIDTH     14  // 16KB data memory
`define CACHE_LINE_WIDTH    128

// Pipeline Configuration
`define PIPELINE_DEPTH      5

// Instruction Formats
`define INST_WIDTH          32
`define OPCODE_WIDTH        7
`define FUNCT3_WIDTH        3
`define FUNCT7_WIDTH        7
`define IMM_WIDTH           20

// Opcodes (RV32I Base Integer Instruction Set)
`define OPCODE_LUI          7'b0110111
`define OPCODE_AUIPC        7'b0010111
`define OPCODE_JAL          7'b1101111
`define OPCODE_JALR         7'b1100111
`define OPCODE_BRANCH       7'b1100011
`define OPCODE_LOAD         7'b0000011
`define OPCODE_STORE        7'b0100011
`define OPCODE_OP_IMM       7'b0010011
`define OPCODE_OP           7'b0110011
`define OPCODE_FENCE        7'b0001111
`define OPCODE_SYSTEM       7'b1110011

// Branch Function Codes
`define FUNCT3_BEQ          3'b000
`define FUNCT3_BNE          3'b001
`define FUNCT3_BLT          3'b100
`define FUNCT3_BGE          3'b101
`define FUNCT3_BLTU         3'b110
`define FUNCT3_BGEU         3'b111

// Load Function Codes
`define FUNCT3_LB           3'b000
`define FUNCT3_LH           3'b001
`define FUNCT3_LW           3'b010
`define FUNCT3_LBU          3'b100
`define FUNCT3_LHU          3'b101

// Store Function Codes
`define FUNCT3_SB           3'b000
`define FUNCT3_SH           3'b001
`define FUNCT3_SW           3'b010

// ALU Operation Codes
`define FUNCT3_ADD_SUB      3'b000
`define FUNCT3_SLL          3'b001
`define FUNCT3_SLT          3'b010
`define FUNCT3_SLTU         3'b011
`define FUNCT3_XOR          3'b100
`define FUNCT3_SRL_SRA      3'b101
`define FUNCT3_OR           3'b110
`define FUNCT3_AND          3'b111

// ALU Function 7 Codes
`define FUNCT7_ADD_SRL      7'b0000000
`define FUNCT7_SUB_SRA      7'b0100000

// System Function Codes
`define FUNCT3_ECALL_EBREAK 3'b000
`define FUNCT3_CSRRW        3'b001
`define FUNCT3_CSRRS        3'b010
`define FUNCT3_CSRRC        3'b011
`define FUNCT3_CSRRWI       3'b101
`define FUNCT3_CSRRSI       3'b110
`define FUNCT3_CSRRCI       3'b111

// Exception Codes
`define EXCEPTION_WIDTH     4
`define EXCEPTION_NONE      4'h0
`define EXCEPTION_ILLEGAL   4'h1
`define EXCEPTION_ECALL     4'h2
`define EXCEPTION_EBREAK    4'h3

// Control Signal Widths
`define ALU_OP_WIDTH        4
`define BRANCH_OP_WIDTH     3
`define MEM_OP_WIDTH        3

// Reset Values
`define PC_RESET_VALUE      32'h00000000
`define REG_RESET_VALUE     32'h00000000

`endif // RISCV_DEFINES_SVH