`timescale 1ns / 1ps
module mips(
    input reset,
    input clk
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

wire RegWriteD,ALUsrcD,MemWriteD,MemToRegD,BranchD,JumpD,JrsignD,EXTopD,NewsignD;
wire [1:0] RegDstD,TuseRsD,TuseRtD,TnewD,CmpAD,CmpBD;
wire [3:0] ALUopD;
wire [31:0] readData1D,readData2D;

wire [31:0] branchTargetD;
wire [31:0] jumpTargetD;
wire [31:0] jrTargetD;
wire EqualD;

wire [31:0] pcW;
wire [31:0] writeDataW;
reg [4:0] writeRegW;
reg RegWriteW;

wire [31:0] cmpSrc1D,cmpSrc2D;

// ID/EX reg
wire [31:0] pcPlus8D;
reg [31:0] readData1E,readData2E,imm32E,pcPlus4E,pcPlus8E;
reg [4:0] rsE,rtE,rdE;
reg [25:0] imm26E;

reg [1:0] RegDstE;
reg RegWriteE,ALUsrcE,MemWriteE,MemToRegE,BranchE,JumpE,JrsignE,NewsignE;
reg [3:0] ALUopE;

wire IDEXReset;

//EX stage
wire [1:0] ForwardAE,ForwardBE;
wire [31:0] forwardData1E,forwardData2E;
wire [31:0] srcAE,srcBE;
reg [1:0] TnewE;
wire [4:0] writeRegE;
wire [31:0] aluResultE;

// EX/MEM reg
reg [31:0] aluResultM, writeDataM;
reg [31:0] pcPlus4M,pcPlus8M;
reg [4:0] writeRegM;
reg [1:0] TnewM;
reg RegWriteM,MemWriteM,MemToRegM,JumpM,NewsignM;

wire EXMEMReset;

// MEM stage
wire [31:0] readDataM;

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

assign pcPlus4F = pcF + 32'h0000_0004;

assign IFIDReset = 1'b0;

npc u_npc (
	.pcPlus4F(pcPlus4F),
	.BranchD(BranchD),
	.JumpD(JumpD),
	.JrsignD(JrsignD),
	.EqualD(EqualD),
    .branchTargetD(branchTargetD),
    .jumpTargetD(jumpTargetD),
    .jrTargetD(jrTargetD),
	.pcNextF(pcNextF)
);

im u_im (
	.pcAddrF(pcF),
	.instrF(instrF)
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
	.MemWrite(MemWriteD),
	.MemToReg(MemToRegD),
	.Branch(BranchD),
	.Jump(JumpD),
	.Jrsign(JrsignD),
	.EXTop(EXTopD),
	.Newsign(NewsignD),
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

	.PCWrite(PCWrite),
	.IFIDWrite(IFIDWrite),
	.IDEXReset(IDEXReset)
);

assign pcPlus8D = pcPlus4D + 32'h0000_0004;
assign EqualD = (cmpSrc1D == cmpSrc2D);
assign branchTargetD = pcPlus4D + (imm32D << 2);
assign jumpTargetD = { pcPlus4D[31:28], imm26D, 2'b00 };
assign jrTargetD = cmpSrc1D;

/****** ID/EX register ******/

always @(posedge clk) begin
	if(reset || IDEXReset) begin
		RegDstE <= 2'b00;
		RegWriteE <= 1'b0;
		ALUsrcE <= 1'b0;
		MemWriteE <= 1'b0;
		MemToRegE <= 1'b0;
		BranchE <= 1'b0;
		JumpE <= 1'b0;
		JrsignE <= 1'b0;
		NewsignE <= 1'b0;
		ALUopE <= 4'b0000;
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
		MemWriteE <= MemWriteD;
		MemToRegE <= MemToRegD;
		BranchE <= BranchD;
		JumpE <= JumpD;
		JrsignE <= JrsignD;
		NewsignE <= NewsignD;
		ALUopE <= ALUopD;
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

assign EXMEMReset = 1'b0;

/****** EX/MEM register ******/

always @(posedge clk) begin
	if(reset || EXMEMReset) begin
		RegWriteM <= 1'b0;
		MemWriteM <= 1'b0;
		MemToRegM <= 1'b0;
		JumpM <= 1'b0;
		NewsignM <= 1'b0;
		TnewM <= 2'b00;
		
		aluResultM <= 32'b0;
		writeDataM <= 32'b0;
		pcPlus4M <= 32'b0;
		pcPlus8M <= 32'b0;
		writeRegM <= 5'b0;
	end
	else begin
		RegWriteM <= RegWriteE;
		MemWriteM <= MemWriteE;
		MemToRegM <= MemToRegE;
		JumpM <= JumpE;
		NewsignM <= NewsignE;
		if(TnewE == 2'b00) begin
			TnewM <= 2'b00;
		end
		else TnewM <= TnewE - 2'b01;
		
		aluResultM <= (JumpE && ~JrsignE) ? pcPlus8E :aluResultE;
		writeDataM <= forwardData2E;
		pcPlus4M <= pcPlus4E;
		pcPlus8M <= pcPlus8E;
		writeRegM <= writeRegE;
	end
end

/****** MEM stage ******/

dm u_dm (
	.addressM(aluResultM),
	.writeDataM(writeDataM),
	.pcM(pcPlus4M - 32'h0000_0004),
	.clk(clk),
	.reset(reset),
	.MemWriteM(MemWriteM),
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
assign writeDataW = JumpW ? pcPlus8W : (MemToRegW ? readDataW : aluResultW);
assign pcW = pcPlus8W - 32'h0000_0008;

endmodule
