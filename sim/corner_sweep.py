import re, subprocess, sys, tempfile, os

NETLIST = sys.argv[1]            # path to tb_col4.spice
N_CELLS = 4
CORNERS = ["tt", "ss", "ff"]
RWL_FALL_START = 6.0             # ns, matches PWL(... 5.1n 1.8 6n 1.8 6.1n 0 ...)
MEAS_AT = 6.1                    # ns

text = open(NETLIST).read()

# grab the .lib line, split into path and corner
lib_match = re.search(r'^\.lib\s+(\S+)\s+\w+\s*$', text, re.M)
lib_path = lib_match.group(1)

# replace the whole user code block with a placeholder
text = re.sub(r'\*{4} begin user architecture code.*?\*{4} end user architecture code',
              '@@USER@@', text, flags=re.S)

# force the RWL pulse to the 1 ns version
text = re.sub(r'^Vrwl .*$',
              f'Vrwl rwl 0 PWL(0 0 5n 0 5.1n 1.8 {RWL_FALL_START}n 1.8 {RWL_FALL_START+0.1:.1f}n 0 20n 0)',
              text, flags=re.M)

def run(corner, k):
    ics = []
    for i in range(1, N_CELLS + 1):
        q, qb = (1.8, 0) if i <= k else (0, 1.8)
        ics.append(f'.ic v(x{i}.q)={q} v(x{i}.qb)={qb}')
    user = '\n'.join([f'.lib {lib_path} {corner}', *ics, '.ic v(rbl)=1.8',
                      '.save v(rbl)', '.tran 1p 10n',
                      f'.meas tran vend find v(rbl) at={MEAS_AT}n'])
    with tempfile.NamedTemporaryFile('w', suffix='.spice', delete=False) as f:
        f.write(text.replace('@@USER@@', user))
        path = f.name
    out = subprocess.run(['ngspice', '-b', path], capture_output=True, text=True)
    os.remove(path)
    m = re.search(r'vend\s*=\s*([-\d.eE+]+)', out.stdout + out.stderr)
    return float(m.group(1)) if m else float('nan')

data = {c: [run(c, k) for k in range(N_CELLS + 1)] for c in CORNERS}

print('\nvend (V) at %.1f ns' % MEAS_AT)
print('  k  ' + '  '.join(f'{c:>7}' for c in CORNERS))
for k in range(N_CELLS + 1):
    print(f'{k:3d}  ' + '  '.join(f'{data[c][k]:7.3f}' for c in CORNERS))

print('\nTotal drop (k=0 to k=%d), first step, last step' % N_CELLS)
for c in CORNERS:
    v = data[c]
    print(f'{c}: drop={v[0]-v[-1]:.3f}  first={v[0]-v[1]:.3f}  last={v[-2]-v[-1]:.3f}')
