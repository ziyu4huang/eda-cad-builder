* complex_subckt_port_swap_080
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.92u L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=720n L=130n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=1u
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 100
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
