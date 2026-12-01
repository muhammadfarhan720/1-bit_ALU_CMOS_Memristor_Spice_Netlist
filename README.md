# Hybrid Memristor-CMOS 1-bit ALU : Hierarchical SPICE Netlist Design & Circuit-Level Verification

## Research paper

[An Advanced 1-bit Arithmetic Logic Unit (ALU) with Hybrid Memristor-CMOS Architecture](https://doi.org/10.36227/techrxiv.16587461.v1) : TechRxiv preprint

This repository contains the SPICE netlists, testbenches and simulation outputs for a 1-bit Arithmetic Logic Unit built from memristor ratioed logic (MRL) gates combined with CMOS inverters, pass transistors and multiplexers. The design is organised as a bottom-up `.SUBCKT` hierarchy: a custom binarized memristor model, two-memristor AND/OR gates, a NAND/NOR/XOR block, 2:1 and 4:1 multiplexers, and the 1-bit ALU that supports nine operations and cascades to N bits. Each level was verified in transient simulation before being instantiated at the next level. The design iterations (52 to 42 memristors) are preserved as separate netlists.

Tool: SPICE · CMOS: 180 nm PTM BSIM3 (Level 49) · Paper: [An Advanced 1-bit Arithmetic Logic Unit (ALU) with Hybrid Memristor-CMOS Architecture](https://doi.org/10.36227/techrxiv.16587461.v1) (TechRxiv preprint) · Authors: Muhammad Farhan Azmine, Urmi Debnath, Yeasir Arafat (BUET), 2021.

## Contents

- [Highlights](#highlights)
- [Design hierarchy](#design-hierarchy)
- [Circuits](#circuits)
- [Memristor device model](#memristor-device-model)
- [Verification methodology](#verification-methodology)
- [Simulation results](#simulation-results)
- [How to run](#how-to-run)
- [Repository structure](#repository-structure)
- [Skills demonstrated](#skills-demonstrated)
- [Citation](#citation)

## Highlights

| Metric | Result |
|---|---|
| 1-bit ALU device count | 42 memristors + 44 transistors, versus 120 transistors for a CMOS-only implementation (about 63% fewer transistors) |
| Operations | 9: NAND, NOR, SUM, SUB, XOR, XNOR, SLT, OR, AND |
| Scalability | Cascadable to N bits through the Cin / Cout / Less signals |
| Signal degradation | Worst case about 4.65% of the 1.8 V logic level (bit '0') |
| Propagation delay (as reported in the paper) | Worst case 487.38 ns versus 6794.69 ns for a CMOS-only reference in the paper's setup (92.83% lower) |
| Static power per MRL gate | 0.32 µW, computed as V²/(R_ON + R_OFF) at 1.8 V |

## Design hierarchy

```mermaid
graph BT
    erzhi["erzhi<br/>binarized memristor model"]
    MAND["MAND<br/>MRL AND (2 memristors)"]
    MOR["MOR<br/>MRL OR (2 memristors)"]
    INV["inverter<br/>CMOS level restorer"]
    OXA["or_xor_and<br/>NAND / NOR / XOR block"]
    MUX2["Mem_mux<br/>2:1 MUX"]
    MUX4["Mux_four_to_one<br/>4:1 MUX"]
    ALU["1-bit ALU<br/>1_bit_alu_memristor_new_design"]
    ALU4["4-bit ALU<br/>(paper architecture)"]
    PN["PMOS / NMOS<br/>pass stage"]

    erzhi --> MAND
    erzhi --> MOR
    MAND --> OXA
    MOR --> OXA
    INV --> OXA
    PN --> OXA
    MAND -- "x2" --> MUX2
    MOR --> MUX2
    INV --> MUX2
    MUX2 -- "x3" --> MUX4
    OXA -- "x4" --> ALU
    MAND --> ALU
    MUX2 --> ALU
    MUX4 --> ALU
    ALU -- "x4" --> ALU4
```

All netlists, testbenches and simulator outputs live in [`netlists/`](netlists/).

| Block | Subcircuit file | Ports | Memristors | MOSFETs | Function |
|---|---|---|---|---|---|
| erzhi | [`erzhi.sub`](netlists/erzhi.sub) | TE BE | 1 | 0 | Binarized threshold memristor |
| MAND | [`MAND.sub`](netlists/MAND.sub) | N001 N002 Vout | 2 | 0 | MRL AND (memristors TE-to-output) |
| MOR | [`MOR.sub`](netlists/MOR.sub) | N001 N002 Vout | 2 | 0 | MRL OR (reversed polarity) |
| inverter | [`inverter.sub`](netlists/inverter.sub) | in out | 0 | 2 | CMOS inverter / level restorer |
| or_xor_and | [`or_xor_and.sub`](netlists/or_xor_and.sub) | a b c_and c_or c_xor | 4 | 6 | NAND, NOR (MRL + restoring inverter) and XOR via PMOS/NMOS pass stage |
| Mem_mux | [`Mem_mux.sub`](netlists/Mem_mux.sub) | s in1 in0 inv_out | 6 | 4 | 2:1 MUX |
| Mux_four_to_one | [`Mux_four_to_one.sub`](netlists/Mux_four_to_one.sub) | s0 s1 in11 in10 in01 in00 out | 18 | 12 | 4:1 MUX select tree |
| 1-bit ALU (top) | [`1_bit_alu_memristor_new_design.scp`](netlists/1_bit_alu_memristor_new_design.scp) | inA inB cin Less op3..op0 → output, c_out | 42 | 44 | 9-operation ALU |

## Circuits

### Memristor ratioed logic gates

<table>
<tr>
<td align="center" width="50%"><img src="docs/figures/fig04_mrl_and.png" width="100%"><br><sub>MRL AND gate (two memristors, MAND)</sub></td>
<td align="center" width="50%"><img src="docs/figures/fig05_mrl_or.png" width="100%"><br><sub>MRL OR gate (reversed polarity, MOR)</sub></td>
</tr>
</table>

### NAND / NOR / XOR block

<img src="docs/figures/fig06_nand_nor_xor_block.png" width="650" alt="NAND, NOR and XOR block">

NAND and NOR are an MRL gate followed by a restoring CMOS inverter. XOR is produced through a PMOS/NMOS pass stage. This block (`or_xor_and.sub`) is instantiated four times in the ALU.

### Multiplexers

<table>
<tr>
<td align="center" width="50%"><img src="docs/figures/fig09_mux2to1.png" width="100%"><br><sub>2:1 MUX (Mem_mux): 6 memristors, 4 transistors</sub></td>
<td align="center" width="50%"><img src="docs/figures/fig11_mux4to1.png" width="100%"><br><sub>4:1 MUX (Mux_four_to_one): three 2:1 MUXes</sub></td>
</tr>
</table>

### 1-bit ALU

<img src="docs/figures/fig12_alu_1bit_schematic.png" width="800" alt="1-bit ALU schematic">

<sub>Top-level 1-bit ALU: 42 memristors and 44 transistors.</sub>

## Memristor device model

The device is a custom behavioural model in [`erzhi.sub`](netlists/erzhi.sub) ("erzhi" is the Chinese word for "binary"). The sign of an internal state variable selects one of two resistance states (HRS/LRS), and a threshold window holds that state when the applied voltage is small, which gives non-volatile behaviour.

- A 1 F capacitor (`Cx`) integrates a state variable X through a behavioural G-source.
- dX/dt = e^-(X-10) for V > +V_th; 0 inside the threshold window (non-volatile hold); -e^-(-X-10) for V < -V_th.
- R = R_OFF if X < 0, otherwise R_ON.
- The terminal current is I = V/R, produced by a second G-source.
- The initial state is X0 = -2 (high-resistance state, HRS).

```spice
.SUBCKT erzhi TE BE
.params R1=10000 R0=1000000 X0=-2
.func dx(V,X)= IF(V>1.2,1/EXP(X-10),IF(V>-1.2,0,-1/EXP(-X-10)))
.func Rm(x) = IF(X<0,R0,R1)
.func Gm(V,X)= V/Rm(X)
Cx XSV 0 {1}
.ic V(XSV)=X0
Gx 0 XSV value = {dx(V(TE,BE),V(XSV,0))}
Gm TE BE value = {Gm (V(TE,BE),V(XSV,0))}
```

<img src="docs/figures/fig03_memristor_iv.png" width="520" alt="Pinched hysteresis I-V of the memristor model">

<sub>Pinched hysteresis I-V characteristic of the model as published in the paper (±0.2 V threshold configuration). The repository's device-level sweep is `true_test.scp` (sine source, 1.3 V amplitude against the ±1.2 V development threshold).</sub>

> **Note** (parameter note): the paper's reported results use R_ON = 100 kΩ, R_OFF = 10 MΩ, a ±0.2 V threshold and 1.8 V logic. The archived development netlists in this repository (Feb–Apr 2021) use R_ON = 10 kΩ, R_OFF = 1 MΩ, a ±1.2 V threshold, 3 V input pulses and a 5 V inverter supply. Edit the `.params` and the sources to reproduce the paper configuration.

Other device models were evaluated during development. These included a Knowm Mean-Metastable-Switch model (`Binarized_subckt.sub`) and a flux–charge model. One flux–charge run (`testing_sub_and.log`) aborted with the SPICE error "Time step too small". That failure motivated the simpler threshold (binarized) model with clean HRS/LRS states. Every gate, block and ALU run that used it completed.

## Verification methodology

Verification is bottom-up and block by block: each level is simulated in isolation with its own testbench before it is used in the next level.

| Level | Unit under test | Testbench |
|---|---|---|
| Device | Memristor I-V sweep | [`true_test.scp`](netlists/true_test.scp) |
| Gates | MRL AND, MRL OR, XOR | [`testing_sub_and.scp`](netlists/testing_sub_and.scp), [`testing_sub_or.scp`](netlists/testing_sub_or.scp), [`xor_gate.scp`](netlists/xor_gate.scp) |
| Inverter | CMOS inverter VTC (`.dc` sweep) | [`inverter.scp`](netlists/inverter.scp) |
| Composite block | NAND / NOR / XOR | [`testbench_or_xor_and.scp`](netlists/testbench_or_xor_and.scp) |
| Multiplexers | 2:1 and 4:1 MUX | [`testbench_Mem_mux.scp`](netlists/testbench_Mem_mux.scp), [`testbench_four_to_mux .scp`](netlists/testbench_four_to_mux%20.scp) |
| Adder | Full adder, with and without level restoration | [`full_adder.scp`](netlists/full_adder.scp), [`signal_reduction_full_adder.scp`](netlists/signal_reduction_full_adder.scp) |
| ALU top | 1-bit ALU | [`1_bit_alu_memristor_new_design.scp`](netlists/1_bit_alu_memristor_new_design.scp) |

### Stimulus planning

- Inputs are binary-weighted `PULSE` sources with periods of 2 s, 4 s, 8 s and 16 s. Together they act as a counter, so every input combination appears within a single transient window.
- Select and opcode lines are DC sources set per run.
- Transient analysis is `.tran 1s 10s`, extended to 20 s for the 4:1 MUX.
- The inverter transfer curve uses a `.dc` sweep.

### Signal integrity and level restoration

Memristor-ratioed stages degrade logic levels when cascaded. Every MRL gate is therefore followed by a CMOS inverter that acts as a level restorer. `signal_reduction_full_adder.scp` alternates 8 MRL gates with 7 inverters to check that levels survive a deep cascade.

### Checking approach

Outputs were checked by inspecting waveforms against the expected truth tables. The testbenches do not contain automated `.meas` checks or self-checking assertions.

### Simulation statistics (from SPICE logs)

| Testbench | Memristors | Matrix size | Sim time |
|---|---|---|---|
| 1-bit ALU (new design) | 42 | 137 | 25.5 s |
| 1-bit ALU (rev. B, notepad) | 42 | 167 | 20.5 s |
| 1-bit ALU (rev. A, google_drive) | 52 | 234 | 20.6 s |
| 4:1 MUX | 18 | 57 | 5.3 s |
| Full adder (signal-restored) | 16 | 51 | 5.1 s |
| 2:1 MUX | 6 | 21 | 1.8 s |
| NAND/NOR/XOR block | 4 | 17 | 2.5 s |

### Design iterations

| Revision | Netlist | Memristors | Change |
|---|---|---|---|
| Rev. A | [`1_bit_ALU_memristor_google_drive.scp`](netlists/1_bit_ALU_memristor_google_drive.scp) | 52 | MUX-based operand inversion with buffer inverters |
| Rev. B | [`1_bit_ALU_memristor_notepad.scp`](netlists/1_bit_ALU_memristor_notepad.scp) | 42 | Operand inversion moved to XOR blocks; buffers removed |
| Final | [`1_bit_alu_memristor_new_design.scp`](netlists/1_bit_alu_memristor_new_design.scp) | 42 | Carry-out rebuilt as NAND–NAND, i.e. Cout = AB + Cin(A⊕B); op-select remapped |

The final design uses 19% fewer memristors than rev. A.

## Simulation results

### Operation table (opcodes)

| Opcode (op3..op0) | Operation |
|---|---|
| 0000 | NAND |
| 0001 | NOR |
| 0010 | SUM |
| 0011 / 1111 | XOR |
| 0110 | SUB |
| 0111 / 1011 | XNOR |
| 1x10 | SLT |
| 1100 | OR |
| 1101 | AND |

<details>
<summary>Opcode table as published in the paper (image)</summary>

<img src="docs/figures/table1_opcodes.png" width="600" alt="Table I: ALU opcodes">

</details>

### Waveforms

<details>
<summary>MRL gate node waveforms (node C = AND, node D = OR)</summary>

<img src="docs/figures/fig07_mrl_node_waveforms.png" width="800" alt="MRL AND and OR node waveforms">

</details>

<details>
<summary>NAND / NOR / XOR block outputs</summary>

<img src="docs/figures/fig08_nand_nor_xor_waveforms.png" width="800" alt="NAND, NOR and XOR block output waveforms">

</details>

<details>
<summary>2:1 MUX internal nodes (e, f, g) and output</summary>

<img src="docs/figures/fig10_mux2to1_waveforms.png" width="800" alt="2:1 MUX waveforms">

</details>

<details>
<summary>1-bit ALU arithmetic operations</summary>

Panels, top to bottom: inputs A and B; SUM (Cin = 0); SUM (Cin = 1); SUB; SLT with Less = 1; SLT with Less = 0.

<img src="docs/figures/fig13_alu_arithmetic_waveforms.png" width="800" alt="1-bit ALU arithmetic waveforms">

</details>

<details>
<summary>1-bit ALU logic operations</summary>

Panels, top to bottom: inputs; AND; OR; XOR; NAND; NOR; XNOR.

<img src="docs/figures/fig14_alu_logic_waveforms.png" width="800" alt="1-bit ALU logic waveforms">

</details>

### Device-count comparison

| Unit | Memristors | Transistors (hybrid) | Transistors (CMOS ref.) |
|---|---|---|---|
| AND | 2 | 0 | 6 |
| OR | 2 | 0 | 6 |
| XOR | 4 | 6 | 12 |
| Inverter | 0 | 2 | 2 |
| 2-to-1 MUX | 6 | 4 | 12 |
| 4-to-1 MUX | 18 | 12 | 36 |
| 1-bit ALU | 42 | 44 | 120 |

<details>
<summary>Device-count table as published in the paper (image)</summary>

<img src="docs/figures/table2_device_count.png" width="600" alt="Table II: device count comparison">

</details>

### Propagation delay

<img src="docs/figures/table3_delay.png" width="600" alt="Table III: propagation delay comparison">

As reported in the paper, the worst-case propagation delay of the hybrid ALU is 487.38 ns, versus 6794.69 ns for the CMOS-only reference in the paper's setup (92.83% lower).

### N-bit extension

<img src="docs/figures/fig15_alu_4bit.png" width="700" alt="4-bit ALU built from four cascaded 1-bit ALUs">

<sub>Four 1-bit ALUs cascaded through Cin / Cout / Less (paper architecture).</sub>

## How to run

1. Clone the repository:
   ```bash
   git clone https://github.com/muhammadfarhan720/1-bit_ALU_CMOS_Memristor_Spice_Netlist.git
   ```
2. Open a netlist (`.scp`/`.sp`) from `netlists/` in a SPICE simulator so that the `.lib` includes resolve relatively.
3. Run the transient analysis.
4. Probe the nodes of interest, for example `V(ina)`, `V(inb)` and `V(output)` for the ALU testbench.

The `.raw`, `.op.raw`, `.log` and `.plt` files are simulator outputs from earlier runs and are kept for reference. They are regenerated when a netlist is re-run.

HSPICE-syntax versions of the model, subcircuits and testbenches (with `.measure` checks) are in [`netlists/hspice/`](netlists/hspice/).

## Repository structure

```
.
├── README.md
├── docs/
│   └── figures/                         Figures and tables from the preprint (fig03 ... fig15, table1 ... table3)
└── netlists/                         SPICE netlists, testbenches, simulator outputs
    ├── erzhi.sub                    Binarized memristor model (used by the final design)
    ├── Binarized_subckt.sub         Knowm Mean-Metastable-Switch model (evaluated, not used)
    ├── MAND.sub, MOR.sub            MRL AND / OR gates
    ├── inverter.sub                 CMOS inverter
    ├── or_xor_and.sub               NAND / NOR / XOR block
    ├── Mem_mux.sub                  2:1 MUX
    ├── Mux_four_to_one.sub          4:1 MUX
    ├── testbench_*.scp              Block testbenches (or_xor_and, Mem_mux, four_to_mux, inverter_mux)
    ├── testing_sub_and/or.scp       Gate testbenches
    ├── full_adder.scp               Full adder
    ├── signal_reduction_full_adder.scp   Level-restored full-adder cascade
    ├── 1_bit_alu_memristor_new_design.scp    Final 1-bit ALU
    ├── 1_bit_ALU_memristor_notepad.scp       ALU rev. B
    ├── 1_bit_ALU_memristor_google_drive.scp  ALU rev. A
    └── *.raw, *.log, *.plt          Simulator outputs
```

Exploratory files: `and.sp`, `true_test*.txt` and `inverter_pti.scp` are exploratory ternary-logic and device experiments adapted from J. K. Eshraghian et al., "High-Density Memristor-CMOS Ternary Logic Family". Credit for the underlying work belongs to those authors.

## Skills demonstrated

- SPICE netlisting and hierarchical `.SUBCKT` / `.lib` library design, from a single device up to a top-level ALU.
- Behavioural device modelling with B/G-sources and `.func` definitions, including initial conditions (`.ic`) for state variables.
- Circuit-level functional verification and stimulus planning: binary-weighted pulse counters that cover all input combinations in one transient window.
- Signal-integrity and level-restoration analysis for cascaded logic.
- Transient convergence debugging ("Time step too small") and model selection driven by simulator behaviour.
- Design iteration with device-count and PPA trade-offs (52 to 42 memristors; 120 to 44 transistors versus a CMOS-only reference).
- Mixed memristor–CMOS circuits with a non-volatile memory element, including decode/select logic (2:1 and 4:1 MUX trees) and datapath blocks (adder, logic unit, comparator).

## Citation

```bibtex
@article{azmine2021alu,
  title   = {An Advanced 1-bit Arithmetic Logic Unit (ALU) with Hybrid Memristor-CMOS Architecture},
  author  = {Azmine, Muhammad Farhan and Debnath, Urmi and Arafat, Yeasir},
  journal = {TechRxiv preprint},
  year    = {2021},
  doi     = {10.36227/techrxiv.16587461.v1}
}
```

Figures in `docs/figures/` are reproduced from the authors' own preprint (CC BY-NC-SA 4.0).

## Author

Muhammad Farhan Azmine — [GitHub](https://github.com/muhammadfarhan720) · [LinkedIn](https://www.linkedin.com/in/muhammad-farhan-azmine-730200150/) · [Web profile](https://muhammadfarhan720.github.io/web-profile/)
