* complex_subckt_port_swap_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr14_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.92u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=7.68u L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=360n
MM0 net15 Vinn net21 gnd! NMOS W=480n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
RR0 Vbiasn net010 68k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
