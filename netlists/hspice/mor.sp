* mor.sp -- memristor-ratioed OR gate subcircuit, HSPICE port of MOR.sub
* Requires (included once by the testbench): erzhi.sp.  No .include here.
* Pins: n001 n002 vout.  Both memristors have their BE on vout.
.subckt MOR n001 n002 vout
xu1 n001 vout erzhi
xu2 n002 vout erzhi
.ends MOR
