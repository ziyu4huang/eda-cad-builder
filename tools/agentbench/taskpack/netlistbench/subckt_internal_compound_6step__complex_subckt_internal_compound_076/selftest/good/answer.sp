* complex_subckt_internal_compound_076
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_cr5_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=720n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=7.68u L=720n
MM7 Voutp net19 net21 gnd! NMOS W=5.76u L=250n
MM3 net23 Vinp net15 gnd! NMOS W=720n L=180n
MM0 net21 Vinn net15 gnd! NMOS W=480n L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=5.76u L=180n
M100 Voutn net24 net25 vdd NMOS w=8u l=0.35u
MM5 Voutp net20 net12 vdd PMOS W=720n L=360n
MM1 net25 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 Vbiasn Biasp gnd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=360n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=130n
M100 Vbiasp Vbiasn net15 gnd! PMOS w=0.35u l=0.24u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
R100 net15 Vbiasp 1k
V100 net15 vdd! DC 0.6
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end
