* tb_or_xor_and.sp -- NAND / NOR / XOR block (HSPICE port of testbench_or_xor_and.scp)
* Run from this directory:  hspice -i tb_or_xor_and.sp -o out/tb_or_xor_and
* Outputs: c_and = NAND(a,b), c_or = NOR(a,b), c_x = XOR(a,b)  (names as in LTspice)
*   a low [0,1] high [1,2] (period 2 s);  b low [0,2] high [2,4] (period 4 s)
*   window mid-points: 0.5 (ab=00)  1.5 (10)  2.5 (01)  3.5 (11)
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

* include tree: each file exactly once, subckt files contain no includes
.include 'models_ptm180.sp'
.include 'erzhi.sp'
.include 'mand.sp'
.include 'mor.sp'
.include 'inverter.sp'
.include 'or_xor_and.sp'

* shared supply (LTspice had a 5 V source inside each inverter subckt)
.global vdd
.param vsup=5
Vsupply vdd 0 dc='vsup'

xu1 a b c_and c_or c_x or_xor_and
V1  a 0 PULSE(3 0 0 1m 1m 1 2)
V2  b 0 PULSE(3 0 0 1m 1m 2 4)

* LTspice: .tran 1s 10s (print interval only); 10 ms used here, same tstop.
.tran 10m 10
.probe tran v(a) v(b) v(c_and) v(c_or) v(c_x)

* ---- self-check ----------------------------------------------------------
* restored levels are ~5 V / ~0 V, MRL nodes ~3 V / ~0 V: threshold 2 V is safe
.param vthr=2.0
* expected (ab=00,10,01,11):  NAND 1 1 1 0 | NOR 1 0 0 0 | XOR 0 1 1 0
.param n00=1 n10=1 n01=1 n11=0
.param r00=1 r10=0 r01=0 r11=0
.param x00=0 x10=1 x01=1 x11=0
.measure tran nand_00 find v(c_and) at=0.5
.measure tran nand_10 find v(c_and) at=1.5
.measure tran nand_01 find v(c_and) at=2.5
.measure tran nand_11 find v(c_and) at=3.5
.measure tran nor_00  find v(c_or)  at=0.5
.measure tran nor_10  find v(c_or)  at=1.5
.measure tran nor_01  find v(c_or)  at=2.5
.measure tran nor_11  find v(c_or)  at=3.5
.measure tran xor_00  find v(c_x)   at=0.5
.measure tran xor_10  find v(c_x)   at=1.5
.measure tran xor_01  find v(c_x)   at=2.5
.measure tran xor_11  find v(c_x)   at=3.5
.measure tran err_nand param='abs(((nand_00>vthr)?1:0)-n00)+abs(((nand_10>vthr)?1:0)-n10)+abs(((nand_01>vthr)?1:0)-n01)+abs(((nand_11>vthr)?1:0)-n11)'
.measure tran err_nor  param='abs(((nor_00>vthr)?1:0)-r00)+abs(((nor_10>vthr)?1:0)-r10)+abs(((nor_01>vthr)?1:0)-r01)+abs(((nor_11>vthr)?1:0)-r11)'
.measure tran err_xor  param='abs(((xor_00>vthr)?1:0)-x00)+abs(((xor_10>vthr)?1:0)-x10)+abs(((xor_01>vthr)?1:0)-x01)+abs(((xor_11>vthr)?1:0)-x11)'
* n_err = 0 -> PASS
.measure tran n_err param='err_nand+err_nor+err_xor'

.end
