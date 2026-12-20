* medium_subckt_internal_compound_013
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=720n L=360n
MM9 net38 net35 gnd! gnd! NMOS W=960n L=130n
MM8 net35 net35 gnd! gnd! NMOS W=2.88u L=130n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM11 net33 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM10 net38 Vinn net33 net39 PMOS W=2.88u L=360n
MM7 net35 Vinp net33 net39 PMOS W=960n L=250n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end
