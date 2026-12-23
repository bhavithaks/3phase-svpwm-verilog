# 3-Phase SVPWM & Dead-Time Controller

Verilog implementation of a 3-phase SVPWM controller with adjustable dead-time and a 1-cycle fault-trip shutdown. Built to practice inverter gate-drive logic and simulated in Icarus Verilog.

## What's Inside

* `rtl/svpwm_duty_gen.v` — Applies the min-max zero-sequence offset (`(vmax + vmin) >>> 1`) to get the SVPWM saddle wave (~15% better DC bus usage than plain SPWM).
* `rtl/pwm_deadtime_trip.v` — Adds a configurable blanking gap (`deadtime_clks`) so the high-side and low-side switches never turn on at the same time. Also kills both outputs on the next clock edge if `fault_trip` goes high.
* `rtl/svpwm_top.v` — Generates the symmetric up-down triangle carrier (`0` to `1000`) and wires up all three phases.
* `tb/svpwm_tb.v` — Sweeps a full 360° cycle, checks for shoot-through overlap on every clock edge, and injects a fault near the end of the cycle.

## Repo Layout

```
├── rtl/
│   ├── docs/
│   │   ├── deadtime_gap.png
│   │   ├── fault_trip.png
│   │   └── svpwm_saddlewave.png
│   ├── pwm_deadtime_trip.v
│   ├── svpwm_duty_gen.v
│   └── svpwm_top.v
├── tb/
│   └── svpwm_tb.v
└── README.md
```

## Simulation Setup

* **Clock:** 100 MHz (10 ns period)
* **Carrier range:** 0 – 1000
* **Input sine amplitude:** 550 (tested above 500 to check SVPWM headroom — duty peaks at `976` and troughs at `24`)
* **Dead-time:** `15` clocks (150 ns) — **0 shoot-through errors**
* **Fault test:** `fault_trip` asserted at `i = 300` (3,000 ns) — both `pwm_h` and `pwm_l` drop to `0` on the next clock edge

### How to Run

Using Icarus Verilog locally:

```bash
iverilog -Wall -g2012 -o svpwm.vvp rtl/*.v tb/svpwm_tb.v
vvp svpwm.vvp
gtkwave svpwm.vcd
```

It also runs on EDA Playground using **Icarus Verilog 12.0** and **EPWave**.

## Waveforms

**SVPWM duty cycles (unsigned)**  
`duty_a_out`, `duty_b_out`, and `duty_c_out` shifted 120° apart with flattened peaks (`976`) and troughs (`24`).
![SVPWM Saddle Wave](rtl/docs/svpwm_saddlewave.png)

**Dead-time gap**  
Zoomed into `pwm_h` and `pwm_l` showing the 150 ns gap where both stay low before the opposite switch turns on.
![Dead-Time Gap](rtl/docs/deadtime_gap.png)

**Fault-trip shutdown**  
All gate outputs drop to `0` as soon as `fault_trip` goes high.
![Fault Trip](rtl/docs/fault_trip.png)
