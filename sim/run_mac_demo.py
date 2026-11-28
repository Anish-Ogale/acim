#!/usr/bin/env python3
"""4-row x 8-column 8T SRAM compute-in-memory MAC demo.

Builds a 4x8 compute array plus a 4-cell all-ones replica column (36 cells
total), runs an 8-cycle bit-serial dot product in ngspice, reconstructs the
MAC from the ratiometric bitline readings, and compares it with the exact
integer dot product.

Mapping
-------
    W[r] bit c  -> cell (row r, column c)
    A[r] bit b  -> rwl[r] during cycle b

At cycle b the partial column count is

    k_est[b][c] = round(n_active[b] * (VDD - v_rbl[b][c])
                        / (VDD - v_ref[b]))

and the reconstructed MAC is

    mac_hw = sum_b sum_c k_est[b][c] * 2**(b + c)

The cell8t subcircuit and the Sky130 .lib path are extracted from an existing
working testbench, so the generated array uses exactly the same device models
and pin order.

Note on geometry: the Sky130 combined model library sets
`.option scale=1.0u`, so geometry in this flow is written in microns without a
unit suffix (`W=8 L=0.15` means 8 um / 0.15 um).  Writing `8u` would be scaled
twice, so the precharge devices deliberately use unitless values.

Usage:
    python3 sim/run_mac_demo.py /path/to/tb_col4.spice
    python3 sim/run_mac_demo.py --plot mac_waveforms.png /path/to/tb_col4.spice

Exit status: 0 if every corner/vector reconstructs the ideal MAC, 1 if any
case fails, 2 on a simulation/parse/plot error.
"""

from __future__ import annotations

import argparse
import math
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Sequence

try:
    import numpy as np
except ImportError as exc:  # pragma: no cover
    print("error: numpy is required (pip install numpy)", file=sys.stderr)
    raise SystemExit(2) from exc

VDD = 1.8
N_ROWS = 4
N_COLS = 8
N_CYCLES = 8

CYCLE_NS = 4.0
TRAN_END_NS = 32.5
EDGE_NS = 0.05

# All edges are 0.05 ns and end at the named time points.
PRE_RISE_START_NS = 1.00
PRE_RISE_END_NS = 1.05
PRE_FALL_START_NS = 3.95
PRE_FALL_END_NS = 4.00

RWL_RISE_START_NS = 1.05
RWL_RISE_END_NS = 1.10
RWL_FALL_START_NS = 2.05
RWL_FALL_END_NS = 2.10
MEAS_OFFSET_NS = 2.10

# The Sky130 library sets scale=1.0u, so these are microns (W=8 -> 8 um).
PRE_W = 8.0
PRE_L = 0.15
BITLINE_CAP = "800f"

CORNERS = ("tt", "ss", "ff")


@dataclass(frozen=True)
class TestVector:
    name: str
    A: tuple[int, int, int, int]
    W: tuple[int, int, int, int]

    def __post_init__(self) -> None:
        if len(self.A) != N_ROWS or len(self.W) != N_ROWS:
            raise ValueError("each test vector needs 4 activations and 4 weights")
        for value in (*self.A, *self.W):
            if not 0 <= value <= 255:
                raise ValueError(f"test vector values must be 0..255, got {value}")


TEST_VECTORS = (
    TestVector("all_zeros", (0, 0, 0, 0), (0, 0, 0, 0)),
    TestVector("max_saturation", (255, 255, 255, 255), (255, 255, 255, 255)),
    TestVector("mixed", (173, 89, 214, 42), (118, 201, 55, 163)),
)


@dataclass(frozen=True)
class ExtractedSource:
    lib_path: str
    subckt: str
    pins: tuple[str, ...]


@dataclass(frozen=True)
class CaseResult:
    corner: str
    vector: TestVector
    ideal_mac: int
    hw_mac: int
    n_active: tuple[int, ...]
    k_est: tuple[tuple[int, ...], ...]
    partials: tuple[int, ...]

    @property
    def passed(self) -> bool:
        return self.hw_mac == self.ideal_mac


# ---------------------------------------------------------------------------
# Netlist extraction
# ---------------------------------------------------------------------------


