* complex_subckt_port_swap_087
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=360n L=360n
MM2 net17 net17 vdd! vdd! PMOS W=2.88u L=500n
MM7 net9 Vinn net13 net22 PMOS W=480n L=130n
MM6 net15 Vinp net13 net22 PMOS W=1.44u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Voutp net9 gnd! gnd! NMOS W=720n L=720n
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=250n
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=720n
MM8 net15 net15 gnd! gnd! NMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
RR0 Vbiasn net010 180
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end
