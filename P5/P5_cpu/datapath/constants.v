`timescale 1ns / 1ps
`define PC_RESET      32'h0000_3000

`define ALU_add       4'b0000
`define ALU_sub       4'b0001
`define ALU_or        4'b0010
`define ALU_and       4'b0011
`define ALU_lui       4'b0100
`define ALU_new       4'b0101

`define RegDstRt      2'b00
`define RegDstRd      2'b01
`define RegDst31      2'b10

`define opcode_r      6'b000000
`define opcode_ori    6'b001101
`define opcode_lw     6'b100011
`define opcode_sw     6'b101011
`define opcode_beq    6'b000100
`define opcode_lui    6'b001111
`define opcode_jal    6'b000011

`define func_add      6'b100000
`define func_sub      6'b100010
`define func_jr       6'b001000
`define func_no      6'b000000

`define forward_none  2'b00
`define forward_M     2'b01
`define forward_W     2'b10

`define Reg0          5'd0
`define Reg31         5'd31