`timescale 1ns / 1ps
module stall(
    input [4:0] rsD,
    input [4:0] rtD,
    input [1:0] TuseRsD,
    input [1:0] TuseRtD,

    input [1:0] TnewE,
    input RegWriteE,
    input [4:0] writeRegE,

    input [1:0] TnewM,
    input RegWriteM,
    input [4:0] writeRegM,

    input isMdD,
    input StartE,
    input BusyE,

    output PCWrite,
    output IFIDWrite,
    output IDEXReset
    );
    wire hazard_rsE = RegWriteE && (writeRegE != 5'd0) && (writeRegE == rsD) && (TuseRsD <TnewE);
    wire hazard_rsM = RegWriteM && (writeRegM != 5'd0) && (writeRegM == rsD) && (TuseRsD <TnewM);
    wire hazard_rtE = RegWriteE && (writeRegE != 5'd0) && (writeRegE == rtD) && (TuseRtD <TnewE);
    wire hazard_rtM = RegWriteM && (writeRegM != 5'd0) && (writeRegM == rtD) && (TuseRtD <TnewM);
    wire MD_stall = ((isMdD) && (StartE | BusyE));
    wire stallAll = hazard_rsE | hazard_rsM | hazard_rtE | hazard_rtM | MD_stall;
    
    assign PCWrite = ~stallAll;
    assign IFIDWrite = ~stallAll;
    assign IDEXReset = stallAll;
endmodule
