* medium_subckt_port_swap_040
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_cr3_2.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=2.88u L=360n
MM9 net21 net12 gnd! gnd! NMOS W=1.44u L=250n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=720n L=130n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=360n L=1u
MM3 net32 Vinp net10 gnd! NMOS W=720n L=130n
MM0 net26 Vinn net10 gnd! NMOS W=2.88u L=360n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=360n L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=1.92u L=180n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=960n L=250n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=2.88u L=500n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=1.44u L=720n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
RR0 net15 gnd! 150
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR3_2 Biasn Biasp CR3_2
.end
