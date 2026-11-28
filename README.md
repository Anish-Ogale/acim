# 64 x 64 SRAM Compute-in-Memory Macro

Analog / mixed-signal design of a SkyWater **sky130A** SRAM compute-in-memory
(CIM) macro: a 64 x 64 array of 8T bit-cells for **8-bit × 8-bit bit-serial
MAC** operations. Eight-bit weights are bit-sliced across columns, and 8-bit
activations are streamed bit-serially across cycles; each column accumulates
the partial sum on its read bitline.

**Status:** cell and column characterization (pre-layout, schematic level).
The 8T cell is functional. The original voltage-mode 64-row read path is not
viable as built; the current design direction is a reduced read-port current
plus a current-mode (virtual-ground / TIA) column readout. See
[`docs/plan.md`](docs/plan.md) for the full review, measurements, and roadmap.

| Item | Value |
|---|---|
| Process | SkyWater sky130A (130 nm) |
| Supply | 1.8 V |
| Cell | 8T, decoupled read port |
| Array | 64 rows x 64 columns, 1 bit/cell |
| Tools | Xschem 3.4.8, ngspice 47, Python 3 |
| Readout (target) | current mode into a virtual ground, 8:1 column mux |

## Current results at a glance

| Benchmark | Setup | Result |
|---|---|---|
| Single 8T cell functionality | Non-destructive read, write 0/1, state retention | Functional |
| 4-cell replica PVT sweep | `tt`/`ss`/`ff`, -40°C to 125°C, `k = 0..4` | 60/60 pass; worst \|error\| = 0.0795 LSB at `ff` / -40°C / `k = 2`; 0.42 LSB margin to 0.5 LSB |
| 4×8 + replica 8-bit × 8-bit bit-serial MAC | `tt`/`ss`/`ff`, 3 vectors | 9/9 exact integer reconstruction; mixed vector = 56919 |
| 64-row scaling study | Voltage mode at 3.2 pF / 1 ns; current mode | Voltage mode collapses to 0.004 V at `k = 64`, linear only to ~8–16 rows. Current mode is linear via KCL but pulls 12.3 mA/col at 192 µA/cell, motivating a read-port resize to `W=0.42 / L=1.0–2.0` |

![8-bit MAC waveforms](docs/figures/mac_waveforms.png)

*Mixed-vector 8-bit × 8-bit MAC waveforms at `tt` (`A=[173,89,214,42]`, `W=[118,201,55,163]`, ideal MAC = 56919).*

Detailed tables, corner sweeps, and the argument for current mode are in
[`docs/plan.md`](docs/plan.md).

## Repository layout

```
.
├── README.md
├── Makefile                 # netlist + run the characterization scripts
├── env.sh                   # PDK_ROOT / PDK / PATH
├── xschemrc                 # project Xschem config (library paths, netlist dir)
├── .spiceinit               # ngspice + sky130 model settings
├── .gitignore
├── xschem/                  # all schematics, symbols, and testbenches (flat)
│   ├── cell8t.sch / .sym    # 8T cell — single source of truth
│   ├── tb_cell8t.sch        # single-cell write/read testbench
│   ├── tb_col4.sch          # 4-cell shared read bitline testbench
│   ├── sram_6t*.sch         # 6T reference cells (read-disturb reference)
│   ├── sram_8t.sch          # older flat 8T + TB (superseded, kept for reference)
│   ├── 4t_cross_sram.sch    # cross-coupled inverter latch (learning artifact)
│   └── archive/             # byte-identical duplicates kept out of the way
├── sim/                     # simulation / characterization harness
│   ├── corner_sweep.py      # tt/ss/ff sweep of the 4-cell read
│   ├── temp_sweep.py        # -40/27/85/125 C sweep
│   ├── col_scale.py         # standalone 64-row read-bitline scaling study
│   ├── verify_replica.py    # PVT + weight-count check against a replica column
│   ├── run_mac_demo.py      # 4x8 + replica bit-serial MAC demo and plot
│   ├── netlist/             # generated netlists (gitignored)
│   └── results/             # CSV / text / plots (small ones committed)
├── docs/
│   ├── plan.md              # design review, measured status, roadmap
│   ├── design-log/          # one entry per working session
│   └── figures/
│       └── mac_waveforms.png  # mixed-vector MAC demo plot
├── pdk/                     # PDK notes and version pinning
├── layout/                  # Magic / KLayout / GDS (planned)
├── verilog/                 # behavioral model + cocotb (planned)
└── scripts/                 # setup, lint, and plot helpers
```

