`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:34:59 11/05/2025 
// Design Name: 
// Module Name:    NPC 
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
module NPC(
    input [31:0] currentPC,
    input [15:0] imm16,
    input [25:0] imm26,
    input branch,
    input zero,
    input jump,
    input jrSign,
    input [31:0] jrPC,
    output [31:0] nextPC
    );
    reg [31:0] npc;
    wire beqSign = branch & zero;
    wire [2:0] npcCtrl = {beqSign,jump,jrSign};
    wire [31:0] branchOffset = {{16{imm16[15]}}, imm16} << 2;
    always @(*) begin
        case(npcCtrl)
            3'b100: npc = currentPC + 32'h0000_0004 + branchOffset;
            3'b010: npc = {currentPC[31:28],imm26,2'b00};
            3'b001: npc = jrPC;
            default: npc = currentPC + 32'h0000_0004;
        endcase
    end
    assign nextPC = npc;
endmodule
