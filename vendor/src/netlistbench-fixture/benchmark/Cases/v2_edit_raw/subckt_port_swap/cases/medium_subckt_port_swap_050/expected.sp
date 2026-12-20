* medium_subckt_port_swap_050
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pnmos_4_cr15_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=360n L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=7.68u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=1.92u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=960n L=1u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos_4 Vbiasp Vbiasn Biasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 47k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 LG_Vbiasp LG_Vbiasn Biasp LG_pnmos_4
xibCR15_1 Biasp CR15_1
.end
