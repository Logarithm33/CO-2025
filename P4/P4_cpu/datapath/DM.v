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
    input [31:0] address,
    input [31:0] writeData,
    input [31:0] pc,
    input clk,
    input reset,
    input DMWE,
    output [31:0] readData
    );
    reg [31:0] dmem [0:3071];
    integer i;

    wire [11:0] dmAddress = address[13:2];

    always @(posedge clk) begin
        if(reset) begin
            for(i = 0; i < 3072; i = i + 1)  dmem[i] <= 32'b0;
        end
        else begin
            if(DMWE) begin
                dmem[dmAddress] <= writeData;
                $display("@%h: *%h <= %h", pc, address, writeData);
            end
        end
    end
    assign readData = dmem[dmAddress];

endmodule
