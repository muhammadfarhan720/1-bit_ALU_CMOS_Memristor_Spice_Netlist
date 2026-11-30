* mux_four_to_one.sp -- 4:1 multiplexer from three Mem_mux, HSPICE port of Mux_four_to_one.sub
* Requires: Mem_mux (mem_mux.sp) and everything it needs. No .include here.
* Pins: s0 s1 in11 in10 in01 in00 out
*   out = s1 ? (s0 ? in11 : in10) : (s0 ? in01 : in00)   (two inversions -> non-inverting)
.subckt Mux_four_to_one s0 s1 in11 in10 in01 in00 out
xu1 s0 in11 in10 mo1 Mem_mux
xu2 s0 in01 in00 mo2 Mem_mux
xu3 s1 mo1 mo2 out Mem_mux
.ends Mux_four_to_one
