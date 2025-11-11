`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:13:36 11/05/2025 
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
    wire [31:0] instr,pc,nextpc;
    IFU ifu (
        .clk(clk),
        .reset(reset),
        .nextPC(nextpc),
        .currentPC(pc),
        .instr(instr)
    );
    wire [5:0] opcode,func;
    wire [4:0] rs,rd,rt;
    wire [15:0] imm16;
    wire [25:0] imm26;
    splitter splitter (
        .instr(instr),
        .opcode(opcode),
        .func(func),
        .rs(rs),
        .rt(rt),
        .rd(rd),
        .imm16(imm16),
        .imm26(imm26)
    );
    wire [1:0] RegDst,ALUsrcA,ALUsrcB;
    wire [3:0] ALUop;
    wire RegWE,DMWE,MemToReg,Branch,Jump,EXTop,Jrsign,Newsign;
    ctrl ctrl (
        .opcode(opcode),
        .func(func),
        .RegDst(RegDst),
        .ALUsrcA(ALUsrcA),
        .ALUsrcB(ALUsrcB),
        .ALUop(ALUop),
        .RegWE(RegWE),
        .DMWE(DMWE),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .Jump(Jump),
        .EXTop(EXTop),
        .Jrsign(Jrsign),
        .Newsign(Newsign)
    );
    wire [31:0] imm32;
    EXT ext (
        .imm16(imm16),
        .EXTop(EXTop),
        .imm32(imm32)
    );
    wire [4:0] readAddress1 = rs;
    wire [4:0] readAddress2 = rt;
    wire [4:0] writeAddress = (RegDst == 2'b00) ? rt:
                        (RegDst == 2'b01) ? rd:
                        (RegDst == 2'b10) ? 5'b11111:
                                            5'b00000;
	wire [31:0] DMReadData;
    wire [31:0] writeData = (MemToReg) ? DMReadData : ALUresult;
    wire [31:0] readData1,readData2;
    GRF grf (
        .clk(clk),
        .reset(reset),
        .RegWE(RegWE),
        .pc(pc),
        .readAddress1(readAddress1),
        .readAddress2(readAddress2),
        .writeAddress(writeAddress),
        .writeData(writeData),
        .readData1(readData1),
        .readData2(readData2)
    );
    wire [31:0] A = (ALUsrcA == 2'b00) ? readData1: 
                    (ALUsrcA == 2'b01) ? pc:
                                         32'h0000_0000;
    wire [31:0] B = (ALUsrcB == 2'b00) ? readData2: 
                    (ALUsrcB == 2'b01) ? imm32:
                    (ALUsrcB == 2'b10) ? 32'h0000_0004:
                                         32'h0000_0000;    
    wire [31:0] ALUresult;
    wire branchZero;
    ALU alu (
        .A(A),
        .B(B),
        .ALUop(ALUop),
        .result(ALUresult),
        .branchZero(branchZero)
    );
    wire NPCBranch = Branch & branchZero;
    NPC npc (
        .currentPC(pc),
        .imm16(imm16),
        .imm26(imm26),
        .branch(NPCBranch),
        .jump(Jump),
        .jrSign(Jrsign),
        .jrPC(readData1),
        .nextPC(nextpc)
    );    
    DM dm (
        .clk(clk),
        .reset(reset),
        .DMWE(DMWE),
        .pc(pc),
        .address(ALUresult),
        .writeData(readData2),
        .readData(DMReadData)
    );      
endmodule
