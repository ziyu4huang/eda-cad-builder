* complex_subckt_port_swap_072
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=720n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=2.88u L=1u
MM7 Voutp net19 net21 gnd! NMOS W=360n L=250n
MM3 net23 Vinp net15 gnd! NMOS W=3.84u L=500n
MM0 net21 Vinn net15 gnd! NMOS W=360n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM6 Voutn net24 net25 vdd PMOS W=960n L=1u
MM5 Voutp net20 net12 vdd PMOS W=3.84u L=180n
MM1 net25 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM2 net12 Vbiasp vdd! vdd! PMOS W=720n L=500n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Vbiasp Vbiasn Biasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos LG_Vbiasp LG_Vbiasn Biasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end
