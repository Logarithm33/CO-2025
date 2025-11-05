`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:31:21 11/05/2025 
// Design Name: 
// Module Name:    ALU 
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
module ALU(
    input [31:0] A,
    input [31:0] B,
    input [3:0] ALUop,
    output [31:0] result,
    output branchZero
    );
    assign branchZero = (A == B);
    reg [31:0] regResult;
    always @(*) begin
        case(ALUop)
            4'b0000: regResult = A + B;
            4'b0001: regResult = A - B;
            4'b0010: regResult = A | B;
            4'b0011: regResult = A & B;
            4'b0100: regResult = { B[15:0], 16'h0000 };
            default: regResult = 32'h0000_0000;
        endcase
    end
    assign result = regResult;
endmodule
