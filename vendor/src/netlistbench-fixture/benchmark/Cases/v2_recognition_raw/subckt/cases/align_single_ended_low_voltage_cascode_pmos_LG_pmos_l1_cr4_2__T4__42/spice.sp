* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr4_2
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=5.76u L=250n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Voutp net17 net20 gnd! NMOS W=3.84u L=360n
MM0 net13 net17 net19 gnd! NMOS W=3.84u L=360n
MM9 net20 net13 gnd! gnd! NMOS W=2.88u L=130n
MM8 net19 net13 gnd! gnd! NMOS W=5.76u L=720n
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS

.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=480n L=180n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=130n
MM9 net024 net024 net023 gnd! NMOS W=2.88u L=250n
MM7 net010 net010 net025 gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=3.84u L=130n
MM10 net024 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR4_2 Biasn Biasp CR4_2
.end
