module rv32i_core (
  input logic clk, reset,
  output logic [31:0] imem_addr,
  input logic [31:0] imem_rdata,
  output logic        trace_valid,
  output logic [31:0] trace_pc, trace_instr, trace_alu_a, trace_alu_b, trace_alu_result,
  output logic [3:0]  trace_alu_op
);
  import rv32i_pkg::*;
  logic [31:0] pc, rs1_data, rs2_data, alu_a, alu_b, alu_result, wb_data, imm;
  logic [4:0] rs1, rs2, rd;
  logic [6:0] opcode;
  logic [2:0] funct3;
  logic [6:0] funct7;
  alu_op_t alu_op;
  logic rd_we, branch_taken, jump, illegal;

  assign imem_addr = pc;
  assign opcode = imem_rdata[6:0]; assign rd = imem_rdata[11:7];
  assign funct3 = imem_rdata[14:12]; assign rs1 = imem_rdata[19:15];
  assign rs2 = imem_rdata[24:20]; assign funct7 = imem_rdata[31:25];
  rv32i_regfile rf (.clk, .reset, .rs1_addr(rs1), .rs2_addr(rs2), .rd_addr(rd), .rd_data(wb_data), .rd_we, .rs1_data, .rs2_data);
  rv32i_alu alu (.op(alu_op), .a(alu_a), .b(alu_b), .result(alu_result));

  always_comb begin
    imm = '0; alu_a = rs1_data; alu_b = rs2_data; alu_op = ALU_ADD;
    rd_we = 1'b0; wb_data = alu_result; branch_taken = 1'b0; jump = 1'b0; illegal = 1'b0;
    unique case (opcode)
      7'b0110011: begin // OP
        rd_we = 1; unique case (funct3)
          3'b000: alu_op = funct7[5] ? ALU_SUB : ALU_ADD;
          3'b001: alu_op = ALU_SLL; 3'b010: alu_op = ALU_SLT; 3'b011: alu_op = ALU_SLTU;
          3'b100: alu_op = ALU_XOR; 3'b101: alu_op = funct7[5] ? ALU_SRA : ALU_SRL;
          3'b110: alu_op = ALU_OR; 3'b111: alu_op = ALU_AND; default: begin rd_we=0; illegal=1; end
        endcase
      end
      7'b0010011: begin // OP-IMM
        rd_we = 1; imm = {{20{imem_rdata[31]}}, imem_rdata[31:20]}; alu_b = imm;
        unique case (funct3)
          3'b000: alu_op=ALU_ADD; 3'b010: alu_op=ALU_SLT; 3'b011: alu_op=ALU_SLTU;
          3'b100: alu_op=ALU_XOR; 3'b110: alu_op=ALU_OR; 3'b111: alu_op=ALU_AND;
          3'b001: begin if (funct7==0) alu_op=ALU_SLL; else begin rd_we=0; illegal=1; end end
          3'b101: begin if (funct7==0) alu_op=ALU_SRL; else if (funct7==7'b0100000) alu_op=ALU_SRA; else begin rd_we=0; illegal=1; end end
          default: begin rd_we=0; illegal=1; end
        endcase
      end
      7'b0110111: begin rd_we=1; wb_data={imem_rdata[31:12],12'b0}; end // LUI
      7'b0010111: begin rd_we=1; wb_data=pc + {imem_rdata[31:12],12'b0}; end // AUIPC
      7'b1100011: begin // BRANCH
        imm={{19{imem_rdata[31]}},imem_rdata[31],imem_rdata[7],imem_rdata[30:25],imem_rdata[11:8],1'b0};
        unique case(funct3)
          3'b000: branch_taken=(rs1_data==rs2_data); 3'b001: branch_taken=(rs1_data!=rs2_data);
          3'b100: branch_taken=($signed(rs1_data)<$signed(rs2_data)); 3'b101: branch_taken=($signed(rs1_data)>=$signed(rs2_data));
          3'b110: branch_taken=(rs1_data<rs2_data); 3'b111: branch_taken=(rs1_data>=rs2_data);
          default: illegal=1;
        endcase
      end
      7'b1101111: begin rd_we=1; jump=1; imm={{11{imem_rdata[31]}},imem_rdata[31],imem_rdata[19:12],imem_rdata[20],imem_rdata[30:21],1'b0}; wb_data=pc+4; end
      7'b1100111: begin if(funct3==0) begin rd_we=1; jump=1; imm={{20{imem_rdata[31]}},imem_rdata[31:20]}; wb_data=pc+4; end else illegal=1; end
      default: illegal=1;
    endcase
  end
  always_ff @(posedge clk) begin
    if (reset) pc <= '0;
    else if (jump && opcode == 7'b1100111) pc <= (rs1_data + imm) & 32'hffff_fffe;
    else if (jump || branch_taken) pc <= pc + imm;
    else pc <= pc + 4;
  end
  assign trace_valid = !reset && !illegal;
  assign trace_pc=pc; assign trace_instr=imem_rdata; assign trace_alu_a=alu_a; assign trace_alu_b=alu_b;
  assign trace_alu_result=alu_result; assign trace_alu_op=alu_op;
endmodule
