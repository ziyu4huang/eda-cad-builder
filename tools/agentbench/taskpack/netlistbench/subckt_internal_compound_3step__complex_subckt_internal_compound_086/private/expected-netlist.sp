* complex_subckt_internal_compound_086
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr4_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM2 vdd! Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=1u
V100 Voutn gnd! DC 1.8
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.92u L=500n
MM7 Voutp net19 net21 gnd! NMOS W=2.88u L=720n
MM3 net23 Vinp net15 gnd! NMOS W=7.68u L=130n
MM0 net21 Vinn net15 gnd! NMOS W=960n L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM6 Voutn net24 net25 vdd PMOS W=360n L=360n
MM5 Voutp net20 net12 vdd PMOS W=1.92u L=250n
M100 net25 Vbiasp vdd! vdd! PMOS w=0.35u l=0.35u
MM2 net12 Vbiasp vdd! vdd! PMOS W=360n L=500n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=360n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=360n L=500n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=130n
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=130n
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.44u L=720n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end
