`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:50:03 10/14/2025 
// Design Name: 
// Module Name:    P1_L0_gray 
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
module gray(
    input Clk,
    input Reset,
    input En,
    output [2:0] Output,
    output Overflow
    );
reg [2:0] binary;
reg Overflowsign;
assign Output = {{binary[2]},{binary[2]^binary[1]},{binary[1]^binary[0]}};
assign Overflow = Overflowsign;
always @(posedge Clk) begin
	if(Reset) begin
		binary <= 3'b000;
		Overflowsign <= 1'b0;
	end
	else if(En) begin
		if(binary == 3'b111) begin
			binary <= 3'b000;
			Overflowsign <= 1'b1;
		end
		else binary <= binary + 1;
	end
end

endmodule
