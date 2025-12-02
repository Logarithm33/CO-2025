`timescale 1ns / 1ps
module bridge(
        input [31:0] cpu_data_addr,
        input [31:0] cpu_data_wdata,
        input [3:0] cpu_data_byteen,
        output [31:0] cpu_data_rdata,

        output [31:0] dm_data_addr,
        output [31:0] dm_data_wdata,
        output [3:0] dm_data_byteen,
        input [31:0] dm_data_rdata,

        output [31:2] TC0_addr,
        output TC0_we,
        output [31:0] TC0_Din,
        input [31:0] TC0_Dcout,

        output [31:2] TC1_addr,
        output TC1_we,
        output [31:0] TC1_Din,
        input [31:0] TC1_Dcout,

        output [31:0] m_int_addr,
        output [3:0] m_int_byteen
    );

    localparam [31:0] DM_START = 32'h0000_0000;
    localparam [31:0] DM_END = 32'h0000_2FFF;
    localparam [31:0] TC0_BASE = 32'h0000_7F00;
    localparam [31:0] TC1_BASE = 32'h0000_7F10;
    localparam [31:0] INT_BASE = 32'h0000_7F20;

    wire hitDM = (cpu_data_addr >= DM_START) && (cpu_data_addr <= DM_END);
    wire hitTC0 = (cpu_data_addr[31:4] == TC0_BASE[31:4]);
    wire hitTC1 = (cpu_data_addr[31:4] == TC1_BASE[31:4]);
    wire hitINT = (cpu_data_addr[31:4] == INT_BASE[31:4]);

    assign dm_data_addr = cpu_data_addr;
    assign dm_data_byteen = hitDM ? cpu_data_byteen : 4'b0000;
    assign dm_data_wdata = cpu_data_wdata;

    assign TC0_addr = cpu_data_addr[31:2];
    assign TC0_Din  = cpu_data_wdata;
    assign TC0_we   = (|cpu_data_byteen) & hitTC0;

    assign TC1_addr = cpu_data_addr[31:2];
    assign TC1_Din  = cpu_data_wdata;
    assign TC1_we   = (|cpu_data_byteen)& hitTC1;

    assign m_int_addr = hitINT ? cpu_data_addr : 32'b0;
    assign m_int_byteen = hitINT ? cpu_data_byteen : 4'b0000;

    assign cpu_data_rdata = hitDM ? dm_data_rdata :
                            hitTC0 ? TC0_Dcout :
                            hitTC1 ? TC1_Dcout : 32'b0;
endmodule