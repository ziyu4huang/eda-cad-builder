* medium_subckt_internal_compound_007
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr16_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM3 net22 Vinp net21 gnd! NMOS W=720n L=720n
MM0 net15 Vinn net21 Voutn NMOS W=720n L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
C100 net22 Voutn 3p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 3.9k
MM2 Vbiasp Vbiasp net6 ctrl_e4a4fb PMOS W=5.76u L=720n
I100 gnd! 0 DC 5e-5
C100 gnd! net6 3p
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end
