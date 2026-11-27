v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {sky130_fd_pr/corner.sym} -170 -230 0 0 {name=CORNER only_toplevel=false corner=tt}
C {vsource.sym} -410 430 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} -410 400 0 0 {name=l6 lab=VDD}
C {gnd.sym} -410 460 0 0 {name=l7 lab=0}
C {code_shown.sym} -170 -70 0 0 {name=s1 only_toplevel=false value=".ic v(x1.q)=0 v(x1.qb)=1.8 v(rbl)=1.8
.save all
.tran 1p 20n
.control
run
plot v(wl)+10 v(rwl)+8 v(pre)+6 v(x1.q)+4 v(rbl)+2 v(x1.qb)
.endc"}
C {vsource.sym} -410 300 0 0 {name=Vblb value="PWL(0 0 9n 0 9.1n 1.8 20n 1.8)" savecurrent=false}
C {vsource.sym} -410 210 0 0 {name=Vbl value="PWL(0 1.8 9n 1.8 9.1n 0 20n 0)" savecurrent=false}
C {vsource.sym} -410 630 0 0 {name=Vwl value="PWL(0 0 1n 0 1.1n 1.8 3n 1.8 3.1n 0 11n 0 11.1n 1.8 13n 1.8 13.1n 0 20n 0)" savecurrent=false}
C {lab_pin.sym} -410 180 2 0 {name=p7 sig_type=std_logic lab=bl}
C {lab_pin.sym} -410 270 2 0 {name=p8 sig_type=std_logic lab=blb}
C {gnd.sym} -410 240 0 0 {name=l3 lab=0}
C {gnd.sym} -410 330 0 0 {name=l4 lab=0}
C {gnd.sym} -410 660 0 0 {name=l13 lab=0}
C {lab_pin.sym} -410 600 2 0 {name=p9 sig_type=std_logic lab=wl}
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
C {cell8t.sym} 300 260 0 0 {name=x1}
C {lab_pin.sym} 150 230 0 0 {name=p1 sig_type=std_logic lab=bl}
C {lab_pin.sym} 150 250 0 0 {name=p2 sig_type=std_logic lab=blb}
C {lab_pin.sym} 150 270 0 0 {name=p3 sig_type=std_logic lab=wl}
C {lab_pin.sym} 150 290 0 0 {name=p4 sig_type=std_logic lab=rwl}
C {vdd.sym} 450 230 1 0 {name=l1 lab=VDD}
C {lab_pin.sym} 450 250 2 0 {name=p5 sig_type=std_logic lab=rbl}
