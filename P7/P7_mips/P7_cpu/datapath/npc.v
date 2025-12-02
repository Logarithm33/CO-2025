`timescale 1ns / 1ps
module npc(
    input [31:0] pcPlus4F,
    input BranchD,
    input JumpD,
    input JrsignD,
    input EqualD,
    input [31:0] branchTargetD,
    input [31:0] jumpTargetD,
    input [31:0] jrTargetD,
    output [31:0] pcNextF
    );
	 reg [31:0] nextPC;
	 
	 always @(*) begin
		if(JumpD) begin
			if(JrsignD) nextPC = jrTargetD;
			else nextPC = jumpTargetD;
		end
		else if(EqualD && BranchD) nextPC = branchTargetD;
		else nextPC = pcPlus4F;
	 end
	 assign pcNextF = nextPC;
endmodule
