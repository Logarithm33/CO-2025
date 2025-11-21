`timescale 1ns / 1ps
module ctrl(
    input [5:0] opcode,
    input [5:0] func,
    output [1:0] RegDst,
    output RegWrite,
    output ALUsrc,
    output MemWrite,
    output MemToReg,
    output Branch,
    output Jump,
    output EXTop,
    output Jrsign,
	output Newsign,
    output [3:0] ALUop,
	output [1:0] TuseRsD,
	output [1:0] TuseRtD,
	output [1:0] TnewD
    );
	 localparam opcode_r = 6'b000000;
    localparam opcode_ori = 6'b001101;
    localparam opcode_lw = 6'b100011;
    localparam opcode_sw = 6'b101011;
    localparam opcode_beq = 6'b000100;
    localparam opcode_lui = 6'b001111;
    localparam opcode_jal = 6'b000011;

    localparam func_add = 6'b100000;
    localparam func_sub = 6'b100010;
    localparam func_jr = 6'b001000;
    localparam func_nop = 6'b000000;

    localparam ALU_add = 4'b0000;
    localparam ALU_sub = 4'b0001;
    localparam ALU_or = 4'b0010;
    localparam ALU_and = 4'b0011;
    localparam ALU_lui = 4'b0100;
	localparam ALU_new = 4'b0101;
	 
	 wire isR = (opcode == opcode_r);
	 wire isAdd = isR && (func == func_add);
	 wire isSub = isR && (func == func_sub);
	 wire isJr = isR && (func == func_jr);
	 wire isNop = isR && (func == 6'b000000);
	 
	 wire isOri = (opcode == opcode_ori);
	 wire isLw = (opcode == opcode_lw);
	 wire isSw = (opcode == opcode_sw);
	 wire isBeq = (opcode == opcode_beq);
	 wire isLui = (opcode == opcode_lui);
	 wire isJal = (opcode == opcode_jal);
	 
	 assign RegDst = (isAdd || isSub) ? 2'b01 :
						  (isOri || isLw || isLui) ? 2'b00 :
						  (isJal) ? 2'b10 :
						  2'b00;
	 assign RegWrite = (isAdd || isSub || isOri || isLw || isLui || isJal);
	 assign ALUsrc = (isOri || isLw || isSw || isLui);
	 assign MemWrite = (isSw);
	 assign MemToReg = (isLw);
	 assign Branch = (isBeq);
	 assign Jump = (isJal || isJr);
	 assign EXTop = (isLw || isSw || isBeq);
	 assign Jrsign = (isJr);
	 assign ALUop = (isAdd || isLw || isSw) ? ALU_add :
	                (isSub || isBeq) ? ALU_sub :
						 (isOri) ? ALU_or :
						 (isLui) ? ALU_lui :
						 ALU_add;
	assign TuseRsD = (isBeq || isJr) ? 2'b00 :
	                 (isAdd || isSub || isOri || isLw || isSw) ? 2'b01 :
					     2'b11;
	assign TuseRtD = (isBeq) ? 2'b00 :
	                 (isAdd || isSub || isSw) ? 2'b01 :
					     2'b11;
	assign TnewD = (isAdd || isSub || isOri || isLui || isJal) ? 2'b01:
	               (isLw) ? 2'b10 :
				   2'b00;
endmodule
