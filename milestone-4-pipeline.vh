// Milestone 4: selected implementation changes from RV32I_CPU/rv32i_cpu.v.
// Extracts in source order; these are not standalone Verilog modules.
// Original course framework credited in README.md.

// Original file lines 29-31
  // ##### minkyeol jang: Start #####
  wire [31:0] inst_D;
  // ##### minkyeol jang: End #####

// Original file lines 35-39
    // ##### minkyeol jang: Start #####
    .opcode		(inst_D[6:0]),
		.funct7		(inst_D[31:25]),
		.funct3		(inst_D[14:12]),
    // ##### minkyeol jang: End #####

// Original file lines 67-70
    // ##### minkyeol jang: Start #####
    .inst_D   (inst_D),
    .Memwrite (Memwrite),
    // ##### minkyeol jang: End #####

// Original file lines 195-197
       // ##### minkyeol jang: Start #####
       3'b001: alucontrol <= #`simdelay (funct7 == 7'b0000000) ? 5'b00100 : 5'bxxxxx; // slli
       // ##### minkyeol jang: End #####

// Original file lines 244-247
                // ##### minkyeol jang: Start #####
                output reg [31:0] inst_D,
                output         Memwrite,
                // ##### minkyeol jang: end #####

// Original file lines 273-333
  // ##### minkyeol jang: Start #####
  reg [31:0] pc_D;
  reg [31:0] pc_E, inst_E;
  reg [31:0] rs1_data_E, rs2_data_E;
  reg auipc_E, lui_E;
  reg regwrite_E, memtoreg_E, memwrite_E;
  reg alusrc_E, branch_E, jal_E, jalr_E;
  reg [4:0] alucontrol_E;
  reg [31:0] aluout_M, result_M, store_data_M;
  reg [4:0] rd_M;
  reg memtoreg_M, memwrite_M, regwrite_M;

  reg [31:0] result_W;
  reg [4:0] rd_W;
  reg regwrite_W;

  wire [31:0] alu_result_E;
  wire [4:0] rs1_E = inst_E[19:15];
  wire [4:0] rs2_E = inst_E[24:20];

  assign rs1 = inst_D[19:15];
  assign rs2 = inst_D[24:20];
  assign rd = inst_E[11:7];
  assign funct3 = inst_E[14:12];

  wire write_W = regwrite_W && (rd_W != 5'd0);

  wire forward_M = regwrite_M && !memtoreg_M && (rd_M != 5'd0);

  wire [31:0] read1_D = (write_W && (rd_W == rs1)) ? result_W : rs1_data;

  wire [31:0] read2_D = (memwrite && forward_M && (rd_M == rs2)) ? result_M : (write_W && (rd_W == rs2)) ? result_W : rs2_data;

  wire [31:0] forward1_E = (forward_M && (rd_M == rs1_E)) ? result_M : (write_W && (rd_W == rs1_E)) ? result_W : rs1_data_E;

  wire [31:0] forward2_E = (forward_M && (rd_M == rs2_E)) ? result_M : (write_W && (rd_W == rs2_E)) ? result_W : rs2_data_E;

  wire [6:0] opcode_D = inst_D[6:0];

  wire uses_rs2_D = (opcode_D == `OP_R) || (opcode_D == `OP_S) || (opcode_D == `OP_B);

  wire uses_rs1_D = uses_rs2_D || (opcode_D == `OP_I_ARITH) || (opcode_D == `OP_I_LOAD) || (opcode_D == `OP_I_JALR);

  wire stall_D = memtoreg_E && (rd != 5'd0) && ((uses_rs1_D && (rd == rs1)) || (uses_rs2_D && (rd == rs2)));

  wire PCWrite = !stall_D;
  wire IFIDWrite = !stall_D;

  wire [13:0] control_D = {
    auipc, lui, regwrite, memtoreg, memwrite,
    alusrc, branch, jal, jalr, alucontrol
    };

  wire [13:0] control_to_E = stall_D ? 14'b0 : control_D;

  wire [31:0] jal_imm_D = {
    {11{inst_D[31]}},
    inst_D[31], inst_D[19:12],
    inst_D[20], inst_D[30:21], 1'b0
    };
  // ##### minkyeol jang: end #####

// Original file lines 341-349
/// ##### minkyeol jang: start #####
  assign beq_taken  =  branch_E & f3beq & Zflag;
  assign blt_taken  =  branch_E & f3blt & (Nflag != Vflag);
  assign bgeu_taken = branch_E & (funct3 == 3'b111) & Cflag;

  assign branch_dest = pc_E + se_br_imm;
  assign jal_dest 	= pc_E + se_jal_imm;
  assign jalr_dest = {alu_result_E[31:1], 1'b0};
  /// ##### minkyeol jang: END #####

// Original file lines 351-371
// ##### minkyeol jang: Start #####
  always @(posedge clk, posedge reset)
  begin
    if (reset)
    pc <= 32'b0;
    else if (PCWrite) begin
      if (jal)
      pc <= #`simdelay (pc_D + jal_imm_D);
      else
      pc <= #`simdelay (pc + 4);
    end
  end
  always @(posedge clk, posedge reset)
  begin
    if (reset) begin
      pc_D <= 32'b0;
      inst_D <= 32'b0;
    end else if (IFIDWrite) begin
      pc_D <= pc;
      inst_D <= jal ? 32'b0 : inst;
      // ##### minkyeol jang: End #####

// Original file lines 375-384
// ##### minkyeol jang: Start #####
  // JAL immediate
  assign jal_imm[20:1] = {inst_E[31],inst_E[19:12],inst_E[20],inst_E[30:21]};
  assign se_jal_imm[31:0] = {{11{jal_imm[20]}},jal_imm[20:1],1'b0};

  // Branch immediate
  assign br_imm[12:1] = {inst_E[31],inst_E[7],inst_E[30:25],inst_E[11:8]};
  assign se_br_imm[31:0] = {{19{br_imm[12]}},br_imm[12:1],1'b0};

// ##### minkyeol jang: End #####

// Original file lines 391-397
    // ##### minkyeol jang: Start #####
    .we			(write_W),
    .rs1			(rs1),
    .rs2			(rs2),
    .rd			(rd_W),
    .rd_data	(result_W),
    // ##### 장민결: End #####

// Original file lines 402-421
// ##### 장민결: Start #####
always @(posedge clk, posedge reset)
begin
  if (reset) begin
    pc_E <= 32'b0;
    inst_E <= 32'b0;
    rs1_data_E <= 32'b0;
    rs2_data_E <= 32'b0;

    {auipc_E, lui_E, regwrite_E, memtoreg_E, memwrite_E, alusrc_E, branch_E, jal_E, jalr_E, alucontrol_E} <= 14'b0;
  end else begin
    pc_E <= pc_D;
    inst_E <= inst_D;
    rs1_data_E <= read1_D;
    rs2_data_E <= read2_D;

    {auipc_E, lui_E, regwrite_E, memtoreg_E, memwrite_E, alusrc_E, branch_E, jal_E, jalr_E, alucontrol_E} <= control_to_E;
  end
end
// ##### minkyeol jang: End #####

// Original file lines 429-432
    // ##### minkyeol jang: Start #####
		.alucont	(alucontrol_E),
		.result	(alu_result_E),
    // ##### minkyeol jang: End #####

// Original file lines 439-466
  // ##### minkyeol jang: start #####
	always@(*)
	begin
		if (auipc_E)
    alusrc1 = pc_E;
    else if (lui_E)
    alusrc1 = 32'b0;
    else
    alusrc1 = forward1_E;
  end
	
	// 2nd source to ALU (alusrc2)
	always@(*)
	begin
    if (auipc_E | lui_E)
    alusrc2 = auipc_lui_imm;
    else if (alusrc_E & memwrite_E)
    alusrc2 = se_imm_stype;
    else if (alusrc_E)
    alusrc2 = se_imm_itype;
    else
    alusrc2 = forward2_E;
  end
	
	assign se_imm_itype = {{20{inst_E[31]}},inst_E[31:20]};
	assign se_imm_stype[31:0] = {{20{inst_E[31]}},inst_E[31:25],inst_E[11:7]};
	assign auipc_lui_imm[31:0] = {inst_E[31:12],12'b0};
  // ##### minkyeol jang: End #####

// Original file lines 469-491
// ##### minkyeol jang: Start #####
always @(posedge clk, posedge reset)
begin
  if (reset) begin
    {memtoreg_M, memwrite_M, regwrite_M} <= 3'b0;
    aluout_M <= 32'b0;
    result_M <= 32'b0;
    store_data_M <= 32'b0;
    rd_M <= 5'b0;
  end else begin
    aluout_M <= alu_result_E;
    result_M <= (jal_E | jalr_E) ? (pc_E + 4) : alu_result_E;
    store_data_M <= forward2_E;
    rd_M <= rd;
    
    {memtoreg_M, memwrite_M, regwrite_M} <= {memtoreg_E, memwrite_E, regwrite_E};
  end
end

assign aluout = aluout_M;
assign MemWdata = store_data_M;
assign Memwrite = memwrite_M;
// ##### minkyeol jang: End #####

// Original file lines 494-515
  // ##### minkyeol jang: start #####
	always@(*)
	begin
		if (memtoreg_M)
    rd_data = MemRdata;
    else
    rd_data = result_M;
  end

  always @(posedge clk, posedge reset)
  begin
    if (reset) begin
      regwrite_W <= 1'b0;
      result_W <= 32'b0;
      rd_W <= 5'b0;
    end else begin
      result_W <= rd_data;
      rd_W <= rd_M;
      regwrite_W <= regwrite_M;
    end
  end
	// ##### minkyeol jang: End #####
