#!/usr/bin/env python3
"""PVT + weight-count verification for the 4-cell 8T SRAM CIM testbench.

Sweeps process corner x temperature x number of stored ones (k) and checks the
ratiometric estimate from the compute column against a 4-cell replica column
that is always programmed to all ones.

For each run:
    k_est = N_CELLS * (VDD - vend) / (VDD - vref)
    error = k_est - k
    pass  = round(k_est) == k

The original netlist is never modified: every case is written to a temporary
file, and interactive `plot` commands are removed so ngspice runs in batch mode.

Usage:
    python3 sim/verify_replica.py /path/to/tb_col4.spice
    python3 sim/verify_replica.py --ngspice /usr/bin/ngspice /path/to/tb_col4.spice

Exit status: 0 if every case passes, 1 if any case fails the rounding check,
2 if a simulation or parse error occurs.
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
from typing import Iterable

VDD = 1.8
N_CELLS = 4
CORNERS = ("tt", "ss", "ff")
TEMPERATURES = (-40, 27, 85, 125)
K_VALUES = (0, 1, 2, 3, 4)
EXPECTED_CASES = len(CORNERS) * len(TEMPERATURES) * len(K_VALUES)

# Run ngspice from the repo root when the project .spiceinit is present, so
# `ngbehavior=hsa` is always picked up regardless of the caller's directory.
_REPO_ROOT = Path(__file__).resolve().parent.parent
_SPICEINIT = _REPO_ROOT / ".spiceinit"
_NGSPICE_CWD = str(_REPO_ROOT) if _SPICEINIT.is_file() else None


@dataclass(frozen=True)
class Result:
    corner: str
    temp: int
    k: int
    vend: float
    vref: float
    k_est: float
    error: float
    abs_error: float
    k_pred: int
    passed: bool


def _finite(value: float, name: str) -> float:
    if not math.isfinite(value):
        raise ValueError(f"{name} is not finite: {value!r}")
    return value


def _parse_measurement(output: str, name: str) -> float:
    """Return the last numeric value printed for a measurement.

    ngspice prints measurements twice in this flow: once from `.meas` and once
    from an explicit `print`.  The explicit print has more digits, so take the
    last match.
    """
    pattern = re.compile(
        rf"^\s*{re.escape(name)}\s*=\s*"
        r"([-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?)\s*$",
        re.MULTILINE,
    )
    matches = pattern.findall(output)
    if not matches:
        raise ValueError(f"could not parse {name!r} from ngspice output")
    return _finite(float(matches[-1]), name)


def _set_ic_node(line: str, node: str, value: str) -> tuple[str, bool]:
    """Set v(<node>) inside an .ic line, returning (new_line, was_found)."""
    pattern = re.compile(
        r"(v\(\s*" + re.escape(node) + r"\s*\)\s*=\s*)(\S+)",
        re.IGNORECASE,
    )
    new_line, count = pattern.subn(lambda m: m.group(1) + value, line)
    return new_line, count > 0


def _insert_before(
    lines: list[str], pattern: str, new_line: str
) -> None:
    """Insert new_line before the first line matching pattern, else before .end."""
    regex = re.compile(pattern, re.IGNORECASE)
    for index, line in enumerate(lines):
        if regex.match(line):
            lines.insert(index, new_line)
            return

    end_regex = re.compile(r"^\s*\.end\b", re.IGNORECASE)
    for index, line in enumerate(lines):
        if end_regex.match(line):
            lines.insert(index, new_line)
            return
    lines.append(new_line)


def _rewrite_ic(text: str, k: int) -> str:
    """Program x1..x4 with k ones; hold xr1..xr4 and both bitlines at 1."""
    desired: dict[str, str] = {}
    for index in range(1, N_CELLS + 1):
        one = index <= k
        desired[f"x{index}.q"] = "1.8" if one else "0"
        desired[f"x{index}.qb"] = "0" if one else "1.8"

    for index in range(1, N_CELLS + 1):
        desired[f"xr{index}.q"] = "1.8"
        desired[f"xr{index}.qb"] = "0"

    desired["rbl"] = "1.8"
    desired["rbl_ref"] = "1.8"

    lines = text.splitlines()
    seen: set[str] = set()
    in_ic = False

    for index, line in enumerate(lines):
        stripped = line.lstrip()
        if re.match(r"^\.ic\b", stripped, re.IGNORECASE):
            in_ic = True
        elif in_ic and stripped.startswith("+"):
            in_ic = True
        else:
            in_ic = False

        if not in_ic:
            continue

        new_line = line
        for node, value in desired.items():
            new_line, found = _set_ic_node(new_line, node, value)
            if found:
                seen.add(node)
        lines[index] = new_line

    missing = [
        f"v({node})={value}"
        for node, value in desired.items()
        if node not in seen
    ]
    if missing:
        _insert_before(
            lines,
            r"^\s*\.control\b",
            ".ic " + " ".join(missing),
        )

    return "\n".join(lines) + ("\n" if text.endswith("\n") else "")


def _rewrite_corner(text: str, corner: str) -> str:
    """Replace the corner token on the Sky130 .lib include line."""
    lines = text.splitlines()
    pattern = re.compile(
        r"^(\s*\.lib\s+(?:\"[^\"]+\"|\S+)\s+)"
        r"(tt|ss|ff|sf|fs)\b(.*)$",
        re.IGNORECASE,
    )
    replacements = 0
    for index, line in enumerate(lines):
        match = pattern.match(line)
        if not match:
            continue
        lines[index] = match.group(1) + corner + match.group(3)
        replacements += 1

    if replacements == 0:
        raise ValueError(
            "could not find a '.lib <path> <corner>' line with a tt/ss/ff "
            "corner in the netlist"
        )

    return "\n".join(lines) + ("\n" if text.endswith("\n") else "")


def _rewrite_temperature(text: str, temp: int) -> str:
    """Remove old temperature directives and add `.option temp=<T>`."""
    lines = text.splitlines()
    kept: list[str] = []

    for line in lines:
        stripped = line.lstrip()

        # Drop standalone .temp directives.
        if re.match(r"^\.temp\b", stripped, re.IGNORECASE):
            continue

        # Remove any temp=... token from .option / .options lines.
        if re.match(r"^\.options?\b", stripped, re.IGNORECASE):
            new_line = re.sub(
                r"\btemp\s*=\s*\S+", "", line, flags=re.IGNORECASE
            )
            new_line = re.sub(r"[ \t]+", " ", new_line).strip()
            if new_line.lower() in (".option", ".options"):
                continue
            kept.append(new_line)
            continue

        kept.append(line)

    _insert_before(kept, r"^\s*\.control\b", f".option temp={temp}")
    return "\n".join(kept) + ("\n" if text.endswith("\n") else "")


def _strip_plot_commands(text: str) -> str:
    """Remove interactive plot commands so `ngspice -b` never opens a window."""
    kept = [
        line
        for line in text.splitlines()
        if not re.match(r"^\s*plot\b", line, re.IGNORECASE)
    ]
    return "\n".join(kept) + ("\n" if text.endswith("\n") else "")


def _build_case_netlist(base_text: str, corner: str, temp: int, k: int) -> str:
    text = _strip_plot_commands(base_text)
    text = _rewrite_corner(text, corner)
    text = _rewrite_ic(text, k)
    text = _rewrite_temperature(text, temp)
    return text


def _output_tail(output: str, lines: int = 25) -> str:
    body = output.strip().splitlines()
    if not body:
        return "(ngspice produced no output)"
    return "\n".join(body[-lines:])


def _run_case(
    base_text: str,
    corner: str,
    temp: int,
    k: int,
    workdir: Path,
    ngspice: str,
) -> tuple[float, float]:
    case_name = f"verify_{corner}_{temp:+d}C_k{k}"
    netlist_path = workdir / f"{case_name}.spice"
    netlist_path.write_text(
        _build_case_netlist(base_text, corner, temp, k), encoding="utf-8"
    )

    try:
        proc = subprocess.run(
            [ngspice, "-b", str(netlist_path)],
            capture_output=True,
            text=True,
            cwd=_NGSPICE_CWD,
        )
    except FileNotFoundError as exc:
        raise RuntimeError(f"ngspice executable not found: {ngspice}") from exc
    except OSError as exc:
        raise RuntimeError(f"failed to launch ngspice ({ngspice}): {exc}") from exc

    combined = proc.stdout
    if proc.stderr:
        combined += "\n" + proc.stderr

    if proc.returncode != 0:
        raise RuntimeError(
            f"ngspice exited with status {proc.returncode}\n"
            f"--- ngspice output tail ---\n{_output_tail(combined)}"
        )

    try:
        vend = _parse_measurement(combined, "vend")
        vref = _parse_measurement(combined, "vref")
    except ValueError as exc:
        raise RuntimeError(
            f"{exc}\n--- ngspice output tail ---\n{_output_tail(combined)}"
        ) from exc

    return vend, vref


def _make_result(
    corner: str, temp: int, k: int, vend: float, vref: float
) -> Result:
    denominator = VDD - vref
    if denominator <= 1e-12:
        raise ValueError(
            f"reference bitline did not discharge: vref={vref:.6g} V, "
            f"VDD={VDD} V (denominator={denominator:.3g})"
        )

    k_est = N_CELLS * (VDD - vend) / denominator
    error = k_est - k
    abs_error = abs(error)
    k_pred = int(round(k_est))

    return Result(
        corner=corner,
        temp=temp,
        k=k,
        vend=vend,
        vref=vref,
        k_est=k_est,
        error=error,
        abs_error=abs_error,
        k_pred=k_pred,
        passed=(k_pred == k),
    )


def _print_header(netlist: Path, ngspice: str) -> None:
    print("PVT + weight-count verification")
    print(f"  netlist : {netlist}")
    print(f"  ngspice : {ngspice}")
    print(f"  VDD     : {VDD} V")
    print(
        f"  matrix  : {len(CORNERS)} corners x {len(TEMPERATURES)} temperatures "
        f"x {len(K_VALUES)} k values = {EXPECTED_CASES} cases"
    )


def _print_table(corner: str, temp: int, results: Iterable[Result]) -> None:
    print()
    print(f"Corner {corner} | Temp {temp:+d} C")
    print("-" * 66)
    print(
        f"{'k':>2}  {'vend (V)':>10}  {'vref (V)':>10}  "
        f"{'k_est':>9}  {'error':>8}  {'result':>6}"
    )
    print(
        f"{'-' * 2}  {'-' * 10}  {'-' * 10}  {'-' * 9}  "
        f"{'-' * 8}  {'-' * 6}"
    )
    for result in results:
        verdict = "PASS" if result.passed else "FAIL"
        print(
            f"{result.k:>2}  {result.vend:>10.6f}  {result.vref:>10.6f}  "
            f"{result.k_est:>9.4f}  {result.error:>+8.4f}  {verdict:>6}"
        )


def _print_summary(results: list[Result]) -> None:
    passed = sum(result.passed for result in results)
    total = len(results)
    worst = max(results, key=lambda result: result.abs_error)
    margin = 0.5 - worst.abs_error

    print()
    print("=" * 72)
    print("Summary")
    print("=" * 72)
    print(f"Total test cases : {total}")
    print(f"Passed           : {passed}/{total} ({100.0 * passed / total:.1f}%)")
    print(f"Worst |error|    : {worst.abs_error:.6f} LSB")
    print(
        f"  at corner={worst.corner}, temp={worst.temp:+d} C, k={worst.k} "
        f"(k_est={worst.k_est:.6f}, error={worst.error:+.6f})"
    )
    print(f"0.5 LSB margin   : {margin:.6f} LSB")
    if worst.abs_error >= 0.5:
        print("WARNING: worst-case error reaches or exceeds the 0.5 LSB threshold")


def _parse_args(argv: list[str] | None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Run a PVT + weight-count verification sweep on a 4-cell 8T SRAM "
            "CIM testbench with a replica reference column."
        )
    )
    parser.add_argument(
        "netlist",
        type=Path,
        help="path to tb_col4.spice (the original file is not modified)",
    )
    parser.add_argument(
        "--ngspice",
        default="ngspice",
        help="ngspice executable (default: ngspice)",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = _parse_args(argv)
    netlist = args.netlist.expanduser()

    if not netlist.is_file():
        print(f"error: netlist not found: {netlist}", file=sys.stderr)
        return 2

    try:
        base_text = netlist.read_text(encoding="utf-8")
    except OSError as exc:
        print(f"error: could not read {netlist}: {exc}", file=sys.stderr)
        return 2

    _print_header(netlist, args.ngspice)

    results: list[Result] = []
    try:
        with tempfile.TemporaryDirectory(prefix="verify_replica_") as temp_dir:
            workdir = Path(temp_dir)
            for corner in CORNERS:
                for temp in TEMPERATURES:
                    temp_results: list[Result] = []
                    for k in K_VALUES:
                        try:
                            vend, vref = _run_case(
                                base_text, corner, temp, k, workdir, args.ngspice
                            )
                            result = _make_result(corner, temp, k, vend, vref)
                        except (RuntimeError, ValueError) as exc:
                            print(
                                f"\nerror: case corner={corner}, temp={temp:+d} C, "
                                f"k={k} failed:\n{exc}",
                                file=sys.stderr,
                            )
                            return 2
                        temp_results.append(result)
                        results.append(result)
                    _print_table(corner, temp, temp_results)
    except KeyboardInterrupt:
        print("\ninterrupted", file=sys.stderr)
        return 2

    _print_summary(results)
    return 0 if all(result.passed for result in results) else 1


if __name__ == "__main__":
    sys.exit(main())
