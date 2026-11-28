v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {sky130_fd_pr/corner.sym} -170 -230 0 0 {name=CORNER only_toplevel=false corner=ss}
C {vsource.sym} -410 430 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} -410 400 0 0 {name=l6 lab=VDD}
C {gnd.sym} -410 460 0 0 {name=l7 lab=0}
C {code_shown.sym} -170 -70 0 0 {name=s1 only_toplevel=false value=".ic v(x1.q)=0 v(x1.qb)=1.8 v(x2.q)=0 v(x2.qb)=1.8
.ic v(x3.q)=0 v(x3.qb)=1.8 v(x4.q)=0 v(x4.qb)=1.8
.ic v(xr1.q)=1.8 v(xr1.qb)=0 v(xr2.q)=1.8 v(xr2.qb)=0
.ic v(xr3.q)=1.8 v(xr3.qb)=0 v(xr4.q)=1.8 v(xr4.qb)=0
.ic v(rbl)=1.8 v(rbl_ref)=1.8
.save all
.tran 1p 10n
.control
run
meas tran vend find v(rbl) at=6.1n
meas tran vref find v(rbl_ref) at=6.1n
print vend
print vref
plot v(rwl)+4 v(pre)+2 v(rbl) v(rbl_ref)
.endc"}
C {vsource.sym} -410 300 0 0 {name=Vblb value="PWL(0 0 9n 0 9.1n 1.8 20n 1.8)" savecurrent=false}
C {vsource.sym} -410 210 0 0 {name=Vbl value="PWL(0 1.8 9n 1.8 9.1n 0 20n 0)" savecurrent=false}
C {vsource.sym} -410 630 0 0 {name=Vwl value=0 savecurrent=false}
C {lab_pin.sym} -410 180 2 0 {name=p7 sig_type=std_logic lab=bl}
C {lab_pin.sym} -410 270 2 0 {name=p8 sig_type=std_logic lab=blb}
C {gnd.sym} -410 240 0 0 {name=l3 lab=0}
C {gnd.sym} -410 330 0 0 {name=l4 lab=0}
C {gnd.sym} -410 660 0 0 {name=l13 lab=0}
C {lab_pin.sym} -410 600 2 0 {name=p9 sig_type=std_logic lab=wl}
C {vsource.sym} -410 530 0 0 {name=Vrwl value="PWL(0 0 5n 0 5.1n 1.8 6n 1.8 6.1n 0 20n 0)" savecurrent=false}
C {gnd.sym} -410 560 0 0 {name=l17 lab=0}
C {lab_pin.sym} -410 500 0 0 {name=p15 sig_type=std_logic lab=rwl}
C {capa.sym} 30 490 0 0 {name=C1
m=1
value=800f
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} 30 460 2 0 {name=p16 sig_type=std_logic lab=rbl}
C {gnd.sym} 30 520 0 0 {name=l18 lab=0}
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
C {vsource.sym} -410 100 0 0 {name=Vpre value="PWL(0 0 4n 0 4.1n 1.8 8n 1.8 8.1n 0 20n 0)" savecurrent=false}
C {lab_pin.sym} -410 70 0 0 {name=p19 sig_type=std_logic lab=pre}
C {gnd.sym} -410 130 0 0 {name=l22 lab=0}
C {cell8t.sym} 300 260 0 0 {name=x1}
C {lab_pin.sym} 150 230 0 0 {name=p1 sig_type=std_logic lab=bl}
C {lab_pin.sym} 150 250 0 0 {name=p2 sig_type=std_logic lab=blb}
C {lab_pin.sym} 150 270 0 0 {name=p3 sig_type=std_logic lab=wl}
C {lab_pin.sym} 150 290 0 0 {name=p4 sig_type=std_logic lab=rwl}
C {vdd.sym} 450 230 1 0 {name=l1 lab=VDD}
C {lab_pin.sym} 450 250 2 0 {name=p5 sig_type=std_logic lab=rbl}
C {cell8t.sym} 720 260 0 0 {name=x2}
C {cell8t.sym} 1090 260 0 0 {name=x3}
C {cell8t.sym} 1470 260 0 0 {name=x4}
C {vdd.sym} 870 230 1 0 {name=l2 lab=VDD}
C {vdd.sym} 1240 230 1 0 {name=l5 lab=VDD}
C {vdd.sym} 1620 230 1 0 {name=l8 lab=VDD}
C {lab_pin.sym} 570 230 0 0 {name=p6 sig_type=std_logic lab=bl}
C {lab_pin.sym} 940 230 0 0 {name=p10 sig_type=std_logic lab=bl}
C {lab_pin.sym} 1320 230 0 0 {name=p11 sig_type=std_logic lab=bl}
C {lab_pin.sym} 570 250 0 0 {name=p12 sig_type=std_logic lab=blb}
C {lab_pin.sym} 940 250 0 0 {name=p13 sig_type=std_logic lab=blb}
C {lab_pin.sym} 1320 250 0 0 {name=p14 sig_type=std_logic lab=blb}
C {lab_pin.sym} 870 250 2 0 {name=p20 sig_type=std_logic lab=rbl}
C {lab_pin.sym} 1240 250 2 0 {name=p21 sig_type=std_logic lab=rbl}
C {lab_pin.sym} 1620 250 2 0 {name=p22 sig_type=std_logic lab=rbl}
C {lab_pin.sym} 570 270 0 0 {name=p23 sig_type=std_logic lab=wl}
C {lab_pin.sym} 940 270 0 0 {name=p24 sig_type=std_logic lab=wl}
C {lab_pin.sym} 1320 270 0 0 {name=p25 sig_type=std_logic lab=wl}
C {lab_pin.sym} 570 290 0 0 {name=p26 sig_type=std_logic lab=rwl}
C {lab_pin.sym} 940 290 0 0 {name=p27 sig_type=std_logic lab=rwl}
C {lab_pin.sym} 1320 290 0 0 {name=p28 sig_type=std_logic lab=rwl}
C {cell8t.sym} 300 610 0 0 {name=xr1}
C {lab_pin.sym} 150 580 0 0 {name=p29 sig_type=std_logic lab=bl}
C {lab_pin.sym} 150 600 0 0 {name=p30 sig_type=std_logic lab=blb}
C {lab_pin.sym} 150 620 0 0 {name=p31 sig_type=std_logic lab=wl}
C {lab_pin.sym} 150 640 0 0 {name=p32 sig_type=std_logic lab=rwl}
C {vdd.sym} 450 580 1 0 {name=l9 lab=VDD}
C {lab_pin.sym} 450 600 2 0 {name=p33 sig_type=std_logic lab=rbl_ref}
C {cell8t.sym} 720 610 0 0 {name=xr2}
C {cell8t.sym} 1090 610 0 0 {name=xr3
}
C {cell8t.sym} 1470 610 0 0 {name=xr4}
C {vdd.sym} 870 580 1 0 {name=l10 lab=VDD}
C {vdd.sym} 1240 580 1 0 {name=l11 lab=VDD}
C {vdd.sym} 1620 580 1 0 {name=l12 lab=VDD}
C {lab_pin.sym} 570 580 0 0 {name=p34 sig_type=std_logic lab=bl}
C {lab_pin.sym} 940 580 0 0 {name=p35 sig_type=std_logic lab=bl}
C {lab_pin.sym} 1320 580 0 0 {name=p36 sig_type=std_logic lab=bl}
C {lab_pin.sym} 570 600 0 0 {name=p37 sig_type=std_logic lab=blb}
C {lab_pin.sym} 940 600 0 0 {name=p38 sig_type=std_logic lab=blb}
C {lab_pin.sym} 1320 600 0 0 {name=p39 sig_type=std_logic lab=blb}
C {lab_pin.sym} 870 600 2 0 {name=p40 sig_type=std_logic lab=rbl_ref}
C {lab_pin.sym} 1240 600 2 0 {name=p41 sig_type=std_logic lab=rbl_ref}
C {lab_pin.sym} 1620 600 2 0 {name=p42 sig_type=std_logic lab=rbl_ref}
C {lab_pin.sym} 570 620 0 0 {name=p43 sig_type=std_logic lab=wl}
C {lab_pin.sym} 940 620 0 0 {name=p44 sig_type=std_logic lab=wl}
C {lab_pin.sym} 1320 620 0 0 {name=p45 sig_type=std_logic lab=wl}
C {lab_pin.sym} 570 640 0 0 {name=p46 sig_type=std_logic lab=rwl}
C {lab_pin.sym} 940 640 0 0 {name=p47 sig_type=std_logic lab=rwl}
C {lab_pin.sym} 1320 640 0 0 {name=p48 sig_type=std_logic lab=rwl}
C {capa.sym} -100 610 0 0 {name=C2
m=1
value=800f
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} -100 580 2 0 {name=p49 sig_type=std_logic lab=rbl_ref}
C {gnd.sym} -100 640 0 0 {name=l14 lab=0}
C {sky130_fd_pr/pfet3_01v8.sym} -260 450 0 0 {name=M1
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
C {vdd.sym} -240 420 0 0 {name=l15 lab=VDD}
C {lab_pin.sym} -240 480 0 0 {name=p50 sig_type=std_logic lab=rbl_ref}
C {lab_pin.sym} -280 450 0 0 {name=p51 sig_type=std_logic lab=pre}
