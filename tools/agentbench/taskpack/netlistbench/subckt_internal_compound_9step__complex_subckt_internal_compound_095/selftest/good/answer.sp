* complex_subckt_internal_compound_095
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr16_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
M100 Voutp Vbiasp vdd! vdd! NMOS w=0.5u l=0.5u
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
M101 Voutn Vinp net14 gnd! PMOS w=0.35u l=0.18u
MM0 Voutp Vinn net14 gnd! NMOS w=4e-6 L=180n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
M100 Voutn net22 net23 gnd! PMOS w=4u l=2.4e-7
MM7 Voutp net19 net21 gnd! NMOS W=1.92u L=250n
MM3 net23 Vinp net15 gnd! NMOS W=720n L=500n
MM0 net21 Vinn net15 gnd! NMOS W=360n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM6 Voutn net24 net25 vdd PMOS W=5.76u L=720n
MM5 Voutp net20 net12 vdd PMOS W=360n L=250n
MM1 net25 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
I100 Vbiasn net15 DC 20u
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS w=1u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 47k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=5.76u L=1u
V100 net6 vdd! DC 0.6
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end
