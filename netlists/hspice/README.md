# HSPICE port of the memristor-CMOS netlists

This directory holds a Synopsys HSPICE port of the LTspice development netlists in `../` (binarized memristor "erzhi", memristor-ratioed AND/OR, NAND/NOR/XOR block, 2:1 and 4:1 memristor multiplexers, signal-restoring full adder and the 1-bit ALU). The LTspice files are untouched and remain the reference.

> **Status: ported syntax, untested.** The files were written by reasoning about HSPICE syntax only; HSPICE was not available when they were created, so nothing here has been run. Before trusting anything, run `tb_mand.sp` and `tb_mux2.sp` on an HSPICE installation and compare the waveforms with the LTspice results in [`../../docs/figures`](../../docs/figures) (for example `fig07_mrl_node_waveforms.png`, `fig10_mux2to1_waveforms.png`).

## Files

| File | Kind | Ported from | Contents |
|---|---|---|---|
| `models_ptm180.sp` | models | `inverter.sub` (identical cards in `or_xor_and.sub`, `inverter_mux.sub`) | PTM 180 nm BSIM3v3 (`level=49`) `nch` / `pch`, and `.param lch wn wp` |
| `erzhi.sp` | subckt | `erzhi.sub` | behavioral binary memristor (`te be r1 r0 x0 vth`) |
| `mand.sp` | subckt | `MAND.sub` | MRL AND (`n001 n002 vout`) |
| `mor.sp` | subckt | `MOR.sub` | MRL OR |
| `inverter.sp` | subckt | `inverter.sub` | CMOS inverter on global node `vdd` |
| `or_xor_and.sp` | subckt | `or_xor_and.sub` | NAND, NOR (MRL + inverter) and XOR (PMOS/NMOS pass stage) |
| `mem_mux.sp` | subckt | `Mem_mux.sub` | 2:1 inverting MUX, pins `s in1 in0 inv_out` |
| `mux_four_to_one.sp` | subckt | `Mux_four_to_one.sub` | 4:1 MUX from three `Mem_mux` |
| `tb_memristor_iv.sp` | testbench | `true_test.scp` | single device, 1.3 V / 1 Hz sine, pinched hysteresis |
| `tb_mand.sp` | testbench | `testing_sub_and.scp` | MRL AND |
| `tb_mor.sp` | testbench | `testing_sub_or.scp` | MRL OR |
| `tb_or_xor_and.sp` | testbench | `testbench_or_xor_and.scp` | NAND/NOR/XOR |
| `tb_mux2.sp` | testbench | `testbench_Mem_mux.scp` | 2:1 MUX, two select values via `.alter` |
| `tb_mux4.sp` | testbench | `testbench_four_to_mux .scp` | 4:1 MUX, four select codes via `.alter` |
| `tb_full_adder_restored.sp` | testbench | `signal_reduction_full_adder.scp` | 8 MRL gates + 7 inverters, Cin = 0 and 1 |
| `tb_alu_1bit.sp` | testbench | `1_bit_alu_memristor_new_design.scp` | final 1-bit ALU, eight opcode runs via `.alter` |

The legacy `inverter_mux.sub` (diode-based mux, older ALU revisions) is not ported: the final ALU does not instantiate it.

### Include structure

The subcircuit files contain **no** `.include`. Every testbench includes exactly the files it needs, each once, so HSPICE never sees a duplicate `.subckt`. Dependency order (also the include order in the testbenches):

```
models_ptm180.sp          (nch, pch, wn/wp/lch)
erzhi.sp                  (memristor)
mand.sp   mor.sp          (need erzhi)
inverter.sp               (needs models)
or_xor_and.sp             (needs mand, mor, inverter, models)
mem_mux.sp                (needs mand, mor, inverter)
mux_four_to_one.sp        (needs mem_mux)
```

| Testbench | Includes |
|---|---|
| `tb_memristor_iv` | erzhi |
| `tb_mand` / `tb_mor` | erzhi, mand / mor |
| `tb_or_xor_and` | models, erzhi, mand, mor, inverter, or_xor_and |
| `tb_mux2` | models, erzhi, mand, mor, inverter, mem_mux |
| `tb_mux4` | as `tb_mux2` plus mux_four_to_one |
| `tb_full_adder_restored` | models, erzhi, mand, mor, inverter |
| `tb_alu_1bit` | all of the above (or_xor_and, mem_mux, mux_four_to_one) |

