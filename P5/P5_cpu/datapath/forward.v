`timescale 1ns / 1ps
module forward(
    input [4:0] rsD,
    input [4:0] rtD,
    input [4:0] rsE,
    input [4:0] rtE,

    input [4:0] writeRegM,
    input [4:0] writeRegW,
    input RegWriteM,
    input RegWriteW,

    output [1:0] CmpAD,
    output [1:0] CmpBD,
    output [1:0] ForwardAE,
    output [1:0] ForwardBE
    );
	assign ForwardAE =  (RegWriteM && (writeRegM != 5'd0) && (writeRegM == rsE)) ?  2'b10 :
	                    (RegWriteW && (writeRegW != 5'd0) && (writeRegW == rsE)) ?  2'b01 :
							                                                        2'b00 ;
																											 
	assign ForwardBE =  (RegWriteM && (writeRegM != 5'd0) && (writeRegM == rtE)) ?  2'b10 :
	                    (RegWriteW && (writeRegW != 5'd0) && (writeRegW == rtE)) ?  2'b01 :
							                                                        2'b00 ;
    assign CmpAD =  (RegWriteM && (writeRegM != 5'd0) && (writeRegM == rsD)) ?  2'b10 :
	                (RegWriteW && (writeRegW != 5'd0) && (writeRegW == rsD)) ?  2'b01 :
							                                                    2'b00 ;
    assign CmpBD =  (RegWriteM && (writeRegM != 5'd0) && (writeRegM == rtD)) ?  2'b10 :
	                (RegWriteW && (writeRegW != 5'd0) && (writeRegW == rtD)) ?  2'b01 :
							                                                    2'b00 ;

endmodule
