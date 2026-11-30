* or_xor_and.sp -- NAND / NOR / XOR block, HSPICE port of or_xor_and.sub
* Requires (included once by the testbench): erzhi.sp mand.sp mor.sp inverter.sp
*   models_ptm180.sp.  No .include here.  Global node vdd must be driven.
* Pins: a b c_and c_or c_xor
*   c_and = NAND(a,b)  (MRL AND + restoring inverter)   [name kept from LTspice]
*   c_or  = NOR(a,b)   (MRL OR  + restoring inverter)
*   c_xor = XOR(a,b)   via PMOS/NMOS pass stage controlled by c_or
.subckt or_xor_and a b c_and c_or c_xor
x1 a b c_and_inv MAND
x_inv1 c_and_inv c_and inverter
x2 a b c_or_inv MOR
x_inv2 c_or_inv c_or inverter
* pass stage: PMOS passes NAND when NOR=0, NMOS pulls low when NOR=1
* (PMOS bulk tied to c_and exactly as in the LTspice netlist)
m_p c_xor c_or c_and c_and pch w='wp' l='lch'
m_n c_xor c_or 0     0     nch w='wn' l='lch'
.ends or_xor_and
