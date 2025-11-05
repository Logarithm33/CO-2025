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


endmodule
