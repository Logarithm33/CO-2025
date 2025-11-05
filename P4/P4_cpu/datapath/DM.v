`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:32:55 11/05/2025 
// Design Name: 
// Module Name:    DM 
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
module DM(
    input [31:0] Address,
    input [31:0] WriteData,
    input [31:0] pc,
    input clk,
    input reset,
    input DMWE,
    output [31:0] ReadData
    );
    reg [31:0] dmem [0:3071];
    integer i;

    wire [11:0] dmAddress = Address[13:2];

    always @(posedge clk) begin
        if(reset) begin
            for(i = 0; i < 3072; i = i + 1)  dmem[i] <= 32'b0;
        end
        else begin
            if(DMWE) begin
                dmem[dmAddress] <= WriteData;
                $display("@%h: *%h <= %h", pc, Address, WriteData);
            end
        end
    end
    assign ReadData = dmem[dmAddress];

endmodule
