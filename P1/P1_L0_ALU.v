`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:22:45 10/14/2025 
// Design Name: 
// Module Name:    P1_L0_ALU 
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
module alu(
    input [31:0] A,
    input [31:0] B,
    input [2:0] ALUOp,
    output [31:0] C
    );
wire [31:0] Arithmetic_Right;
reg [31:0] result_reg;
wire [4:0] shift_count;

assign shift_count = B[4:0];

integer i;
always@(*) begin
	result_reg = A;
	for(i = 0;i < shift_count;i = i +1) begin
		result_reg = {{A[31]},result_reg[31:1]};
	end
end

assign Arithmetic_Right = result_reg;
assign C = (ALUOp == 3'b000) ? (A + B) :
			  (ALUOp == 3'b001) ? (A - B) :
			  (ALUOp == 3'b010) ? (A & B) :
			  (ALUOp == 3'b011) ? (A | B) :
			  (ALUOp == 3'b100) ? (A >> B) :
			  (ALUOp == 3'b101) ? (Arithmetic_Right) :
			  32'h00000000;
				
endmodule
