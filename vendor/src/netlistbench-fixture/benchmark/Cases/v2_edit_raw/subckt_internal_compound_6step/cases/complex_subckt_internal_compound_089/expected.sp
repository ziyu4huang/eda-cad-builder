* complex_subckt_internal_compound_089
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr4_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS w=4u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=360n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=720n L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=500n
MM0 net15 Vinn net21 gnd! NMOS w=0.000004 L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM6 Voutn Vbiasn ctrl_1d0e08 gnd! NMOS W=2.88u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=0.35u l=2.4e-7
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=720n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=360n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=180n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=130n
MM10 net024 ctrl_0aeb7e vdd! vdd! PMOS W=1.92u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
L100 net025 Vbiasp 10n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end
