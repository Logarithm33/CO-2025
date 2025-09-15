`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    20:42:49 09/11/2025 
// Design Name: 
// Module Name:    timer 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
`define CLOSEMODE 2'b00
`define SETMODE 2'b01
`define OPENMODE 2'b10
`define CLOSETIME 8'b11111111
`define SETTIME 8'b0
module timer(
    input clk,
    input reset,
    input on,
    input off,
    input ok,
    input mode,
    input [7:0] value,
    output [7:0] out
    );
    reg [7:0] timer;
    reg [1:0] status;
    reg [1:0] countDown;
    reg setSign;
    reg timerMode;
    reg [7:0] currentValue;

assign out = timer;

task RESET; 
begin
    timer <= `CLOSETIME;
    status <= `CLOSEMODE;
    countDown <= 2'b10;
    currentValue <= 8'b0;
    setSign <= 1'b0;
end
endtask
always @(posedge reset) begin
    RESET;
end;

always @(posedge clk) begin
    if(status == `CLOSEMODE) begin
        if(off && countDown == 2'b00) RESET;
        else if(countDown == 2'b10 && on) begin
            countDown <= 2'b01;
        end
        else if(countDown == 2'b01) begin
            countDown <= 2'b00;
        end
        else if(countDown == 2'b00) begin
            status <= `SETMODE;
            timer <= `SETTIME;
            countDown <= 2'b10;
        end
    end
    else if(status == `SETMODE) begin
        if(off) RESET;
        else if(ok) begin
            timerMode <= mode;
            currentValue <= value;
            setSign <= 1'b1;
        end
        else if(setSign) begin
            status <= `OPENMODE;
            timer <= currentValue;
            setSign <= 1'b0;
        end
    end
    else begin
        if(off) RESET;
        else if(timer != 8'b0) timer <= timer - 1'b1;
        else if(timerMode == 1'b1) timer <= currentValue;
        else RESET;
    end
end

endmodule
