`timescale 1ns / 1ps
module be(
    input [1:0] addressM,
    input [31:0] originDataM,
    input [1:0] StoreTypeM,
    output reg [31:0] writeDataM,
    output reg [3:0] ByteEn
    );
always @(*) begin
    case(StoreTypeM) 
        2'b01: begin
            ByteEn = 4'b1111;
            writeDataM = originDataM;
        end
        2'b10: begin
            if(addressM[1]) begin
                ByteEn = 4'b1100;
                writeDataM = {originDataM[15:0],16'b0};
            end
            else begin
                ByteEn = 4'b0011;
                writeDataM = {16'b0,originDataM[15:0]};
            end
        end
        2'b11: begin
            case(addressM)
                2'b00 : begin
                    ByteEn = 4'b0001;
                    writeDataM = {24'b0,originDataM[7:0]};
                end
                2'b01 : begin
                    ByteEn = 4'b0010;
                    writeDataM = {16'b0,originDataM[7:0],8'b0};
                end
                2'b10 : begin
                    ByteEn = 4'b0100;
                    writeDataM = {8'b0,originDataM[7:0],16'b0};
                end
                2'b11 : begin
                    ByteEn = 4'b1000;
                    writeDataM = {originDataM[7:0],24'b0};
                end
            endcase
        end
        default: begin
            ByteEn = 4'b0000;
            writeDataM = 32'h0000_0000;
        end
    endcase

end
endmodule