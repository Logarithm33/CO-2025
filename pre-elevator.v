`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    09:56:32 09/10/2025 
// Design Name: 
// Module Name:    elevator 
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
`define F1 3'b001
`define F2 3'b010
`define F3 3'b011
`define F4 3'b100
`define F5 3'b101
`define F6 3'b110
`define F7 3'b111
module elevator(
    input [2:0] from,
    input clk,
    input reset,
    output out
    );
reg [2:0] floor;
reg toward;
reg status;
reg [2:0] target;

assign out = (floor == target||floor == from)?1:0;
always@(posedge clk)
begin
	if(reset) begin
		floor <= `F1;
		toward <= 1'b1;
		status <= 1'b0;
		target <= 3'b000;
	end
	else if(from == 3'b000&&status == 1'b0) begin
		if(floor == `F7&&toward) begin
			floor <= `F6;
			toward <= ~toward;
		end
		else if(floor == `F1&&!toward) begin
			floor <= `F2;
			toward <= ~toward;
		end
		else if(toward) floor <= floor + 1'b1;
		else floor <= floor - 1'b1;
	end
	else if(from != 3'b000) begin
		status <= 1'b1;
		target <= from;
		if(floor == from) begin
			status <= 1'b0;
			target <= 3'b000;
		end
		else if(floor < from) begin
			toward <= 1'b1;
			floor <= floor + 1'b1;
		end
		else begin
			toward <= 1'b0;
			floor <= floor - 1'b1;
		end
	end
	else begin
		if(floor == target) begin
			status <= 1'b0;
			target <= 3'b000;
		end
		else if(floor < target) begin
			toward <= 1'b1;
			floor <= floor + 1'b1;
		end
		else begin
			toward <= 1'b0;
			floor <= floor - 1'b1;
		end
	end
end
endmodule