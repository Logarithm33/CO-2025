`timescale 1ns / 1ps
module npc(
    input [31:0] pcPlus4F,
    input BranchE,
    input JumpE,
    input JrsignE,
    input EqualE,
    input [31:0] branchTargetE,
    input [31:0] jumpTargetE,
    input [31:0] jrTargetE,
    output [31:0] pcNextF
    );
	 reg [31:0] nextPC;
	 
	 always @(*) begin
		if(JumpE) begin
			if(JrsignE) nextPC = jrTargetE;
			else nextPC = jumpTargetE;
		end
		else if(EqualE && BranchE) nextPC = branchTargetE;
		else nextPC = pcPlus4F;
	 end
	 assign pcNextF = nextPC;
endmodule
