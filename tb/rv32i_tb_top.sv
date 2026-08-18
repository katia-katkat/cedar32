module rv32i_tb_top (
  input logic clk, reset,
  output logic [31:0] imem_addr,
  input logic [31:0] imem_rdata,
  output logic trace_valid,
  output logic [31:0] trace_pc, trace_instr, trace_alu_a, trace_alu_b, trace_alu_result,
  output logic [3:0] trace_alu_op
);
  rv32i_core dut (.*);
  dpi_alu_checker alu_checker_i (.clk, .reset, .valid(trace_valid), .op(trace_alu_op), .a(trace_alu_a), .b(trace_alu_b), .result(trace_alu_result));
endmodule
