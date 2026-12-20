* medium_subckt_port_swap_011
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=500n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=1u
MM7 net9 Vinn net13 net22 PMOS W=360n L=720n
MM6 net15 Vinp net13 net22 PMOS W=960n L=180n
MM5 net13 Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=1u
MM9 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=1.44u L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end
