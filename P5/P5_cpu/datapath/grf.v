`timescale 1ns / 1ps
module grf(
    input [4:0] readAddress1,
    input [4:0] readAddress2,
    input [4:0] writeAddress,
    input [31:0] writeData,
    input clk,
    input reset,
    input RegWrite,
    input [31:0] pcW,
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
            if(RegWrite && writeAddress != 5'd0) begin
                regs[writeAddress] <= writeData;
                $display("%d@%h: $%d <= %h",$time, pcW, writeAddress, writeData);
            end
        end
    end

    assign readData1 = (readAddress1 == 5'd0) ? 32'b0 :
                       (RegWrite && writeAddress != 5'd0 && writeAddress == readAddress1) ? writeData :
                                                                                    regs[readAddress1];

    assign readData2 = (readAddress2 == 5'd0) ? 32'b0 :
                       (RegWrite && writeAddress != 5'd0 && writeAddress == readAddress2) ? writeData :
                                                                                    regs[readAddress2];

endmodule