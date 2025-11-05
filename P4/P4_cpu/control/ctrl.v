`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:39:41 11/05/2025 
// Design Name: 
// Module Name:    ctrl 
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
module ctrl(
    input [5:0] opcode,
    input [5:0] func,
    output RegDst,
    output RegWE,
    output ALUsrc,
    output DMWE,
    output MemToReg,
    output Branch,
    output Jump,
    output EXTop,
    output Jalsign,
    output Jrsign,
    output [3:0] ALUop
    );

    localparam opcode_r = 6'b000000;
    localparam opcode_ori = 6'001101;
    localparam opcode_lw = 6'b100011;
    localparam opcode_sw = 6'b101011;
    localparam opcode_beq = 6'b000100;
    localparam opcode_lui = 6'b001111;
    localparam opcode_jal = 6'b000011;

    localparam func_add = 6'b100000;
    localparam func_sub = 6'b100010;
    localparam func_jr = 6'b001000;
    localparam func_nop = 6'b000000;

    localparam ALU_add = 4'b0000;
    localparam ALU_sub = 4'b0001;
    localparam ALU_or = 4'b0010;
    localparam ALU_and = 4'b0011;
    localparam ALU_lui = 4'b0100;

    reg regdst_r;
    reg regwe_r;
    reg alusrc_r;
    reg dmwe_r;
    reg memtoreg_r;
    reg branch_r;
    reg jump_r;
    reg extop_r;
    reg jalsign_r;
    reg jrsign_r;
    reg [3:0] aluop_r;

    always @(*) begin
        regdst_r = 1'b0;
        regwe_r = 1'b0;
        alusrc_r = 1'b0;
        dmwe_r = 1'b0;
        memtoreg_r = 1'b0;
        branch_r = 1'b0;
        jump_r = 1'b0;
        extop_r = 1'b0;
        jalsign_r = 1'b0;
        jrsign_r = 1'b0;
        aluop_r = ALU_add;
        
        case(opcode)
            opcode_r: begin
                regdst_r = 1'b1;
                regwe_r = 1'b1;
                case(func)
                    func_add: aluop_r = ALU_add;
                    func_sub: aluop_r = ALU_sub;
                    func_jr: begin
                        regwe_r = 1'b0;
                        jrsign_r = 1'b1;
                    end
                    func_nop: regwe_r = 1'b0;
                    default: regwe_r = 1'b0;
                endcase
            end

            opcode_ori: begin
                regdst_r = 1'b0;
                regwe_r = 1'b1;
                alusrc_r = 1'b1;
                extop_r = 1'b0;
                aluop_r = ALU_or;
            end

            opcode_lw: begin
                regdst_r = 1'b0;
                regwe_r = 1'b1;
                alusrc_r = 1'b1;
                extop_r = 1'b1;
                memtoreg_r = 1'b1;
                aluop_r = ALU_add;
            end
        endcase
    end
endmodule
