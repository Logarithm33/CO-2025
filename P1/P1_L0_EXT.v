`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    12:08:19 10/14/2025 
// Design Name: 
// Module Name:    P1_L0_EXT 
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
module ext(
    input [15:0] imm,
    input [1:0] EOp,
    output [31:0] ext
    );
	 
reg [31:0] result;
always @(*) begin
	case(EOp)
		2'b00: result = {{16{imm[15]}}, imm};
		2'b01: result = {{16{1'b0}}, imm};
		2'b10: result = {imm, 16'b0}; 
		2'b11: result = {{16{imm[15]}}, imm} << 2; 
	endcase
		
end

assign ext = result;


endmodule
