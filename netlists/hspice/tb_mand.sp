* tb_mand.sp -- memristor-ratioed AND gate (HSPICE port of testing_sub_and.scp)
* Run from this directory:  hspice -i tb_mand.sp -o out/tb_mand
* Inputs (LTspice PULSE(3 0 0 .0001 .0001 1 2 10) / (... 2 4 10), Ncycles dropped):
*   N1 low [0,1] high [1,2] ... (period 2 s);  N2 low [0,2] high [2,4] (period 4 s)
*   window mid-points: 0.5 (N1N2=00)  1.5 (10)  2.5 (01)  3.5 (11)
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

.include 'erzhi.sp'
.include 'mand.sp'

xu1 n1 n2 vout MAND
V1  n1 0 PULSE(3 0 0 0.1m 0.1m 1 2)
V2  n2 0 PULSE(3 0 0 0.1m 0.1m 2 4)

* LTspice: .tran 1s 10s  (1 s = print interval only). HSPICE tstep is also a step
* ceiling, so 10 ms is used for usable waveforms; tstop is unchanged.
.tran 10m 10
.probe tran v(n1) v(n2) v(vout) v(xu1.xu1.xsv) v(xu1.xu2.xsv)

* ---- self-check: output at the middle of each input window -------------
.param vthr=1.5
* expected logic AND: 00->0  10->0  01->0  11->1
.param w00=0 w10=0 w01=0 w11=1
.measure tran v_ab00 find v(vout) at=0.5
.measure tran v_ab10 find v(vout) at=1.5
.measure tran v_ab01 find v(vout) at=2.5
.measure tran v_ab11 find v(vout) at=3.5
* n_err = number of windows whose logic level (v > vthr) differs from expected; 0 = PASS
.measure tran n_err param='abs(((v_ab00>vthr)?1:0)-w00)+abs(((v_ab10>vthr)?1:0)-w10)+abs(((v_ab01>vthr)?1:0)-w01)+abs(((v_ab11>vthr)?1:0)-w11)'

.end
