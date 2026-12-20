* complex_subckt_port_swap_076
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr2_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=250n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=960n L=1u
MM7 Voutp net19 net21 gnd! NMOS W=3.84u L=250n
MM3 net23 Vinp net15 gnd! NMOS W=1.92u L=250n
MM0 net21 Vinn net15 gnd! NMOS W=2.88u L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 Voutn net24 net25 vdd PMOS W=7.68u L=500n
MM5 Voutp net20 net12 vdd PMOS W=3.84u L=500n
MM1 net25 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 180
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
