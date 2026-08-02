//////////////////module_1 instantiation//////////////////////////////////////////////
module DFF_and_mux(D,clk,CEN,rst,OUT);
           ///////////////parameters///////////////
parameter WIDTH = 18 ;
parameter SEL = 1 ;
parameter RSTTYPE ="SYNC" ;
          ////////////ports decleration////////////
input [WIDTH-1 : 0] D ;
input clk,CEN,rst;
output reg [WIDTH-1 : 0] OUT ;
          /////////////DFF/////////////////////////
generate
    if (SEL) begin
        if (RSTTYPE =="SYNC") begin
             always @(posedge clk) begin
        if (rst)
          OUT<=0;  
        else if (CEN)
                OUT <= D;
             end  
        end
        else begin
            always @(posedge clk  or posedge rst) begin
              if (rst)
          OUT<=0;  
         else
            if (CEN)
                OUT<=D;
            end
        end
    end
      else begin
        always @(*) begin
              OUT=D;
        end
      end
endgenerate
endmodule

////////////////////////module_2 instantiation////////////////////////////////////////////////////

module MUX4_1(in0,in1,in2,in3,sel_m,OUT);

parameter width = 48;
input [width-1:0] in0,in1,in2,in3;
input [1:0] sel_m;
output reg [width-1:0] OUT;

always @(*) begin
    case (sel_m)
       2'b00 : OUT=in0;
       2'b01 : OUT=in1;
       2'b10 : OUT=in2;
       2'b11 : OUT=in3;
        default: OUT=0;
    endcase
end

endmodule

//////////////////////////////////TOP MODULE//////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////

module DSP48A1(A,B,D,C,clk,CARRYIN,OPMODE,BCIN,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,
             CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);
              ////////////////parameters////////////////////////////
 parameter A0REG =0 ,A1REG =1 ,B0REG =0 ,B1REG =1 , CREG=1,DREG=1,MREG=1,PREG=1,CARRYINREG=1,CARRYOUTREG=1,
            OPMODEREG=1, CARRYINSEL="OPMODE5",B_INPUT="DIRECT",RSTTYPE="SYNC";
             ///////////////ports decleration//////////////////////

input [17:0] A,B,D,BCIN ;
input [47:0] C , PCIN;
input [7:0] OPMODE;
input clk,CARRYIN,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;

output [17:0] BCOUT;
output [47:0] PCOUT , P ;
output [35:0] M ;
output CARRYOUT,CARRYOUTF;

wire [17:0] B_MUX,B_OUT,D_OUT,A_OUT,A_OUTF,PRE_A_S_OUT,B1_IN,B1_OUT,A_OUT_F ;
wire [35:0] MULTI_OUT,M_OUT ;
wire [47:0] C_OUT,PCOUT_X,CONC_OUT,OUT_X,OUT_Z,POST_A_S_OUT ;
wire [7:0] OPMODE_OUT;
wire CYI_IN,CYI_OUT,CYO_OUT;

            ///////////////////select B OR BCIN////////////////////////
assign B_MUX=(B_INPUT=="DIRECT")? B:BCIN;
///////////////////////////////////DFF & MUX Block///////////////////////////////////////////////////////////
  DFF_and_mux #(.WIDTH(18),.SEL(DREG),.RSTTYPE(RSTTYPE))D_REG(.D(D),.clk(clk),.CEN(CED),.rst(RSTD),.OUT(D_OUT));//DREG
  DFF_and_mux #(.WIDTH(18),.SEL(B0REG),.RSTTYPE(RSTTYPE))B0_REG(.D(B_MUX),.clk(clk),.CEN(CEB),.rst(RSTB),.OUT(B_OUT));//B0REG
  DFF_and_mux #(.WIDTH(18),.SEL(A0REG),.RSTTYPE(RSTTYPE))A0_REG(.D(A),.clk(clk),.CEN(CEA),.rst(RSTA),.OUT(A_OUT));//A0REG
  DFF_and_mux #(.WIDTH(48),.SEL(CREG),.RSTTYPE(RSTTYPE))C_REG(.D(C),.clk(clk),.CEN(CEC),.rst(RSTC),.OUT(C_OUT));//CREG
