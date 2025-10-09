# 16-bit Multicycle RISC Processor (ENCS 4370 Project)

## Project Overview

This repository contains the design and implementation of a custom **16-bit Reduced Instruction Set Computer (RISC) Multicycle Processor** developed as a course project for **ENCS 4370: Computer Architecture** at Birzeit University.

The project's goal was to design a complete datapath and control unit capable of executing a custom instruction set, ranging from basic arithmetic to complex tasks like branching, calling, and jumping. The implementation uses a multicycle architecture to optimize hardware utilization and manage complex instruction flows.

## Key Architectural Features

*   **Architecture:** Custom Multicycle RISC processor.
*   **Word and Instruction Size:** 16 bits.
*   **Register File:** 8 general-purpose 16-bit registers, labeled **R0 - R7**.
    *   **R0** is hardwired to zero; any write attempts are discarded.
    *   **R7** is a special-purpose register used as the Program Counter (PC) / Return Address Register for `CALL`/`RET` instructions.
*   **Memory:** Separate physical memory units for **Instructions** and **Data** (similar to Harvard Architecture).
    *   Byte addressable memory.
    *   Little Endian byte ordering.
*   **Control Unit:** Implemented as a state machine with 16 states to manage instruction execution across multiple clock cycles.
*   **Performance:** Instructions execute in **2 to 5 clock cycles** (Instruction Cycle Times Table - Page 31).

---

## Instruction Set Architecture (ISA) Summary

The ISA is divided into four main instruction formats: R-Type, I-Type, J-Type, and S-Type.

| Type | Format | Key Instructions | Description |
| :--- | :--- | :--- | :--- |
| **R-Type** | `Opcode(4), Rd(3), Rs1(3), Rs2(3), Unused(3)` | `AND`, `ADD`, `SUB` | Register-to-Register arithmetic/logic operations. |
| **I-Type** | `Opcode(4), Mode(1), Rd(3), Rs1(3), Imm(5)` | `ADDI`, `ANDI`, `LW`, `LBu`, `LBs`, `BGT`, `BLT`, `BEQ`, `BNE` (and 'Z' variants) | Immediate operations, Loads, and Conditional Branches. Includes special `Mode` bit for Load (Sign/Zero extension) and Branch (comparison with Rs1 or R0). |
| **J-Type** | `Opcode(4), Jump Offset(12)` or `Opcode(4), Unused(12)` | `JMP`, `CALL`, `RET` | Unconditional jumps, function calls (saves PC+2 to R7), and returns (PC = R7). |
| **S-Type** | `Opcode(4), Rs(3), Imm(9)` | `Sv` | Store an immediate 9-bit value to a memory address specified by `Rs`. |

---

## Implementation Details (Verilog Modules)

The processor is implemented in modular Verilog HDL, featuring the following core components:

| Module Name | Description |
| :--- | :--- |
| `computer` / `CPU` | Top-level modules connecting the Datapath and Control Unit. |
| `datapath` | Contains the Register File, ALU, Muxes, Registers (PC, IR, A, B, MDR, ALUOut), Shifters, and Extenders. |
| `control_unit` | The main FSM (Finite State Machine) that asserts the control signals for all datapath components based on the current state, Opcode, and Mode. |
| `ALUcontrol` | Decodes the `ALUOp` signal from the control unit into the 2-bit `ALUCtrl` signal for the ALU. |
| `ALU` | Handles `ADD`, `SUB`, `AND`, and a special `RSUB` (Reverse Subtract) operation, producing flags (Zero, Negative, Overflow). |
| `PCcontrol` | A dedicated unit to determine when the PC should be written to, handling both unconditional writes (`JMP`, `CALL`, `RET`) and conditional writes (`Branch` instructions based on ALU flags). |
| `reg_file` | Implements the 8 general-purpose registers, with asynchronous read and synchronous write (ignoring writes to R0). |
| `instructionMemory` | Asynchronously reads 16-bit instructions (2 bytes) from the instruction memory. |
| `dataMemory` | Synchronously writes 16-bit words and asynchronously reads 1-byte (`LB`) or 2-byte (`LW`) data from data memory. |
| `extender` | Handles sign-extension for most I-type immediates and zero-extension for `ANDI`. |

---

## Testing and Verification

The processor's functionality was rigorously verified using a custom assembler (`Customasm`) and tested with several programs to cover all instruction types and edge cases.

Key verification tests include:

1.  **General Run:** A sequence covering all basic arithmetic, memory access (`LW`, `SW`, `LBu`, `LBs`, `Sv`), and jump/branch instructions.
2.  **Jump, Call & Return:** Verifying function calls (saving the return address in R7) and correct program flow using jumps.
3.  **Jump Concatenation Test:** Verifying the complex J-Type address calculation: `PC = {PC[15:13], Immediate * 2}`.
4.  **Branch Edge Cases:** Testing branches with zero, maximum/minimum signed values, and overflow conditions to validate the ALU flags and `PCcontrol` logic.
5.  **R0 & ANDI Tests:** Confirmed that R0 cannot be written to, and the `ANDI` instruction correctly uses **zero-extension** for its immediate.
6.  **Functional Programs:**
    *   **Fibonacci Sequence:** Calculated the sequence up to $N=10$ using loops, branches, and function calls.
    *   **Array Load & Sum:** Loaded an array of incrementing values into memory, then summed them up using memory-load instructions (`LW`).

---

## Project Team & Course

| Student Name | Student ID | Role |
| :--- | :--- | :--- |
| Jihad Awad | 1210088 | Shifters, Extenders, ALU/PC Control Logic, Boolean Equations. |
| Laith Ahmad | 1210426 | Muxes, State Diagram Initial Design, Datapath/Control Unit Modules. |
| Amr Zedan | 1210239 | Components, Control Signal Tables, Testbenches, Verification, Testing. |

**Course:** ENCS 4370 - Computer Architecture
**Institution:** Birzeit University
**Instructors:** Dr. Ayman Hroub & Dr. Aziz Qaroush
**Date:** 22/06/2024
