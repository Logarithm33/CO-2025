`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:52:46 11/14/2025 
// Design Name: 
// Module Name:    im 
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
module im(
    input [31:0] pcAddrF,
    output [31:0] instrF
    );
	 reg [31:0] imem [0:4095];
	 initial begin
		$readmemh("code.txt",imem);
	 end
	 
	 wire [31:0] offset = pcAddrF - 32'h0000_3000;
	 wire [11:0] index = offset[13:2];
	 
	 assign instrF = imem[index];
endmodule
