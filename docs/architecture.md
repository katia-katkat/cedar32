# Architecture

Cedar32 is a single-cycle, in-order RV32I execution core. Each rising edge commits at most one register write and updates the PC. The instruction at `imem_addr` is decoded combinationally before that edge.

`rv32i_core` owns decoding, immediate construction, writeback selection, branch comparison, and PC selection. `rv32i_regfile` implements two asynchronous read ports and a synchronous write port; addresses zero read as zero and writes to zero are discarded. `rv32i_alu` is a separately reusable purely combinational arithmetic block.

The datapath selects register/immediate ALU operands for OP/OP-IMM. LUI and AUIPC use direct writeback values; JAL/JALR write `PC+4`. Branches use signed comparisons only for BLT/BGE and unsigned comparisons for BLTU/BGEU. JALR clears bit zero of its target as required by the ISA.

Single-cycle was selected over a pipeline because it makes the first implementation auditable: there are no interlock, forwarding, or flush states to obscure ISA correctness. The tradeoff is a long combinational path (instruction memory → decode/register file → ALU → writeback/PC), which limits clock frequency. The interface is intentionally suitable for future synthesis and a pipelined replacement.
