# SRAM Compute-in-Memory — project review and forward plan

**Date:** 2026-11-26
**Tools:** Xschem 3.4.8, ngspice 47, SkyWater sky130A (volare install at `~/.volare/sky130A`)
**Target:** 64 x 64 bit-cell array, 8T SRAM cell, 8-bit activations / 8-bit weights

---

## 0. TL;DR

1. **The cell works.** It holds state, writes 0 and 1 correctly, and the decoupled
   read port means reading does not disturb the stored value.
2. **The 64-row analog read does not work as built.** With the current read-port
   sizing (`W=0.75 / L=0.15`) one cell pulls ~192 uA and the shared read bitline
   saturates after ~4-8 rows. Your `col_scale.py` was already circling this problem.
3. **The fix is an operating-point choice, not a new cell.** Reduce the read-port
   current to ~13-25 uA/cell (`W=0.42`, `L=1.0-2.0`) and read the column in
   **current mode into a virtual ground (TIA)**, or add a real integration capacitor
   if you insist on voltage mode. Current mode is the recommended path.
4. **The RWL/WL split is the key architectural idea** you already have: `wl` is a
   per-row write wordline, `rwl` is a per-column-block read enable. Keep it.
5. **Do not scale to 64 x 64 next.** Lock the spec, rebuild the testbenches as a
   parameterized Python/ngspice harness, then build an 8x8 or 16x16 sub-array with
   decoder + precharge + readout. Scale after the sub-array is golden-model clean.

---

## 1. Inventory of what exists

| File | What it is | Verdict |
|---|---|---|
| `cell8t.sch` / `cell8t.sym` | 8T cell as a reusable subcircuit (6 pins) | **Keep, clean up.** This is the source of truth. |
| `tb_cell8t.sch` | Single-cell TB: precharge PFET, 200 fF, write/read schedule | **Keep, rebuild as parameterized TB.** |
| `tb_col4.sch` | 4 cells sharing one RBL, 800 fF, k-sweep | **Keep the idea, make N/C parameters.** |
| `corner_sweep.py` | tt/ss/ff sweep of the 4-cell read | **Keep, factor into shared harness.** |
| `temp_sweep.py` | -40/27/85/125 C sweep | **Keep, factor into shared harness.** |
| `col_scale.py` | Standalone 64-row RBL scaling experiment | **Keep, fix the idle-row model.** |
| `sram_8t.sch` | Flat 8T + full TB embedded | **Redundant.** Older version of `cell8t` + TB. Archive it. |
| `sram_6t.sch` | 6T cell + TB | **Reference only.** 6T has read disturb; 8T is the right CIM cell. |
| `sram_6t_2.sch` | 6T variant | **Reference.** |
| `untitled.sch` | Byte-identical duplicate of `sram_6t_2.sch` | **Delete / rename.** |
| `inverter.sch` | Byte-identical duplicate of `4t_cross_sram.sch` | **Delete / rename.** |
| `4t_cross_sram.sch` | Cross-coupled inverter latch + pulse | **Learning artifact.** Keep in `docs/` or archive. |
| `xschemrc` | Copy of the system xschemrc | **Replace with a small project-local rc.** |
| `.spiceinit` | `ngbehavior=hsa`, `ng_nomodcheck` | **Keep, move to `pdk/`.** |

**Biggest hygiene issues:** duplicate files, no git, no README, generated netlists
landing in `~/.xschem/simulations` (outside the project), and the project
`xschemrc` fails in batch mode because `PDK_ROOT` is not set.

---

## 2. Measured status (what I actually ran)

### 2.1 Cell storage / write

From `tb_cell8t.spice` with the original `.ic`:

| Measurement | Result |
|---|---|
| Hold `q=0` for 2 ns, all wordlines low | `q = 2.9e-8 V` (stable) |
| Write 1 (`bl=1.8`, `blb=0`, `wl` pulse) | `q = 1.8003 V`, `qb = -0.6 uV` |
| Write 0 (`bl=0`, `blb=1.8`, `wl` pulse) | `q = 3.6e-8 V` |
| Read of a stored 1 on 200 fF | RBL drops ~0.74 V in ~0.8 ns |

