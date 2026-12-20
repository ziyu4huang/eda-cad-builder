* ALIGN circuit single_ended_low_voltage_cascode_pmos_LG_npmos_cr2_2
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=480n L=360n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=720n
MM5 net11 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM1 Voutp net17 net20 gnd! NMOS W=360n L=250n
MM0 net13 net17 net19 gnd! NMOS W=5.76u L=360n
MM9 net20 net13 gnd! gnd! NMOS W=5.76u L=250n
MM8 net19 net13 gnd! gnd! NMOS W=1.44u L=130n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=1u
MM0 neta neta vdd! vdd! PMOS W=480n L=720n
.ENDS

.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 12k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.44u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
