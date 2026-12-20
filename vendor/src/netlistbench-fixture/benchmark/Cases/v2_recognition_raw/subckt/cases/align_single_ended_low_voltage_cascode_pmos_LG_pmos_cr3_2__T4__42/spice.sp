* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_pmos_cr3_2
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=1.44u L=250n
MM6 net13 Vinp net11 net18 PMOS W=5.76u L=130n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Voutp net17 net20 gnd! NMOS W=1.44u L=720n
MM0 net13 net17 net19 gnd! NMOS W=360n L=720n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=250n
MM8 net19 net13 gnd! gnd! NMOS W=5.76u L=180n
.ENDS

.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS

.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
RR0 net15 gnd! 33k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=130n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR3_2 Biasn Vbiasp CR3_2
.end
