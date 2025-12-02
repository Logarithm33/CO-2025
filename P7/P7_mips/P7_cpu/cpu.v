`timescale 1ns / 1ps
module cpu(
    input clk,
    input reset,

    input [31:0] i_inst_rdata,
	output [31:0] i_inst_addr,

    input [31:0] cpu_data_rdata,
    output [31:0] cpu_data_addr,
    output [31:0] cpu_data_wdata,
    output [3 :0] cpu_data_byteen,

    output [31:0] m_inst_addr,
    output w_grf_we,
    output [4:0] w_grf_addr,
    output [31:0] w_grf_wdata,
    output [31:0] w_inst_addr,

	output [31:0] macroscopic_pc,

	input [5:0] HWInt
    );
/****** Definition ******/
// IF stage
reg [31:0] pcF;
wire [31:0] pcNextF ,pcPlus4F , instrF,pcNextNormalF;
wire PCWriteStall,PCWrite;

// IF/ID reg
reg [31:0] instrD;
reg [31:0] pcPlus4D;
wire IFIDWrite;
wire IFIDReset;

// ID stage
wire [31:0] pcD;
wire [5:0] opcodeD ,funcD;
wire [4:0] rsD ,rtD ,rdD;
wire [15:0] imm16D;
wire [25:0] imm26D;
wire [31:0] imm32D;

wire RegWriteD,ALUsrcD,MemToRegD,BranchD,JumpD,JrsignD,EXTopD,NewsignD,MDSignD,MDStartD,HIWeD,LOWeD;
wire [2:0] LoadTypeD,MDopD;
wire [1:0] StoreTypeD,ResultSignD;
wire [1:0] RegDstD,TuseRsD,TuseRtD,TnewD,CmpAD,CmpBD;
wire [3:0] ALUopD;
wire [31:0] readData1D,readData2D;

wire [31:0] branchTargetD;
wire [31:0] jumpTargetD;
wire [31:0] jrTargetD;
wire [1:0] BranchTypeD;
wire BranchConditionD;

wire [31:0] pcW;
wire [31:0] writeDataW;
reg [4:0] writeRegW;
reg RegWriteW;

wire [31:0] cmpSrc1D,cmpSrc2D;
wire [31:0] pcPlus8D;

// ID/EX reg
reg [31:0] readData1E,readData2E,imm32E,pcPlus4E,pcPlus8E;
reg [4:0] rsE,rtE,rdE;
reg [25:0] imm26E;

reg [1:0] RegDstE,ResultSignE;
reg RegWriteE,ALUsrcE,MemToRegE,BranchE,JumpE,JrsignE,NewsignE,MDSignE,MDStartE,HIWeE,LOWeE;
reg [1:0] TnewE;
reg [2:0] LoadTypeE,MDopE;
reg [1:0] StoreTypeE;
reg [3:0] ALUopE;

wire IDEXResetStall,IDEXReset;

//EX stage
wire [1:0] ForwardAE,ForwardBE;
wire [31:0] forwardData1E,forwardData2E;
wire [31:0] srcAE,srcBE;
wire [4:0] writeRegE;
wire [31:0] aluResultE,finalResultE;
wire BusyE;

wire [31:0] HI,LO;

// EX/MEM reg
reg [31:0] aluResultM;
reg [31:0] pcPlus4M,pcPlus8M;
reg [4:0] writeRegM,rdM;
reg [31:0] originDataM;
reg [1:0] TnewM;
reg RegWriteM,MemToRegM,JumpM,NewsignM;
reg [2:0] LoadTypeM;
reg [1:0] StoreTypeM;

wire EXMEMReset;

// MEM stage
wire [31:0] readDataM,forwardDataM;
wire [31:0] rawReadDataM;
wire [31:0] writeDataM;
wire [3:0] ByteEnM;

// MEM/WB reg
reg MemToRegW,JumpW,NewsignW;
reg [31:0] aluResultW,readDataW;
reg [31:0] pcPlus8W;
reg [31:0] cp0ReadDataW;

wire MEMWBReset;

// Cp0
wire [31:0] cp0ReadDataM;
wire [31:0] epcOutM;
wire ReqM;

wire [4:0] ExcCodeM;
wire [31:0] victimPCM = m_inst_addr;

wire EXLResetM = EretM;
wire Cp0WriteD,Mfc0D,SyscallD,EretD;
reg Cp0WriteE,Mfc0E,SyscallE,EretE;
reg Cp0WriteM,Mfc0M,SyscallM,EretM;
reg Mfc0W;

//exc 
wire AdELpcD,RID;
reg AdELpcE,AdELpcM,RIE,RIM;
wire OverflowE;
reg OverflowM;
wire OverflowEnD;
reg OverflowEnE,OverflowEnM;
wire hasExcM;
reg BDF,BDD,BDE,BDM;

wire pcValidD,pcValidE,pcValidM;






/****** IF stage ******/

always @(posedge clk) begin
	if(reset) begin
		pcF <= 32'h0000_3000;
		BDF <= 1'b0;
	end
	else if(PCWrite) begin
		pcF <= pcNextF;
		if(flushExc) begin
			BDF <= 1'b0;
		end
		else begin
			BDF <= BranchD | JumpD;
		end
	end
end

assign i_inst_addr = pcF;
assign instrF = i_inst_rdata;

assign pcPlus4F = pcF + 32'h0000_0004;

assign IFIDReset = flushExc;

npc u_npc (
	.pcPlus4F(pcPlus4F),
	.BranchD(BranchD),
	.JumpD(JumpD),
	.JrsignD(JrsignD),
	.EqualD(BranchConditionD),
    .branchTargetD(branchTargetD),
    .jumpTargetD(jumpTargetD),
    .jrTargetD(jrTargetD),
	.pcNextF(pcNextNormalF)
);

assign pcNextF = ReqM ? 32'h0000_4180 :
                 EretM ? epcOutM :
				 pcNextNormalF;

/****** IF/ID register ******/

always @(posedge clk) begin
	if(reset || IFIDReset) begin
		pcPlus4D <= 32'b0;
		instrD <= 32'd0;
		BDD <= 1'b0;
	end
	else if(IFIDWrite) begin
		pcPlus4D <= pcPlus4F;
		instrD <= instrF;
		BDD <= BDF;
	end
end

/****** ID stage ******/
assign pcD = pcPlus4D - 32'h0000_0004;
assign pcValidD = (pcPlus4D != 32'b0);
assign AdELpcD = ((pcD[1:0] != 2'b00) || (pcD < 32'h0000_3000) || (pcD > 32'h0000_6fff)) & pcValidD;

splitter u_splitter (
	.instr(instrD),
   .opcode(opcodeD),
   .rs(rsD),
   .rt(rtD),
   .rd(rdD),
   .func(funcD),
   .imm16(imm16D),
   .imm26(imm26D)
);

ctrl u_ctrl (
	.opcode(opcodeD),
	.func(funcD),
	.rs(rsD),

	.RegDst(RegDstD),
	.RegWrite(RegWriteD),
	.ALUsrc(ALUsrcD),
	.MemToReg(MemToRegD),
	.Branch(BranchD),
	.Jump(JumpD),
	.Jrsign(JrsignD),
	.EXTop(EXTopD),
	.Newsign(NewsignD),

	.LoadType(LoadTypeD),
	.StoreType(StoreTypeD),
	.BranchType(BranchTypeD),
	.ResultSign(ResultSignD),

	.MDop(MDopD),
	.MDSign(MDSignD),
	.MDStart(MDStartD),
	.HIWe(HIWeD),
	.LOWe(LOWeD),
	.ALUop(ALUopD),

	.Cp0Write(Cp0WriteD),
	.Mfc0(Mfc0D),
	.Syscall(SyscallD),
	.Eret(EretD),
	.OverflowEn(OverflowEnD),
	.RI(RID),

	.TuseRsD(TuseRsD),
	.TuseRtD(TuseRtD),
	.TnewD(TnewD)
);

grf u_grf (
   .readAddress1(rsD),       
   .readAddress2(rtD),        
   .writeAddress(writeRegW),  
   .writeData(writeDataW),    
   .clk(clk),
   .reset(reset),
   .RegWrite(RegWriteW),         
   .pcW(pcW),                 
   .readData1(readData1D),    
   .readData2(readData2D)     
);

ext u_ext (
	.imm16(imm16D),
	.EXTop(EXTopD),
	.imm32(imm32D)
);

assign cmpSrc1D = (CmpAD == 2'b10) ? forwardDataM :
                  (CmpAD == 2'b01) ? writeDataW :
                                     readData1D;

assign cmpSrc2D = (CmpBD == 2'b10) ? forwardDataM :
                  (CmpBD == 2'b01) ? writeDataW :
                                     readData2D;

stall u_stall (
	.rsD(rsD),
	.rtD(rtD),
	.TuseRsD(TuseRsD),
	.TuseRtD(TuseRtD),

	.TnewE(TnewE),
	.RegWriteE(RegWriteE),
	.writeRegE(writeRegE),

	.TnewM(TnewM),
	.RegWriteM(RegWriteM),
	.writeRegM(writeRegM),

	.isMdD(MDSignD),
	.StartE(MDStartE),
	.BusyE(BusyE),

	.PCWrite(PCWriteStall),
	.IFIDWrite(IFIDWrite),
	.IDEXReset(IDEXResetStall)
);
assign flushExc = ReqM | EretM;
assign PCWrite = flushExc | PCWriteStall;
assign IDEXReset = flushExc ? 1'b1 : IDEXResetStall;

cmp u_cmp (
	.cmpSrc1D(cmpSrc1D),
	.cmpSrc2D(cmpSrc2D),
	.BranchTypeD(BranchTypeD),
	.BranchConditionD(BranchConditionD)
);

assign pcPlus8D = pcPlus4D + 32'h0000_0004;
assign branchTargetD = pcPlus4D + (imm32D << 2);
assign jumpTargetD = { pcPlus4D[31:28], imm26D, 2'b00 };
assign jrTargetD = cmpSrc1D;

/****** ID/EX register ******/

always @(posedge clk) begin
	if(reset || IDEXReset) begin
		RegDstE <= 2'b00;
		RegWriteE <= 1'b0;
		ALUsrcE <= 1'b0;
		MemToRegE <= 1'b0;
		BranchE <= 1'b0;
		JumpE <= 1'b0;
		JrsignE <= 1'b0;
		NewsignE <= 1'b0;
		ALUopE <= 4'b0000;
		MDopE <= 3'b000;
		MDSignE <= 1'b0;
		MDStartE <= 1'b0;
		HIWeE <= 1'b0;
		LOWeE <= 1'b0;
		ResultSignE <= 2'b00;
		LoadTypeE <= 3'b000;
		StoreTypeE <= 2'b00;
		TnewE <= 2'b00;
		Cp0WriteE <= 1'b0;
		EretE <= 1'b0;
		SyscallE <= 1'b0;
		Mfc0E <= 1'b0;
		OverflowEnE <= 1'b0;
		RIE <= 1'b0;
		AdELpcE <= 1'b0;
		BDE <= 1'b0;
		
		readData1E <= 32'b0;
		readData2E <= 32'b0;
		imm32E <= 32'b0;
		pcPlus4E <= 32'b0;
		pcPlus8E <= 32'b0;
		rsE <= 5'b0;
		rtE <= 5'b0;
		rdE <= 5'b0;
		imm26E <= 26'b0;
	end
	else begin
	   RegDstE <= RegDstD;
		RegWriteE <= RegWriteD;
		ALUsrcE <= ALUsrcD;
		MemToRegE <= MemToRegD;
		BranchE <= BranchD;
		JumpE <= JumpD;
		JrsignE <= JrsignD;
		NewsignE <= NewsignD;
		ALUopE <= ALUopD;
		MDopE <= MDopD;
		MDSignE <= MDSignD;
		MDStartE <= MDStartD;
		HIWeE <= HIWeD;
		LOWeE <= LOWeD;
		ResultSignE <= ResultSignD;
		LoadTypeE <= LoadTypeD;
		StoreTypeE <= StoreTypeD;
		TnewE <= TnewD;
		Cp0WriteE <= Cp0WriteD;
		EretE <= EretD;
		SyscallE <= SyscallD;
		Mfc0E <= Mfc0D;
		OverflowEnE <= OverflowEnD;
		RIE <= RID;
		AdELpcE <= AdELpcD;
		BDE <= BDD;
		
		readData1E <= readData1D;
		readData2E <= readData2D;
		imm32E <= imm32D;
		pcPlus4E <= pcPlus4D;
		pcPlus8E <= pcPlus8D;
		rsE <= rsD;
		rtE <= rtD;
		rdE <= rdD;
		imm26E <= imm26D;
		if(AdELpcD || RID) begin
			RegDstE <= 2'b00;
			RegWriteE <= 1'b0;
			ALUsrcE <= 1'b0;
			MemToRegE <= 1'b0;
			BranchE <= 1'b0;
			JumpE <= 1'b0;
			JrsignE <= 1'b0;
			NewsignE <= 1'b0;
			ALUopE <= 4'b0000;
			MDopE <= 3'b000;
			MDSignE <= 1'b0;
			MDStartE <= 1'b0;
			HIWeE <= 1'b0;
			LOWeE <= 1'b0;
			ResultSignE <= 2'b00;
			LoadTypeE <= 3'b000;
			StoreTypeE <= 2'b00;
			TnewE <= 2'b00;
			Cp0WriteE <= 1'b0;
			EretE <= 1'b0;
			SyscallE <= 1'b0;
			Mfc0E <= 1'b0;
			OverflowEnE <= 1'b0;
		end
	end
end

/****** EX stage ******/

forward u_forward (
	.rsE(rsE),
	.rtE(rtE),
	.rsD(rsD),
	.rtD(rtD),
	.writeRegM(writeRegM),
	.writeRegW(writeRegW),
	.RegWriteM(RegWriteM),
	.RegWriteW(RegWriteW),
	.ForwardAE(ForwardAE),
	.ForwardBE(ForwardBE),
	.CmpAD(CmpAD),
	.CmpBD(CmpBD)
);

assign forwardData1E = (ForwardAE == 2'b10) ? forwardDataM :
                       (ForwardAE == 2'b01) ? writeDataW :
                                              readData1E ;
assign forwardData2E = (ForwardBE == 2'b10) ? forwardDataM :
                       (ForwardBE == 2'b01) ? writeDataW :
                                              readData2E ;

assign srcAE = forwardData1E;
assign srcBE = ALUsrcE ? imm32E : forwardData2E;
assign writeRegE = (RegDstE == 2'b00) ? rtE :
						 (RegDstE == 2'b01) ? rdE :
						 (RegDstE == 2'b10) ? 5'd31:
						                      5'd0;
													 
alu u_alu (
	.A(srcAE),
	.B(srcBE),
	.ALUop(ALUopE),
	.result(aluResultE),
	.Overflow(OverflowE)
);

md u_md (
	.clk(clk),
	.reset(reset),
	.start(MDStartE & ~ReqM),
	.A(srcAE),
	.B(srcBE),
	.MDop(MDopE),
	.HIWe(HIWeE & ~ReqM),
	.LOWe(LOWeE & ~ReqM),
	.HI(HI),
	.LO(LO),
	.busy(BusyE)
);

assign finalResultE = (ResultSignE == 2'b01) ? HI :
                      (ResultSignE == 2'b10) ? LO :
					  (ResultSignE == 2'b11) ? pcPlus8E :
					  aluResultE;
assign EXMEMReset = ReqM;

/****** EX/MEM register ******/

always @(posedge clk) begin
	if(reset || EXMEMReset) begin
		RegWriteM <= 1'b0;
		MemToRegM <= 1'b0;
		JumpM <= 1'b0;
		NewsignM <= 1'b0;
		LoadTypeM <= 3'b000;
		StoreTypeM <= 2'b00;
		TnewM <= 2'b00;
		Cp0WriteM <= 1'b0;
		EretM <= 1'b0;
		SyscallM <= 1'b0;
		Mfc0M <= 1'b0;
		rdM <= 5'b0;
		AdELpcM <= 1'b0;
		OverflowM <= 1'b0;
		OverflowEnM <= 1'b0;
		RIM <= 1'b0;
		BDM <= 1'b0;
		
		aluResultM <= 32'b0;
		originDataM <= 32'b0;
		pcPlus4M <= 32'b0;
		pcPlus8M <= 32'b0;
		writeRegM <= 5'b0;
	end
	else begin
		RegWriteM <= RegWriteE;
		MemToRegM <= MemToRegE;
		JumpM <= JumpE;
		NewsignM <= NewsignE;
		LoadTypeM <= LoadTypeE;
		StoreTypeM <= StoreTypeE;
		if(TnewE == 2'b00) begin
			TnewM <= 2'b00;
		end
		else TnewM <= TnewE - 2'b01;
		Cp0WriteM <= Cp0WriteE;
		EretM <= EretE;
		SyscallM <= SyscallE;
		Mfc0M <= Mfc0E;
		rdM <= rdE;
		AdELpcM <= AdELpcE;
		OverflowM <= OverflowE;
		OverflowEnM <= OverflowEnE;
		RIM <= RIE;
		BDM <= BDE;
		
		aluResultM <= finalResultE;
		originDataM <= forwardData2E;
		pcPlus4M <= pcPlus4E;
		pcPlus8M <= pcPlus8E;
		writeRegM <= writeRegE;
	end
end

/****** MEM stage ******/
excunit u_excunit (
    .AdELpcM(AdELpcM),
    .OverflowM(OverflowM),
    .OverflowEnM(OverflowEnM),
    .SyscallM(SyscallM),
    .RIM(RIM),

    .MemToRegM(MemToRegM),
    .LoadTypeM(LoadTypeM),
    .StoreTypeM(StoreTypeM),
    .aluResultM(aluResultM),

    .ExcCodeM(ExcCodeM),
	.AdEL_LoadM(AdEL_LoadM),
	.AdEL_StoreM(AdEL_StoreM),
    .hasExcM(hasExcM)
);

cp0 u_cp0 (
	.clk(clk),
	.reset(reset),
	.Cp0Write(Cp0WriteM & ~(hasExcM | ReqM)),
	.Cp0Address(rdM),
	.Cp0WriteData(originDataM),
	.Cp0ReadData(cp0ReadDataM),

	.victimPC(victimPCM),
	.BDin(BDM),
	.ExcCode(ExcCodeM),
	.HWInt(HWInt),
	.EXLReset(EXLResetM),
	.EPCout(epcOutM),
	.Req(ReqM)
);

be u_be(
	.addressM(aluResultM[1:0]),
	.originDataM(originDataM),
	.StoreTypeM(StoreTypeM),
	.writeDataM(writeDataM),
	.ByteEn(ByteEnM)
);

assign cpu_data_addr = aluResultM;
assign cpu_data_wdata = writeDataM;
assign m_inst_addr = pcPlus4M - 32'h0000_0004;
assign cpu_data_byteen = (AdEL_StoreM || ReqM) ? 4'b0000: ByteEnM;
assign rawReadDataM = cpu_data_rdata;

de u_de(
	.addressM(aluResultM[1:0]),
	.rawReadDataM(rawReadDataM),
	.LoadTypeM(LoadTypeM),
	.readDataM(readDataM)
);

assign forwardDataM = Mfc0M ? cp0ReadDataM : aluResultM;
assign MEMWBReset = 1'b0;

/****** MEM/WB register ******/

always @(posedge clk) begin
    if(reset || MEMWBReset) begin
        RegWriteW <= 1'b0;
        MemToRegW <= 1'b0;
        JumpW <= 1'b0;
		NewsignW <= 1'b0;
		Mfc0W <= 1'b0;
		
		writeRegW <= 5'b0;
        aluResultW <= 32'b0;
        readDataW <= 32'b0;
        pcPlus8W  <= 32'b0;
		cp0ReadDataW <= 32'b0;
    end
    else begin
        RegWriteW <= (hasExcM || ReqM) ? 1'b0 :RegWriteM;
        MemToRegW <= MemToRegM;
		JumpW <= JumpM;
		NewsignW <= NewsignM;
		Mfc0W <= Mfc0M;
        
		writeRegW <= writeRegM;
        aluResultW <= aluResultM;
        readDataW <= (AdEL_LoadM) ? 32'b0 :readDataM;
        pcPlus8W  <= pcPlus8M;
		cp0ReadDataW <= cp0ReadDataM;
    end
end
/****** WB stage ******/
wire [31:0] normalWriteDataW =MemToRegW ? readDataW : aluResultW;
assign writeDataW = Mfc0W ? cp0ReadDataW : normalWriteDataW;
assign pcW = pcPlus8W - 32'h0000_0008;

assign w_grf_we = RegWriteW;
assign w_grf_addr = writeRegW;
assign w_grf_wdata = writeDataW;
assign w_inst_addr = pcW;

assign macroscopic_pc = pcPlus4M- 32'h0000_0004;
endmodule
