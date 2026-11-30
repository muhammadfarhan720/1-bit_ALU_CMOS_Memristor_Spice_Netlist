* tb_alu_1bit.sp -- 1-bit memristor/CMOS ALU, final design (42 memristors)
* HSPICE port of 1_bit_alu_memristor_new_design.scp  (top-level circuit is written in this file)
* Run from this directory:  hspice -i tb_alu_1bit.sp -o out/tb_alu_1bit     (9 runs: base + 8 .alter)
*
* Instantiated sub-circuits (exactly what the LTspice .scp instantiates):
*   or_xor_and x4, MAND x1, inverter x2 (c_out, Mux_Less), Mem_mux x1, Mux_four_to_one x1
* NOTE: the LTspice file also had  .lib inverter_mux.sub  but never instantiates inverter_mux
*       (older revision, diode-based mux), so it is NOT ported.
*
* Datapath (from the netlist):
*   out_A = op3 xor inA      out_B = op2 xor inB        (operand inversion)
*   out_nand/out_nor/out_xor = NAND/NOR/XOR(out_A,out_B)
*   out_sum = cin xor out_xor                         c_out = A1*B1 + cin*(A1 xor B1), A1=out_A B1=out_B
*   Mux_Less = op3 ? Less : out_sum
*   output  = Mux_four_to_one(s0=op0, s1=op1, in11=out_xor, in10=Mux_Less, in01=out_nor, in00=out_nand)
* i.e. op1 op0 = 00 NAND | 01 NOR | 10 SUM/SLT | 11 XOR, and op3/op2 invert A/B.
*   0000 NAND  0001 NOR  0010 SUM  0011 XOR  1100 NAND(~A,~B)=OR  1101 NOR(~A,~B)=AND
*   0110 SUB (B inverted, cin=1)   0111 XNOR   1x10 SLT (Less input)
* This agrees with the opcode table in the repository README (checked by tracing the netlist).
*
* Inputs (LTspice: V1 PULSE(3 0 0 .01 .001 1 2 10) in the older file, .001/.001 in the
* final .scp; Ncycles dropped):
*   inA low [0,1] high [1,2] (period 2 s);  inB low [0,2] high [2,4] (period 4 s)
*   window mid-points: 0.5 (A,B=0,0)  1.5 (1,0)  2.5 (0,1)  3.5 (1,1)
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

* include tree: every file exactly once; the subckt files contain no includes
.include 'models_ptm180.sp'
.include 'erzhi.sp'
.include 'mand.sp'
.include 'mor.sp'
.include 'inverter.sp'
.include 'or_xor_and.sp'
.include 'mem_mux.sp'
.include 'mux_four_to_one.sp'

* shared 5 V supply for all CMOS stages (was one source per inverter subckt in LTspice)
.global vdd
.param vsup=5
Vsupply vdd 0 dc='vsup'

* ---- 1-bit ALU (verbatim topology of the LTspice final .scp) -------------
xorA  op3 inA dummy_nand_A dummy_nor_A out_A or_xor_and
xuxorB op2 inB dummy_nand_B dummy_nor_B out_B or_xor_and

xu1 out_A out_B out_nand out_nor out_xor or_xor_and
xu2 cin out_xor e_nand e_nor out_sum or_xor_and
xu3 out_nand e_nand c_out_inv MAND
xu4 c_out_inv c_out inverter

xumuxless_inv op3 Less out_sum Mux_Less_inv Mem_mux
xumuxless Mux_Less_inv Mux_Less inverter

xumuxoutput op0 op1 out_xor Mux_Less out_nor out_nand alu_out Mux_four_to_one

* ---- stimulus: opcode bits and carry-in / Less are DC, set by parameters --
.param vlog=3
.param b_op3=0 b_op2=0 b_op1=0 b_op0=0 b_cin=0 b_less=0
VA  inA 0 PULSE(3 0 0 1m 1m 1 2)
VB  inB 0 PULSE(3 0 0 1m 1m 2 4)
V3  cin  0 dc='b_cin*vlog'
V4  Less 0 dc='b_less*vlog'
V5  op3  0 dc='b_op3*vlog'
V6  op2  0 dc='b_op2*vlog'
V7  op1  0 dc='b_op1*vlog'
V8  op0  0 dc='b_op0*vlog'

