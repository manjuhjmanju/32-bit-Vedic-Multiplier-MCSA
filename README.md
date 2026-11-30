# 32-bit Vedic Multiplier using Modified Carry Select Adder (MCSA)

32-bit Vedic multiplier based on the Urdhva Tiryakbhyam sutra, with a Modified Carry Select Adder (RCA + BEC + MUX) for partial product addition. Designed in Verilog, simulated, and synthesized with Cadence Genus in 45 nm GPDK technology.

## Project Overview

A Vedic multiplier splits a large multiplication into smaller multiplications and adds the shifted partial products. This project builds a 32x32 multiplier from the same method repeated at every level (4-bit, 8-bit, 16-bit, 32-bit), and uses an MCSA instead of a plain ripple carry adder to add the partial products.

## Architecture

- **4x4 Urdhva block:** vertical and crosswise multiplication, column by column.
- **Combine block:** the operands are split into halves, giving partial products P00, P01 (two cross terms) and P02. The cross terms are added and shifted, then joined with P00 and P02.
- **MCSA:** every 4-bit group has an RCA (carry-in = 0), a BEC (gives RCA + 1) and a MUX that selects using the previous carry.
- **Clocked wrapper:** input registers and an output register, so the design is synchronous. Latency is 2 clock cycles.

Hierarchy: `urdhva4` > `vedic8` > `vedic16` > `vedic32` > `vedic_32x32_mcsa` (top)

## Key Features

- 32 x 32 bit unsigned multiplication, 64-bit product
- Urdhva Tiryakbhyam method at every level
- Modified Carry Select Adder (RCA + BEC + MUX)
- Synchronous design with active-low reset (`rst_n`)
- Synthesized in 45 nm GPDK (SVT, slow corner)

## Repository Structure

| File | Description |
|------|-------------|
| `mcsl.v` | Design file (top module: `vedic_32x32_mcsa`) |
| `mcsl_tb.v` | Self-checking testbench |
| `constraints.sdc` | Timing constraints (10 ns clock) |
| `synth.tcl` | Genus synthesis script |
| `reports/` | Area, power, timing and gate reports |
| `images/` | Simulation waveform |

## Simulation

- Testbench: `mcsl_tb`
- Directed tests: 15 (including corner cases such as `FFFFFFFF x FFFFFFFF`, `0 x FFFFFFFF`, `80000000 x 80000000`)
- Random tests: 500
- Result: **ALL TESTS PASSED**

![Simulation waveform](images/waveform.png)

## Synthesis (Cadence Genus, 45 nm GPDK)

Run inside the folder that has `mcsl.v` and `constraints.sdc`:

```
genus -f synth.tcl
```

| Parameter | Result |
|-----------|--------|
| Clock | 10 ns (100 MHz) |
| Cell area | TBD |
| Total power | TBD |
| Timing slack | TBD |

## Tools Used

- Verilog HDL
- Xilinx Vivado
- Cadence SimVision
- Cadence Genus
- GPDK 45 nm library

## Project Status

RTL design, simulation and logic synthesis are completed. Physical design (floorplan, placement, routing) is in progress.

## Authors

- Manjunath H J

## Reference

Gupta et al., "Design and Implementation of Efficient 32-Bit Vedic Multiplier," DICCT 2025.