def extract_source(text: str) -> ExtractedSource:
    """Pull the Sky130 .lib line, cell8t subcircuit, and pin order from a TB."""
    lib_match = re.search(
        r"^\s*\.lib\s+(?P<path>\"[^\"]+\"|\S+)\s+"
        r"(?P<corner>tt|ss|ff|sf|fs)\b.*$",
        text,
        re.MULTILINE | re.IGNORECASE,
    )
    if not lib_match:
        raise ValueError(
            "could not find a '.lib <path> <corner>' line with a tt/ss/ff "
            "corner in the source netlist"
        )

    subckt_match = re.search(
        r"(?ims)^[ \t]*\.subckt\s+cell8t\b.*?^[ \t]*\.ends\b[^\n]*",
        text,
    )
    if not subckt_match:
        raise ValueError("could not find a '.subckt cell8t ... .ends' block")

    subckt = subckt_match.group(0).strip()
    header = subckt.splitlines()[0]
    tokens = header.split()
    pins: list[str] = []
    for token in tokens[2:]:
        if token.lower().startswith("params:") or "=" in token:
            break
        pins.append(token)

    expected = {"vdd", "bl", "blb", "wl", "rbl", "rwl"}
    if len(pins) != len(expected) or {pin.lower() for pin in pins} != expected:
        raise ValueError(
            "unexpected cell8t pin list in the source netlist: "
            f"{pins!r} (expected a 6-pin VDD bl blb wl rbl rwl subcircuit)"
        )

    return ExtractedSource(
        lib_path=lib_match.group("path"),
        subckt=subckt,
        pins=tuple(pins),
    )


# ---------------------------------------------------------------------------
# Waveform construction
# ---------------------------------------------------------------------------


def _add_point(points: list[tuple[float, float]], time_ns: float, value: float) -> None:
    """Append a PWL point, collapsing duplicate times and keeping time ordered."""
    if points and abs(points[-1][0] - time_ns) < 1e-9:
        points[-1] = (time_ns, value)
    elif not points or time_ns > points[-1][0] + 1e-12:
        points.append((time_ns, value))


def _fmt_time(time_ns: float) -> str:
    if abs(time_ns) < 1e-12:
        return "0"
    return f"{time_ns:.3f}n"


def _pwl(points: Sequence[tuple[float, float]]) -> str:
    body = " ".join(f"{_fmt_time(time)} {value:g}" for time, value in points)
    return f"PWL({body})"


def precharge_points() -> list[tuple[float, float]]:
    points: list[tuple[float, float]] = []
    for cycle in range(N_CYCLES):
        t0 = cycle * CYCLE_NS
        _add_point(points, t0, 0.0)
        _add_point(points, t0 + PRE_RISE_START_NS, 0.0)
        _add_point(points, t0 + PRE_RISE_END_NS, VDD)
        _add_point(points, t0 + PRE_FALL_START_NS, VDD)
        _add_point(points, t0 + PRE_FALL_END_NS, 0.0)
    _add_point(points, TRAN_END_NS, 0.0)
    return points


def rwl_points(bits: Sequence[int]) -> list[tuple[float, float]]:
    points: list[tuple[float, float]] = [(0.0, 0.0)]
    for cycle, bit in enumerate(bits):
        if not bit:
            continue
        t0 = cycle * CYCLE_NS
        _add_point(points, t0 + RWL_RISE_START_NS, 0.0)
        _add_point(points, t0 + RWL_RISE_END_NS, VDD)
        _add_point(points, t0 + RWL_FALL_START_NS, VDD)
        _add_point(points, t0 + RWL_FALL_END_NS, 0.0)
    _add_point(points, TRAN_END_NS, 0.0)
    return points


def _cell_instance(
    src: ExtractedSource,
    name: str,
    *,
    vdd: str,
    bl: str,
    blb: str,
    wl: str,
    rbl: str,
    rwl: str,
) -> str:
    """Instantiate cell8t using the pin order found in the source netlist."""
    values = {
        "vdd": vdd,
        "bl": bl,
        "blb": blb,
        "wl": wl,
        "rbl": rbl,
        "rwl": rwl,
    }
    ordered = " ".join(values[pin.lower()] for pin in src.pins)
    return f"{name} {ordered} cell8t"


