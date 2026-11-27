# Layout

Placeholder for the physical design flow. Nothing here yet — all work so far
is schematic level.

Planned layout (see `docs/plan.md` section 5, Phase 4):

```
layout/
├── magic/     # .mag cells, extraction, PEX
├── klayout/   # DRC/LVS decks and runsets
└── gds/       # streamed-out GDS
```

Flow:

1. 8T cell in Magic, DRC + LVS clean.
2. 4x4 tile to settle well taps, metal pitch, and strapping.
3. Full array + peripherals; DRC/LVS clean GDS.
4. `ext2spice` PEX of the read path, re-simulate and compare to schematic.

The bitline RC matters for this design, so post-layout PEX is required, not
optional.
