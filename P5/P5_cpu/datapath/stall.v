`timescale 1ns / 1ps
module stall(
    input [5:0] opcodeD,
    input [5:0] funcD,
    input [4:0] rsD,
    input [4:0] rtD,
    input [4:0] rsE,
    input [4:0] rtE,

    input MemToRegE,
    input RegWriteE,
    input [4:0] writeRegE,

    input MemToRegM,
    input RegWriteM,
    input [4:0] writeRegM,

    output PCWrite,
    output IFIDWrite,
    output IDEXReset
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
	 
	 wire isR = (opcodeD == opcode_r);
	 wire isAdd = isR && (funcD == func_add);
	 wire isSub = isR && (funcD == func_sub);
	 wire isJr = isR && (funcD == func_jr);
	 wire isNop = isR && (funcD == 6'b000000);
	 
	 wire isOri = (opcodeD == opcode_ori);
	 wire isLw = (opcodeD == opcode_lw);
	 wire isSw = (opcodeD == opcode_sw);
	 wire isBeq = (opcodeD == opcode_beq);
	 wire isLui = (opcodeD == opcode_lui);
	 wire isJal = (opcodeD == opcode_jal);
	 
	 wire useRsD = (isAdd || isSub || isJr || isOri || isLw || isSw || isBeq);
	 wire useRtD = (isAdd || isSub || isSw || isBeq);
	 
	 wire lwStall;
	 assign lwStall = (MemToRegE && (rtE != 5'd0) && ((useRsD && (rsD == rtE)) || (useRtD && (rtD == rtE))));
	 
     wire branchStall;
     assign branchStall = (isBeq || isJr) && RegWriteE && (writeRegE != 5'd0) && ((useRsD && (rsD == writeRegE)) || (useRtD && (rtD == writeRegE)));

     wire exbranchStall;
     assign exbranchStall = (isBeq || isJr) && MemToRegM && RegWriteM && (writeRegM != 5'd0) && ((useRsD && (rsD == writeRegM)) || (useRtD && (rtD == writeRegM)));
     wire stallAll = lwStall || branchStall || exbranchStall;
	 assign PCWrite = ~stallAll;
	 assign IFIDWrite = ~stallAll;
	 assign IDEXReset = stallAll;

endmodule