def build_netlist(
    src: ExtractedSource,
    corner: str,
    vector: TestVector,
    wrdata_path: Path | None = None,
) -> str:
    activation_bits = [
        [(vector.A[row] >> cycle) & 1 for cycle in range(N_CYCLES)]
        for row in range(N_ROWS)
    ]

    lines: list[str] = [
        f"* 4x8 + replica 8T SRAM CIM MAC demo: corner={corner}",
        f"* A={list(vector.A)} W={list(vector.W)}",
        "* Sky130 geometry is in microns (PDK lib sets .option scale=1.0u)",
        f".lib {src.lib_path} {corner}",
        ".global VDD",
        "",
        "VDD VDD 0 1.8",
        "Vwl wl 0 0",
        "Vbl bl 0 1.8",
        "Vblb blb 0 1.8",
        f"Vpre pre 0 {_pwl(precharge_points())}",
    ]

    for row in range(N_ROWS):
        lines.append(
            f"Vrwl{row} rwl{row} 0 {_pwl(rwl_points(activation_bits[row]))}"
        )

    lines.append("")
    lines.append("* 4x8 compute array: row -> rwl, column -> rbl")
    for row in range(N_ROWS):
        for col in range(N_COLS):
            lines.append(
                _cell_instance(
                    src,
                    f"x_r{row}_c{col}",
                    vdd="VDD",
                    bl="bl",
                    blb="blb",
                    wl="wl",
                    rbl=f"rbl{col}",
                    rwl=f"rwl{row}",
                )
            )

    lines.append("")
    lines.append("* 4-cell all-ones replica column, one rwl per row")
    for row in range(N_ROWS):
        lines.append(
            _cell_instance(
                src,
                f"xr_r{row}",
                vdd="VDD",
                bl="bl",
                blb="blb",
                wl="wl",
                rbl="rbl_ref",
                rwl=f"rwl{row}",
            )
        )

    lines.append("")
    lines.append("* precharge PFETs (W=8 um, L=0.15 um) and 800 fF bitline loads")
    for col in range(N_COLS):
        lines.append(
            f"XM_pre_c{col} rbl{col} pre VDD VDD "
            f"sky130_fd_pr__pfet_01v8 W={PRE_W:g} L={PRE_L:g} nf=1"
        )
    lines.append(
        f"XM_pre_ref rbl_ref pre VDD VDD "
        f"sky130_fd_pr__pfet_01v8 W={PRE_W:g} L={PRE_L:g} nf=1"
    )

    for col in range(N_COLS):
        lines.append(f"C_c{col} rbl{col} 0 {BITLINE_CAP}")
    lines.append(f"C_ref rbl_ref 0 {BITLINE_CAP}")

    lines.append("")
    lines.append("* initial conditions: weights and all-ones replica")
    for row in range(N_ROWS):
        for col in range(N_COLS):
            one = (vector.W[row] >> col) & 1
            q = "1.8" if one else "0"
            qb = "0" if one else "1.8"
            lines.append(
                f".ic v(x_r{row}_c{col}.q)={q} v(x_r{row}_c{col}.qb)={qb}"
            )

    for row in range(N_ROWS):
        lines.append(f".ic v(xr_r{row}.q)=1.8 v(xr_r{row}.qb)=0")

    bitline_ic = " ".join(f"v(rbl{col})=1.8" for col in range(N_COLS))
    lines.append(f".ic {bitline_ic} v(rbl_ref)=1.8")

    lines.append("")
    lines.append(
        ".save "
        + " ".join(f"v(rbl{col})" for col in range(N_COLS))
        + " v(rbl_ref) v(pre)"
        + " "
        + " ".join(f"v(rwl{row})" for row in range(N_ROWS))
    )
    lines.append(".tran 5p 32.5n")
    lines.append(".control")
    lines.append("run")

    for cycle in range(N_CYCLES):
        t_meas = cycle * CYCLE_NS + MEAS_OFFSET_NS
        for col in range(N_COLS):
            lines.append(
                f"meas tran v_b{cycle}_c{col} find v(rbl{col}) "
                f"at={_fmt_time(t_meas)}"
            )
        lines.append(
            f"meas tran v_ref_b{cycle} find v(rbl_ref) at={_fmt_time(t_meas)}"
        )

    if wrdata_path is not None:
        lines.append("set wr_singlescale")
        lines.append("set wr_vecnames")
        lines.append(
            f"wrdata {wrdata_path.as_posix()} "
            "v(pre) v(rwl0) v(rwl1) v(rwl2) v(rwl3) "
            "v(rbl7) v(rbl0) v(rbl_ref)"
        )

    lines.append(".endc")
    lines.append("")
    lines.append(src.subckt)
    lines.append("")
    lines.append(".end")
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------------------
# Simulation
# ---------------------------------------------------------------------------


