* complex_subckt_internal_compound_073
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM5 Voutn net22 vdd! vdd! PMOS W=3.84u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 net22 Vinp net21 gnd! NMOS w=0.0000005 L=250n
MM0 net15 Vinn net21 gnd! NMOS W=1.92u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
L100 Voutn net22 10n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM0 Vbiasp ctrl_8fc996 vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=5.76u L=500n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=1u
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=180n
MM7 net010 net010 net025 gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=480n L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
