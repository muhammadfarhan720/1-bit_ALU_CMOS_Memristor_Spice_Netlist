* tb_full_adder_restored.sp -- full adder with level-restoring inverters
* (HSPICE port of signal_reduction_full_adder.scp; 8 MRL gates + 7 inverters in the cascade)
* Run from this directory:  hspice -i tb_full_adder_restored.sp -o out/tb_full_adder_restored  (2 runs)
* S = A xor B xor C,  cout = AB + C(A xor B)
* Inputs: inA low [0,2] high [2,4] (period 4 s);  inB low [0,1] high [1,2] (period 2 s)
*   window mid-points: 0.5 (A,B=0,0)  1.5 (0,1)  2.5 (1,0)  3.5 (1,1)
* LTspice inC was a PULSE with v1=v2=0, i.e. constant 0 V.  Here inC is DC b_cin*3 V
* (default 0 = same as LTspice); the .alter run uses Cin = 1.
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

.include 'models_ptm180.sp'
.include 'erzhi.sp'
.include 'mand.sp'
.include 'mor.sp'
.include 'inverter.sp'

.global vdd
.param vsup=5
Vsupply vdd 0 dc='vsup'

XU2 ina out_u2 inverter
XU3 out_u2 inb out_u3 MAND
XU1 inb out_u1 inverter
XU4 out_u1 ina out_u4 MAND
XU5 out_u3 out_u4 out_u5 MOR
XU5_inv out_u5 out_u5_inv inverter
XU6 inc out_u6 inverter
XU9 out_u5_inv out_u6 out_u9 MOR
XU8 out_u6 out_u5_inv out_u8 MAND
XU7 out_u2 out_u1 out_u7 MOR
XU10 out_u9 out_u10 inverter
XU11 out_u7 out_u9 out_u11 MAND
XU12 out_u8 out_u10 out_u12 MOR
XU13 out_u11 cout inverter
XU14 out_u12 s inverter

.param b_cin=0
VinA ina 0 PULSE(3 0 0 1m 1m 2 4)
VinB inb 0 PULSE(3 0 0 1m 1m 1 2)
Vc   inc 0 dc='b_cin*3'

* LTspice: .tran 1s 10s (print interval only); 10 ms used here, same tstop.
.tran 10m 10
.probe tran v(ina) v(inb) v(inc) v(s) v(cout) v(out_u5) v(out_u9) v(out_u11) v(out_u12)

* ---- self-check ----------------------------------------------------------
.param vthr=2.0
* expected for windows (A,B) = 00, 01, 10, 11  (Cin = 0): S = 0 1 1 0 ; cout = 0 0 0 1
.param s0=0 s1=1 s2=1 s3=0 c0=0 c1=0 c2=0 c3=1
.measure tran s_w0 find v(s)    at=0.5
.measure tran s_w1 find v(s)    at=1.5
.measure tran s_w2 find v(s)    at=2.5
.measure tran s_w3 find v(s)    at=3.5
.measure tran c_w0 find v(cout) at=0.5
.measure tran c_w1 find v(cout) at=1.5
.measure tran c_w2 find v(cout) at=2.5
.measure tran c_w3 find v(cout) at=3.5
.measure tran err_s param='abs(((s_w0>vthr)?1:0)-s0)+abs(((s_w1>vthr)?1:0)-s1)+abs(((s_w2>vthr)?1:0)-s2)+abs(((s_w3>vthr)?1:0)-s3)'
.measure tran err_c param='abs(((c_w0>vthr)?1:0)-c0)+abs(((c_w1>vthr)?1:0)-c1)+abs(((c_w2>vthr)?1:0)-c2)+abs(((c_w3>vthr)?1:0)-c3)'
* n_err = 0 -> PASS
.measure tran n_err param='err_s+err_c'

.alter Cin = 1 : S = NOT(A xor B), cout = A or B
.param b_cin=1 s0=1 s1=0 s2=0 s3=1 c0=0 c1=1 c2=1 c3=1

.end
