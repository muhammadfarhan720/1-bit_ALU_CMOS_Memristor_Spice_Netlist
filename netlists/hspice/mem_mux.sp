* mem_mux.sp -- memristor 2:1 inverting multiplexer, HSPICE port of Mem_mux.sub
* (the 4-pin variant with inv_out, i.e. the one used by the final ALU and by
*  Mux_four_to_one; the older 'Mem_mux .sub' with a non-inverting output is not ported).
* Requires: erzhi.sp mand.sp mor.sp inverter.sp models_ptm180.sp. No .include here.
* Pins: s in1 in0 inv_out      inv_out = NOT( s ? in1 : in0 )
.subckt Mem_mux s in1 in0 inv_out
xu1 s in1 vout1 MAND
xu2 s s_bar inverter
xu3 s_bar in0 vout2 MAND
xu6 vout1 vout2 mux_o MOR
xu7 mux_o inv_out inverter
.ends Mem_mux
