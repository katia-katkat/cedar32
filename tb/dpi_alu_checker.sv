module dpi_alu_checker (
  input logic clk, reset, valid,
  input logic [3:0] op,
  input logic [31:0] a, b, result
);
`ifndef SYNTHESIS
  import "DPI-C" function int dpi_alu_ref(input int op, input int a, input int b);
  int expected;
  always @(posedge clk) begin
    if (!reset && valid) begin
      expected = dpi_alu_ref({28'b0, op}, a, b);
      assert (result === expected)
        else $error("DPI ALU mismatch: op=%0d a=%h b=%h expected=%h actual=%h", op, a, b, expected, result);
    end
  end
`endif
endmodule
