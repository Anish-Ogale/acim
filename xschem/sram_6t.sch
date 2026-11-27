v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 700 -1000 700 -970 {lab=QB}
N 600 -990 660 -990 {lab=Q}
N 700 -980 760 -980 {lab=QB}
N 660 -1030 660 -940 {lab=Q}
N 980 -1000 980 -970 {lab=Q}
N 880 -990 940 -990 {lab=QB}
N 980 -980 1040 -980 {lab=Q}
N 940 -1030 940 -940 {lab=QB}
C {vdd.sym} 700 -1060 0 0 {name=l1 lab=VDD}
C {gnd.sym} 700 -910 0 0 {name=l2 lab=0}
C {vsource.sym} 460 -970 0 0 {name=Vdd value=1.8 savecurrent=false}
C {vdd.sym} 460 -1000 0 0 {name=l3 lab=VDD}
C {gnd.sym} 460 -940 0 0 {name=l4 lab=0}
C {sky130_fd_pr/corner.sym} 390 -1280 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 1090 -1250 0 0 {name=SPICE only_toplevel=false value=".ic V(Q)=0.0 V(QB)=1.8
.tran 10p 20n
.save all
.control
run
plot v(WL)+6 v(BL)+4 v(BLB)+2 v(Q) v(QB)
.endc"}
C {sky130_fd_pr/pfet3_01v8.sym} 680 -1030 0 0 {name=M1
W=0.5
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
W=1.5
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
C {lab_pin.sym} 600 -990 0 0 {name=p1 sig_type=std_logic lab=Q}
C {lab_pin.sym} 760 -980 0 0 {name=p3 sig_type=std_logic lab=QB}
C {vdd.sym} 980 -1060 0 0 {name=l5 lab=VDD}
C {gnd.sym} 980 -910 0 0 {name=l6 lab=0}
C {sky130_fd_pr/pfet3_01v8.sym} 960 -1030 0 0 {name=M3
W=0.5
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
C {sky130_fd_pr/nfet3_01v8.sym} 960 -940 0 0 {name=M4
W=1.5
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
C {lab_pin.sym} 880 -990 0 0 {name=p2 sig_type=std_logic lab=QB}
C {lab_pin.sym} 1040 -980 0 0 {name=p4 sig_type=std_logic lab=Q}
C {sky130_fd_pr/nfet3_01v8.sym} 560 -840 0 0 {name=M5
W=0.75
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
C {sky130_fd_pr/nfet3_01v8.sym} 780 -850 0 0 {name=M6
W=0.75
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
C {lab_pin.sym} 580 -870 2 0 {name=p5 sig_type=std_logic lab=QB}
C {lab_pin.sym} 580 -810 0 0 {name=p6 sig_type=std_logic lab=BLB}
C {lab_pin.sym} 540 -840 0 0 {name=p7 sig_type=std_logic lab=WL}
C {lab_pin.sym} 800 -880 2 0 {name=p8 sig_type=std_logic lab=Q}
C {lab_pin.sym} 800 -820 0 0 {name=p9 sig_type=std_logic lab=BL}
C {lab_pin.sym} 760 -850 0 0 {name=p10 sig_type=std_logic lab=WL}
C {vsource.sym} 600 -1160 0 0 {name=VWL value="PWL(0n 0 1.9n 0 2n 1.8 5n 1.8 5.1n 0 9.9n 0 10n 1.8 13n 1.8 13.1n 0 20n 0)" savecurrent=false}
C {gnd.sym} 600 -1130 0 0 {name=l7 lab=0}
C {vdd.sym} 600 -1190 0 0 {name=l8 lab=WL}
C {vsource.sym} 600 -1280 0 0 {name=VBL value="PWL(0n 1.8 7.9n 1.8 8n 0 15.9n 0 16n 1.8 20n 1.8)" savecurrent=false}
C {gnd.sym} 600 -1250 0 0 {name=l9 lab=0}
C {vdd.sym} 600 -1310 0 0 {name=l10 lab=BL}
C {vsource.sym} 600 -1400 0 0 {name=VBLB value="PWL(0n 0 7.9n 0 8n 1.8 15.9n 1.8 16n 1.8 20n 1.8)" savecurrent=false}
C {vdd.sym} 600 -1430 0 0 {name=l11 lab=BLB}
C {gnd.sym} 600 -1370 0 0 {name=l12 lab=0}
