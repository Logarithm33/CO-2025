`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:00:46 10/21/2025 
// Design Name: 
// Module Name:    P1_json 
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
module json(
    input clk,
    input reset,
    input [7:0] char,
    output [7:0] cur_num,
    output [7:0] max_num
    );
reg [7:0] curreg;
reg [7:0] maxreg;
reg [3:0] status;
reg [7:0] counter;
assign cur_num = curreg;
assign max_num = maxreg;
always@(posedge clk or posedge reset) begin
	if(reset) begin
		curreg <= 8'b0;
		maxreg <= 8'b0;
		status <= 3'b0;
		counter <= 8'b1;
	end
	else begin
		case(status) 
			4'b0000: begin
				if(char == "{") status <= 4'b0001;
				else status <= 4'b0000;
			end
			4'b0001: begin
				if(char == 8'h22) status <= 4'b0010;
				else if(char == "}") begin
					curreg <= 8'b0;
					maxreg <= maxreg;
					counter <= 8'b1;
					status <= 4'b0000;
				end
				else status <= 4'b0001;
			end
			4'b0010: begin
				if(char == 8'h22) status <= 4'b1001;
				else status <= 4'b0011;
			end
			4'b0011: begin
				if(char == 8'h22) status <= 4'b0100;
				else status <= 4'b0011;
			end
			4'b0100: begin
				if(char == ":") status <= 4'b0101;
				else status <= 4'b0100;
			end
			4'b0101: begin
				if(char == 8'h22) status <= 4'b0110;
				else status <= 4'b0101;
			end
			4'b0110: begin
				if(char == 8'h22) status <= 4'b1001;
				else status <= 4'b0111;
			end
			4'b0111: begin
				if(char == 8'h22) status <= 4'b1000;
				else status <= 4'b0111;
			end
			4'b1000: begin
				if(char == "}") begin
					status <= 4'b0000;
					curreg <= counter;
					maxreg <= (maxreg < counter) ? counter:maxreg;
					counter <= 8'b1;
				end
				else if(char == ",") begin
					counter <= counter + 8'b1;
					status <= 4'b0001;
				end
				else status <= 4'b1000;
			end
			4'b1001: begin
				if(char == "}") begin
					curreg <= 8'b0;
					maxreg <= maxreg;
					counter <= 8'b1;
					status <= 4'b0000;
				end
				else status <= 4'b1001;
			end
		endcase
	end
end


endmodule
