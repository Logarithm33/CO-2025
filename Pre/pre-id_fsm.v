`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    13:36:12 09/11/2025 
// Design Name: 
// Module Name:    id_fsm 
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
module id_fsm(
    input [7:0] char,
    input clk,
    output out
    );
reg PreChar;
reg Status;
assign out=Status;
always@(posedge clk) begin
    if((char >= 8'd97 && char <= 8'd122) || (char >= 8'd65 && char <= 8'd90)) begin
        Status <= 1'b0;
        PreChar <= 1'b1;
    end
    else if(char >= 8'd48 && char <= 8'd57) begin
        if(Status == 1'b1) begin
            Status <= 1'b1;
        end
        else if(PreChar == 1'b1) begin
            Status <= 1'b1;
        end
        else Status <= 1'b0;
		  PreChar <= 1'b0;
    end
    else begin
		Status <= 1'b0;
		PreChar <= 1'b0;
	 end
end
endmodule
