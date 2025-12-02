`timescale 1ns / 1ps
module mips(
    input clk,                   
    input reset,                 
    input interrupt,             
    output [31:0] macroscopic_pc, 

    output [31:0] i_inst_addr,    
    input  [31:0] i_inst_rdata,   

    output [31:0] m_data_addr,  
    input  [31:0] m_data_rdata,  
    output [31:0] m_data_wdata,  
    output [3 :0] m_data_byteen,  

    output [31:0] m_int_addr,    
    output [3 :0] m_int_byteen,  

    output [31:0] m_inst_addr,    

    output w_grf_we,              
    output [4 :0] w_grf_addr,    
    output [31:0] w_grf_wdata,  

    output [31:0] w_inst_addr    
);
    wire [31:0] cpu_data_addr;
    wire [31:0] cpu_data_wdata;
    wire [31:0] cpu_data_rdata;
    wire [3:0] cpu_data_byteen;
    wire [5:0] HWInt;

    wire [31:2] TC0_addr;
    wire TC0_we;
    wire [31:0] TC0_Din;
    wire [31:0] TC0_Dout;
    wire TC0_IRQ;

    wire [31:2] TC1_addr;
    wire TC1_we;
    wire [31:0] TC1_Din;
    wire [31:0] TC1_Dout;
    wire TC1_IRQ;

    assign HWInt[0] = TC0_IRQ;
    assign HWInt[1] = TC1_IRQ;
    assign HWInt[2] = interrupt;
    assign HWInt[5:3] = 3'b000;

    cpu u_cpu (
        .clk(clk),
        .reset(reset),
        .i_inst_addr(i_inst_addr),
        .i_inst_rdata(i_inst_rdata),
        
        .cpu_data_rdata(cpu_data_rdata),
        .cpu_data_addr(cpu_data_addr),
        .cpu_data_wdata(cpu_data_wdata),
        .cpu_data_byteen(cpu_data_byteen),

        .m_inst_addr(m_inst_addr),
        .w_grf_we(w_grf_we),
        .w_grf_addr(w_grf_addr),
        .w_grf_wdata(w_grf_wdata),
        .w_inst_addr(w_inst_addr),

        .macroscopic_pc(macroscopic_pc),
        .HWInt(HWInt)
    );

    bridge u_bridge(
        .cpu_data_addr(cpu_data_addr),
        .cpu_data_wdata(cpu_data_wdata),
        .cpu_data_byteen(cpu_data_byteen),
        .cpu_data_rdata(cpu_data_rdata),

        .dm_data_addr(m_data_addr),
        .dm_data_wdata(m_data_wdata),
        .dm_data_byteen(m_data_byteen),
        .dm_data_rdata(m_data_rdata),

        .TC0_addr(TC0_addr),
        .TC0_we(TC0_we),
        .TC0_Din(TC0_Din),
        .TC0_Dout(TC0_Dout),

        .TC1_addr(TC1_addr),
        .TC1_we(TC1_we),
        .TC1_Din(TC1_Din),
        .TC1_Dout(TC1_Dout),

        .m_int_addr(m_int_addr),
        .m_int_byteen(m_int_byteen)
    );

    TC u_TC0 (
        .clk(clk),
        .reset(reset),
        .Addr(TC0_addr),
        .WE(TC0_we),
        .Din(TC0_Din),
        .Dout(TC0_Dout),
        .IRQ(TC0_IRQ)
    );

    TC u_TC1 (
        .clk(clk),
        .reset(reset),
        .Addr(TC1_addr),
        .WE(TC1_we),
        .Din(TC1_Din),
        .Dout(TC1_Dout),
        .IRQ(TC1_IRQ)
    );
endmodule