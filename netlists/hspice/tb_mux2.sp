* tb_mux2.sp -- memristor 2:1 inverting MUX (HSPICE port of testbench_Mem_mux.scp)
* Run from this directory:  hspice -i tb_mux2.sp -o out/tb_mux2     (2 runs: .alter)
* Mem_mux pins: s in1 in0 inv_out ; inv_out = NOT(s ? in1 : in0)
*   run 1: s = 3 V (as in LTspice) -> out = NOT a   run 2 (.alter): s = 0 V -> out = NOT b
*   a low [0,1] high [1,2] (period 2 s);  b low [0,2] high [2,4] (period 4 s)
*   window mid-points: 0.5 (ab=00)  1.5 (10)  2.5 (01)  3.5 (11)
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

.include 'models_ptm180.sp'
.include 'erzhi.sp'
.include 'mand.sp'
.include 'mor.sp'
.include 'inverter.sp'
.include 'mem_mux.sp'

.global vdd
.param vsup=5
Vsupply vdd 0 dc='vsup'

* select as parameter: 3 V = in1 selected (LTspice testbench), 0 V = in0 selected
.param sv=3

xu1 s a b out Mem_mux
V1  a 0 PULSE(3 0 0 1m 1m 1 2)
V2  b 0 PULSE(3 0 0 1m 1m 2 4)
V3  s 0 dc='sv'

* LTspice: .tran 1s 10s (print interval only); 10 ms used here, same tstop.
.tran 10m 10
.probe tran v(a) v(b) v(s) v(out) v(xu1.vout1) v(xu1.vout2) v(xu1.mux_o) v(xu1.s_bar)

* ---- self-check ----------------------------------------------------------
.param vthr=2.0
* expected logic of out for ab = 00,10,01,11
.param w00=1 w10=0 w01=1 w11=0
.measure tran v_ab00 find v(out) at=0.5
.measure tran v_ab10 find v(out) at=1.5
.measure tran v_ab01 find v(out) at=2.5
.measure tran v_ab11 find v(out) at=3.5
* n_err = number of windows with wrong logic level; 0 = PASS
.measure tran n_err param='abs(((v_ab00>vthr)?1:0)-w00)+abs(((v_ab10>vthr)?1:0)-w10)+abs(((v_ab01>vthr)?1:0)-w01)+abs(((v_ab11>vthr)?1:0)-w11)'

* every .alter lists ALL changed params (does not rely on cumulative behaviour)
.alter s=0 selects in0 (b): out = NOT b
.param sv=0 w00=1 w10=1 w01=0 w11=0

.end