def _expected_measurement_names() -> list[str]:
    names: list[str] = []
    for cycle in range(N_CYCLES):
        for col in range(N_COLS):
            names.append(f"v_b{cycle}_c{col}")
        names.append(f"v_ref_b{cycle}")
    return names


def _parse_measurements(output: str) -> dict[str, float]:
    pattern = re.compile(
        r"^\s*([A-Za-z_]\w*)\s*=\s*"
        r"([-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?)\s*$",
        re.MULTILINE,
    )
    values: dict[str, float] = {}
    for name, value in pattern.findall(output):
        parsed = float(value)
        if math.isfinite(parsed):
            values[name.lower()] = parsed
    return values


def _output_tail(output: str, lines: int = 30) -> str:
    body = output.strip().splitlines()
    if not body:
        return "(ngspice produced no output)"
    return "\n".join(body[-lines:])


def _run_case(
    src: ExtractedSource,
    corner: str,
    vector: TestVector,
    workdir: Path,
    ngspice: str,
    *,
    capture_waveforms: bool = False,
    timeout_s: float = 300.0,
) -> tuple[dict[str, float], tuple[np.ndarray, dict[str, np.ndarray]] | None]:
    netlist_path = workdir / f"mac_{corner}_{vector.name}.spice"
    wrdata_path = workdir / f"mac_{corner}_{vector.name}.dat"

    netlist_path.write_text(
        build_netlist(
            src,
            corner,
            vector,
            wrdata_path=wrdata_path if capture_waveforms else None,
        ),
        encoding="utf-8",
    )

    try:
        proc = subprocess.run(
            [ngspice, "-b", str(netlist_path)],
            capture_output=True,
            text=True,
            timeout=timeout_s,
        )
    except FileNotFoundError as exc:
        raise RuntimeError(f"ngspice executable not found: {ngspice}") from exc
    except subprocess.TimeoutExpired as exc:
        raise RuntimeError(
            f"ngspice timed out after {timeout_s:g} s for "
            f"corner={corner}, vector={vector.name}"
        ) from exc
    except OSError as exc:
        raise RuntimeError(f"failed to launch ngspice ({ngspice}): {exc}") from exc

    combined = proc.stdout
    if proc.stderr:
        combined += "\n" + proc.stderr

    if proc.returncode != 0:
        raise RuntimeError(
            f"ngspice exited with status {proc.returncode} for "
            f"corner={corner}, vector={vector.name}\n"
            f"--- ngspice output tail ---\n{_output_tail(combined)}"
        )

    measurements = _parse_measurements(combined)
    missing = [
        name for name in _expected_measurement_names() if name not in measurements
    ]
    if missing:
        preview = ", ".join(missing[:8])
        if len(missing) > 8:
            preview += f", ... ({len(missing)} total)"
        raise RuntimeError(
            f"missing measurements for corner={corner}, vector={vector.name}: "
            f"{preview}\n--- ngspice output tail ---\n{_output_tail(combined)}"
        )

    waveform = None
    if capture_waveforms:
        waveform = _load_wrdata(wrdata_path)

    return measurements, waveform


