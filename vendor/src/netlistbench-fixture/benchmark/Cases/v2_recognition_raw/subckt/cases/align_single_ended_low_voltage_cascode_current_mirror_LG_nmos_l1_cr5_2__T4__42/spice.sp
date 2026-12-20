* ALIGN circuit single_ended_low_voltage_cascode_current_mirror_LG_nmos_l1_cr5_2
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=1u
MM0 net11 Vinn net13 gnd! NMOS W=480n L=360n
MM4 net13 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM6 net11 net18 net19 vdd! PMOS W=5.76u L=250n
MM5 Voutp net18 net20 vdd! PMOS W=1.92u L=360n
MM1 net20 net11 vdd! vdd! PMOS W=7.68u L=1u
MM2 net19 net11 vdd! vdd! PMOS W=960n L=1u
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end
