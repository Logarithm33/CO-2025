`timescale 1ns / 1ps
module ctrl(
    input [5:0] opcode,
    input [5:0] func,
	input [4:0] rs,

    output [1:0] RegDst,
    output RegWrite,
    output ALUsrc,
    output MemToReg,
    output Branch,
    output Jump,
    output EXTop,
    output Jrsign,
	output Newsign,

	output [1:0] ResultSign,
	output [1:0] StoreType,
	output [2:0] LoadType,
	output [1:0] BranchType,
    output [3:0] ALUop,

	output [2:0] MDop,
	output MDStart,
	output MDSign,
	output HIWe,
	output LOWe,

	output Cp0Write,
	output Mfc0,
	output Syscall,
	output Eret,
	output OverflowEn,
	output RI,

	output [1:0] TuseRsD,
	output [1:0] TuseRtD,
	output [1:0] TnewD
    );
parameter opcode_r = 6'b000000;
parameter opcode_ori = 6'b001101;
parameter opcode_lw = 6'b100011;
parameter opcode_sw = 6'b101011;
parameter opcode_beq = 6'b000100;
parameter opcode_bne = 6'b000101;
parameter opcode_lui = 6'b001111;
parameter opcode_jal = 6'b000011;
parameter opcode_addi = 6'b001000;
parameter opcode_andi = 6'b001100;
parameter opcode_lb = 6'b100000;
parameter opcode_lh = 6'b100001;
parameter opcode_sb = 6'b101000;
parameter opcode_sh = 6'b101001;

parameter func_add = 6'b100000;
parameter func_sub = 6'b100010;
parameter func_jr = 6'b001000;
parameter func_and = 6'b100100;
parameter func_or = 6'b100101;
parameter func_slt = 6'b101010;
parameter func_sltu = 6'b101011;
parameter func_nop = 6'b000000;

parameter func_mult = 6'b011000;
parameter func_multu = 6'b011001;
parameter func_div = 6'b011010;
parameter func_divu = 6'b011011;
parameter func_mfhi = 6'b010000;
parameter func_mflo = 6'b010010;
parameter func_mthi = 6'b010001;
parameter func_mtlo = 6'b010011;
parameter func_syscall = 6'b001100;

parameter opcode_cp0 = 6'b010000;
parameter func_eret = 6'b011000;
parameter rs_mfc0 = 5'b00000;
parameter rs_mtc0 = 5'b00100;

parameter ALU_add = 4'b0000;
parameter ALU_sub = 4'b0001;
parameter ALU_or = 4'b0010;
parameter ALU_and = 4'b0011;
parameter ALU_lui = 4'b0100;
parameter ALU_slt = 4'b0101;
parameter ALU_sltu = 4'b0110;

parameter branch_beq = 2'b00;
parameter branch_bne = 2'b01;

parameter MD_mult = 2'b00;
parameter MD_multu = 2'b01;
parameter MD_div = 2'b10;
parameter MD_divu = 2'b11;

	wire isR = (opcode == opcode_r);
	wire isAdd = isR && (func == func_add);
	wire isSub = isR && (func == func_sub);
	wire isJr = isR && (func == func_jr);
	wire isNop = isR && (func == func_nop);
	wire isAnd = isR && (func == func_and);
	wire isOr = isR && (func == func_or);
	wire isSlt = isR && (func == func_slt);
	wire isSltu = isR && (func == func_sltu);
	
	wire isAndi = (opcode == opcode_andi);
	wire isAddi = (opcode == opcode_addi);
	wire isOri = (opcode == opcode_ori);
	wire isLw = (opcode == opcode_lw);
	wire isSw = (opcode == opcode_sw);
	wire isBeq = (opcode == opcode_beq);
	wire isBne = (opcode == opcode_bne);
	wire isLui = (opcode == opcode_lui);
	wire isJal = (opcode == opcode_jal);
	wire isLb = (opcode == opcode_lb);
	wire isLh = (opcode == opcode_lh);
	wire isSb = (opcode == opcode_sb);
	wire isSh = (opcode == opcode_sh);
	 
	wire isMult  = isR && (func == func_mult );  
	wire isMultu = isR && (func == func_multu);  
	wire isDiv   = isR && (func == func_div  ); 
	wire isDivu  = isR && (func == func_divu ); 

	wire isMfhi  = isR && (func == func_mfhi );  
	wire isMflo  = isR && (func == func_mflo ); 
	wire isMthi  = isR && (func == func_mthi );
	wire isMtlo  = isR && (func == func_mtlo );

	assign Syscall = isR && (func == func_syscall);
	wire isCp0 = (opcode == opcode_cp0);
	assign Eret = isCp0 && (func == func_eret);
	assign Mfc0 = isCp0 && (rs == rs_mfc0);
	wire Mtc0 = isCp0 && (rs == rs_mtc0); 

	wire isCal_r = (isAdd | isSub | isAnd | isOr | isSlt | isSltu);
	wire isCal_i = (isAddi | isAndi | isOri | isLui);
	wire isCal_md = (isMult | isMultu | isDiv | isDivu);
	wire isMove_md = (isMfhi | isMflo | isMthi | isMtlo);
	wire isMd = isCal_md | isMove_md;

	wire isLoad = (isLw | isLb | isLh);
	wire isStore = (isSw | isSb | isSh);
	wire isBranch = (isBeq | isBne);

	assign RegDst = (isCal_r | isMfhi | isMflo) ? 2'b01 :
					(isJal) ? 2'b10 :
					2'b00;
	assign RegWrite = (isCal_r | isCal_i | isJal | isLoad | isMfhi | isMflo | Mfc0);
	assign ALUsrc = (isCal_i | isLoad | isStore);
	assign MemToReg = (isLoad);
	assign Branch = (isBranch);
	assign Jump = (isJal | isJr);
	assign EXTop = (isLoad | isStore | isBranch| isAddi);
	assign Jrsign = (isJr);
	assign ALUop = (isAdd | isLoad | isStore | isAddi) ? ALU_add :
	                (isSub) ? ALU_sub :
					(isOri | isOr) ? ALU_or :
					(isAnd | isAndi) ? ALU_and :
					(isLui) ? ALU_lui :
					(isSlt) ? ALU_slt :
					(isSltu) ? ALU_sltu :
					ALU_add;
	assign Newsign = 1'b0;
	assign ResultSign = isMfhi ? 2'b01 :
	                    isMflo ? 2'b10 :
						isJal ? 2'b11 :
						2'b00;
	assign MDop = (isMult) ? 3'b000 :
	              (isMultu) ? 3'b001 :
				  (isDiv) ? 3'b010 :
				  (isDivu) ? 3'b011 :
				  3'b000;
	assign MDStart = isCal_md;
	assign MDSign = isMd;
	assign HIWe = isMthi;
	assign LOWe = isMtlo;
	assign BranchType = (isBeq) ? branch_beq :
	                    (isBne) ? branch_bne :
						2'b10;
	assign StoreType = (isSw) ? 2'b01 : 
	                   (isSh) ? 2'b10 :
					   (isSb) ? 2'b11 :
					   2'b00;
	assign LoadType = (isLh) ? 3'b100 :
					  (isLb) ? 3'b010 :
					  3'b000;
	assign Cp0Write = Mtc0;
	assign OverflowEn = isAdd | isAddi | isSub;
	assign TuseRsD = (isJr | isBranch) ? 2'b00 :
	                 (isAddi | isAndi | isCal_r | isOri | isLoad | isStore | isCal_md | isMthi | isMtlo) ? 2'b01 :
					 2'b11;
	assign TuseRtD = (isBranch) ? 2'b00 :
	                 (isCal_r | isStore | isCal_md) ? 2'b01 :
					 (Mtc0) ? 2'b10 :
					 2'b11;
	assign TnewD = (isCal_i | isCal_r | isJal | isMfhi | isMflo) ? 2'b01:
	               (isLoad | Mfc0) ? 2'b10 :
				   2'b00;
	assign RI = ~(isNop | isAdd | isSub | isAnd | isOr | isSlt | isSltu | 
	              isAddi | isAndi | isOri | isLui |
                  isLw | isLb | isLh | isSw | isSb | isSh |
                  isMult | isMultu | isDiv | isDivu |
                  isMfhi | isMflo | isMthi | isMtlo |
                  isBeq | isBne | isJr | isJal |
                  Syscall | Mfc0 | Mtc0 | Eret);
endmodule
