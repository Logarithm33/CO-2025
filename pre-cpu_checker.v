`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:24:31 09/13/2025 
// Design Name: 
// Module Name:    cpu_checker 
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
    reg [3:0] status;
    reg [1:0] decimalCount;
    reg [3:0] hexaCount;
    reg [1:0] mode;

task RESET;
begin
    status <= 4'b0000;
    decimalCount <= 2'b11;
    hexaCount <= 4'b1000;
    mode <= 2'b00;
end
endtask

assign format_type = (status == 4'b1011) ? mode : 2'b00;
always @(posedge clk) begin
    if(reset) begin
        RESET;
    end
    else begin
        case (status)
            4'b0000: begin
                if(char == "^") begin
                    status <= 4'b0001;
                    mode <= 2'b00;
                end
                else RESET;
            end
            4'b0001: begin
                if(char >= "1" && char <= "9") status <= 4'b0010;
                else RESET;
            end
            4'b0010: begin
                if(char >= "0" && char <= "9" && decimalCount!=0) begin
                    status <= 4'b0010;
                    decimalCount <= decimalCount - 2'b01;
                end
                else if(char == "@") begin
                    status <= 4'b0011;
                    decimalCount <= 2'b11;
                end
                else RESET;
            end
            4'b0011: begin
                if(((char >= "0" && char <= "9") || (char >="a" && char <= "f")) && hexaCount != 4'b0000) begin
                    status <= 4'b0011;
                    hexaCount <= hexaCount - 4'b0001;
                end
                else if(char == ":" && hexaCount == 4'b0000) begin
                    status <= 4'b0100;
                    hexaCount <= 4'b1000;
                end
                else RESET;
            end
            4'b0100: begin
                if(char == " ") status <= 4'b0100;
                else if(char == "$") status <= 4'b0101;
                else if(char == "*") status <= 4'b1100;
                else RESET;
            end
            4'b0101: begin
                mode <= 2'b01;
                if(char >= "1" && char <= "9") status <= 4'b0110;
                else RESET;
            end
            4'b0110: begin
                if(char >= "0" && char <= "9" && decimalCount!=0) begin
                    status <= 4'b0110;
                    decimalCount <= decimalCount - 2'b01;
                end
                else if(char == " ") begin
                    status <= 4'b0111;
                    decimalCount <= 2'b11;
                end
                else RESET;
            end
            4'b0111: begin
                if(char == " ") status <= 4'b0111;
                else if(char == "<") status <= 4'b1000;
                else RESET;
            end
            4'b1000: begin
                if(char == "=") status <= 4'b1001;
                else RESET;
            end
            4'b1001: begin
                if(char == " ") status <= 4'b1001;
                else if(((char >= "0" && char <= "9") || (char >="a" && char <= "f"))) begin
                    hexaCount <= hexaCount - 4'b0001;
                    status <= 4'b1010;
                end
                else RESET;
            end
            4'b1010: begin
                if(((char >= "0" && char <= "9") || (char >="a" && char <= "f")) && hexaCount != 4'b0000) begin
                    status <= 4'b1010;
                    hexaCount <= hexaCount -4'b0001;
                end
                else if(hexaCount == 4'b0000 && char == "#") begin
                    hexaCount <= 4'b1000;
                    status <= 4'b1011;
                end
                else RESET;
            end
            4'b1011: begin
                RESET;
            end
            4'b1100: begin
                mode <= 2'b10;
                if(char >= "1" && char <= "9") status <= 4'b1101;
                else RESET;
            end
            4'b1101: begin
                if(char >= "0" && char <= "9" && decimalCount!=0) begin
                    status <= 4'b1101;
                    decimalCount <= decimalCount - 2'b01;
                end
                else if(char == " ") begin
                    status <= 4'b0111;
                    decimalCount <= 2'b11;
                end
                else RESET;
            end
            default: begin
					RESET;
		    end
        endcase
    end
end
endmodule
