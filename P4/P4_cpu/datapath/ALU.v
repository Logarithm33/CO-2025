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
    localparam ALU_add = 4'b0000;
    localparam ALU_sub = 4'b0001;
    localparam ALU_or = 4'b0010;
    localparam ALU_and = 4'b0011;
    localparam ALU_lui = 4'b0100;
    localparam ALU_new = 4'b0101;

    assign branchZero = (A == B) && (ALUop == ALU_sub);
    reg [31:0] regResult;

    always @(*) begin
        case(ALUop)
            ALU_add: regResult = A + B;
            ALU_sub: regResult = A - B;
            ALU_or: regResult = A | B;
            ALU_and: regResult = A & B;
            ALU_lui: regResult = { B[15:0], 16'h0000 };
            ALU_new: begin
                regResult = 32'h0000_0000;
            end
            default: regResult = 32'h0000_0000;
        endcase
    end
    assign result = regResult;
endmodule
