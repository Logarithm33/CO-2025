`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:10:34 10/14/2025 
// Design Name: 
// Module Name:    P1_L0_EXPR 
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
module expr(
    input clk,
    input clr,
    input [7:0] in,
    output out
    );

reg [1:0] status;
assign out = (status == 2'b10) ? 1 : 0;
always @(posedge clk or posedge clr) begin
	if(clr) begin
		status <= 2'b00;
	end
	else begin
		case(status) 
			2'b00: begin
				if(in == "*" || in == "+") status <= 2'b01;
				else status <= 2'b10;
			end
			2'b01: status <= 2'b01;
			2'b10: begin
				if(in == "*" || in == "+") status <= 2'b00;
				else status <= 2'b01;
			end
			default: status <= 2'b00;
		endcase		
	end
end
endmodule
