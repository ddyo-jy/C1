`ifndef RISCV_DEFINES_SVH
`define RISCV_DEFINES_SVH

// =============================================================================
// RISC-V Basic Definitions
// =============================================================================

// Basic Parameters
`define XLEN                32      // 32-bit RISC-V
`define INST_WIDTH          32      // Instruction width
`define OPCODE_WIDTH        7       // Opcode field width

// Register File
`define NUM_REGS            32      // x0-x31
`define REG_ADDR_WIDTH      5       // log2(32) = 5 bits

`endif // RISCV_DEFINES_SVH