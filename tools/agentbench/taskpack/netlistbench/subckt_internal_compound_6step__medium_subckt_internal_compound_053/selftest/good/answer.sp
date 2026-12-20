* medium_subckt_internal_compound_053
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 vdd! Vbiasp vdd! vdd! PMOS W=960n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=2.88u L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u l=3.5e-7
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=0.35u l=2.4e-7
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=360n
MM8 net025 net010 net023 gnd! NMOS W=720n L=130n
M100 net024 net024 net023 gnd! NMOS w=8u l=0.24u
MM7 net010 net010 net025 gnd! NMOS W=720n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.92u L=180n
MM10 net024 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM4 net010 Vbiasp vdd! vdd! PMOS w=0.0000005 L=180n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
