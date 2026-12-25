// Milestone 5: selected implementation changes from RV32I_CPU/rv32i_cpu.v.
// Extracts in source order; these are not standalone Verilog modules.
// Original course framework credited in README.md.

// Original file lines 320-322
  // ##### minkyeol jang: Start ##### (Milestone 5) 
  wire FlushD, FlushE;
  // ##### minkyeol jang: End ##### (Milestone 5) 

// Original file lines 331-331
  wire [13:0] control_to_E = (stall_D || FlushE) ? 14'b0 : control_D;

// Original file lines 333-350
  // ##### minkyeol jang: Start ##### (Milestone 5)
  wire bne_taken;
  wire bge_taken;
  wire bltu_taken;

  wire BranchTakenE;
  wire PCSrcE;
  wire [31:0] PCTargetE;

  assign bne_taken = branch_E & (funct3 == 3'b001) & ~Zflag;
  assign bge_taken = branch_E & (funct3 == 3'b101) & ~(Nflag ^ Vflag);
  assign bltu_taken = branch_E & (funct3 == 3'b110) & ~Cflag;
  assign BranchTakenE = beq_taken | bne_taken | blt_taken | bge_taken | bltu_taken | bgeu_taken;
  assign PCSrcE = BranchTakenE | jal_E | jalr_E;
  assign PCTargetE = jalr_E ? jalr_dest : jal_E ? jal_dest : branch_dest;
  assign FlushD = PCSrcE;
  assign FlushE = PCSrcE;
  // ##### minkyeol jang: End ##### (Milestone 5) 

// Original file lines 371-397
/// ##### minkyeol jang: start #####
  always @(posedge clk, posedge reset)
  begin
    if (reset)
      pc <= 32'b0;
    else if (PCSrcE)
      pc <= #`simdelay PCTargetE;
    else if (PCWrite)
      pc <= #`simdelay (pc + 4);
  end

  always @(posedge clk, posedge reset)
  begin
    if (reset) begin
      pc_D <= 32'b0;
      inst_D <= 32'b0;
    end
    else if (FlushD) begin
      pc_D <= 32'b0;
      inst_D <= 32'b0;
    end
    else if (IFIDWrite) begin
      pc_D <= pc;
      inst_D <= inst;
    end
  end
  // ##### minkyeol jang: End ##### (Milestone 5)

// Original file lines 425-453
// ##### minkyeol jang: start ##### (Milestone 5)
always @(posedge clk, posedge reset)
begin
  if (reset) begin
    pc_E <= 32'b0;
    inst_E <= 32'b0;
    rs1_data_E <= 32'b0;
    rs2_data_E <= 32'b0;

    {auipc_E, lui_E, regwrite_E, memtoreg_E, memwrite_E, alusrc_E, branch_E, jal_E, jalr_E, alucontrol_E} <= 14'b0;
  end
  else if (FlushE) begin
    pc_E <= 32'b0;
    inst_E <= 32'b0;
    rs1_data_E <= 32'b0;
    rs2_data_E <= 32'b0;

    {auipc_E, lui_E, regwrite_E, memtoreg_E, memwrite_E, alusrc_E, branch_E, jal_E, jalr_E, alucontrol_E} <= 14'b0;
  end
  else begin
    pc_E <= pc_D;
    inst_E <= inst_D;
    rs1_data_E <= read1_D;
    rs2_data_E <= read2_D;

    {auipc_E, lui_E, regwrite_E, memtoreg_E, memwrite_E, alusrc_E, branch_E, jal_E, jalr_E, alucontrol_E} <= control_to_E;
  end
end
// ##### minkyeol jang: End ##### (Milestone 5)
