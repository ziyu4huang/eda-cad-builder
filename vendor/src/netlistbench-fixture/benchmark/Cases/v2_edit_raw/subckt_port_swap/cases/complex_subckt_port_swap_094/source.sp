* complex_subckt_port_swap_094
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr3_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.92u L=360n
MM7 Voutn net9 gnd! gnd! NMOS W=3.84u L=1u
MM3 net20 Vinp net16 gnd! NMOS W=720n L=130n
MM0 net11 Vinn net16 gnd! NMOS W=2.88u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 net9 net11 vdd! vdd! PMOS W=3.84u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=720n L=1u
MM1 net20 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net11 net11 vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
RR0 net15 gnd! 1k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end
