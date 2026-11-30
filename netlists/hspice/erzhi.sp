* erzhi.sp -- binarized behavioral memristor ("erzhi" = binary), HSPICE port
* Port of LTspice netlists/erzhi.sub.  Contains NO .include.
*
* State variable x lives on the 1 F capacitor Cx (v(xsv)).
*   dx/dt =  exp(10-x)    for  V(te,be) >  +vth
*         =  0            for  -vth < V(te,be) < +vth   (non-volatile hold)
*         = -exp(10+x)    for  V(te,be) <  -vth
*   R = r0 (HRS) if x < 0, else r1 (LRS);   I(te->be) = V/R
* Binary IF behaviour is kept to match LTspice.
*
* Development defaults (same as the LTspice development netlists):
*   r1=10k (Ron) r0=1meg (Roff) x0=-2 (initial state = HRS) vth=1.2
* Paper values would be r1=100k r0=10meg vth=0.2 (override per instance, e.g.
*   xu1 a b erzhi r1=100k r0=10meg vth=0.2 ).
*
* User functions are defined at file level (global) and take every device
* constant as an argument, so they do not depend on subcircuit parameter scope.
* They are used inside G-source CUR= expressions with node-voltage arguments.
.param dxf(vin,xs,vt)='vin>vt ? 1/exp(xs-10) : (vin>-vt ? 0 : -1/exp(-xs-10))'
.param rmf(xs,rhi,rlo)='xs<0 ? rhi : rlo'

.subckt erzhi te be r1=10k r0=1meg x0=-2 vth=1.2
Cx   xsv 0 1 ic='x0'
.ic  v(xsv)='x0'
* state-variable integrator drive (current into the 1 F cap == dx/dt)
Gx   0 xsv cur='dxf(v(te,be),v(xsv),vth)'
* terminal current  I = V / R(x)
Gm   te be cur='v(te,be)/rmf(v(xsv),r0,r1)'
.ends erzhi

* ---------------------------------------------------------------------------
* OPTIONAL smooth variant (better Newton convergence, NOT the default).
* Replace the two .param functions above and keep the subckt unchanged.
* dv = edge width of the threshold (V), dxs = edge width of the HRS/LRS switch.
*   .param dxf(vin,xs,vt)='0.5*(1+tanh((vin-vt)/0.02))/exp(xs-10) - 0.5*(1-tanh((vin+vt)/0.02))/exp(-xs-10)'
*   .param rmf(xs,rhi,rlo)='1/( 1/rhi + (1/rlo-1/rhi)*0.5*(1+tanh(xs/0.05)) )'
* Note: the smooth dxf leaks a tiny dx/dt inside the window, so the stored
* state drifts slightly; the exact IF version above holds it exactly.
*
* FALLBACK if your HSPICE rejects user functions with v() arguments in CUR=:
* inline the ternaries, e.g.
*   Gx 0 xsv cur='v(te,be)>vth ? 1/exp(v(xsv)-10) : (v(te,be)>-vth ? 0 : -1/exp(-v(xsv)-10))'
*   Gm te be cur='v(te,be)/(v(xsv)<0 ? r0 : r1)'
* FALLBACK if .ic inside a subcircuit is not honoured: put in the testbench
*   .ic v(xu1.xsv)=-2   (one per memristor instance path) or use .tran ... uic.