Includes are relative paths, so **run HSPICE from this directory**.

## How to run

```sh
cd netlists/hspice
mkdir -p out
hspice -i tb_mux2.sp -o out/tb_mux2          # -> out/tb_mux2.lis, .tr0 (waveforms), .mt0 (.measure results)
```

(`hspice tb_mux2.sp -o out/tb_mux2` also works on most installations.) Runs with `.alter` blocks write one result set per run (`.tr0`, `.tr1`, ... and `.mt0`, `.mt1`, ...). Open the `.tr*` files in WaveView / Custom WaveView. All testbenches use `.option post=2 probe`, so only the `.probe`d signals are saved.

### Self-check

Each testbench has `.measure` statements that sample the output in the middle of every input window (the PULSE timing is documented in each file's header) and a final `n_err` measure that counts windows whose logic level (`v > vthr`, 1.5 V for the 3 V MRL gates, 2 V otherwise) differs from the expected truth table. **`n_err = 0` means PASS.** Look for it in the `.mt*` file or the `.lis` listing. `tb_memristor_iv.sp` instead checks the HRS/LRS current ratio (about 100) and the sign of the state variable.

### ALU opcode runs (`tb_alu_1bit.sp`)

| Run | op3 op2 op1 op0 | Cin | Operation |
|---|---|---|---|
| base | 0000 | 0 | NAND |
| `.alter` | 0001 | 0 | NOR |
| `.alter` | 0010 | 0 | SUM |
| `.alter` | 0011 | 0 | XOR |
| `.alter` | 1100 | 0 | OR |
| `.alter` | 1101 | 0 | AND |
| `.alter` | 0111 | 0 | XNOR |
| `.alter` | 0110 | 1 | SUB |
| `.alter` | 0010 | 1 | SUM with carry in |

The bits are `.param b_op3 b_op2 b_op1 b_op0 b_cin b_less`, multiplied by `vlog = 3` V in the DC sources; the expected output / carry-out truth tables are `.param eo.. / ec..`. Every `.alter` block re-lists all parameters, so it does not matter whether your HSPICE version treats `.alter` changes as cumulative. The opcode meaning was verified by tracing the netlist: `op3` / `op2` XOR the A / B operands, `op1 op0` select the 4:1 MUX (`00` NAND, `01` NOR, `10` SUM-or-SLT, `11` XOR), which reproduces the opcode table in the top-level README. SLT (`1x10`) is not covered by a run; set `b_op3=1 b_op1=1 b_op0=0` and `b_less` to try it.

## LTspice to HSPICE syntax mapping

| LTspice | HSPICE (this port) |
|---|---|
| `.lib erzhi.sub` used as include | `.include 'erzhi.sp'`, once per testbench; no includes inside subcircuit files |
| `.SUBCKT erzhi TE BE` + `.params R1=.. R0=.. X0=..` inside | `.subckt erzhi te be r1=10k r0=1meg x0=-2 vth=1.2` (parameters on the subckt line, overridable per instance) |
| `.func dx(V,X)=IF(c,a,b)` | `.param dxf(vin,xs,vt)='c ? a : b'` (ternary, device constants passed as arguments) |
| `.func Rm(x)=IF(X<0,R0,R1)` | `.param rmf(xs,rhi,rlo)='xs<0 ? rhi : rlo'` |
| `Gx 0 XSV value={dx(V(TE,BE),V(XSV,0))}` | `Gx 0 xsv cur='dxf(v(te,be),v(xsv),vth)'` |
| `Gm TE BE value={Gm(...)}` | `Gm te be cur='v(te,be)/rmf(v(xsv),r0,r1)'` |
| `Cx XSV 0 {1}` | `Cx xsv 0 1 ic='x0'` |
| `.ic V(XSV)=X0` | `.ic v(xsv)='x0'` (inside the subckt) |
| `.model NMOS NMOS Level=49 ...` (card repeated in each .sub) | one `models_ptm180.sp`: `.model nch nmos level=49 ...`, `.model pch pmos ...` |
| `M_n out in 0 0 NMOS l=180nm` (no W) | `Mn out in 0 0 nch w='wn' l='lch'` (`wn=400n`, `wp=800n`, `lch=180n`) |
| `Vdd Vdd 0 5` inside every inverter subckt | `.global vdd`, `.param vsup=5`, `Vsupply vdd 0 dc='vsup'` in the testbench |
| `PULSE(V1 V2 Td Tr Tf Ton Tper Ncycles)` | `PULSE(v1 v2 td tr tf pw per)` (Ncycles dropped; zero edge times written as 1u) |
| `SINE(0 1.3 1 0 0 0 0)` | `SIN(0 1.3 1 0 0 0)` |
| `GND` node | node `0` |
| `.tran 1s 10s` (print interval 1 s) | `.tran 10m 10`: in HSPICE the first argument is also an internal step ceiling, so a finer one is used; stop time unchanged |
| `.tran 0 3s 0 3m` | `.tran 3m 3` and `.option delmax=3m` |
| `.backanno`, `.end` | `.backanno` removed; `.end` kept |
| `Ix(U1:BE)` plot | 0 V sense source `Vsns` and `i(vsns)` |
| `.step` / `.dc` source edits per run | `.param` driven sources and `.alter` blocks |
| `.plt` / waveform viewer | `.option post=2 probe` + `.probe tran ...` |
| (none) | `.measure tran ... find v(x) at=...` for self-checking; `.option method=gear runlvl=5` for the abrupt memristor switching |
| `l=180nm` | `l=180n` (`m` is milli, `meg` is mega in both tools) |

Smooth (tanh-based) variants of `dxf` / `rmf` are provided as comments in `erzhi.sp`. The binary IF behaviour is the default, to match LTspice.

## Assumptions and differences from the LTspice runs

- **MOSFET widths.** The LTspice netlists specify only `l=180nm`, so LTspice used its default W (100 u). The port uses the widths from the paper, NMOS 400 nm / PMOS 800 nm, set by `.param wn wp lch` in `models_ptm180.sp`. This changes drive strength and gate capacitance compared with the archived LTspice waveforms. To mimic LTspice, add `.param wn=100u wp=100u` after the model include in a testbench.
- **Supply.** One shared 5 V supply on global node `vdd` per testbench instead of one source inside every inverter subcircuit (same voltage as before).
- **Model cards.** PTM cards copied unchanged (blank lines removed). `Cta/Ctp/Pta/Ptp` are not BSIM3v3 parameters; expect "unknown parameter" warnings, not errors.
- **Time step.** The print step is 10 ms instead of LTspice's 1 s (see table); `.measure` samples are interpolated on the simulated points.
- **Pass/fail thresholds** (`vthr`) and the 4:1 MUX sample times were derived by hand from the PULSE timing and the expected logic, not from a run.
- **Risky constructs** to check first if HSPICE rejects a file: parameter functions called with `v()` arguments inside `cur=` (fallback: inline ternaries, see `erzhi.sp`); `.ic` inside a subcircuit (fallback in `erzhi.sp`); ternaries inside `.measure ... param=` (the `n_err` lines can simply be deleted); ternary in the `Eref` source of `tb_mux4.sp`; `.param` changes inside `.alter`.
- No `ngspice` or other simulator was used to check the syntax.

## Parameter note

The paper's reported results use R_ON = 100 kOhm, R_OFF = 10 MOhm, a +-0.2 V threshold and 1.8 V logic. These netlists follow the archived development netlists (Feb to Apr 2021): **R_ON = 10 kOhm, R_OFF = 1 MOhm, Vth = +-1.2 V, 3 V input pulses and a 5 V inverter supply**. To reproduce the paper configuration, change the defaults on the `.subckt erzhi` line of `erzhi.sp` to `r1=100k r0=10meg vth=0.2` (or override them on an `erzhi` instance in a device-level testbench), lower the input pulse amplitudes and `vsup` to 1.8 V, and re-derive the thresholds in the `.measure` checks.
