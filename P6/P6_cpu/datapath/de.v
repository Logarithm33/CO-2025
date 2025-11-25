`timescale 1ns / 1ps
module de(
    input [1:0] addressM,
    input [31:0] rawReadDataM,
    input [2:0] LoadTypeM,
    output reg [31:0] readDataM
    );
always @(*) begin
    case(LoadTypeM)
        3'b000: readDataM = rawReadDataM;
        3'b001: begin
            case(addressM)
                2'b00: readDataM = {24'b0,rawReadDataM[7:0]};
                2'b01: readDataM = {24'b0,rawReadDataM[15:8]};
                2'b10: readDataM = {24'b0,rawReadDataM[23:16]};
                2'b11: readDataM = {24'b0,rawReadDataM[31:24]};
            endcase
        end
        3'b010: begin
            case(addressM)
                2'b00: readDataM = {{24{rawReadDataM[7]}},rawReadDataM[7:0]};
                2'b01: readDataM = {{24{rawReadDataM[15]}},rawReadDataM[15:8]};
                2'b10: readDataM = {{24{rawReadDataM[23]}},rawReadDataM[23:16]};
                2'b11: readDataM = {{24{rawReadDataM[31]}},rawReadDataM[31:24]};
            endcase
        end
        3'b011: begin
            if (addressM[1]) begin
                readDataM = {16'b0,rawReadDataM[31:16]};
            end
            else begin
                readDataM = {16'b0,rawReadDataM[15:0]};
            end
        end
        3'b100: begin
            if (addressM[1]) begin
                readDataM = {{16{rawReadDataM[31]}},rawReadDataM[31:16]};
            end
            else begin
                readDataM = {{16{rawReadDataM[15]}},rawReadDataM[15:0]};
            end
        end
        default: readDataM = rawReadDataM;
    endcase
end
endmodule