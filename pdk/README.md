# PDK

The project targets **SkyWater sky130A**. The local install is managed with
[volare](https://github.com/efabless/volare) at:

```
$HOME/.volare/sky130A
```

`PDK_ROOT` should point at the parent directory (`$HOME/.volare`) and `PDK`
should be `sky130A`; `env.sh` sets both.

```bash
source env.sh
ls "$PDK_ROOT/$PDK/libs.tech/combined/sky130.lib.spice"
```

Key paths used by the flow:

| What | Path |
|---|---|
| ngspice models | `$PDK_ROOT/$PDK/libs.tech/combined/sky130.lib.spice` |
| Xschem symbols | `$PDK_ROOT/$PDK/libs.tech/xschem` |
| Magic tech | `$PDK_ROOT/$PDK/libs.tech/magic/sky130A.magicrc` |
| KLayout DRC | `$PDK_ROOT/$PDK/libs.tech/klayout/drc` |

The ngspice init file lives at the repository root as `.spiceinit`
(`ngbehavior=hsa`, `ng_nomodcheck`). Run simulations from the repo root so
ngspice picks it up.

## Version pinning

Record the volare version / PDK hash here when the design is tagged, e.g.:

```bash
volare ls --pdk sky130A
# or
cat "$PDK_ROOT/sky130A/SOURCES"
```

(Not yet pinned — do this before the first tagged release.)
