* complex_subckt_internal_compound_068
* source_path=corpus/db/complex/align_fully_differential_pmos_LG_pnmos_4_cr4_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.92u L=720n
MM6 Voutn Voutp net12 net16 PMOS W=1.92u L=500n
MM5 net12 Vbiasp vdd! ctrl_61673e PMOS W=2.88u L=130n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=3.84u L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=1u l=2.4e-7
MM0 Vbiasp net6 gnd! gnd! NMOS w=1u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
M101 Vbiasn Vbiasp vdd! vdd! PMOS w=1u l=0.5u
MM3 Vbiasp Vbiasp vdd! net6 PMOS W=7.68u L=360n
M102 net6 Biasp vdd! vdd! PMOS w=8u l=2.4e-7
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=3.84u L=180n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=250n
MM9 net024 net024 net023 gnd! NMOS W=5.76u L=720n
MM7 net010 net010 net025 gnd! NMOS W=360n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
C100 net023 gnd! 3p
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end
