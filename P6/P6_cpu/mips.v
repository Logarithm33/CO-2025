`timescale 1ns / 1ps
module mips(
    input clk,
    input reset,
    input [31:0] i_inst_rdata,
    input [31:0] m_data_rdata,
    output [31:0] i_inst_addr,
    output [31:0] m_data_addr,
    output [31:0] m_data_wdata,
    output [3 :0] m_data_byteen,
    output [31:0] m_inst_addr,
    output w_grf_we,
    output [4:0] w_grf_addr,
    output [31:0] w_grf_wdata,
    output [31:0] w_inst_addr
    );
/****** Definition ******/
// IF stage
reg [31:0] pcF;
wire [31:0] pcNextF ,pcPlus4F , instrF;
wire PCWrite;

// IF/ID reg
reg [31:0] instrD;
reg [31:0] pcPlus4D;
wire IFIDWrite;
wire IFIDReset;

// ID stage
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

wire IDEXReset;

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
reg [4:0] writeRegM;
reg [31:0] originDataM;
reg [1:0] TnewM;
reg RegWriteM,MemToRegM,JumpM,NewsignM;
reg [2:0] LoadTypeM;
reg [1:0] StoreTypeM;

wire EXMEMReset;

// MEM stage
wire [31:0] readDataM;
wire [31:0] rawReadDataM;
wire [31:0] writeDataM;
wire [3:0] ByteEnM;

// MEM/WB reg
reg MemToRegW,JumpW,NewsignW;
reg [31:0] aluResultW,readDataW;
reg [31:0] pcPlus8W;

wire MEMWBReset;










/****** IF stage ******/

always @(posedge clk) begin
	if(reset) pcF <= 32'h0000_3000;
	else if(PCWrite) pcF <= pcNextF;
	else pcF <= pcF;
end

assign i_inst_addr = pcF;
assign instrF = i_inst_rdata;

assign pcPlus4F = pcF + 32'h0000_0004;

assign IFIDReset = 1'b0;

npc u_npc (
	.pcPlus4F(pcPlus4F),
	.BranchD(BranchD),
	.JumpD(JumpD),
	.JrsignD(JrsignD),
	.EqualD(BranchConditionD),
    .branchTargetD(branchTargetD),
    .jumpTargetD(jumpTargetD),
    .jrTargetD(jrTargetD),
	.pcNextF(pcNextF)
);

/****** IF/ID register ******/

always @(posedge clk) begin
	if(reset || IFIDReset) begin
		pcPlus4D <= 32'd0;
		instrD <= 32'd0;
	end
	else if(IFIDWrite) begin
		pcPlus4D <= pcPlus4F;
		instrD <= instrF;
	end
end

/****** ID stage ******/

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

assign cmpSrc1D = (CmpAD == 2'b10) ? aluResultM :
                  (CmpAD == 2'b01) ? writeDataW :
                                     readData1D;

assign cmpSrc2D = (CmpBD == 2'b10) ? aluResultM :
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

	.PCWrite(PCWrite),
	.IFIDWrite(IFIDWrite),
	.IDEXReset(IDEXReset)
);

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
		
		readData1E <= readData1D;
		readData2E <= readData2D;
		imm32E <= imm32D;
		pcPlus4E <= pcPlus4D;
		pcPlus8E <= pcPlus8D;
		rsE <= rsD;
		rtE <= rtD;
		rdE <= rdD;
		imm26E <= imm26D;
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

assign forwardData1E = (ForwardAE == 2'b10) ? aluResultM :
                       (ForwardAE == 2'b01) ? writeDataW :
                                              readData1E ;
assign forwardData2E = (ForwardBE == 2'b10) ? aluResultM :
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
	.result(aluResultE)
);

md u_md (
	.clk(clk),
	.reset(reset),
	.start(MDStartE),
	.A(srcAE),
	.B(srcBE),
	.MDop(MDopE),
	.HIWe(HIWeE),
	.LOWe(LOWeE),
	.HI(HI),
	.LO(LO),
	.busy(BusyE)
);

assign finalResultE = (ResultSignE == 2'b01) ? HI :
                      (ResultSignE == 2'b10) ? LO :
					  (ResultSignE == 2'b11) ? pcPlus8E :
					  aluResultE;
assign EXMEMReset = 1'b0;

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
		
		aluResultM <= finalResultE;
		originDataM <= forwardData2E;
		pcPlus4M <= pcPlus4E;
		pcPlus8M <= pcPlus8E;
		writeRegM <= writeRegE;
	end
end

/****** MEM stage ******/

be u_be(
	.addressM(aluResultM[1:0]),
	.originDataM(originDataM),
	.StoreTypeM(StoreTypeM),
	.writeDataM(writeDataM),
	.ByteEn(ByteEnM)
);

assign m_data_addr = aluResultM;
assign m_data_wdata = writeDataM;
assign m_inst_addr = pcPlus4M - 32'h0000_0004;
assign m_data_byteen = ByteEnM;
assign rawReadDataM = m_data_rdata;

de u_de(
	.addressM(aluResultM[1:0]),
	.rawReadDataM(rawReadDataM),
	.LoadTypeM(LoadTypeM),
	.readDataM(readDataM)
);

assign MEMWBReset = 1'b0;

/****** MEM/WB register ******/

always @(posedge clk) begin
    if(reset || MEMWBReset) begin
        RegWriteW <= 1'b0;
        MemToRegW <= 1'b0;
        JumpW <= 1'b0;
		NewsignW <= 1'b0;
		
		writeRegW <= 5'b0;
        aluResultW <= 32'b0;
        readDataW <= 32'b0;
        pcPlus8W  <= 32'b0;
    end
    else begin
        RegWriteW <= RegWriteM;
        MemToRegW <= MemToRegM;
		JumpW <= JumpM;
		NewsignW <= NewsignM;
        
		writeRegW <= writeRegM;
        aluResultW <= aluResultM;
        readDataW <= readDataM;
        pcPlus8W  <= pcPlus8M;
    end
end
/****** WB stage ******/
assign writeDataW = MemToRegW ? readDataW : aluResultW;
assign pcW = pcPlus8W - 32'h0000_0008;

assign w_grf_we = RegWriteW;
assign w_grf_addr = writeRegW;
assign w_grf_wdata = writeDataW;
assign w_inst_addr = pcW;

endmodule
