`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   10:55:10 11/15/2025
// Design Name:   mips
// Module Name:   E:/ISEpractice/P5_cpu/datapath/tb.v
// Project Name:  ISEpractice
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: mips
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module tb;

	// Inputs
	reg reset;
	reg clk;

	// Instantiate the Unit Under Test (UUT)
	mips uut (
		.reset(reset), 
		.clk(clk)
	);

		initial begin
			reset = 1;
			clk = 0;
			#20;
			reset = 0;
		end
        
		always #5 clk = ~clk;


      
endmodule

