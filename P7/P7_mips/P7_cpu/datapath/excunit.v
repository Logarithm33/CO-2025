`timescale 1ns / 1ps
module excunit(
    input AdELpcM,
    input OverflowM,
    input OverflowEnM,
    input RIM,
    input SyscallM,

    input MemToRegM,
    input [2:0] LoadTypeM,
    input [1:0] StoreTypeM,
    input [31:0] aluResultM,

    output [4:0] ExcCodeM,
    output AdEL_LoadM,
    output AdEL_StoreM,
    output hasExcM
    );          
    wire OvExcM = (OverflowEnM & OverflowM);

    wire isLwM = (MemToRegM) & (LoadTypeM == 3'b000);
    wire isLhM = (MemToRegM) & (LoadTypeM == 3'b100);
    wire isLbM = (MemToRegM) & (LoadTypeM == 3'b010);

    wire unalignedLoadM = (isLwM && (aluResultM[1:0] != 2'b00)) || (isLhM && (aluResultM[0] != 1'b0));
    wire addOvLoadM = (MemToRegM) & OverflowM;

    assign AdEL_LoadM = ((isLbM | isLwM | isLhM) && (unalignedLoadM || addOvLoadM));

    wire isSwM = (StoreTypeM == 2'b01);
    wire isShM = (StoreTypeM == 2'b10);
    wire isSbM = (StoreTypeM == 2'b11);

    wire unalignedStoreM = (isSwM && (aluResultM[1:0] != 2'b00)) || (isShM && (aluResultM[0] != 1'b0));
    wire addOvStoreM = (isSbM | isSwM | isShM) && OverflowM;

    assign AdEL_StoreM = ((isSbM | isSwM | isShM) && (unalignedStoreM || addOvStoreM));
    assign ExcCodeM = (AdELpcM) ? 5'd4 :
				  (RIM) ? 5'd10 :
				  (OvExcM) ? 5'd12 :
				  (AdEL_LoadM) ? 5'd4 :
				  (AdEL_StoreM) ? 5'd5 :
				  (SyscallM) ? 5'd8 :
				   5'd0;
    assign hasExcM = (ExcCodeM != 5'd0);
endmodule