# 64x64 SRAM compute-in-memory — top-level build
#
#   make netlist        netlist every xschem/tb_*.sch into sim/netlist/
#   make sim-col4       tt/ss/ff sweep of the 4-cell column
#   make sim-temp       temperature sweep of the 4-cell column
#   make sim-colscale   64-row read-bitline scaling study
#   make sim            all of the above
#   make clean          remove generated netlists and raw files

SHELL    := /bin/bash
PYTHON   ?= python3

PDK_ROOT ?= $(HOME)/.volare
PDK      ?= sky130A
export PDK_ROOT
export PDK

XSCHEM   ?= xschem
NETDIR   := sim/netlist
RESDIR   := sim/results

TBS  := $(wildcard xschem/tb_*.sch)
NETS := $(patsubst xschem/%.sch,$(NETDIR)/%.spice,$(TBS))

.PHONY: all netlist sim sim-col4 sim-temp sim-colscale clean distclean

all: netlist

netlist: $(NETS)

$(NETDIR)/%.spice: xschem/%.sch
	@mkdir -p $(NETDIR)
	$(XSCHEM) -x -n -q -s -o $(NETDIR) $<

sim: netlist sim-col4 sim-temp sim-colscale

sim-col4: $(NETDIR)/tb_col4.spice
	@mkdir -p $(RESDIR)
	$(PYTHON) sim/corner_sweep.py $< | tee $(RESDIR)/tb_col4_corners.txt

sim-temp: $(NETDIR)/tb_col4.spice
	@mkdir -p $(RESDIR)
	$(PYTHON) sim/temp_sweep.py $< | tee $(RESDIR)/tb_col4_temp.txt

sim-colscale:
	@mkdir -p $(RESDIR)
	$(PYTHON) sim/col_scale.py | tee $(RESDIR)/col_scale.txt

clean:
	rm -f $(NETS) $(RESDIR)/*.raw

distclean: clean
	rm -f $(RESDIR)/*.txt $(RESDIR)/*.csv
