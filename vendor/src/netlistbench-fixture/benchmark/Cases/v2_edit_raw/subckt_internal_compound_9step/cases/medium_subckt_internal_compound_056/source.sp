* medium_subckt_internal_compound_056
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr5_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=960n L=1u
MM8 net12 net12 gnd! gnd! NMOS W=1.44u L=720n
MM7 Voutp Vinn net10 net14 PMOS W=1.92u L=1u
MM6 net12 Vinp net10 net14 PMOS W=1.92u L=180n
MM5 net10 Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=960n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=720n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end
