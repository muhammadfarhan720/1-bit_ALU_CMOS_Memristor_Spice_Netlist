* tb_memristor_iv.sp -- single-memristor pinched-hysteresis sweep (HSPICE port of true_test.scp)
* Run from this directory:  hspice -i tb_memristor_iv.sp -o out/tb_memristor_iv
* Sine 1.3 V / 1 Hz against the +-1.2 V development threshold.
*   LTspice:  V3 N001 GND SINE(0 1.3 1 0 0 0 0)   .tran 0 3s 0 3m
*   HSPICE :  SIN(vo va freq td theta phase) ; Ncycles dropped ; max step 3 ms
.option post=2 probe
* method=gear/runlvl=5 help the abrupt (IF-type) memristor switching converge
.option method=gear runlvl=5
.option measdgt=6 delmax=3m

.include 'erzhi.sp'

V3   n001 0    SIN(0 1.3 1 0 0 0)
* 0 V sense source: i(vsns) = current INTO the memristor (LTspice plotted Ix(U1:BE))
Vsns n001 n002 dc=0
xu1  n002 0 erzhi

.tran 3m 3
.probe tran v(n001) i(vsns) v(xu1.xsv)

* ---- self-check (development parameters R1=10k, R0=1meg, Vth=1.2) --------
* v = 1.3*sin(2*pi*t): v>+1.2 for t~0.125..0.375 (-> LRS), v<-1.2 for t~0.625..0.875 (-> HRS)
* At t=0.1 and 0.4 (and 0.6 / 0.9) |v| = 0.764 V, but the device is in HRS vs LRS:
*   i(0.1)~0.76uA (HRS), i(0.4)~76uA (LRS), i(0.6)~-76uA (LRS), i(0.9)~-0.76uA (HRS)
.measure tran i_up    find i(vsns) at=0.1
.measure tran i_dn    find i(vsns) at=0.4
.measure tran i_neg_a find i(vsns) at=0.6
.measure tran i_neg_b find i(vsns) at=0.9
.measure tran i_zero  find i(vsns) at=0.5
.measure tran x_t0p5  find v(xu1.xsv) at=0.5
.measure tran x_t1p0  find v(xu1.xsv) at=1.0
.measure tran ratio_pos param='i_dn/i_up'
.measure tran ratio_neg param='i_neg_a/i_neg_b'
* n_err = 0 -> PASS (resistance ratio ~100 on both branches, state flips sign)
.measure tran n_err param='((ratio_pos>10)?0:1)+((ratio_neg>10)?0:1)+((x_t0p5>0)?0:1)+((x_t1p0<0)?0:1)'

.end
