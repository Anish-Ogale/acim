# Scripts

Placeholder for repository-level helper scripts (setup, lint, plotting).
Simulation and characterization harnesses live in `sim/` instead.

Ideas:

- `setup.sh` — check for xschem / ngspice / PDK and print versions.
- `plot_results.py` — turn `sim/results/*.txt` into PNG/PDF figures.
- `lint_sch.py` — catch duplicate symbols, missing `.sym`, stale netlists.
