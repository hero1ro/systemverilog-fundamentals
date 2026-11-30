# SystemVerilog Fundamentals — FPGA Learning Journey

A learning repository of **RTL implementations and self-checking testbenches** covering my foundational digital-design exercises (Days 1–10). These designs are for learning and simulation, not production-ready IP. UART TX will later move into a dedicated UART system project.

## Modules

| Module | Concept | Testbench |
|---|---|---|
| `mux2.sv` | 2:1 multiplexer | `tb_mux2.sv` |
| `mux4.sv` | Parameterized 4:1 multiplexer | `tb_mux4.sv` |
| `alu8.sv` | 8-bit ALU: add/sub/logic/shifts, zero flag | `tb_alu8.sv` |
| `register8.sv` | 8-bit register, synchronous reset and enable | `tb_register8.sv` |
| `seq_detector_1011.sv` | Overlapping Mealy sequence detector | `tb_seq_detector_1011.sv` |
| `shift_register.sv` | Parameterized right shift register with load | `tb_shift_register.sv` |
| `tick_counter.sv` | Parameterized modulo-N counter and one-cycle tick | `tb_tick_counter.sv` |
| `uart_tx.sv` | UART 8N1 transmitter (one-cycle `send` when idle) | `tb_uart_tx.sv` |

## Run tests

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog` and `vvp`). Then from the repository root:

```bash
bash scripts/run_tests.sh
```

All eight tests should print `PASS ...` and exit successfully. These testbenches intentionally test representative cases rather than prove every possible behavior.

To run just one example in EDA Playground, copy `rtl/mux4.sv` to **design.sv** and `tb/tb_mux4.sv` to **testbench.sv**, using a SystemVerilog-capable simulator.

## File organization

- `rtl/`: synthesizable hardware modules
- `tb/`: simulation-only, self-checking testbenches
- `scripts/`: automated local test runner
- `docs/`: future architecture diagrams and screenshots

## Next steps

- Add UART RX, FIFO, and loopback to a separate `fpga-uart-system` repository.
- Add timing diagrams and synthesis results after verifying them.
- Keep ECE 411 class assignment solutions private and follow course academic-integrity rules.

## Notes

This repository contains educational RTL examples; simulation results don't establish FPGA timing closure or hardware performance. Parameter values such as `CYCLES` and `CLKS_PER_BIT` must be >= 1.
