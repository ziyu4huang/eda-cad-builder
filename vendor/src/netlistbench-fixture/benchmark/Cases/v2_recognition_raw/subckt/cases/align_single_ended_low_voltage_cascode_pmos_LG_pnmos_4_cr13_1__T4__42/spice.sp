* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr13_1
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=1u
MM6 net13 Vinp net11 net18 PMOS W=2.88u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Voutp net17 net20 gnd! NMOS W=1.92u L=500n
MM0 net13 net17 net19 gnd! NMOS W=360n L=720n
MM9 net20 net13 gnd! gnd! NMOS W=360n L=180n
MM8 net19 net13 gnd! gnd! NMOS W=1.92u L=180n
.ENDS

.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS

.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end
