`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    20:48:11 09/10/2025 
// Design Name: 
// Module Name:    code 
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
module code(
    input Clk,
    input Reset,
    input Slt,
    input En,
    output [63:0] Output0,
    output [63:0] Output1
    );
reg [2:0] counttime;
reg [63:0] count0;
reg [63:0] count1;

assign Output0 = count0;
assign Output1 = count1;
always@(posedge Clk) begin
	if(Reset) begin
        count0 <= 64'b0;
        count1 <= 64'b0;
        counttime <= 3'b0;
   end
   else if(En) begin
        if(!Slt) count0 <= count0 + 64'b1;
        else begin
            counttime <= counttime + 3'b1;
            if(counttime == 3) begin
                count1 <=  count1 + 64'b1;
                counttime <= 3'b0;
            end
        end
    end
end	 
endmodule
