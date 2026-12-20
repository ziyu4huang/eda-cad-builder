* complex_subckt_internal_compound_069
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr5_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u l=2.4e-7
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=180n
M100 Voutn Vinp net14 gnd! NMOS w=4u l=2.4e-7
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=250n
V100 vdd! Voutp DC 0.6
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=7.68u L=360n
MM7 Voutp net19 net21 gnd! NMOS W=3.84u L=130n
MM3 net23 Vinp net15 gnd! NMOS W=1.92u L=360n
MM0 net21 Vinn net15 gnd! NMOS w=0.000002 L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM6 Voutn net24 net25 vdd PMOS W=2.88u L=180n
MM5 Voutp net20 net12 vdd PMOS W=2.88u L=180n
MM1 net25 Vbiasp vdd! Vbiasp PMOS W=1.44u L=250n
MM2 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=250n
MM8 net6 net6 gnd! 0 NMOS W=1.44u L=180n
MM2 Vbiasn gnd! vdd! vdd! PMOS W=480n L=180n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=0.35u l=0.5u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=720n
L100 Biasp gnd! 10n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=360n
MM4 net15 net014 gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end
