* complex_subckt_internal_compound_098
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr16_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=720n L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 net22 Vinp net21 gnd! NMOS W=960n L=1u
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
I100 net22 Vinp DC 20u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS w=0.0000005 L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR1 Vbiasp gnd! 82k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end
