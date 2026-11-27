# 8-bit ALU using Verilog

A small combinational arithmetic logic unit with eight operations and three status flags. The project covers RTL design, simulation using Icarus Verilog, and generic gate-level synthesis using Yosys. It was developed and run on EDA Playground.

## Design

The ALU takes two 8-bit inputs (`A` and `B`) and a 3-bit operation selector (`OP`). The output `Y` is 8 bits wide. There is no clock or reset because the design does not store any state.

| OP | Operation | Result |
| --- | --- | --- |
| 000 | Addition | A + B |
| 001 | Subtraction | A - B |
| 010 | AND | A & B |
| 011 | OR | A OR B |
| 100 | XOR | A XOR B |
| 101 | NOT | ~A |
| 110 | Increment | A + 1 |
| 111 | Decrement | A - 1 |

The NOT, increment and decrement operations ignore B. Arithmetic results wrap to eight bits.

- **Carry:** unsigned carry for addition/increment; unsigned borrow for subtraction/decrement. Cleared for logical operations.
- **Zero:** set when Y is zero.
- **Overflow:** set when a signed arithmetic result is outside the 8-bit two’s complement range (-128 to 127). Cleared for logical operations.

## Simulation

The self-checking testbench compares the result and all three flags against expected values. It includes one normal case for each operation and eight boundary cases, such as 255 + 1, 127 + 1 and 0 - 1.

All 16 directed tests passed in Icarus Verilog 12.0. The run lasted 160 ns. This is directed testing, not exhaustive verification.

![Simulation waveform](simulation/waveform.png)

The captured waveform shows six signals in hexadecimal where applicable; Zero was checked by the testbench but is not displayed in this capture.

[Simulation log screenshot](simulation/test_results.png)

## Synthesis

Yosys was used first to generate an optimized RTL schematic and then to map the design to generic logic cells using `synth -top alu_8bit`.

| Metric | Result |
| --- | ---: |
| Logic cells | 351 |
| Wires | 347 |
| Wire bits | 370 |
| Memories | 0 |
| Processes | 0 |

| Cell type | Count |
| --- | ---: |
| ANDNOT | 130 |
| AND | 10 |
| MUX | 10 |
| NAND | 9 |
| NOR | 30 |
| NOT | 16 |
| ORNOT | 14 |
| OR | 92 |
| XNOR | 4 |
| XOR | 36 |

The generated [netlist](synthesis/alu_netlist.v), [JSON netlist](synthesis/alu_netlist.json) and [synthesis report](synthesis/synthesis_report.txt) are included. The [RTL schematic](docs/rtl_schematic.png) is from the initial RTL synthesis run, before generic gate mapping.

These counts refer to generic logic cells, not transistors or physical chip area. No technology-specific timing, power, layout or fabrication was performed. Post-synthesis simulation has not been performed.

## Running locally

From the repository root, with Icarus Verilog and Yosys installed:

```sh
iverilog -g2012 -s alu_tb -o alu_sim rtl/alu_8bit.v testbench/alu_tb.sv
vvp alu_sim
yosys -s synthesis/run.ys
```

Open `dump.vcd` in GTKWave to inspect the waveforms. For EDA Playground, paste the RTL and testbench into the design and testbench editors, select Icarus Verilog and enable EPWave. For synthesis, select Yosys and use `synthesis/eda_run.ys` with the design editor named `design.sv`.

## Files

- `rtl/` — ALU source
- `testbench/` — self-checking testbench
- `simulation/` — screenshots from the simulation run
- `synthesis/` — scripts, netlists and synthesis statistics
- `docs/` — RTL schematic
