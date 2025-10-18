`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:33:14 10/14/2025 
// Design Name: 
// Module Name:    P1_L1_BlockChecker 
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
module BlockChecker(
    input clk,
    input reset,
    input [7:0] in,
    output result
    );
	reg [3:0] status;
	reg [31:0] counter;
    wire [7:0] char;
    assign char = (in >= "A" && in <= "Z") ? in - "A" + "a" : in;
    always @(posedge clk) begin
        if(reset) begin
            counter <= 32'b0;
            status <= 4'b0001;
        end
        else begin
            case(status) 
                4'b0: begin
                    status <= 4'b0;
                end
                4'b0001: begin
                    if(counter[31] == 1) status <= 4'b0;
                    else begin
                        if(char == " ") status <= 4'b0001;
                        else if(char == "b") status <= 4'b0010;
                        else if(char == "e") status <= 4'b0111;
                        else status <= 4'b1010;
                    end
                end
                4'b0010: begin
                    if(char == "e") status <= 4'b0011;
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b0011: begin
                    if(char == "g") status <= 4'b0100;
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b0100: begin
                    if(char == "i") status <= 4'b0101;
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b0101: begin
                    if(char == "n") begin
                        counter <= counter + 32'b1;
                        status <= 4'b0110;
                    end
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b0110: begin
                    if(char == " ") status <= 4'b0001;
                    else begin
                        status <= 4'b1010;
                        counter <= counter - 32'b1;
                    end
                end
                4'b0111: begin
                    if(char == "n") status <= 4'b1000;
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b1000: begin
                    if(char == "d") begin
                        counter <= counter - 32'b1;
                        status <= 4'b1001;
                    end
                    else if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                4'b1001: begin
                    if(char == " ") status <= 4'b0001;
                    else begin
                        status <= 4'b1010;
                        counter <= counter + 32'b1;
                    end
                end
                4'b1010: begin
                    if(char == " ") status <= 4'b0001;
                    else status <= 4'b1010;
                end
                default: status <= 4'b0;
            endcase
        end
    end
    assign result = (counter == 32'b0) ? 1'b1: 1'b0;
endmodule
