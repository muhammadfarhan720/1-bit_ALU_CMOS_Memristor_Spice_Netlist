* tb_mor.sp -- memristor-ratioed OR gate (HSPICE port of testing_sub_or.scp)
* Run from this directory:  hspice -i tb_mor.sp -o out/tb_mor
* LTspice used PULSE(3 0 0 0 0 1 2 10); zero edge times are replaced by 1 us here
* (HSPICE substitutes tstep for a zero rise/fall time).
*   N1 low [0,1] high [1,2] (period 2 s);  N2 low [0,2] high [2,4] (period 4 s)
*   window mid-points: 0.5 (N1N2=00)  1.5 (10)  2.5 (01)  3.5 (11)
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6

.include 'erzhi.sp'
.include 'mor.sp'

xu1 n1 n2 vout MOR
V1  n1 0 PULSE(3 0 0 1u 1u 1 2)
V2  n2 0 PULSE(3 0 0 1u 1u 2 4)

* LTspice: .tran 1s 10s (print interval only); 10 ms used here, same tstop.
.tran 10m 10
.probe tran v(n1) v(n2) v(vout) v(xu1.xu1.xsv) v(xu1.xu2.xsv)

* ---- self-check ----------------------------------------------------------
.param vthr=1.5
* expected logic OR: 00->0  10->1  01->1  11->1
.param w00=0 w10=1 w01=1 w11=1
.measure tran v_ab00 find v(vout) at=0.5
.measure tran v_ab10 find v(vout) at=1.5
.measure tran v_ab01 find v(vout) at=2.5
.measure tran v_ab11 find v(vout) at=3.5
.measure tran n_err param='abs(((v_ab00>vthr)?1:0)-w00)+abs(((v_ab10>vthr)?1:0)-w10)+abs(((v_ab01>vthr)?1:0)-w01)+abs(((v_ab11>vthr)?1:0)-w11)'

.end
