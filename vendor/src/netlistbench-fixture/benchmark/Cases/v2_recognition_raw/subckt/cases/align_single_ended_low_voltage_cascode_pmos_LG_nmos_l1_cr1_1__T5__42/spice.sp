* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr1_1
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=960n L=130n
MM6 net13 Vinp net11 net18 PMOS W=960n L=250n
MM5 net11 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Voutp net17 net20 gnd! NMOS W=480n L=250n
MM0 net13 net17 net19 gnd! NMOS W=2.88u L=1u
MM9 net20 net13 gnd! gnd! NMOS W=7.68u L=500n
MM8 net19 net13 gnd! gnd! NMOS W=1.44u L=130n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS

.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end
