* complex_subckt_internal_compound_100
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_cr16_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
M100 Voutn Vbiasp vdd! vdd! PMOS w=8u l=0.18u
MM2 Voutp gnd! vdd! vdd! PMOS W=1.92u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=130n
MM0 Voutp Vinn net14 gnd! NMOS w=2u L=1u
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=5.76u L=360n
MM7 Voutp net19 net21 gnd! NMOS W=2.88u L=130n
MM3 net23 Vinp net15 gnd! NMOS W=1.44u L=1u
MM0 net21 Vinn net15 gnd! NMOS W=7.68u L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM6 Voutn net24 ctrl_c222f9 vdd PMOS W=360n L=1u
M100 Voutp net20 net12 vdd PMOS w=0.8u l=0.35u
MM1 net25 Vbiasp vdd! vdd! PMOS W=480n L=250n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 6.8k
RR1 Vbiasp gnd! 22k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end