///////////////////////////////OPMODE INISTANTIATION//////////////////////////////////////////////////////////
  DFF_and_mux #(.WIDTH(8),.SEL(OPMODEREG),.RSTTYPE(RSTTYPE))OPMODE_REG(.D(OPMODE),.clk(clk),.CEN(CEOPMODE),.rst(RSTOPMODE),.OUT(OPMODE_OUT));
///////////////////////////////PRE_ADDER/SUBTRACTER///////////////////////////////////////////////////////////
assign PRE_A_S_OUT=(OPMODE_OUT[6]==1)? (D_OUT-B_OUT):(D_OUT+B_OUT);
////////////////////////////SELECT PRE_ADDER/SUBTRACTER OR B_OUT &&& INPUTS TO MULTIPLIER/////////////////////
assign B1_IN=(OPMODE_OUT[4]==1)? PRE_A_S_OUT:B_OUT;
  DFF_and_mux #(.WIDTH(18),.SEL(B1REG),.RSTTYPE(RSTTYPE))B1_REG(.D(B1_IN),.clk(clk),.CEN(CEB),.rst(RSTB),.OUT(B1_OUT));
assign BCOUT=B1_OUT; 
  DFF_and_mux #(.WIDTH(18),.SEL(A1REG),.RSTTYPE(RSTTYPE))A1_REG(.D(A_OUT),.clk(clk),.CEN(CEA),.rst(RSTA),.OUT(A_OUT_F));
assign MULTI_OUT=B1_OUT*A_OUT_F;
                      /////////////////MREG/////////////////////////////
  DFF_and_mux #(.WIDTH(36),.SEL(MREG),.RSTTYPE(RSTTYPE))M_REG(.D(MULTI_OUT),.clk(clk),.CEN(CEM),.rst(RSTM),.OUT(M_OUT));
//M BUFFER/////////////
assign M=(M_OUT);
//concatination//////////////////////////////////////////////////////
assign CONC_OUT={D_OUT[11:0],A_OUT_F,B1_OUT};
//X_MUX 4_1 stage/////////////////////////////////////////////////////
  MUX4_1 #(.width(48))MUX_X(.in0(48'b0),.in1({12'b0,M_OUT}),.in2(PCOUT_X),.in3(CONC_OUT),.sel_m(OPMODE_OUT[1:0]),.OUT(OUT_X));
  MUX4_1 #(.width(48))MUX_Z(.in0(48'b0),.in1({PCIN}),.in2(P),.in3(C_OUT),.sel_m(OPMODE_OUT[3:2]),.OUT(OUT_Z));
       //selecct OPMODE[5] OR CARRYIN////////////////////////////////////
assign CYI_IN=(CARRYINSEL=="OPMODE5")?OPMODE_OUT[5]:(CARRYINSEL=="CARRYIN")?CARRYIN:0;
  DFF_and_mux #(.WIDTH(1),.SEL(CARRYINREG),.RSTTYPE(RSTTYPE))CYI_OUT_REG(.D(CYI_IN),.clk(clk),.CEN(CECARRYIN),.rst(RSTCARRYIN),.OUT(CYI_OUT));
//Post_ADDER_SUBTRACTER////////////////////////////////////////////
assign {CYO_OUT,POST_A_S_OUT}=(OPMODE_OUT[7]==1)? (OUT_Z-(OUT_X+CYI_OUT)):(OUT_Z+OUT_X+CYI_OUT);
  DFF_and_mux #(.WIDTH(48),.SEL(PREG),.RSTTYPE(RSTTYPE))P_OUT_REG(.D(POST_A_S_OUT),.clk(clk),.CEN(CEP),.rst(RSTP),.OUT(P));
assign PCOUT=P; 
assign PCOUT_X=P; 
   DFF_and_mux #(.WIDTH(1),.SEL(CARRYOUTREG),.RSTTYPE(RSTTYPE))CYO_OUT_REG(.D(CYO_OUT),.clk(clk),.CEN(CECARRYIN),.rst(RSTCARRYIN),.OUT(CARRYOUT));
assign CARRYOUTF=CARRYOUT;
endmodule