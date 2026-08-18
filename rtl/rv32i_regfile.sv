module rv32i_regfile (
  input logic clk, reset,
  input logic [4:0] rs1_addr, rs2_addr, rd_addr,
  input logic [31:0] rd_data,
  input logic rd_we,
  output logic [31:0] rs1_data, rs2_data
);
  logic [31:0] regs [1:31];
  always_comb begin
    rs1_data = (rs1_addr == 0) ? 32'b0 : regs[rs1_addr];
    rs2_data = (rs2_addr == 0) ? 32'b0 : regs[rs2_addr];
  end
  always_ff @(posedge clk) begin
    if (reset) begin
      for (int i = 1; i < 32; i++) regs[i] <= '0;
    end else if (rd_we && rd_addr != 0) begin
      regs[rd_addr] <= rd_data;
    end
  end
endmodule
