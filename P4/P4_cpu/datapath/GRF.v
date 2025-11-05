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
    input [4:0] readAddress1,
    input [4:0] readAddress2,
    input [4:0] writeAddress,
    input [31:0] writeData,
    input clk,
    input reset,
    input RegWE,
    input [31:0] pc,
    output [31:0] readData1,
    output [31:0] readData2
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
            if(RegWE && writeAddress != 5'd0) begin
                regs[writeAddress] <= writeData;
                $display("@%h: $%d <= %h", pc, writeAddress, writeData);
            end
        end
    end

    assign readData1 = (readAddress1 == 5'd0) ? 32'b0 : regs[readAddress1];
    assign readData2 = (readAddress2 == 5'd0) ? 32'b0 : regs[readAddress2];
endmodule
