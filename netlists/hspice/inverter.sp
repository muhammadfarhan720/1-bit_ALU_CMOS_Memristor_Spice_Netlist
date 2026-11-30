* inverter.sp -- CMOS inverter / level restorer, HSPICE port of inverter.sub
* Requires (included once by the testbench): models_ptm180.sp (nch, pch, wn, wp, lch).
* Supply is the GLOBAL node vdd (testbench declares  .global vdd  and drives it);
* the LTspice subcircuit had its own internal 5 V source, removed here.
* Widths wn=400n / wp=800n come from models_ptm180.sp (LTspice gave no W).
.subckt inverter in out
Mn out in 0   0   nch w='wn' l='lch'
Mp out in vdd vdd pch w='wp' l='lch'
.ends inverter
