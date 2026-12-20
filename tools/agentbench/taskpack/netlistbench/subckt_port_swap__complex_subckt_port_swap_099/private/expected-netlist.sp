* complex_subckt_port_swap_099
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Vbiasp Vbiasn Biasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos LG_Vbiasp LG_Vbiasn Biasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end
