# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a 32-bit RISC-V CPU (RV32I) implementation project written in SystemVerilog. The CPU features a 5-stage pipeline architecture (IF-ID-EX-MEM-WB).

## Development Commands

Development commands will be added when simulation environment is set up.

## Code Architecture

### Module Hierarchy and Dependencies

**Implementation Order (Bottom-Up)**:
1. **Common Definitions** (`rtl/common/`) - Must be implemented first
2. **Execution Units** (`rtl/units/`) - Core computational modules
3. **Memory Subsystem** (`rtl/memory/`) - Memory interfaces
4. **Pipeline Stages** (`rtl/pipeline/`) - Individual pipeline stages
5. **Control Logic** (`rtl/core/`) - Control and hazard units
6. **Top-Level Integration** (`rtl/core/riscv_core.sv`) - Final integration

### Critical Dependencies

**Essential Foundation Files**:
- `rtl/common/riscv_defines.svh` - Core constants, opcodes, data widths
- `rtl/common/riscv_pkg.sv` - Structures, enums, functions
- `rtl/common/riscv_interfaces.sv` - Interface definitions

**Core Execution Units** (can be developed in parallel):
- `rtl/units/riscv_alu.sv` - Arithmetic/Logic operations
- `rtl/units/riscv_regfile.sv` - 32-register file (2R/1W ports)
- `rtl/units/riscv_branch_unit.sv` - Branch condition evaluation

**Pipeline Flow** (implement in IF→ID→EX→MEM→WB order):
- `rtl/pipeline/riscv_if_stage.sv` - Instruction fetch, PC management
- `rtl/pipeline/riscv_id_stage.sv` - Decode, register read, immediate generation
- `rtl/pipeline/riscv_ex_stage.sv` - ALU operations, branch calculation
- `rtl/pipeline/riscv_mem_stage.sv` - Memory access (load/store)
- `rtl/pipeline/riscv_wb_stage.sv` - Register writeback

### Data Flow Architecture

**Pipeline Data Path**:
```
IF (PC) → ID (Decode) → EX (ALU) → MEM (Memory) → WB (Regfile)
   ↑         ↓           ↓          ↓            ↓
  PC ←   Branch      ALU Result   Memory      Register
 Update   Target                   Data        Write
```

**Control Signal Flow**:
```
Control Unit (ID Stage) → EX Control → MEM Control → WB Control
                       ↓            ↓             ↓
                   ALU Operation  Memory R/W   Reg Write Enable
```

**Hazard Detection Flow**:
```
Hazard Unit ← Monitor All Pipeline Stages
    ↓
Forwarding/Stalling Signals → Pipeline Registers
```

### Key Interface Specifications

**Pipeline Register Interfaces**:
- **IF/ID**: PC[31:0], instruction[31:0]
- **ID/EX**: control signals, rs1_data[31:0], rs2_data[31:0], immediate[31:0], PC[31:0]
- **EX/MEM**: ALU_result[31:0], mem_write_data[31:0], control signals
- **MEM/WB**: mem_read_data[31:0], ALU_result[31:0], rd_addr[4:0], reg_write_en

**Memory Interfaces**:
- **Instruction Memory**: addr[31:0] → instruction[31:0]
- **Data Memory**: addr[31:0], wdata[31:0], byte_en[3:0], r/w enables → rdata[31:0]

## Implementation Status and Task Tracking

The project follows the task list defined in `task.md`. Current implementation follows a 7-phase approach:

1. **Phase 1**: Common definitions and packages (Foundation)
2. **Phase 2**: Basic execution units (ALU, RegFile, Branch Unit)
3. **Phase 3**: Memory subsystem (Instruction/Data memory, Controller)
4. **Phase 4**: Pipeline stages (IF→ID→EX→MEM→WB sequential implementation)
5. **Phase 5**: Control logic (Control Unit, Hazard Detection)
6. **Phase 6**: Top-level integration (riscv_core.sv)
7. **Phase 7**: Testbench development and verification

**Priority Indicators in task.md**:
- ⭐⭐⭐ Essential modules (CPU core functionality)
- ⭐⭐ Important modules (feature completeness)
- ⭐ Additional modules (can be implemented later)

## Testing Strategy

**Unit Testing Approach**:
- Test individual modules in isolation with comprehensive edge cases
- Verify register file x0 constant behavior and multi-port access
- Validate ALU operations including overflow and zero flag generation
- Test branch unit with all condition types (BEQ, BNE, BLT, BGE, BLTU, BGEU)

**Integration Testing Strategy**:
- Start with simple instruction sequences (R-type, I-type)
- Progress to memory operations (load/store)
- Test branch and jump instructions
- Verify pipeline hazard handling (data hazards, control hazards)
- Test forwarding mechanisms and pipeline stalling

**Debugging Methodology**:
1. Syntax/compile errors → SystemVerilog compliance
2. Unit module functionality → Individual component verification
3. Pipeline stage integration → Inter-stage signal flow
4. Full pipeline operation → Instruction execution flow
5. Hazard handling → Pipeline efficiency and correctness

## Project Structure Context

- **Language**: SystemVerilog (IEEE 1800-2017)
- **Simulator**: Verilator 5.038
- **Target**: 32-bit RISC-V RV32I Base Integer Instruction Set
- **Architecture**: 5-stage pipeline with hazard detection and forwarding
- **Memory**: Harvard architecture (separate instruction/data memory)

Most files are currently empty placeholders following the documented directory structure. Implementation should follow the dependency order specified in the task list to ensure proper module integration.