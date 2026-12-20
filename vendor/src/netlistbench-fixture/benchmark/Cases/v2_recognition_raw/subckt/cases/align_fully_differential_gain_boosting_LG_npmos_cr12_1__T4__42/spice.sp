* ALIGN circuit fully_differential_gain_boosting_LG_npmos_cr12_1
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=500n
.ENDS

.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=360n L=360n
MM7 Voutp net19 net21 gnd! NMOS W=7.68u L=500n
MM3 net23 Vinp net15 gnd! NMOS W=3.84u L=720n
MM0 net21 Vinn net15 gnd! NMOS W=960n L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 Voutn net24 net25 vdd PMOS W=1.44u L=250n
MM5 Voutp net20 net12 vdd PMOS W=1.44u L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=960n L=250n
MM2 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=360n
MM0 neta neta vdd! vdd! PMOS W=3.84u L=130n
.ENDS

.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM1 net10 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM2 Vbiasn net10 vdd! vdd! PMOS W=7.68u L=720n
RRF vdd! Vbiasn 100
RR0 vdd! net10 47k
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
