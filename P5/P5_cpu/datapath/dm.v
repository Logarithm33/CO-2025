`timescale 1ns / 1ps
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
                $display("%d@%h: *%h <= %h",$time, pcM, addressM, writeDataM);
            end
        end
    end
    assign readDataM = dmem[dmAddress];

endmodule