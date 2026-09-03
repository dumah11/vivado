# RISC-V CPU Components & Peripheral IP (VHDL)

A modular VHDL implementation of a single-cycle RISC-V-style CPU datapath, plus a small library of peripheral and interface IP. Each module was developed, testbenched, and simulated as its own project in Xilinx Vivado — see the companion [`vivado_projects`](https://github.com/dumah11/vivado_projects) repo for the `.xpr` project files.

## CPU datapath

| Module | Role |
|---|---|
| `RBmodel` | Register file — 32×32-bit registers, dual read ports (`rs1`, `rs2`), single write-back port |
| `ALUM` | ALU — add/subtract/AND/etc., operation selected by `selALUOp` |
| `PCCUMODEL` | Program counter unit — outputs the current PC and PC+4 |
| `IMMODEL` | Instruction memory — 128×32-bit words, preloaded with RISC-V machine code |
| `EXECMODEL` | Operand-select mux feeding the ALU (register / immediate / PC) |
| `DataLoader` | Load unit — decodes LW / LH / LB / LHU |
| `DToM` | Store unit — decodes SW / SH / SB |
| `WBModel` | Write-back mux — selects what's written back to the register file |
| `RAM_m` | Data RAM — 256×32-bit words |
| `ROM_m` | ROM — 256×32-bit words |
| `RISCV_Memory_IO` | Memory-mapped I/O address decoder |

## Peripheral & interface IP

| Module | Role |
|---|---|
| `UARTRXM` | UART receiver with configurable baud rate |
| `I2CM` | I2C master with memory-mapped control/data registers |
| `SPI_M` | SPI master over an AHB-Lite bus interface |
| `SSI_Model` | SSI-style master over an AHB-Lite bus interface |
| `NandFlash_Model` | NAND flash controller over AHB-Lite |
| `FIFO_model` | Parametrized synchronous FIFO (configurable width/depth) |
| `Debouncer` | Debounces an asynchronous input pin |
| `Edge_Detector` | Two-flip-flop synchronizer / edge detector for an async input |
| `tap_controller` | JTAG TAP controller — full 16-state FSM per IEEE 1149.1 |
| `fsm_file2` | Small example FSM (IDLE / CONFIG / DRIVE) |

## Verification

Most modules ship with a matching `_tb.vhd` testbench, and each was set up and simulated as an individual Vivado project rather than one integrated top-level system.
