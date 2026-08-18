# Cedar32 — RV32I datapath and verification project

Cedar32 is a deliberately small, explainable RISC-V project: a synthesizable single-cycle RV32I execution core plus a DPI-C ALU oracle and a Cocotb verification environment. It is intended as a clear, self-contained reference implementation rather than a production CPU.

## Motivation

The project demonstrates the boundary between ISA intent, RTL implementation, host-language reference models, and automated simulation. A single-cycle core makes every datapath decision observable while still exercising real instruction fetch, decode, register state, PC redirection, and writeback.

## Architecture

```mermaid
flowchart LR
 I[Instruction memory] --> F[PC / fetch]
 F --> D[Decode + immediate generator]
 D --> R[32 x 32 register file]
 R --> A[RV32I ALU]
 A --> W[Writeback]
 D --> P[PC select: +4 / branch / jump]
 A -. operands/result .-> DPI[DPI-C ALU reference checker]
```

The core retires one instruction each rising edge; instruction memory is a combinational interface. There is no data-memory port, so this is an execution-focused RV32I subset rather than a full SoC.

Implemented ISA: `LUI`, `AUIPC`, `JAL`, `JALR`, all six conditional branches, and RV32I `OP` / `OP-IMM` arithmetic-logical operations: ADD/SUB, shifts, signed/unsigned comparisons, XOR/OR/AND. Arithmetic wraps naturally to 32 bits. `x0` is hard-wired to zero.

## Run it

```bash
# Debian/Ubuntu prerequisites
sudo apt install verilator gcc make python3-pip
python3 -m pip install 'cocotb>=1.8,<2'

make c-model       # standalone C oracle checks
make test          # Verilator + Cocotb, including SV DPI checker
make lint          # Verilator lint
make perf          # writes results/performance.csv
```

`make check-deps` provides short diagnostics when Verilator or Cocotb is absent. Cocotb drives a simple combinational instruction-memory model and reads the register-file state hierarchically for architectural checks.

## Verification strategy

Directed tests cover sign extension, `x0`, arithmetic wrapping, logical and arithmetic shifts, branch redirection, JAL link/address behavior, and LUI. A seeded randomized test (`0xC0C07B`) generates ALU instruction sequences and prints operation/operand/register detail on failures. In parallel, every valid RTL ALU transaction is checked in SystemVerilog against `dpi/alu_ref.c` through DPI-C.

The C model uses fixed-width integer operations and a separate switch implementation; it is not generated from RTL. See [DPI details](docs/dpi.md) and [verification details](docs/verification.md).

## Performance experiment

`make perf` analyzes two 40-retired-instruction streams: one straight-line and one with ten taken control transfers. The measured model result is 40 cycles, CPI 1.00 for both, which follows directly from this core's single-cycle PC-select path: a taken branch redirects PC in the branch's own execution cycle. This establishes a useful baseline for a future pipeline, where branch resolution and hazards would create CPI variation. The script, not a hand-maintained table, generates the CSV.

## Limitations and future work

No loads/stores, CSR/traps, compressed instructions, interrupts, formal verification, or synthesis constraints are included. The most valuable next step is a 3–5 stage pipeline with a data-memory interface, forwarding/stalling, branch flush measurement, and instruction-level differential testing against a broader ISA model.

## Tooling

The repository uses SystemVerilog for synthesizable RTL, C11 for the independent ALU reference model, Python/Cocotb for tests, Verilator for simulation and linting, and Make for common commands. GitHub Actions runs the verification suite for pushes and pull requests.

Further technical detail: [architecture](docs/architecture.md), [DPI-C](docs/dpi.md), and [verification](docs/verification.md).
