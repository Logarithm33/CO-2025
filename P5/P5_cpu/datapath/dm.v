`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    21:56:25 11/14/2025 
// Design Name: 
// Module Name:    dm 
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
module dm(
    input [31:0] addressM,
    input [31:0] writeDataM,
    input [31:0] pcM,
    input clk,
    input reset,
    input MemWriteM,
    output [31:0] readDataM
    );
    reg [31:0] dmem [0:3071];
    integer i;

    wire [11:0] dmAddress = addressM[13:2];

    always @(posedge clk) begin
        if(reset) begin
            for(i = 0; i < 3072; i = i + 1)  dmem[i] <= 32'b0;
        end
        else begin
            if(MemWriteM) begin
                dmem[dmAddress] <= writeDataM;
                $display("@%h: *%h <= %h", pcM, addressM, writeDataM);
            end
        end
    end
    assign readDataM = dmem[dmAddress];

endmodule