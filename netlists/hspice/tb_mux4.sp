* tb_mux4.sp -- memristor 4:1 MUX (HSPICE port of "testbench_four_to_mux .scp")
* Run from this directory:  hspice -i tb_mux4.sp -o out/tb_mux4     (4 runs: .alter)
* Mux_four_to_one pins: s0 s1 in11 in10 in01 in00 out
*   out = s1 ? (s0 ? in11 : in10) : (s0 ? in01 : in00)      (non-inverting)
* LTspice testbench: s0 = 3 V, s1 = 0 V  -> out follows in01 (run 1).  .alter adds the
* other three select codes.  Input pulse width / period (s):
*   in11 1/2   in10 2/4   in01 4/8   in00 8/16 ; tstop 20 s
* An ideal E-source 'ref' selects the expected input; out is compared with it at 8 times
* that are mid-window for every input.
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
.include 'mux_four_to_one.sp'

.global vdd
.param vsup=5
Vsupply vdd 0 dc='vsup'

* select bits (1 = 3 V)
.param s0b=1 s1b=0
.param vlog=3

xu1 s0 s1 in11 in10 in01 in00 out Mux_four_to_one
V1  in11 0 PULSE(3 0 0 1m 1m 1 2)
V2  in10 0 PULSE(3 0 0 1m 1m 2 4)
V3  in01 0 PULSE(3 0 0 1m 1m 4 8)
V4  in00 0 PULSE(3 0 0 1m 1m 8 16)
V5  s0 0 dc='s0b*vlog'
V6  s1 0 dc='s1b*vlog'

* ideal reference = the input the select code should route to out
Eref ref 0 vol='(s1b>0.5) ? ((s0b>0.5) ? v(in11) : v(in10)) : ((s0b>0.5) ? v(in01) : v(in00))'

* LTspice: .tran 1s 20s (print interval only); 10 ms used here, same tstop.
.tran 10m 20
.probe tran v(in11) v(in10) v(in01) v(in00) v(s0) v(s1) v(out) v(ref) v(xu1.mo1) v(xu1.mo2)

* ---- self-check: logic level of out must equal logic level of ref --------
.param vthr=2.0
.measure tran vo1 find v(out) at=0.5
.measure tran vo2 find v(out) at=1.5
.measure tran vo3 find v(out) at=2.5
.measure tran vo4 find v(out) at=3.5
.measure tran vo5 find v(out) at=5.5
.measure tran vo6 find v(out) at=9.5
.measure tran vo7 find v(out) at=13.5
.measure tran vo8 find v(out) at=17.5
.measure tran vr1 find v(ref) at=0.5
.measure tran vr2 find v(ref) at=1.5
.measure tran vr3 find v(ref) at=2.5
.measure tran vr4 find v(ref) at=3.5
.measure tran vr5 find v(ref) at=5.5
.measure tran vr6 find v(ref) at=9.5
.measure tran vr7 find v(ref) at=13.5
.measure tran vr8 find v(ref) at=17.5
* n_err = number of sample times where logic(out) != logic(ref); 0 = PASS
.measure tran n_err param='abs(((vo1>vthr)?1:0)-((vr1>vthr)?1:0))+abs(((vo2>vthr)?1:0)-((vr2>vthr)?1:0))+abs(((vo3>vthr)?1:0)-((vr3>vthr)?1:0))+abs(((vo4>vthr)?1:0)-((vr4>vthr)?1:0))+abs(((vo5>vthr)?1:0)-((vr5>vthr)?1:0))+abs(((vo6>vthr)?1:0)-((vr6>vthr)?1:0))+abs(((vo7>vthr)?1:0)-((vr7>vthr)?1:0))+abs(((vo8>vthr)?1:0)-((vr8>vthr)?1:0))'

.alter s1s0=00 selects in00
.param s0b=0 s1b=0
.alter s1s0=10 selects in10
.param s0b=0 s1b=1
.alter s1s0=11 selects in11
.param s0b=1 s1b=1

.end
