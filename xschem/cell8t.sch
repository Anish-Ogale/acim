v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 0 180 30 180 {lab=qb}
N 0 240 30 240 {lab=qb}
N 70 210 150 210 {lab=q}
N 220 180 220 210 {lab=q}
N 220 180 250 180 {lab=q}
N 220 240 250 240 {lab=q}
N 220 210 220 240 {lab=q}
N 290 210 370 210 {lab=qb}
N -0 180 -0 210 {lab=qb}
N -0 210 -0 240 {lab=qb}
C {sky130_fd_pr/nfet_01v8.sym} 50 240 0 0 {name=M1
W=1.5
L=0.15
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
C {gnd.sym} 70 270 0 0 {name=l2 lab=0}
C {gnd.sym} 70 240 3 0 {name=l8 lab=0}
C {sky130_fd_pr/pfet3_01v8.sym} 50 180 0 0 {name=M2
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
C {lab_pin.sym} 150 210 2 0 {name=p1 sig_type=std_logic lab=q}
C {sky130_fd_pr/nfet_01v8.sym} 270 240 0 0 {name=M3
W=1.5
L=0.15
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
C {vdd.sym} 290 150 0 0 {name=l9 lab=VDD}
C {gnd.sym} 290 270 0 0 {name=l10 lab=0}
C {gnd.sym} 290 240 3 0 {name=l12 lab=0}
C {sky130_fd_pr/pfet3_01v8.sym} 270 180 0 0 {name=M4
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
C {lab_pin.sym} 370 210 2 0 {name=p2 sig_type=std_logic lab=qb}
C {lab_pin.sym} 110 390 0 0 {name=p5 sig_type=std_logic lab=qb}
C {lab_pin.sym} 330 390 0 0 {name=p6 sig_type=std_logic lab=q}
C {lab_pin.sym} 290 360 0 0 {name=p11 sig_type=std_logic lab=wl}
C {sky130_fd_pr/nfet_01v8.sym} 90 360 0 0 {name=M5
W=0.75
L=0.15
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
C {sky130_fd_pr/nfet_01v8.sym} 310 360 0 0 {name=M6
W=0.75
L=0.15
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
C {gnd.sym} 110 360 3 0 {name=l14 lab=0}
C {gnd.sym} 330 360 3 0 {name=l15 lab=0}
C {sky130_fd_pr/nfet_01v8.sym} 180 570 0 0 {name=M7
W=0.75
L=0.15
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
C {sky130_fd_pr/nfet_01v8.sym} 180 510 0 0 {name=M8
W=0.75
L=0.15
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
C {gnd.sym} 200 600 0 0 {name=l16 lab=0}
C {lab_pin.sym} 160 510 0 0 {name=p14 sig_type=std_logic lab=q}
C {gnd.sym} 200 510 3 0 {name=l19 lab=0}
C {gnd.sym} 200 570 3 0 {name=l20 lab=0}
C {ipin.sym} 70 360 0 0 {name=p7 lab=wl}
C {ipin.sym} 160 570 0 0 {name=p8 lab=rwl}
C {ipin.sym} 330 330 1 0 {name=p9 lab=bl}
C {ipin.sym} 110 330 2 0 {name=p15 lab=blb}
C {iopin.sym} -100.2884192246516 289.7598345268804 3 0 {name=p16 lab=rbl}
C {iopin.sym} -85.28841922465153 169.7598345268802 3 0 {name=p17 lab=VDD}
C {lab_pin.sym} 0 210 0 0 {name=p3 sig_type=std_logic lab=qb}
C {lab_pin.sym} 220 210 0 0 {name=p4 sig_type=std_logic lab=q}
C {vdd.sym} 70 150 0 0 {name=l1 lab=VDD}
C {lab_pin.sym} 200 480 1 0 {name=p10 sig_type=std_logic lab=rbl}
