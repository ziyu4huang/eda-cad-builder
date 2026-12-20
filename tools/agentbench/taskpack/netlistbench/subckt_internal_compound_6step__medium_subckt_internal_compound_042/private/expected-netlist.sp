* medium_subckt_internal_compound_042
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=5.76u L=250n
MM9 net38 net35 Voutp gnd! NMOS W=3.84u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=960n L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM11 net33 Vbiasp vdd! vdd! PMOS W=960n l=0.00000024
MM10 net38 Vinn net33 net39 PMOS W=720n L=720n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Biasp net6 gnd! gnd! NMOS W=960n L=130n
MM8 net6 Biasp gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=360n
M100 Vbiasn Vbiasn gnd! gnd! PMOS w=0.35u l=0.24u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 gnd! Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end
