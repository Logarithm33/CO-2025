`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:21:11 11/05/2025 
// Design Name: 
// Module Name:    IFU 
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
module IFU(
    input reset,
    input clk,
    input [31:0] nextPC,
    output [31:0] currentPC,
    output [31:0] instr
    );
    reg [31:0] pc;
    reg [31:0] imem [0:4095];
    localparam initialPC = 32'h0000_3000;
    initial begin
        $readmemh("code.txt",imem);
    end

    always @(posedge clk) begin
        if(reset) pc <= initialPC;
        else pc <= nextPC;
    end

    assign currentPC = pc;
    wire [31:0] pcOffset = pc - initialPC;
    wire [11:0] imAddress = pcOffset[13:2];
    assign instr = imem[imAddress];
endmodule
