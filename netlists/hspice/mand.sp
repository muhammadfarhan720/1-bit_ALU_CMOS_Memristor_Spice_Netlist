* mand.sp -- memristor-ratioed AND gate subcircuit, HSPICE port of MAND.sub
* Requires (included once by the testbench): erzhi.sp.  No .include here.
* Pins: n001 n002 vout.  Both memristors have their TE on vout.
.subckt MAND n001 n002 vout
xu1 vout n001 erzhi
xu2 vout n002 erzhi
.ends MAND
