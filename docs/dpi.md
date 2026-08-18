# DPI-C reference model

SystemVerilog DPI-C lets simulation call a foreign C function. Cedar32 imports this function in `tb/dpi_alu_checker.sv`:

```systemverilog
import "DPI-C" function int dpi_alu_ref(input int op, input int a, input int b);
```

At every valid clock edge the checker passes the encoded ALU operation plus 32-bit operand bit patterns to C, then asserts that the returned result equals RTL output. `dpi/alu_ref.c` exposes `int dpi_alu_ref(int, int, int)` and delegates to a C11 `uint32_t` reference implementation. Casts preserve the bits while `int32_t` is used only where signed RV32 comparisons/arithmetic shifts are architecturally required.

This is a simulator-to-C boundary only: no synthesized hardware depends on DPI. The checker is guarded with `ifndef SYNTHESIS`; the RTL modules remain synthesizable. Verilator compiles `dpi/alu_ref.c` alongside the generated simulation through `VERILATOR_EXTRA_ARGS` in `sim/Makefile`.
