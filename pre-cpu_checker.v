`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:53:46 09/21/2025 
// Design Name: 
// Module Name:    cpu_checker_1 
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
module cpu_checker(
    input clk,
    input reset,
    input [7:0] char,
    output [1:0] format_type
    );
	reg [5:0] status;
    reg mode;
assign format_type = (status != 40) ? 2'b00 :
                     (mode) ? 2'b10 :
                     2'b01;
always @(posedge clk) begin
	if(reset) status <= 0;
    else begin
        case (status)
            0: if(char == "^") status <= 1;
            1: begin 
                if(char >= "1" && char <= "9") status <= 2;
                else status <= 0;
            end
            2,3,4: begin
                if(char >= "0" && char <= "9") status <= status + 1;
                else if(char == "@") status <= 6;
                else status <= 0;
            end
            5: begin
                if(char == "@") status <= 6;
                else status <= 0;
            end
            6,7,8,9,10,11,12,13: begin
                if((char >= "0" && char <= "9") || (char >= "a" && char <= "f")) status <= status + 1;
                else status <= 0;
            end
            14: begin
                if(char == ":") status <= 15;
                else status <= 0;
            end
            15: begin
                if(char == " ") status <= 15;
                else if(char == "$") begin
                    status <= 16;
                    mode <= 0;
                end
                else if(char == "*") begin
                    status <= 31;
                    mode <= 1;
                end
                else status <= 0;
            end
            16: begin 
                if(char >= "1" && char <= "9") status <= 17;
                else status <= 0;
            end
            17,18,19: begin
                if(char >= "0" && char <= "9") status <= status + 1;
                else if(char == " ") status <= 20;
                else if(char == "<") status <= 21;
                else status <= 0;
            end
            20: begin
                if(char == " ") status <= 20;
                else if(char == "<") status <= 21;
                else status <= 0;
            end
            21: begin
                if(char == "=") status <= 22;
                else status <= 0;
            end
            22: begin
                if(char == " ") status <= 22;
                else if((char >= "0" && char <= "9") || (char >= "a" && char <= "f")) status <= 23;
                else status <= 0;
            end
            23,24,25,26,27,28,29: begin
                if((char >= "0" && char <= "9") || (char >= "a" && char <= "f")) status <= status + 1;
                else status <= 0;
            end
            30: begin
                if(char == "#") status <= 40;
                else status <= 0;
            end
            31,32,33,34,35,36,37,38: begin
                if((char >= "0" && char <= "9") || (char >= "a" && char <= "f")) status <= status + 1;
                else status <= 0;
            end
            39: begin
                if(char == " ") status <= 39;
                else if(char == "<") status <= 21;
                else status <= 0;
            end
            40: begin
                status <= 0;
            end
            default: status <= 0;
        endcase
    end
end
	


endmodule
