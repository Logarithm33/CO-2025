`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:46:48 11/14/2025 
// Design Name: 
// Module Name:    mips 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module mips(
    input reset,
    input clk
    );
/****** IF stage ******/
reg [31:0] pcF;
wire [31:0] pcNextF ,pcPlus4F , instrF;
wire PCWrite;

always @(posedge clk) begin
	if(reset) pcF <= 32'h0000_3000;
	else if(PCWrite) pcF <= pcNextF;
	else pcF <= pcF;
end

assign pcPlus4F = pcF + 32'h0000_0004;
assign pcNextF = pcPlus4F;//要修改
assign PCWrite = 1'b1;//要修改

im u_im (
	.pcAddrF(pcF),
	.instrF(instrF)
);

/****** IF/ID register ******/
reg [31:0] instrD;
reg [31:0] pcPlus4D;
wire IFIDWrite;
wire IFIDReset;

assign IFIDWrite = 1'b1;//要修改
assign IFIDReset = 1'b0;//要修改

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
wire [5:0] opcodeD ,funcD;
wire [4:0] rsD ,rtD ,rdD;
wire [15:0] imm16D;
wire [25:0] imm26D;
wire [31:0] imm32D;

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
wire RegWriteD,ALUsrcD,MemWriteD,MemToRegD,BranchD,JumpD,JrsignD,EXTopD;
wire [1:0] RegDstD;
wire [3:0] ALUopD;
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
	.ALUop(ALUopD)
);

wire [31:0] readData1D,readData2D;
wire [31:0] pcW;
wire [31:0] writeDataW;
reg [4:0] writeRegW;
reg RegWriteW;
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
wire [31:0] pcPlus8D = pcPlus4D + 32'h0000_0004;

/****** ID/EX register ******/
reg [31:0] readData1E,readData2E,imm32E,pcPlus4E,pcPlus8E;
reg [4:0] rsE,rtE,rdE;
reg [25:0] imm26E;

reg [1:0] RegDstE;
reg RegWriteE,ALUsrcE,MemWriteE,MemToRegE,BranchE,JumpE,JrsignE;
reg [3:0] ALUopE;

wire IDEXReset = 1'b0;//后续修改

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
		ALUopE <= 4'b0000;
		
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
		ALUopE <= ALUopD;
		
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
wire [31:0] srcAE,srcBE;
assign srcAE = readData1E;
assign srcBE = ALUsrcE ? imm32E : readData2E;

wire [4:0] writeRegE;
assign writeRegE = (RegDstE == 2'b00) ? rtE :
						 (RegDstE == 2'b01) ? rdE :
						 (RegDstE == 2'b10) ? 5'd31:
						                      5'd0;
wire [31:0] aluResultE;
wire EqualE;
													 
alu u_alu (
	.A(srcAE),
	.B(srcBE),
	.ALUop(ALUopE),
	.result(aluResultE),
	.Equal(EqualE)
);

wire [31:0] branchTargetE = pcPlus4E + (imm32E << 2);
wire [31:0] jumpTargetE = { pcPlus4E[31:28],imm26E,2'b00};
wire [31:0] jrTargetE = readData1E;

/****** EX/MEM register ******/
reg [31:0] aluResultM, writeDataM;
reg [31:0] branchTargetM,jumpTargetM,jrTargetM;
reg [31:0] pcPlus4M,pcPlus8M;
reg [4:0] writeRegM;

reg RegWriteM,MemWriteM,MemToRegM,BranchM,JumpM,JrsignM;
reg EqualM;

wire EXMEMReset = 1'b0;//后续修改

always @(posedge clk) begin
	if(reset || EXMEMReset) begin
		RegWriteM <= 1'b0;
		MemWriteM <= 1'b0;
		MemToRegM <= 1'b0;
		BranchM <= 1'b0;
		JumpM <= 1'b0;
		JrsignM <= 1'b0;
		EqualM <= 1'b0;
		
		aluResultM <= 32'b0;
		writeDataM <= 32'b0;
		branchTargetM <= 32'b0;
		jumpTargetM <= 32'b0;
		jrTargetM <= 32'b0;
		pcPlus4M <= 32'b0;
		pcPlus8M <= 32'b0;
		writeRegM <= 5'b0;
	end
	else begin
		RegWriteM <= RegWriteE;
		MemWriteM <= MemWriteE;
		MemToRegM <= MemToRegE;
		BranchM <= BranchE;
		JumpM <= JumpE;
		JrsignM <= JrsignE;
		EqualM <= EqualE;
		
		aluResultM <= aluResultE;
		writeDataM <= readData2E;//sw 写 DM 的数据
		branchTargetM <= branchTargetE;
		jumpTargetM <= jumpTargetE;
		jrTargetM <= jrTargetE;
		pcPlus4M <= pcPlus4E;
		pcPlus8M <= pcPlus8E;
		writeRegM <= writeRegE;
	end
end

/****** MEM stage ******/
wire [31:0] readDataM;

dm u_dm (
	.addressM(aluResultM),
	.writeDataM(writeDataM),
	.pcM(pcPlus4M - 32'h0000_0004),
	.clk(clk),
	.reset(reset),
	.MemWriteM(MemWriteM),
	.readDataM(readDataM)
);

/****** MEM/WB register ******/
reg MemToRegW;
reg [31:0] aluResultW,readDataW;
reg [31:0] pcPlus8W;

wire MEMWBReset = 1'b0;//后续修改

always @(posedge clk) begin
    if(reset || MEMWBReset) begin
        RegWriteW <= 1'b0;
        MemToRegW <= 1'b0;
        writeRegW <= 5'b0;
        
        aluResultW <= 32'b0;
        readDataW <= 32'b0;
        pcPlus8W  <= 32'b0;
    end
    else begin
        RegWriteW <= RegWriteM;
        MemToRegW <= MemToRegM;
        writeRegW <= writeRegM;

        aluResultW <= aluResultM;
        readDataW <= readDataM;
        pcPlus8W  <= pcPlus8M;
    end
end
/****** WB stage ******/
assign writeDataW = MemToRegW ? readDataW : aluResultW;
assign pcW = pcPlus8W - 32'h0000_0008;

endmodule
