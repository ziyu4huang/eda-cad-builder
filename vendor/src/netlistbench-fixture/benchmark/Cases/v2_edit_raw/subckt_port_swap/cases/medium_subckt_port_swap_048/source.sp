* medium_subckt_port_swap_048
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pmos_l1_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=180n
MM0 net15 Vinn net21 gnd! NMOS W=7.68u L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR13_2 Biasn Biasp CR13_2
.end
