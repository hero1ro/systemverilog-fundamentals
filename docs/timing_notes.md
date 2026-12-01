
# Day 16 — FPGA Timing Fundamentals

## Overview

This project compares combinational and registered
arithmetic datapaths in SystemVerilog.

Both modules calculate:

result = (a + b) XOR c

The arithmetic sum is widened to 9 bits.

## Combinational Datapath

- Uses always_comb.
- Does not store the result.
- Output changes in response to input changes.
- Has no clock input.

## Registered Datapath

- Uses always_ff.
- Captures the result on the rising clock edge.
- Uses a synchronous reset.
- Stores the output in a 9-bit register.

## Important Timing Concepts

### Setup Time

Minimum time data must remain stable before a
capturing clock edge.

### Hold Time

Minimum time data must remain stable after a
capturing clock edge.

### Critical Path

The path that most restricts the achievable
clock frequency.

### Maximum Clock Frequency

f_max = 1 / T_min

For an idealized same-clock register path:

T_min >= t_clock_to_Q + t_comb + t_setup

Real timing also considers clock skew and uncertainty.

## Verification

The testbench checks five input combinations,
including zero and maximum input values.

Simulation verifies functionality, not the
actual maximum clock frequency of an FPGA.

## Future Improvements

- Add pipeline stages.
- Run synthesis and timing analysis.
- Compare latency, throughput, and resource usage.
