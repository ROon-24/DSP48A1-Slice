module DSP48A1_TB();
////input///////////////
reg [17:0] A,B,D,BCIN ;
reg [47:0] C , PCIN;
reg [7:0] OPMODE;
reg clk,CARRYIN,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
////output_DUT//////////
wire [17:0] BCOUT;
wire [47:0] PCOUT , P ;
wire [35:0] M ;
wire CARRYOUT,CARRYOUTF;
////output_exp./////////
reg [17:0] BCOUT_exp;
reg [47:0] PCOUT_exp , P_exp ;
reg [35:0] M_exp ;
reg CARRYOUT_exp,CARRYOUTF_exp;
////instantiation/////////
 DSP48A1 DUT(A,B,D,C,clk,CARRYIN,OPMODE,BCIN,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,
             CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);
////clk generation////////
initial begin
    clk=0;
    forever begin
        #1 clk=~clk;
    end
end
////rst stage///////////
initial begin
 ///drive//////
RSTA=1;
RSTB=1;
RSTM=1;
RSTP=1;
RSTC=1;
RSTD=1;
RSTCARRYIN=1;
RSTOPMODE=1;
A=$random;
B=$random;
D=$random;
C=$random;
CARRYIN=$random;
OPMODE=$random;
BCIN=$random;
PCIN=$random;
CEA=1;
CEB=1;
CEM=1;
CEP=1;
CEC=1;
CED=1;
CECARRYIN=1;
CEOPMODE=1;

///wait//////
@(negedge clk);
///expected val.///
BCOUT_exp=0;
PCOUT_exp=0;
P_exp=0;
M_exp=0;
CARRYOUT_exp=0;
CARRYOUTF_exp=0;
///check/////////
if ( BCOUT!=BCOUT_exp || PCOUT != PCOUT_exp || P != P_exp || M != M || CARRYOUT != CARRYOUT_exp || CARRYOUTF != CARRYOUTF_exp ) begin
    $display("THERE IS a DUT ERROR P_dut=%h,P_expect =%h ",P ,P_exp);
    $stop;
end
///Deassert////////
RSTA=0;
RSTB=0;
RSTM=0;
RSTP=0;
RSTC=0;
RSTD=0;
RSTCARRYIN=0;
RSTOPMODE=0;

CEA=1;
CEB=1;
CEM=1;
CEP=1;
CEC=1;
CED=1;
CECARRYIN=1;
CEOPMODE=1;

/////PATH_1///////////
OPMODE=8'b11011101;
A = 20; B = 10; C = 350; D = 25;
repeat(4)@(negedge clk);

BCOUT_exp='hf;
PCOUT_exp='h32;
P_exp='h32;
M_exp='h12c;
CARRYOUT_exp='h0;
CARRYOUTF_exp='h0;

if ( BCOUT!=BCOUT_exp || PCOUT != PCOUT_exp || P != P_exp || M != M || CARRYOUT != CARRYOUT_exp || CARRYOUTF != CARRYOUTF_exp ) begin
    $display("THERE IS a DUT ERROR P_dut=%h,P_expect =%h ",P ,P_exp);
    $stop;
end

/////PATH_2///////////
OPMODE=8'b00010000;
A = 20; B = 10; C = 350; D = 25;
repeat(3)@(negedge clk);

BCOUT_exp='h23;
PCOUT_exp='h0;
P_exp='h0;
M_exp='h2bc;
CARRYOUT_exp='h0;
CARRYOUTF_exp='h0;

if ( BCOUT!=BCOUT_exp || PCOUT != PCOUT_exp || P != P_exp || M != M || CARRYOUT != CARRYOUT_exp || CARRYOUTF != CARRYOUTF_exp ) begin
    $display("THERE IS a DUT ERROR P_dut=%h,P_expect =%h ",P ,P_exp);
    $stop;
end

/////PATH_3///////////
OPMODE=8'b00001010;
A = 20; B = 10; C = 350; D = 25;
repeat(3)@(negedge clk);

BCOUT_exp='ha;
PCOUT_exp='h0;
P_exp='h0;
M_exp='hc8;
CARRYOUT_exp='h0;
CARRYOUTF_exp='h0;

if ( BCOUT!=BCOUT_exp || PCOUT != PCOUT_exp || P != P_exp || M != M || CARRYOUT != CARRYOUT_exp || CARRYOUTF != CARRYOUTF_exp ) begin
    $display("THERE IS a DUT ERROR P_dut=%h,P_expect =%h ",P ,P_exp);
    $stop;
end

/////PATH_4///////////
OPMODE=8'b10100111;
A =5; B = 6; C =350; D =25; PCIN=3000;
repeat(3)@(negedge clk);

BCOUT_exp='h6;
PCOUT_exp='hfe6fffec0bb1;
P_exp='hfe6fffec0bb1;
M_exp='h1e;
CARRYOUT_exp='h1;
CARRYOUTF_exp='h1;

repeat(3)@(negedge clk);

if ( BCOUT!=BCOUT_exp || PCOUT != PCOUT_exp || P != P_exp || M != M || CARRYOUT != CARRYOUT_exp || CARRYOUTF != CARRYOUTF_exp ) begin
    $display("THERE IS a DUT ERROR P_dut=%h,P_expect =%h ",P ,P_exp);
    $stop;
end

$stop;
end 
endmodule