def _load_wrdata(
    path: Path,
) -> tuple[np.ndarray, dict[str, np.ndarray]]:
    try:
        raw = np.loadtxt(path, skiprows=1)
    except Exception as exc:  # noqa: BLE001 - report a clear plotting error
        raise RuntimeError(f"could not read waveform data {path}: {exc}") from exc

    if raw.ndim != 2 or raw.shape[1] != 9:
        raise RuntimeError(
            f"unexpected wrdata shape in {path}: {raw.shape} (expected N x 9)"
        )

    columns = ("pre", "rwl0", "rwl1", "rwl2", "rwl3", "rbl7", "rbl0", "rbl_ref")
    time_ns = raw[:, 0] * 1e9
    data = {name: raw[:, index + 1] for index, name in enumerate(columns)}
    return time_ns, data


# ---------------------------------------------------------------------------
# Reconstruction and reporting
# ---------------------------------------------------------------------------


def reconstruct(
    corner: str, vector: TestVector, measurements: dict[str, float]
) -> CaseResult:
    n_active: list[int] = []
    k_est: list[tuple[int, ...]] = []
    partials: list[int] = []

    for cycle in range(N_CYCLES):
        active = sum((vector.A[row] >> cycle) & 1 for row in range(N_ROWS))
        n_active.append(active)

        if active == 0:
            row_est = (0,) * N_COLS
        else:
            v_ref = measurements[f"v_ref_b{cycle}"]
            denominator = VDD - v_ref
            if denominator <= 1e-12:
                raise ValueError(
                    f"reference bitline did not discharge at corner={corner}, "
                    f"cycle={cycle}: v_ref={v_ref:.6g} V"
                )
            row_est = tuple(
                int(
                    round(
                        active
                        * (VDD - measurements[f"v_b{cycle}_c{col}"])
                        / denominator
                    )
                )
                for col in range(N_COLS)
            )

        k_est.append(row_est)
        partials.append(sum(row_est[col] << col for col in range(N_COLS)))

    hw_mac = sum(partials[cycle] << cycle for cycle in range(N_CYCLES))
    ideal_mac = sum(vector.A[row] * vector.W[row] for row in range(N_ROWS))

    return CaseResult(
        corner=corner,
        vector=vector,
        ideal_mac=ideal_mac,
        hw_mac=hw_mac,
        n_active=tuple(n_active),
        k_est=tuple(k_est),
        partials=tuple(partials),
    )


def _print_header(netlist: Path, src: ExtractedSource) -> None:
    print("4x8 + 1-replica 8T SRAM CIM MAC demo")
    print(f"  source netlist : {netlist}")
    print(f"  Sky130 lib     : {src.lib_path}")
    print(f"  cell8t pins    : {' '.join(src.pins)}")
    print("  array          : 4 rows x 8 columns + 4-cell replica (36 cells)")
    print(f"  supply         : {VDD} V")
    print(
        f"  timing         : {N_CYCLES} cycles x {CYCLE_NS:g} ns "
        f"= {N_CYCLES * CYCLE_NS:g} ns (tran to {TRAN_END_NS:g} ns)"
    )
    print(
        f"  precharge      : W={PRE_W:g} um, L={PRE_L:g} um, "
        "C=800 fF per bitline"
    )
    print(
        f"  corners        : {', '.join(CORNERS)}; "
        f"vectors: {', '.join(vector.name for vector in TEST_VECTORS)}"
    )
    print()


def _fmt_vector(values: Sequence[int]) -> str:
    return "[" + ",".join(str(value) for value in values) + "]"


def _print_summary(results: Sequence[CaseResult]) -> None:
    print()
    print("=" * 132)
    print("Summary")
    print("=" * 132)
    print(
        f"{'Corner':<6}  {'Vector A':<20}  {'Vector W':<20}  "
        f"{'Ideal':>6}  {'CiM MAC':>7}  {'Cycle popcounts (n_active)':<30}  Result"
    )
    print("-" * 132)
    for result in results:
        popcounts = "[" + ",".join(str(value) for value in result.n_active) + "]"
        print(
            f"{result.corner:<6}  {_fmt_vector(result.vector.A):<20}  "
            f"{_fmt_vector(result.vector.W):<20}  "
            f"{result.ideal_mac:>6}  {result.hw_mac:>7}  "
            f"{popcounts:<30}  {'PASS' if result.passed else 'FAIL'}"
        )

    print()
    print(
        "Cycle popcounts = n_active[b] = number of rows whose activation bit b "
        "is 1; the replica column tracks this count."
    )


