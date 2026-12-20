* medium_subckt_internal_compound_053
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM2 Voutp Vbiasn vdd! vdd! PMOS W=360n L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=720n
MM0 Voutp vdd! net14 gnd! NMOS W=2.88u L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
M102 Vbiasp Biasn gnd! gnd! PMOS w=8u l=0.35u
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=4u l=0.18u
M101 Vbiasp Vbiasp vdd! vdd! NMOS w=1u l=0.35u
R100 vdd! Vbiasp 17
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=360n
MM8 net025 net010 net023 gnd! NMOS W=720n L=130n
MM9 net024 net024 net023 gnd! NMOS W=480n L=180n
MM7 net010 net010 net025 gnd! NMOS W=720n L=720n
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=1u l=0.5u
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.92u L=180n
MM10 net024 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
M101 Vbiasn Vbiasp vdd! vdd! NMOS w=2e-6 l=0.5u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
L100 net024 0 1n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
