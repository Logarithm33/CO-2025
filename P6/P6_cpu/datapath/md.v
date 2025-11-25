`timescale 1ns / 1ps
module md(
        input clk,
        input reset,

        input start,
        input [31:0] A,
        input [31:0] B,
        input [1:0] MDop,

        input HIWe,
        input LOWe,

        output reg [31:0] HI,
        output reg [31:0] LO,

        output reg busy
    );
    reg [3:0] counter;
	 reg [31:0] A_r,B_r;
	 reg [1:0] MDop_r;
	 
always @(posedge clk) begin
    if(reset) begin
        HI <= 32'b0;
        LO <= 32'b0;
        counter <= 4'b0;
        busy <= 1'b0;
		  A_r <= 32'b0;
		  B_r <= 32'b0;
		  MDop_r <= 2'b0;
    end
    else begin
        if(HIWe) HI <= A;
        if(LOWe) LO <= A;

        if(start && !busy) begin
            busy <= 1'b1;
				A_r <= A;
				B_r <= B;
				MDop_r <= MDop;
            counter <= (MDop == 2'b10 || MDop == 2'b11) ? 4'd10 : 4'd5;
        end

        if(busy) begin
            if(counter > 4'b0001) counter <= counter - 4'b0001;
            else begin
                busy <= 1'b0;
					 counter <= 4'b0;
                case(MDop_r)
                    2'b00: begin
                        {HI,LO} <= $signed(A_r) * $signed(B_r);
                    end
                    2'b01: begin
                        {HI,LO} <= A_r * B_r;
                    end
                    2'b10: begin
                        LO <= $signed(A_r) / $signed(B_r);
                        HI <= $signed(A_r) % $signed(B_r);
                    end
                    2'b11: begin
                        LO <= A_r / B_r;
                        HI <= A_r % B_r;
                    end
                endcase
            end
        end
    end
end
endmodule