def _print_mixed_detail(results: Sequence[CaseResult], corner: str = "tt") -> None:
    mixed = next(
        (
            result
            for result in results
            if result.corner == corner and result.vector.name == "mixed"
        ),
        None,
    )
    if mixed is None:
        return

    print()
    print(f"Mixed-vector cycle detail (corner {corner})")
    print(
        f"  A={_fmt_vector(mixed.vector.A)}  W={_fmt_vector(mixed.vector.W)}  "
        f"ideal MAC={mixed.ideal_mac}"
    )
    print(
        f"  {'cycle':>5}  {'n_active':>8}  "
        f"{'k_est[c0..c7]':<28}  {'partial_mac':>11}"
    )
    for cycle in range(N_CYCLES):
        row = " ".join(str(value) for value in mixed.k_est[cycle])
        print(
            f"  {cycle:>5}  {mixed.n_active[cycle]:>8}  "
            f"{row:<28}  {mixed.partials[cycle]:>11}"
        )


def _print_failures(results: Sequence[CaseResult]) -> None:
    failures = [result for result in results if not result.passed]
    if not failures:
        return

    print()
    print("Failed cases")
    for result in failures:
        delta = result.hw_mac - result.ideal_mac
        print(
            f"  {result.corner}: A={_fmt_vector(result.vector.A)} "
            f"W={_fmt_vector(result.vector.W)} ideal={result.ideal_mac} "
            f"cim={result.hw_mac} delta={delta:+d}"
        )


def _plot_waveforms(
    time_ns: np.ndarray,
    data: dict[str, np.ndarray],
    vector: TestVector,
    ideal_mac: int,
    corner: str,
    path: Path,
) -> None:
    try:
        import matplotlib

        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError as exc:  # pragma: no cover
        raise RuntimeError(
            "matplotlib is required to save mac_waveforms.png "
            "(pip install matplotlib)"
        ) from exc

    fig, (ax_control, ax_bitline) = plt.subplots(
        2,
        1,
        sharex=True,
        figsize=(12.0, 7.0),
        gridspec_kw={"height_ratios": (1.0, 1.15)},
    )

    ax_control.plot(time_ns, data["pre"], label="pre", color="black", lw=1.4)
    colors = ("tab:blue", "tab:orange", "tab:green", "tab:red")
    for row, color in enumerate(colors):
        ax_control.plot(
            time_ns,
            data[f"rwl{row}"],
            label=f"rwl{row}",
            color=color,
            lw=1.2,
        )

    ax_bitline.plot(
        time_ns, data["rbl7"], label="rbl7 (MSB)", color="tab:purple", lw=1.5
    )
    ax_bitline.plot(
        time_ns, data["rbl0"], label="rbl0 (LSB)", color="tab:cyan", lw=1.5
    )
    ax_bitline.plot(
        time_ns,
        data["rbl_ref"],
        label="rbl_ref",
        color="black",
        lw=1.2,
        ls="--",
    )

    for cycle in range(1, N_CYCLES):
        boundary = cycle * CYCLE_NS
        for axis in (ax_control, ax_bitline):
            axis.axvline(boundary, color="0.55", ls=":", lw=0.8)

    for cycle in range(N_CYCLES):
        measured_at = cycle * CYCLE_NS + MEAS_OFFSET_NS
        for axis in (ax_control, ax_bitline):
            axis.axvline(
                measured_at, color="crimson", ls="--", lw=0.6, alpha=0.35
            )

    ax_control.set_ylabel("Control (V)")
    ax_control.set_ylim(-0.1, 2.0)
    ax_control.grid(True, alpha=0.3)
    ax_control.legend(loc="upper right", ncol=5, fontsize=8, framealpha=0.9)

    ax_bitline.set_ylabel("Bitline (V)")
    ax_bitline.set_xlabel("Time (ns)")
    ax_bitline.set_ylim(0.0, 2.0)
    ax_bitline.set_xlim(0.0, TRAN_END_NS)
    ax_bitline.grid(True, alpha=0.3)
    ax_bitline.legend(loc="upper right", ncol=3, fontsize=9, framealpha=0.9)

    fig.suptitle(
        f"4x8 CIM MAC waveforms ({corner}): "
        f"A={_fmt_vector(vector.A)}, W={_fmt_vector(vector.W)}, "
        f"ideal MAC={ideal_mac}",
        fontsize=11,
    )
    fig.text(
        0.5,
        0.005,
        "Dotted = cycle boundary; faint dashed = 2.10 ns measurement point",
        ha="center",
        fontsize=8,
        color="0.35",
    )
    fig.tight_layout(rect=(0, 0.02, 1, 0.97))

    path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(path, dpi=150, bbox_inches="tight")
    plt.close(fig)


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------


