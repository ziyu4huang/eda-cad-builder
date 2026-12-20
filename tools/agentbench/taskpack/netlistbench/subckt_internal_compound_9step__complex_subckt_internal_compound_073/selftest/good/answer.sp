* complex_subckt_internal_compound_073
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM5 Voutn net22 vdd! vdd! PMOS W=3.84u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 net22 Vinp net21 gnd! NMOS W=1.92u L=250n
M100 net15 Vinn net21 gnd! PMOS w=8u l=0.5u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
I100 net21 Vbiasp DC 20u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u l=0.24u
MM0 Vbiasp Vbiasp vdd! ctrl_63bfe0 PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM8 net025 net010 vdd! gnd! NMOS W=5.76u L=1u
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=180n
MM7 net010 net010 net025 gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=480n L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u l=1.8e-7
C100 Vbiasn 0 2e-12
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
