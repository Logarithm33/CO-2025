`timescale 1ns / 1ps
module alu(
    input [31:0] A,
    input [31:0] B,
    input [3:0] ALUop,
    output [31:0] result,
    output Overflow
    );
parameter ALU_add = 4'b0000;
parameter ALU_sub = 4'b0001;
parameter ALU_or = 4'b0010;
parameter ALU_and = 4'b0011;
parameter ALU_lui = 4'b0100;
parameter ALU_slt = 4'b0101;
parameter ALU_sltu = 4'b0110;

    reg [31:0] regResult;
    reg ov;
    wire [32:0] exA = {A[31],A};
    wire [32:0] exB = {B[31],B};
    wire [32:0] exAdd = exA + exB;
    wire [32:0] exSub = exA - exB;

    always @(*) begin
        regResult = 32'b0;
        ov = 1'b0;
        case(ALUop)
            ALU_add: begin
                regResult = exAdd[31:0];
                ov = (exAdd[32] != exAdd[31]);
            end
            ALU_sub: begin
                regResult = exSub[31:0];
                ov = (exSub[32] != exSub[31]);
            end
            ALU_or: regResult = A | B;
            ALU_and: regResult = A & B;
            ALU_lui: regResult = { B[15:0], 16'h0000 };
            ALU_slt: regResult = ($signed(A) < $signed(B)) ? 32'h0000_0001 : 32'h0000_0000;
            ALU_sltu: regResult = (A < B) ? 32'h0000_0001 : 32'h0000_0000;
            default: regResult = 32'h0000_0000;
        endcase
    end
    assign result = regResult;
    assign Overflow = ov;
endmodule

