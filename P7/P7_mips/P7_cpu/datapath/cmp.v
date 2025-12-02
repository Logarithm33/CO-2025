`timescale 1ns / 1ps
module cmp(
    input [31:0] cmpSrc1D,
    input [31:0] cmpSrc2D,
    input [1:0] BranchTypeD,
    output BranchConditionD
    );
parameter branch_beq = 2'b00;
parameter branch_bne = 2'b01;
assign BranchConditionD = (BranchTypeD == branch_beq) ? (cmpSrc1D == cmpSrc2D) :
                          (BranchTypeD == branch_bne) ? (cmpSrc1D != cmpSrc2D) :
                           1'b0;

endmodule