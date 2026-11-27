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
C {vsource.sym} -410 430 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} -410 400 0 0 {name=l6 lab=VDD}
C {gnd.sym} -410 460 0 0 {name=l7 lab=0}
C {code_shown.sym} -170 -70 0 0 {name=s1 only_toplevel=false value=".ic v(q)=0 v(qb)=1.8 v(rbl)=1.8
.save all
.tran 1p 20n
.control
run
plot v(wl)+10 v(rwl)+8 v(pre)+6 v(q)+4 v(rbl)+2 v(qb)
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
C {lab_pin.sym} 110 330 2 0 {name=p3 sig_type=std_logic lab=blb}
C {lab_pin.sym} 330 330 2 0 {name=p4 sig_type=std_logic lab=bl}
C {lab_pin.sym} 110 390 0 0 {name=p5 sig_type=std_logic lab=qb}
C {lab_pin.sym} 330 390 0 0 {name=p6 sig_type=std_logic lab=q}
C {vsource.sym} -410 300 0 0 {name=Vblb value="PWL(0 0 9n 0 9.1n 1.8 20n 1.8)" savecurrent=false}
C {vsource.sym} -410 210 0 0 {name=Vbl value="PWL(0 1.8 9n 1.8 9.1n 0 20n 0)" savecurrent=false}
C {vsource.sym} -410 630 0 0 {name=Vwl value="PWL(0 0 1n 0 1.1n 1.8 3n 1.8 3.1n 0 11n 0 11.1n 1.8 13n 1.8 13.1n 0 20n 0)" savecurrent=false}
C {lab_pin.sym} -410 180 2 0 {name=p7 sig_type=std_logic lab=bl}
C {lab_pin.sym} -410 270 2 0 {name=p8 sig_type=std_logic lab=blb}
C {gnd.sym} -410 240 0 0 {name=l3 lab=0}
C {gnd.sym} -410 330 0 0 {name=l4 lab=0}
C {gnd.sym} -410 660 0 0 {name=l13 lab=0}
C {lab_pin.sym} -410 600 2 0 {name=p9 sig_type=std_logic lab=wl}
C {lab_pin.sym} 70 360 0 0 {name=p10 sig_type=std_logic lab=wl}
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
C {sky130_fd_pr/nfet_01v8.sym} 280 560 0 0 {name=M7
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
C {sky130_fd_pr/nfet_01v8.sym} 280 500 0 0 {name=M8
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
C {lab_pin.sym} 260 560 0 0 {name=p12 sig_type=std_logic lab=rwl}
C {gnd.sym} 300 590 0 0 {name=l16 lab=0}
C {lab_pin.sym} 300 470 2 0 {name=p13 sig_type=std_logic lab=rbl}
C {lab_pin.sym} 260 500 0 0 {name=p14 sig_type=std_logic lab=q}
C {vsource.sym} -410 530 0 0 {name=Vrwl value="PWL(0 0 5n 0 5.1n 1.8 7n 1.8 7.1n 0 15n 0 15.1n 1.8 17n 1.8 17.1n 0 20n 0)" savecurrent=false}
C {gnd.sym} -410 560 0 0 {name=l17 lab=0}
C {lab_pin.sym} -410 500 0 0 {name=p15 sig_type=std_logic lab=rwl}
C {capa.sym} 30 490 0 0 {name=C1
m=1
value=200f
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} 30 460 2 0 {name=p16 sig_type=std_logic lab=rbl}
C {gnd.sym} 30 520 0 0 {name=l18 lab=0}
C {gnd.sym} 300 500 3 0 {name=l19 lab=0}
C {gnd.sym} 300 560 3 0 {name=l20 lab=0}
C {sky130_fd_pr/pfet3_01v8.sym} -100 360 0 0 {name=M9
W=2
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
C {vdd.sym} -80 330 0 0 {name=l21 lab=VDD}
C {lab_pin.sym} -80 390 0 0 {name=p17 sig_type=std_logic lab=rbl}
C {lab_pin.sym} -120 360 0 0 {name=p18 sig_type=std_logic lab=pre}
C {vsource.sym} -410 100 0 0 {name=Vpre value="PWL(0 0 4n 0 4.1n 1.8 8n 1.8 8.1n 0 14n 0 14.1n 1.8 18n 1.8 18.1n 0 20n 0)" savecurrent=false}
C {lab_pin.sym} -410 70 0 0 {name=p19 sig_type=std_logic lab=pre}
C {gnd.sym} -410 130 0 0 {name=l22 lab=0}
