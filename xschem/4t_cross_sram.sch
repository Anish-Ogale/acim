v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 700 -1000 700 -970 {lab=out}
N 600 -990 660 -990 {lab=in}
N 700 -980 760 -980 {lab=out}
N 660 -1030 660 -940 {lab=in}
C {vdd.sym} 700 -1060 0 0 {name=l1 lab=VDD}
C {gnd.sym} 700 -910 0 0 {name=l2 lab=0}
C {vsource.sym} 460 -970 0 0 {name=Vdd value=1.8 savecurrent=false}
C {vdd.sym} 460 -1000 0 0 {name=l3 lab=VDD}
C {gnd.sym} 460 -940 0 0 {name=l4 lab=0}
C {gnd.sym} 460 -830 0 0 {name=Vin1 lab=0
value=0}
C {sky130_fd_pr/corner.sym} 390 -1280 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 560 -1270 0 0 {name=SPICE only_toplevel=false value=".tran 10p 8n
.save all
.control
run
plot v(in) v(out)
.endc"}
C {sky130_fd_pr/pfet3_01v8.sym} 680 -1030 0 0 {name=M1
W=1
L=0.15
body=VDD
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 680 -940 0 0 {name=M2
W=1
L=0.15
body=GND
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {lab_pin.sym} 600 -990 0 0 {name=p1 sig_type=std_logic lab=in}
C {lab_pin.sym} 460 -890 0 0 {name=p2 sig_type=std_logic lab=in}
C {lab_pin.sym} 760 -980 0 0 {name=p3 sig_type=std_logic lab=out}
C {vsource.sym} 460 -860 0 0 {name=Vin value="PULSE(0 1.8 1n 50p 50p 2n 4n)" savecurrent=false}
