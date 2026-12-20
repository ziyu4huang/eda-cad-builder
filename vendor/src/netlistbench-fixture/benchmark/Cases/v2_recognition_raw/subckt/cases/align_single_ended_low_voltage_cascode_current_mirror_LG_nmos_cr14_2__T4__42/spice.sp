* ALIGN circuit single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr14_2
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=130n
MM0 net11 Vinn net13 gnd! NMOS W=7.68u L=130n
MM4 net13 Vbiasn gnd! gnd! NMOS W=720n L=130n
MM6 net11 net18 net19 vdd! PMOS W=480n L=500n
MM5 Voutp net18 net20 vdd! PMOS W=1.44u L=1u
MM1 net20 net11 vdd! vdd! PMOS W=7.68u L=360n
MM2 net19 net11 vdd! vdd! PMOS W=720n L=130n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
RR0 Vbiasn net010 1.5k
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end
