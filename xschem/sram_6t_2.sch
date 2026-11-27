v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 0 180 0 210 {lab=qb}
N 0 180 30 180 {lab=qb}
N 0 240 30 240 {lab=qb}
N 0 210 0 240 {lab=qb}
N 70 210 150 210 {lab=q}
N 220 180 220 210 {lab=q}
N 220 180 250 180 {lab=q}
N 220 240 250 240 {lab=q}
N 220 210 220 240 {lab=q}
N 290 210 370 210 {lab=qb}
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
C {vdd.sym} 70 150 0 0 {name=l1 lab=VDD}
C {gnd.sym} 70 270 0 0 {name=l2 lab=0}
C {sky130_fd_pr/corner.sym} -170 -230 0 0 {name=CORNER only_toplevel=false corner=tt}
C {vdd.sym} 0 210 3 0 {name=l5 lab=qb}
C {vsource.sym} -110 270 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} -110 240 0 0 {name=l6 lab=VDD}
C {gnd.sym} -110 300 0 0 {name=l7 lab=0}
C {code_shown.sym} -170 -70 0 0 {name=s1 only_toplevel=false value=".ic v(q)=1.8 v(qb)=0
.save all
.tran 1p 5n
.control
run
plot v(wl)+4 v(q)+2 v(qb)
.endc"}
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
C {vdd.sym} 220 210 3 0 {name=l11 lab=q}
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
C {sky130_fd_pr/pfet3_01v8.sym} 90 360 0 0 {name=M5
W=0.75
L=0.15
body=0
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
C {sky130_fd_pr/pfet3_01v8.sym} 310 360 0 0 {name=M6
W=0.75
L=0.15
body=0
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
C {lab_pin.sym} 110 330 2 0 {name=p3 sig_type=std_logic lab=blb}
C {lab_pin.sym} 330 330 2 0 {name=p4 sig_type=std_logic lab=bl}
C {lab_pin.sym} 110 390 0 0 {name=p5 sig_type=std_logic lab=qb}
C {lab_pin.sym} 330 390 0 0 {name=p6 sig_type=std_logic lab=q}
C {vsource.sym} -10 470 0 0 {name=Vblb value=1.8 savecurrent=false}
C {vsource.sym} -110 470 0 0 {name=Vbl value=0 savecurrent=false}
C {vsource.sym} -290 360 0 0 {name=Vwl value="PWL(0 0 1n 0 1.1n 1.8 3n 1.8 3.1n 0)" savecurrent=false}
C {lab_pin.sym} -110 440 2 0 {name=p7 sig_type=std_logic lab=bl}
C {lab_pin.sym} -10 440 2 0 {name=p8 sig_type=std_logic lab=blb}
C {gnd.sym} -110 500 0 0 {name=l3 lab=0}
C {gnd.sym} -10 500 0 0 {name=l4 lab=0}
C {gnd.sym} -110 150 0 0 {name=l13 lab=0}
C {lab_pin.sym} -290 330 2 0 {name=p9 sig_type=std_logic lab=wl}
C {lab_pin.sym} 70 360 0 0 {name=p10 sig_type=std_logic lab=wl}
C {lab_pin.sym} 290 360 0 0 {name=p11 sig_type=std_logic lab=wl}