The cell is functional and the read is non-destructive. Good.

### 2.2 4-cell shared column (`tb_col4`, 800 fF, 6.1 ns)

| k (# of 1s) | tt | ss | ff |
|---:|---:|---:|---:|
| 0 | 1.802 | 1.802 | 1.802 |
| 1 | 1.575 | 1.611 | 1.534 |
| 2 | 1.353 | 1.422 | 1.273 |
| 3 | 1.137 | 1.237 | 1.021 |
| 4 | 0.926 | 1.055 | 0.780 |

Total drop over 4 rows: **0.876 V (tt), 0.747 V (ss), 1.022 V (ff)**;
about 0.22 V/row. Roughly linear over 4 rows, but already ~0.9 V of full-scale
for only 4 rows — there is no headroom left for 64.

### 2.3 64-row scaling (`col_scale.py`, 3.2 pF, 1 ns)

| k | 0 | 1 | 2 | 4 | 8 | 16 | 32 | 64 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| RBL (V) | 1.800 | 1.739 | 1.678 | 1.558 | 1.320 | 0.870 | 0.207 | 0.004 |
| step/row | - | 61 mV | 61 mV | 60 mV | 59 mV | 56 mV | 42 mV | 6 mV |

First step 61 mV, last/first = 0.10. **Linear only to ~8-16 rows**, then the line
collapses. With 800 fF it is worse (k=4 already at 0.24 V).

### 2.4 Current-mode read (RBL pinned at 1.8 V)

| k | 0 | 1 | 2 | 4 | 8 | 16 | 32 | 64 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| I (mA) | 0 | 0.192 | 0.383 | 0.766 | 1.533 | 3.065 | 6.130 | 12.261 |
| uA/cell | - | 191.6 | 191.6 | 191.6 | 191.6 | 191.6 | 191.6 | 191.6 |

**Perfectly linear** (KCL), but 12.3 mA per column is far too much:
64 columns would be ~786 mA / 1.4 W.

### 2.5 Read current vs read-port sizing (one cell, `V_RBL=1.8`)

| W (um) | L (um) | I_cell (uA) | 64-row column (mA) |
|---:|---:|---:|---:|
| 0.75 | 0.15 | 191.6 | 12.26 |
| 1.50 | 0.15 | 415.5 | 26.6 |
| 0.42 | 0.15 | 98.7 | 6.32 |
| 0.42 | 0.30 | 71.4 | 4.57 |
| 0.42 | 0.50 | 46.1 | 2.95 |
| 0.42 | 1.00 | 26.9 | 1.72 |
| 0.42 | 2.00 | 13.8 | 0.88 |

Sky130 minimum finger width for `nfet_01v8` is **0.42 um** (your `xschemrc` checks
this). Lengths of 1-2 um are legal and are the power knob.

`I_cell` is essentially flat versus `V_RBL` above ~0.9 V (26.9 -> 24.9 uA from
1.8 V to 0.9 V for W/L = 0.42/1.0). That is what makes a virtual-ground current
readout attractive: the cell behaves as a good current source.

### 2.6 A viable 64-row voltage-mode point (if you add the cap)

With `W=0.42 / L=1.0` and a **3.2 pF integration capacitor**, 1 ns read:

| k | 0 | 1 | 2 | 4 | 8 | 16 | 32 | 48 | 64 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| RBL (V) | 1.801 | 1.793 | 1.785 | 1.769 | 1.738 | 1.675 | 1.549 | 1.425 | 1.301 |

Full scale 0.50 V, 7.9 mV/row, last/first = 0.982. That is ~6-bit resolution and
~2 % nonlinearity. With `L=2.0` and 3.2 pF: 0.19 V full scale, 3.0 mV/row,
last/first = 0.993 (very linear, but smaller signal).

**Caveat:** 3.2 pF is not the wire capacitance of a 64-row local bitline. A local
RBL is more like tens of fF. So this operating point requires an *added* MIM/MOS
integration capacitor, which costs roughly 1500 um^2 per column at sky130 MIM
density. That is why current mode is the better default.

---

## 3. The core design equation

A passive read bitline is a current integrator:

```
dV_RBL/dt = - (1/C_RBL) * sum_i ( q_i * I_cell(V_RBL) )
```

Two consequences:

1. **Linearity requires `dV << VDD`** (or a pinned node). Once `V_RBL` falls, the
   read devices leave saturation and the per-row current shrinks. That is the
   compression in the tables above. Rule of thumb: keep full-scale swing below
   ~15-20 % of VDD for <2 % INL.
2. **Total read current scales with the whole array.** For a 64 x 64 array:
   `I = 4096 * I_cell`. At 192 uA that is 786 mA; at 25 uA it is 102 mA. With an
   8:1 column mux only 512 cells are active at once, giving 12.8 mA. Sizing the
   read port down is mandatory no matter which readout you pick.

---

## 4. Recommended architecture

### 4.1 Cell

Keep the 8T cell: 6T storage + 2 stacked NMOS read port. The read port is
**decoupled**, so:
- no read disturb (unlike the 6T),
- the read can be continuous during a CIM accumulate,
- `wl` stays a per-row write wordline, `rwl` becomes a per-column-block read enable.

Suggested sizing for CIM (to be confirmed by margin/MC):
- pull-down `W=1.0-1.5 / L=0.15`
- pull-up `W=0.42-0.5 / L=0.15`
- pass gate `W=0.5-0.75 / L=0.15`
- **read port `W=0.42 / L=1.0-2.0`** (this is the CIM knob: 25 uA or 14 uA per cell)

Keep the classic ratios `Wp : Wpass : Wpd = 1 : 1.5 : 3` for write margin and
read stability, and check them at ss/125 C and with mismatch.

### 4.2 Readout: current mode into a virtual ground (recommended)

```
        V_ref (0.9 V)
           |
     RBL --+---(-) TIA (+)--- V_bias
           |        |
          cell     Rf
           |        |
          GND      V_out = V_ref + Rf * I_col
```

- The TIA holds RBL at ~0.9 V, so every cell sees the same `V_DS` and the column
  currents add exactly (KCL). No saturation, no compression.
- `I_col = k * 25 uA` -> with `Rf = 1 kOhm`, 25 mV/row, 1.6 V full scale at 64 rows.
- Use an **8:1 column mux** so only 8 TIAs (or one shared TIA) are needed and peak
  power drops 8x.
- The local RBL is only tens of fF, so the TIA input pole is in the GHz range; this
  is much easier than making a 3.2 pF passive integrator.
- This is the readout to build first, even if the first version uses an ideal
  behavioral op-amp.

### 4.3 Alternative: voltage mode + added capacitor

Only if a TIA is too much analog design for v1. Add a ~1.6-3.2 pF cap per column,
precharge to VDD, read for ~1 ns, then SAR/compare. It works (section 2.6), but the
cap area and the precharge sizing are real costs. Use it as a fallback, not the
target.

### 4.4 Alternative: time-domain / PWM

Drive `rwl` for a pulse width proportional to the 8-bit activation and integrate on
the RBL; the accumulated charge is linear in time. Attractive for 8-bit
activations without a DAC, but needs a time-to-digital converter per column. Keep
as a phase-2 option.

### 4.5 Data mapping (write this down explicitly)

The phrase "8-bit activations and 8-bit weights" can be mapped several ways. My
recommendation for the first macro:

- 1 bit per cell.
- An 8-bit weight = 8 cells, either 8 rows in one column or 8 adjacent columns.
- Binary activations applied **bit-sliced over 8 cycles** (one bit plane per cycle),
  accumulating digitally with a shift-add. No DAC, no analog activation.
- Per cycle the column sum is `0..64` (7 bits) -> SAR ADC or comparator + counter.
- Final result: `sum_t 2^t * (sum_i w_i * x_i^t)`.

This gives an exact golden model and keeps the analog part simple. Analog
activation (DAC on `rwl`) is a later optimization; the read current is
`I ∝ (V_rwl - Vth)^2` in saturation, so it is not linear without care.

### 4.6 Target spec to fill in (put this in `docs/02-spec.md`)

| Parameter | Target |
|---|---|
| Array | 64 x 64 cells, 1 bit/cell |
| Cell | 8T, decoupled read |
| Weight precision | 1 bit/cell, 8 bits/weight (8 cells) |
| Activation precision | 1-8 bits, bit-sliced |
| Readout | current-mode TIA, 8:1 column mux, 7-bit SAR |
| Supply | 1.8 V |
| Read current | 13-25 uA/cell |
| Read time | 1-2 ns |
| Throughput | ~4096 MAC/cycle; 100-300 MHz -> 0.4-1.2 TOPS (1-bit) |
| Energy | ~45 fJ/cell-read -> ~0.2 nJ/vector |
| Accuracy | <2 % error vs Python golden model, <1 LSB INL |
| Corners | tt/ss/ff/sf/fs, -40/27/85/125 C, 1.62/1.8/1.98 V |
| Layout | Magic, DRC+LVS clean, PEX re-sim |

---

## 5. Roadmap with exit criteria

### Phase 0 — Reproducibility (1 day)
- `git init`, commit the current state as `v0.0-as-found`.
- Add `README.md`, `LICENSE` (CERN-OHL-S-2.0 or Apache-2.0), `.gitignore`, `env.sh`.
- Fix `PDK_ROOT` (see section 8) so batch netlisting works.
- Write `docs/02-spec.md` from section 4.6 and `docs/01-architecture.md` with the
  data mapping. **Exit:** a fresh shell can netlist + simulate from the Makefile.

### Phase 1 — Cell hardening (1 week)
- Rebuild the cell TBs as parameters: `tb_cell_write_read`, `tb_cell_snm`
  (butterfly), `tb_cell_retention`, `tb_cell_read_iv`.
- Sweep PVT + mismatch; record:
  - write margin (both directions) > 10 % of VDD,
  - butterfly SNM > 200 mV at ss/125 C,
  - retention droop < 50 mV over 10 ms at 125 C,
  - `I_read` sigma/mu < 5 %,
  - read-port `I-V` flatness for the TIA.
- Extract/estimate the real RBL capacitance (layout or PDK cap tables) and replace
  the 200 fF / 800 fF guesses.
- **Exit:** a one-page cell report with margin numbers at all corners, and a
  single chosen cell sizing.

### Phase 2 — Sub-array + peripherals (2 weeks)
- Build an 8x8 or 16x16 sub-array (rows x cols) with:
  - row decoder + WL driver (write),
  - global RWL driver (read enable),
  - precharge (or TIA input bias),
  - column mux,
  - one ideal TIA + ideal comparator/SAR per muxed output.
- Simulate a full cycle: load weights, apply an activation vector, read all columns,
  compare bit-exactly/within 1 LSB to a Python golden model.
- Measure INL/DNL vs number of rows and vs `I_cell`; pick the sub-array height.
- **Exit:** `make sim` produces a CSV + plot of measured vs golden for all 2^N
  activation patterns at N=8, at tt and ss.

### Phase 3 — 64 x 64 macro (3-4 weeks)
- Instantiate the chosen number of sub-arrays (e.g. 4 x 16-row blocks or 8 x 8-row
  blocks) with local RBL + mux + accumulate.
- Design the real TIA (or the real precharge + SAR) and the timing generator
  (non-overlapping precharge / read / evaluate).
- Add the digital back-end: bit-plane shift-add, output register, weight/activation
  scan chains.
- Full PVT + MC, power/energy budget, and a Python golden-model co-simulation.
- **Exit:** 64x64 macro simulates a 64x64 binary matvec correctly at tt/ss/ff and
  27/85 C, with a documented energy/MAC.

### Phase 4 — Layout (3-4 weeks)
- Cell in Magic, DRC + LVS + PEX, re-simulate the cell.
- 4x4 tile to discover array-level rules (well taps, metal pitch, strapping).
- Full array + peripherals; DRC/LVS clean GDS.
- Post-layout re-simulation of the read path; compare to schematic.
- **Exit:** GDS + DRC report + LVS report + PEX netlist in `layout/`.

### Phase 5 — Writeup
- README with block diagram, measured results, energy/MAC, and a design-log index.
- Optional: a short paper/blog post; the negative result in section 2.3 is a good
  story ("why naive voltage-mode CIM does not scale to 64 rows").

---

## 6. Verification plan (testbenches to have)

| TB | Type | Measures |
|---|---|---|
| `tb_cell_write_read` | tran | write 0/1 both directions, read 0/1, read disturb |
| `tb_cell_snm` | DC | butterfly curves, SNM at corners |
| `tb_cell_retention` | tran (ms) | `q` droop at 85/125 C |
| `tb_cell_read_iv` | DC sweep | `I_read` vs `V_RBL`, output resistance |
| `tb_col_n` | tran | one column, N rows, k-sweep, linearity/INL |
| `tb_subarray` | tran | full write + read cycle vs golden model |
| `tb_macro` | tran | 64x64 matvec, PVT + MC |
| `tb_tia` | AC/tran | bandwidth, offset, input impedance, noise |
| `tb_timing` | tran | non-overlap, precharge settling, worst-case cycle |

Every TB should be netlisted by `make netlist` and run by `make sim`, with results
written to CSV. No manual `.control` blocks in the schematic except a minimal
`.tran`; the analysis lives in the Python harness so it is versioned and diffable.

---

## 7. Repository structure

```
sram-cim/
├── README.md                  # what it is, status, how to run, results
├── LICENSE                    # CERN-OHL-S-2.0 (hardware) or Apache-2.0
├── Makefile
├── .gitignore
├── env.sh                     # PDK_ROOT, PDK, PATH
├── docs/
│   ├── 00-overview.md
│   ├── 01-architecture.md     # data mapping, block diagram
│   ├── 02-spec.md             # targets from section 4.6
│   ├── design-log/2026-11-26.md
│   ├── adr/0001-readout-topology.md
│   └── figures/
├── pdk/
│   ├── README.md              # volare version/hash, install command
│   └── spiceinit
├── xschem/
│   ├── xschemrc                # small project rc, sets library path
│   ├── cells/                  # cell8t.sch/.sym  (single source of truth)
│   ├── blocks/                 # decoder, wl driver, precharge, tia, sar, timing
│   ├── array/                  # subarray, macro top
│   └── tb/                     # tb_*.sch
├── sim/
│   ├── run.py                  # netlist -> ngspice -> parse -> CSV/plot
│   ├── corners.py
│   ├── mc.py
│   ├── golden.py               # Python bit-accurate MAC model
│   ├── netlist/                # generated, gitignored
│   └── results/                # CSV + PNG (commit the small ones)
├── layout/
│   ├── magic/                  # .mag, extract, PEX
│   ├── klayout/                # DRC/LVS decks, gds
│   └── gds/
├── verilog/                    # behavioral model + cocotb (later)
└── scripts/                    # setup, lint, plot helpers
```

Xschem resolves symbols relative to the schematic directory and
`XSCHEM_LIBRARY_PATH`. If you split into `cells/` and `blocks/`, add them in the
project `xschemrc`:

```tcl
append XSCHEM_LIBRARY_PATH :$env(PWD)/xschem/cells
append XSCHEM_LIBRARY_PATH :$env(PWD)/xschem/blocks
```

or keep everything flat until the refactor is done. Do not move files and rename
symbols in the same commit.

### 7.1 `env.sh`

```bash
export PDK_ROOT="$HOME/.volare"
export PDK=sky130A
export PATH="$PATH:$HOME/.local/bin"
```

**Why this matters:** in batch mode xschem currently dies with
`can't read "PDK_ROOT": no such variable` at `xschemrc` line 503. With
`PDK_ROOT` set, this works:

```bash
xschem -x -n -q -s -o sim/netlist xschem/tb/tb_cell8t.sch
```

(Note: `-x` is "no X", `-s` is "spice", `-o` is the netlist output path.)

### 7.2 `Makefile` sketch

```make
PDK_ROOT ?= $(HOME)/.volare
PDK      ?= sky130A
NETDIR   := sim/netlist
RESDIR   := sim/results

TBS := $(wildcard xschem/tb/*.sch)
NET := $(patsubst xschem/tb/%.sch,$(NETDIR)/%.spice,$(TBS))

all: netlist

netlist: $(NET)

$(NETDIR)/%.spice: xschem/tb/%.sch
	@mkdir -p $(NETDIR)
	PDK_ROOT=$(PDK_ROOT) PDK=$(PDK) \
	  xschem -x -n -q -s -o $(NETDIR) $<

sim: netlist
	python3 sim/run.py --netdir $(NETDIR) --out $(RESDIR)

clean:
	rm -rf $(NETDIR) $(RESDIR)/*.raw

.PHONY: all netlist sim clean
```

### 7.3 `.gitignore`

```
sim/netlist/
sim/results/*.raw
simulation/
*.raw
*.log
__pycache__/
*.pyc
*.o
*.so
.DS_Store
```

Keep `.sch`, `.sym`, `.spice` (hand-written models), CSV/PNG results, and GDS.
Do not commit generated netlists; they are reproducible from the schematics.

### 7.4 Git workflow

- `main` is always runnable (`make sim` passes).
- Feature branches: `feat/tia`, `feat/decoder`, `feat/cell-snm`.
- Tags: `v0.1-cell`, `v0.2-subarray`, `v1.0-macro`.
- Commit messages: `cell: reduce read port to W=0.42 L=1.0`, not "update".
- **Design log per session** in `docs/design-log/YYYY-MM-DD.md`: what I changed,
  what I ran, what I saw, what is next. This is the single highest-value habit for
  a project you return to after weeks.
- Optional CI: a GitHub Action that installs ngspice and runs the pure-Python
  golden model + a fast tt simulation (no PDK in CI; skip PDK-dependent tests or
  use a container with volare).

---

## 8. Tooling

- **PDK:** `~/.volare/sky130A` (volare). Record the volare version/hash in
  `pdk/README.md`; `PDK_ROOT` and `PDK` must be exported (section 7.1).
- **Schematic/sim:** Xschem + ngspice (already working). Use `-x -n -q -s` for
  batch netlisting.
- **Layout:** use **Magic** for sky130: it has the tech file, DRC, LVS (with
  Netgen), and `ext2spice` PEX. For a CIM array, the bitline RC matters, so PEX is
  not optional. Magic's tech is at
  `$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc`.
- **KLayout:** best for GDS viewing, DRC deck runs
  (`$PDK_ROOT/sky130A/libs.tech/klayout/drc`), and stream-out. Not a replacement
  for Magic's PEX in this flow.
- On CachyOS/Arch: `sudo pacman -S klayout` and install `magic` + `netgen` from
  the AUR (or build from source). Neither is installed right now.
- **Golden model:** a small Python/NumPy bit-accurate model of the array is worth
  more than any single testbench. Write it before the macro.

---

## 9. Specific fixes to current files

1. **`cell8t.sch`:** remove the duplicate/unused `lab_pin`/`iopin` instances
   (`p3,p4,p5,p6,p10,p16,p17`) that are not in the symbol. They create duplicate
   internal labels and confuse LVS. Decide explicitly whether `VDD`/`VSS` are
   global or pins; add `VSS` (and well taps) before layout.
2. **`cell8t.sym`:** 6 pins is fine for simulation, but `VDD` should not be
   `inout`; make the read/write pins match the final array intent (`wl` per row,
   `rwl` per block).
3. **`sram_8t.sch`:** archive or delete; `cell8t.sch` + `tb_cell8t.sch` supersedes
   it. Do not maintain two copies.
4. **`untitled.sch`, `inverter.sch`:** delete/rename; they are byte-identical
   duplicates of `sram_6t_2.sch` and `4t_cross_sram.sch`.
5. **`col_scale.py`:** the "idle rows" branch uses `gate=1.8, rwl=0`, which models an
   unselected row holding a 1. For a CIM read all rows are selected, so the correct
   idle model is `gate=0, rwl=1.8` for the cells storing 0. The numerical impact is
   small (both are leakage), but the interpretation is wrong. Fix it and label the
   `k` axis "number of 1s among all active rows."
6. **Testbench `.ic` usage:** fine for characterization, but add a real
   write-then-read sequence for functional tests. Do not rely on `.ic` for the
   macro; use the write path.
7. **`tb_cell8t` precharge:** the precharge PFET (`W=2`) is the only device restoring
   the line. Size it for the target cycle time (it must supply `C*dV/t`); at
   3.2 pF and 1 ns it is marginal. Add a precharge-settling measurement.
8. **Embedded `.control` blocks:** keep them minimal (`.tran`, `.save`) and move
   measurements into the Python harness, so sweeps are reproducible and diffable.
9. **Corner/temp scripts:** factor the duplicated netlist-rewriting and parsing
   into `sim/common.py`; return explicit errors instead of `NaN` when a `.meas`
   fails.

---

## 10. Next 7 days (checklist)

- [ ] `git init`, commit as-found snapshot, add README/LICENSE/.gitignore/env.sh.
- [ ] Export `PDK_ROOT`; verify `xschem -x -n -q -s` batch netlisting.
- [ ] Write `docs/02-spec.md` (section 4.6) and `docs/01-architecture.md` (4.5).
- [ ] Move generated netlists into `sim/netlist` (`local_netlist_dir` or Makefile).
- [ ] Clean `cell8t.sch`; choose one cell sizing; archive duplicates.
- [ ] Rebuild `tb_cell_write_read` and `tb_cell_snm`; run PVT + mismatch.
- [ ] Extract/estimate RBL capacitance; replace 200 fF/800 fF guesses.
- [ ] Reproduce section 2.3 and 2.5 in the repo as `sim/` scripts + CSV + plots.
- [ ] Build the 8-row column with the chosen `W/L` and an ideal TIA; verify
      measured vs golden for all 256 activation patterns.
- [ ] Write the first design-log entry and pick the sub-array height for Phase 2.

---

## Conventions

- One design-log entry per session in `docs/design-log/YYYY-MM-DD.md`.
- Generated netlists and raw waveform files are gitignored; schematics,
  hand-written models, scripts, and small CSV/plots are committed.
- Keep the cell in `cell8t.sch` / `cell8t.sym` as the single source of truth.
  Do not fork it into testbenches.
- Commit messages name the block and the change, e.g.
  `cell: reduce read port to W=0.42 L=1.0`.

## Notes / open items

- `xschem/archive/` holds `inverter.sch` (duplicate of `4t_cross_sram.sch`) and
  `untitled.sch` (duplicate of `sram_6t_2.sch`); both are byte-identical to
  their originals and can be deleted once confirmed.
- The 200 fF / 800 fF bitline capacitors in the testbenches are placeholders;
  a real RBL capacitance estimate is still needed.
- `cell8t.sch` still has unused `lab_pin` instances and an unresolved
  `VDD`/`VSS` global-vs-pin decision (see `docs/plan.md` section 9).
- No license has been chosen yet.
