* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_pmos_cr14_2
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=7.68u L=720n
MM6 net13 Vinp net11 net18 PMOS W=5.76u L=360n
MM5 net11 Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Voutp net17 net20 gnd! NMOS W=2.88u L=180n
MM0 net13 net17 net19 gnd! NMOS W=3.84u L=360n
MM9 net20 net13 gnd! gnd! NMOS W=7.68u L=250n
MM8 net19 net13 gnd! gnd! NMOS W=1.44u L=500n
.ENDS

.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
RR0 Vbiasn net010 15k
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
