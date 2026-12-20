* complex_subckt_internal_compound_068
* source_path=corpus/db/complex/align_fully_differential_pmos_LG_pnmos_4_cr4_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.92u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=1.92u L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=180n
L100 net6 Vbiasn 100n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=3.84u L=180n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=250n
MM9 net024 net024 net023 gnd! NMOS W=5.76u l=0.24u
MM7 net010 net010 net025 gnd! NMOS W=360n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=2e-6 l=0.5u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end
