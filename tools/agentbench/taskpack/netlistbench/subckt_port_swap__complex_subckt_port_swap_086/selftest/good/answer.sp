* complex_subckt_port_swap_086
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Voutn Vinp Vinn
MM8 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
MM7 Voutn net9 gnd! gnd! NMOS W=5.76u L=130n
MM3 net20 Vinp net16 gnd! NMOS W=1.44u L=720n
MM0 net11 Vinn net16 gnd! NMOS W=3.84u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM6 net9 net11 vdd! vdd! PMOS W=480n L=500n
MM5 Voutn net20 vdd! vdd! PMOS W=1.44u L=130n
MM1 net20 net20 vdd! vdd! PMOS W=720n L=130n
MM2 net11 net11 vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
RR0 Vbiasn net010 22k
.ENDS
xiota LG_Vbiasn Voutn Vinp Vinn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end
