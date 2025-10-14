`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    14:23:11 09/20/2025 
// Design Name: 
// Module Name:    pre-timer 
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
reg [2:0] status;
reg currentMode;
reg [7:0] currentValue;
assign out = (status <= 2)? 8'b11111111:
             (status <= 4)? 8'b00000000:
             timer;
always @(posedge clk or posedge reset) begin
	if(reset) begin
		status <= 0;
	end
	else begin
        case (status)
            0: status <= (on)? 1 : 0;
            1: status <= 2;
            2: status <= (off)? 0 : 3;
            3: begin
                status <= (off)? 0 :
                          (ok)?  4 :
                                 3;
                currentMode <= mode;
                currentValue <= value;
            end
            4: begin
                status <= (off) ? 0 : 5;
                timer <= currentValue;
            end
            5: begin
                if(off) status <= 0;
                else if(timer != 0) begin
                    timer <= timer - 1;
                end
                else if(currentMode == 1) begin
                    timer <= currentValue;
                end
                else status <= 0;
            end
        endcase
    end
end
endmodule