* LTspice: .tran 1s 10s (print interval only); 10 ms used here, same tstop.
.tran 10m 10
.probe tran v(inA) v(inB) v(alu_out) v(c_out) v(out_xor) v(out_sum) v(out_nand) v(out_nor) v(Mux_Less)

* ---- self-check ----------------------------------------------------------
* expected logic of alu_out and c_out for windows (A,B) = 00,10,01,11
* (base case below = opcode 0000 NAND, cin=0:  out 1 1 1 0 ; c_out = AB -> 0 0 0 1)
.param vthr=2.0
.param eo00=1 eo10=1 eo01=1 eo11=0
.param ec00=0 ec10=0 ec01=0 ec11=1
.measure tran o_00 find v(alu_out) at=0.5
.measure tran o_10 find v(alu_out) at=1.5
.measure tran o_01 find v(alu_out) at=2.5
.measure tran o_11 find v(alu_out) at=3.5
.measure tran k_00 find v(c_out) at=0.5
.measure tran k_10 find v(c_out) at=1.5
.measure tran k_01 find v(c_out) at=2.5
.measure tran k_11 find v(c_out) at=3.5
.measure tran err_out param='abs(((o_00>vthr)?1:0)-eo00)+abs(((o_10>vthr)?1:0)-eo10)+abs(((o_01>vthr)?1:0)-eo01)+abs(((o_11>vthr)?1:0)-eo11)'
.measure tran err_cout param='abs(((k_00>vthr)?1:0)-ec00)+abs(((k_10>vthr)?1:0)-ec10)+abs(((k_01>vthr)?1:0)-ec01)+abs(((k_11>vthr)?1:0)-ec11)'
* n_err = 0 -> PASS for this opcode (output and carry)
.measure tran n_err param='err_out+err_cout'

* ======================= opcode runs (each .alter lists ALL params) ==========
* run 1 (above): 0000 NAND

.alter 0001 NOR
.param b_op3=0 b_op2=0 b_op1=0 b_op0=1 b_cin=0 b_less=0
.param eo00=1 eo10=0 eo01=0 eo11=0  ec00=0 ec10=0 ec01=0 ec11=1

.alter 0010 SUM (cin=0)
.param b_op3=0 b_op2=0 b_op1=1 b_op0=0 b_cin=0 b_less=0
.param eo00=0 eo10=1 eo01=1 eo11=0  ec00=0 ec10=0 ec01=0 ec11=1

.alter 0011 XOR
.param b_op3=0 b_op2=0 b_op1=1 b_op0=1 b_cin=0 b_less=0
.param eo00=0 eo10=1 eo01=1 eo11=0  ec00=0 ec10=0 ec01=0 ec11=1

.alter 1100 OR  (NAND of inverted operands)
.param b_op3=1 b_op2=1 b_op1=0 b_op0=0 b_cin=0 b_less=0
.param eo00=0 eo10=1 eo01=1 eo11=1  ec00=1 ec10=0 ec01=0 ec11=0

.alter 1101 AND (NOR of inverted operands)
.param b_op3=1 b_op2=1 b_op1=0 b_op0=1 b_cin=0 b_less=0
.param eo00=0 eo10=0 eo01=0 eo11=1  ec00=1 ec10=0 ec01=0 ec11=0

* ---- extra cases beyond the required six ----
.alter 0111 XNOR
.param b_op3=0 b_op2=1 b_op1=1 b_op0=1 b_cin=0 b_less=0
.param eo00=1 eo10=0 eo01=0 eo11=1  ec00=0 ec10=1 ec01=0 ec11=0

.alter 0110 SUB (cin=1): sum bit = A xor B, c_out = A >= B
.param b_op3=0 b_op2=1 b_op1=1 b_op0=0 b_cin=1 b_less=0
.param eo00=0 eo10=1 eo01=1 eo11=0  ec00=1 ec10=1 ec01=0 ec11=1

.alter 0010 SUM with cin=1: sum = NOT(A xor B), c_out = A or B
.param b_op3=0 b_op2=0 b_op1=1 b_op0=0 b_cin=1 b_less=0
.param eo00=1 eo10=0 eo01=0 eo11=1  ec00=0 ec10=1 ec01=1 ec11=1

.end
