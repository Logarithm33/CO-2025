`timescale 1ns / 1ps
module cp0(
    input clk,
    input reset,
    input Cp0Write,
    input [4:0] Cp0Address,
    input [31:0] Cp0WriteData,
    output reg [31:0] Cp0ReadData,
    input [31:0] victimPC,
    input BDin,
    input [4:0] ExcCode,
    input [5:0] HWInt,
    input EXLReset,
    output [31:0] EPCout,
    output Req
    );
    reg [31:0] SR; //12
    reg [31:0] Cause; //13
    reg [31:0] EPC; //14

    assign EPCout = {EPC[31:2],2'b00};
    wire [5:0] IM = SR[15:10];
    wire EXL = SR[1];
    wire IE = SR[0];
    
    wire [5:0] IP = Cause[15:10];

    wire IntReq = (|(HWInt & IM)) & IE & ~EXL;
    wire ExcReq = (ExcCode != 5'd0) & ~EXL;
    wire Enter = (IntReq | ExcReq);
    assign Req = Enter;

    always@(*) begin
        case(Cp0Address)
            5'd12: Cp0ReadData = SR;
            5'd13: Cp0ReadData = Cause;
            5'd14: Cp0ReadData = EPC;
            default: Cp0ReadData = 32'b0;
        endcase
    end

    always @(posedge clk) begin
        if(reset) begin
            SR <= 32'b0;
            Cause <= 32'b0;
            EPC <= 32'b0;
        end
        else begin
            Cause[15:10] <= HWInt;

            if(Cp0Write & ~Enter) begin
                case(Cp0Address)
                    5'd12: begin
                        SR[15:10] <= Cp0WriteData[15:10];
                        SR[1] <= Cp0WriteData[1];
                        SR[0] <= Cp0WriteData[0];
                    end
                    5'd14: EPC <= Cp0WriteData;
                endcase
            end

            if(Enter) begin
                SR[1] <= 1'b1;
                
                if(IntReq) begin
                    Cause[6:2] <= 5'd0;
                    Cause[31] <= BDin;
                    EPC <= BDin ? (victimPC - 32'h0000_0004) : victimPC;
                end
                else begin
                    Cause[6:2] <= ExcCode;
                    Cause[31] <= BDin;
                    EPC <= BDin ? (victimPC - 32'h0000_0004) : victimPC;
                end
            end

            if(EXLReset) begin
                SR[1] <= 1'b0;
            end
        end
    end

endmodule