Schematics are intentionally kept **flat** in `xschem/` for now: Xschem
resolves symbols next to the schematic, and `tb_*` testbenches instantiate
`cell8t.sym`. Splitting into `cells/` / `blocks/` / `tb/` is a later refactor
that must add the directories to `XSCHEM_LIBRARY_PATH` first.

## Quick start

Prerequisites: Xschem, ngspice, Python 3, and a sky130A PDK install.

```bash
source env.sh                 # sets PDK_ROOT=$HOME/.volare, PDK=sky130A
make netlist                  # xschem -> sim/netlist/*.spice
make sim-col4                 # 4-cell corner sweep -> sim/results/
make sim-temp                 # temperature sweep
make sim-colscale             # 64-row scaling study
```

`make sim` runs all three. Generated netlists go to `sim/netlist/` and are not
committed. Run commands from the repository root so `./xschemrc` and
`./.spiceinit` are picked up.

### Script usage

```bash
# 4-cell shared-column sweep (needs a netlisted tb_col4.spice)
python3 sim/corner_sweep.py sim/netlist/tb_col4.spice
python3 sim/temp_sweep.py   sim/netlist/tb_col4.spice

# Standalone read-bitline scaling; writes its own netlists
python3 sim/col_scale.py --rows 64 --ks 0,1,2,4,8,16,32,64 \
    --caps 800f,3.2p --windows 1n

# Full PVT + weight-count verification against an all-ones replica column
python3 sim/verify_replica.py sim/netlist/tb_col4.spice

# 4x8 + replica bit-serial MAC demo; checked-in plot: docs/figures/mac_waveforms.png
python3 sim/run_mac_demo.py sim/netlist/tb_col4.spice
```

`col_scale.py` takes `--lib` (default `$PDK_ROOT/sky130A/libs.tech/combined/sky130.lib.spice`),
`--corner`, `--temp`, `--rows`, `--ks`, `--caps`, `--windows`, and the
precharge/read-device widths.

`verify_replica.py` sweeps `tt`/`ss`/`ff` x `-40/27/85/125 C` x `k=0..4` (60
cases), rewrites the compute-cell `.ic` values, keeps the replica column and
both bitlines initialized to 1, strips `plot` commands, and reports
`k_est`, error, pass/fail, overall pass rate, and worst-case error margin
against the 0.5 LSB threshold. It works on a temporary copy, so the input
netlist is never modified; it exits non-zero if any case fails.

`run_mac_demo.py` extracts the `.lib` path, `cell8t` subcircuit, and pin order
from the source testbench, builds a 4-row x 8-column array plus a 4-cell
all-ones replica column, and runs the 8-cycle bit-serial MAC (4 ns/cycle,
32.5 ns total). It compares the reconstructed integer MAC with the exact
dot product for three vectors at `tt`/`ss`/`ff`; the checked-in mixed-vector
waveforms are in [`docs/figures/mac_waveforms.png`](docs/figures/mac_waveforms.png).
The Sky130 library sets `.option scale=1.0u`, so the generated geometry is in
microns without a unit suffix (`W=8 L=0.15` = 8 um / 0.15 um).

## Design direction

1. Keep the 8T cell: 6T storage + decoupled 2-NMOS read port, so reads do not
   disturb the stored value.
2. Shrink the read port (`W=0.42 / L=1.0-2.0`) so a 64-row column carries
   0.9-1.7 mA instead of 12 mA.
3. Read in **current mode into a virtual ground** (TIA holds the RBL at a fixed
   bias), so column currents add exactly and the cell behaves as a current
   source. Use an 8:1 column mux to cut peak power.
4. Map 8-bit weights to 8 one-bit cells and bit-slice activations over 8
   cycles; accumulate digitally. This keeps a bit-accurate Python golden model
   possible.
5. Do not jump to 64 x 64. First build an 8x8 or 16x16 sub-array with decoder,
   precharge/bias, mux, and one ideal TIA, and validate it against the golden
   model.

Roadmap and exit criteria: [`docs/plan.md`](docs/plan.md) sections 4-5.

