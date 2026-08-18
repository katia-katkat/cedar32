# Verification methodology

The top-level testbench instantiates the core and an SV DPI checker. Cocotb supplies clock/reset and responds combinationally to the instruction address using a Python dictionary, which is enough to model a zero-latency instruction ROM without adding a proprietary dependency.

`tests/test_rv32i.py` has two layers. The directed program verifies decode, signed immediates, wraparound, SRA versus SRL, conditional branch skip, JAL target/link, LUI, and protected `x0`. The randomized program uses the fixed seed `0xC0C07B`, emits OP-IMM setup and OP instructions, calculates expected fixed-width Python results, and reports seed, opcode, inputs, destination register, expected and actual values on failure.

Every valid decoded instruction also feeds operands, op, and result to the DPI checker, so a mismatch gives an immediate SV assertion with hexadecimal operands. This is deliberately a focused ALU oracle: architectural tests independently validate decode, PC control, and writeback.

Run `make test`. The Cocotb result XML and simulator build live in generated directories and are ignored by Git.