def _parse_args(argv: list[str] | None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Build and simulate a 4x8 + replica 8T SRAM CIM array performing "
            "an 8-bit x 8-bit bit-serial dot product."
        )
    )
    parser.add_argument(
        "netlist",
        type=Path,
        help="source tb_col4.spice used to extract .lib and the cell8t subckt",
    )
    parser.add_argument(
        "--ngspice",
        default="ngspice",
        help="ngspice executable (default: ngspice)",
    )
    parser.add_argument(
        "--plot",
        type=Path,
        default=Path("mac_waveforms.png"),
        help="output PNG for the mixed-vector waveforms (default: mac_waveforms.png)",
    )
    parser.add_argument(
        "--no-plot",
        action="store_true",
        help="skip the waveform plot",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=300.0,
        help="per-simulation timeout in seconds (default: 300)",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = _parse_args(argv)
    netlist = args.netlist.expanduser()

    if not netlist.is_file():
        print(f"error: source netlist not found: {netlist}", file=sys.stderr)
        return 2

    try:
        text = netlist.read_text(encoding="utf-8")
        src = extract_source(text)
    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    _print_header(netlist, src)

    results: list[CaseResult] = []
    plot_payload: tuple[np.ndarray, dict[str, np.ndarray]] | None = None
    plot_meta: tuple[TestVector, int, str] | None = None

    total_cases = len(CORNERS) * len(TEST_VECTORS)
    case_number = 0

    try:
        with tempfile.TemporaryDirectory(prefix="cim_mac_") as temp_dir:
            workdir = Path(temp_dir)
            for corner in CORNERS:
                for vector in TEST_VECTORS:
                    case_number += 1
                    capture = (
                        corner == "tt"
                        and vector.name == "mixed"
                        and not args.no_plot
                    )
                    print(
                        f"[{case_number:>2}/{total_cases}] "
                        f"corner={corner:<2} vector={vector.name:<14} "
                        f"A={_fmt_vector(vector.A)} W={_fmt_vector(vector.W)}",
                        flush=True,
                    )
                    measurements, waveform = _run_case(
                        src,
                        corner,
                        vector,
                        workdir,
                        args.ngspice,
                        capture_waveforms=capture,
                        timeout_s=args.timeout,
                    )
                    result = reconstruct(corner, vector, measurements)
                    results.append(result)
                    if capture:
                        plot_payload = waveform
                        plot_meta = (vector, result.ideal_mac, corner)
    except (RuntimeError, ValueError, OSError) as exc:
        print(f"\nerror: {exc}", file=sys.stderr)
        return 2

    _print_summary(results)
    _print_mixed_detail(results)
    _print_failures(results)

    if not args.no_plot:
        if plot_payload is None or plot_meta is None:
            print(
                "error: mixed-vector waveform data was not captured",
                file=sys.stderr,
            )
            return 2
        vector, ideal_mac, corner = plot_meta
        try:
            _plot_waveforms(
                plot_payload[0],
                plot_payload[1],
                vector,
                ideal_mac,
                corner,
                args.plot.expanduser(),
            )
        except (RuntimeError, OSError) as exc:
            print(f"error: could not save waveform plot: {exc}", file=sys.stderr)
            return 2
        print(f"\nSaved waveform plot: {args.plot.expanduser()}")

    return 0 if all(result.passed for result in results) else 1


if __name__ == "__main__":
    sys.exit(main())
