* complex_subckt_port_swap_074
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=360n L=360n
MM2 net17 net17 vdd! vdd! PMOS W=3.84u L=130n
MM7 net9 Vinn net13 net22 PMOS W=480n L=180n
MM6 net15 Vinp net13 net22 PMOS W=1.44u L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=7.68u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=720n
MM9 net9 net9 gnd! gnd! NMOS W=2.88u L=130n
MM8 net15 net15 gnd! gnd! NMOS W=960n L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=130n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.92u L=500n
MM5 net15 net15 gnd! gnd! NMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end
