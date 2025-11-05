`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:30:14 11/05/2025 
// Design Name: 
// Module Name:    GRF 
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
module GRF(
    input [4:0] ReadAddress1,
    input [4:0] ReadAddress2,
    input [4:0] WriteAddress,
    input [31:0] WriteData,
    input clk,
    input reset,
    input RegWE,
    input [31:0] PC,
    output [31:0] ReadData1,
    output [31:0] ReadData2
    );
    reg [31:0] regs [0:31];
    integer i;

    always @(posedge clk) begin
        if(reset) begin
            for(i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'b0;
            end
        end
        else begin
            if(RegWE && WriteAddress != 5'd0) begin
                regs[WriteAddress] <= WriteData;
                $display("@%h: $%d <= %h", PC, WriteAddress, WriteData);
            end
        end
    end

    assign ReadData1 = (ReadAddress1 == 5'd0) ? 32'b0 : regs[ReadAddress1];
    assign ReadData2 = (ReadAddress2 == 5'd0) ? 32'b0 : regs[ReadAddress2];
endmodule
