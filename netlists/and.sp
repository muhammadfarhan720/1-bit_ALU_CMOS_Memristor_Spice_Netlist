* RRAM-TAND Gate
* Fig. 3 from "High-Density Memristor-CMOS Ternary Logic Family"
* Netlist by Jason K. Eshraghian, University of Michigan

* Input Signals
*V1 N001 GND PWL(0s 0V 2.9u 0V 3u 0.5V 5.9u 0.5V 6u 1V)
*V2 N002 GND PWL(0s 0V 0.9u 0V 1u 0.5V 1.9u 0.5V 2u 1V
*+2.9u 1V 3u 0V 3.9u 0V 4u 0.5V 4.9u 0.5V 5u 1V 5.9u 1V 6u 0V
*+6.9u 0V 7u 0.5V 7.9u 0.5V 8u 1V 8.9u 1V)

VSin N001 GND SINE( 0 1 1000 0 0 0 10)


* TAND Gate
XU1 gnd N001 erzhi
*XU2 Out N002 FLT2 MEM_KNOWM Ron=100 Roff=10000 Von=0.2 Voff=0.2 TAU=5E-10 x0=0


*C1 Out GND 47f ic=0
*R1 Out GND 1

* Simulation & Libraries
.tran 1ms 10ms 
.lib erzhi.sub
.backanno
.end
