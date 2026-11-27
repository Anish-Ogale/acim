#!/usr/bin/env python3
"""
Step 1: scale one read bitline to R rows using the multiplier trick.

For each k (number of active rows storing 1):
  - one nfet stack (M8 gate=q=1.8, M7 gate=rwl pulse) with m=k   -> active rows
  - one nfet stack (M8 gate=1.8,   M7 gate=0)         with m=R-k -> idle rows (leakage)
  - precharge PFET, capacitor C on rbl

Reports, per capacitor and read window: rbl voltage by k, swing, step compression,
and a rough bitline energy per read (E = C * VDD * dV, the charge restored by precharge).

Usage:
  python3 col_scale.py --lib $PDK_ROOT/sky130A/libs.tech/combined/sky130.lib.spice
  python3 col_scale.py --lib <path> --rows 16 --caps 100f,200f,400f --ks 0,1,2,4,8,16
"""
import argparse, os, re, subprocess, sys, tempfile

VDD = 1.8

def netlist(lib, corner, temp, rows, k, cap, pre_w, rd_w, rd_l, windows):
    t_rise = 0.5e-9  # rwl starts rising here (same as your testbench)
    meas = "\n".join(
        f"meas tran v{i} find v(rbl) at={(t_rise + w) * 1e9:.3f}n" for i, w in enumerate(windows)
    )
    prints = " ".join(f"v{i}" for i in range(len(windows)))
    tend = (t_rise + max(windows)) * 1e9 + 1.0
    idle = rows - k
    stacks = []
    if k > 0:
        stacks.append(
            f"XM8a rbl q mida 0 sky130_fd_pr__nfet_01v8 L={rd_l} W={rd_w} nf=1 m={k}\n"
            f"XM7a mida rwl 0 0 sky130_fd_pr__nfet_01v8 L={rd_l} W={rd_w} nf=1 m={k}"
        )
    if idle > 0:
        stacks.append(
            f"XM8i rbl q midi 0 sky130_fd_pr__nfet_01v8 L={rd_l} W={rd_w} nf=1 m={idle}\n"
            f"XM7i midi rwli 0 0 sky130_fd_pr__nfet_01v8 L={rd_l} W={rd_w} nf=1 m={idle}"
        )
    return f"""* col_scale rows={rows} k={k} C={cap}
.lib {lib} {corner}
.temp {temp}
Vdd VDD 0 {VDD}
Vq q 0 {VDD}
Vpre pre 0 PWL(0 0 0.4n 0 0.47n {VDD} 100n {VDD})
Vrwl rwl 0 PWL(0 0 0.5n 0 0.57n {VDD} 100n {VDD})
Vrwli rwli 0 0
XMp rbl pre VDD VDD sky130_fd_pr__pfet_01v8 L=0.15 W={pre_w} nf=1
C1 rbl 0 {cap}
{chr(10).join(stacks)}
.ic v(rbl)={VDD}
.tran 5p {tend:.3f}n
.control
run
{meas}
print {prints}
.endc
.end
"""

def run(nl):
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "t.spice")
        open(p, "w").write(nl)
        out = subprocess.run(["ngspice", "-b", p], capture_output=True, text=True).stdout
    vals = {}
    for m in re.finditer(r"^\s*v(\d+)\s*=\s*([-+0-9.eE]+)", out, re.M):
        vals[int(m.group(1))] = float(m.group(2))
    return vals

def si(s):
    mult = {"f": 1e-15, "p": 1e-12, "n": 1e-9, "u": 1e-6}
    return float(s[:-1]) * mult[s[-1]] if s[-1] in mult else float(s)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lib", default=os.path.expandvars("$PDK_ROOT/sky130A/libs.tech/combined/sky130.lib.spice"))
    ap.add_argument("--corner", default="tt")
    ap.add_argument("--temp", type=float, default=27)
    ap.add_argument("--rows", type=int, default=64)
    ap.add_argument("--ks", default="0,1,2,4,8,16,32,64")
    ap.add_argument("--caps", default="800f,3.2p,12.8p")
    ap.add_argument("--windows", default="1n,2n,3n,5.6n")
    ap.add_argument("--pre_w", type=float, default=2.0, help="precharge PFET width (um)")
    ap.add_argument("--rd_w", type=float, default=0.75, help="read stack NFET width (um)")
    ap.add_argument("--rd_l", type=float, default=0.15)
    a = ap.parse_args()

    ks = [int(x) for x in a.ks.split(",") if int(x) <= a.rows]
    windows = [si(x) for x in a.windows.split(",")]
    for cap in a.caps.split(","):
        # precharge width scales with C so the line can recover; override with --pre_w
        for wi, w in enumerate(windows):
            res = {}
            for k in ks:
                v = run(netlist(a.lib, a.corner, a.temp, a.rows, k, cap, a.pre_w, a.rd_w, a.rd_l, windows))
                if wi not in v:
                    sys.exit(f"no measurement for k={k}; check ngspice output / lib path")
                res[k] = v[wi]
            print(f"\nC={cap}  window={w*1e9:.1f} ns  rows={a.rows}  corner={a.corner}  T={a.temp:g}C")
            print("  k    rbl(V)   drop(V)   step/row(V)   E_bl(fJ)")
            prev = None
            for k in ks:
                drop = VDD - res[k]
                step = "" if prev is None or k == prev[0] else f"{(prev[1] - res[k]) / (k - prev[0]):.4f}"
                e = si(cap) * VDD * drop * 1e15
                print(f" {k:3d}   {res[k]:.3f}   {drop:.3f}     {step:>8}     {e:8.1f}")
                prev = (k, res[k])
            steps = [(res[ks[i - 1]] - res[ks[i]]) / (ks[i] - ks[i - 1]) for i in range(1, len(ks))]
            if steps:
                print(f"  step compression (last/first): {steps[-1] / steps[0]:.2f}   "
                      f"(k=0 droop from leakage: {VDD - res[0]:.3f} V)")

if __name__ == "__main__":
    main()
