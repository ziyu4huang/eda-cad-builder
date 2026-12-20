* complex_subckt_internal_compound_090
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=720n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=5.76u l=0.00000024
MM7 Voutp net19 net21 gnd! NMOS W=2.88u L=180n
MM3 net23 Vinp net15 gnd! NMOS W=360n L=1u
MM0 net21 Vinn net15 gnd! NMOS W=5.76u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutn net24 net25 vdd PMOS W=2.88u L=250n
MM5 Voutp net20 net12 vdd PMOS W=360n L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=360n L=180n
MM2 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! Vbiasn PMOS W=3.84u L=130n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
R100 gnd! 0 4.7k
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 ctrl_2ff3b5 Vbiasn gnd! NMOS W=1.44u L=500n
MM8 net025 net010 net023 gnd! NMOS W=720n L=360n
MM9 net024 net024 net023 gnd! NMOS W=960n L=500n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=960n L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
M100 net023 net024 net010 vdd! PMOS w=1u l=0.18u
C100 net010 gnd! 100p
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
