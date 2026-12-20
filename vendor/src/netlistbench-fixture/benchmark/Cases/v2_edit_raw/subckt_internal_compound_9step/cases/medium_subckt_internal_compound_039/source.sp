* medium_subckt_internal_compound_039
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pmos_cr9_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=480n L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM5 Voutn net22 vdd! vdd! PMOS W=960n L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM3 net22 Vinp net21 gnd! NMOS W=960n L=180n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 1.2k
RRF vdd! Vbiasn 680
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=720n L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR9_1 Biasn CR9_1
.end
