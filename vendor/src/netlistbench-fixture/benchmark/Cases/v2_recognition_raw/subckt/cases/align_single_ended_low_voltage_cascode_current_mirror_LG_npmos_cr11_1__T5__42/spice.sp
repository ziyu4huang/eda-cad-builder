* ALIGN circuit single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr11_1
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=7.68u L=1u
MM0 net11 Vinn net13 gnd! NMOS W=1.92u L=1u
MM4 net13 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net11 net18 net19 vdd! PMOS W=960n L=250n
MM5 Voutp net18 net20 vdd! PMOS W=480n L=360n
MM1 net20 net11 vdd! vdd! PMOS W=5.76u L=180n
MM2 net19 net11 vdd! vdd! PMOS W=480n L=500n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=360n
MM0 neta neta vdd! vdd! PMOS W=960n L=500n
.ENDS

.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 100k
MM1 net9 Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=1.92u L=360n
MM2 Vbiasn net9 vdd! vdd! PMOS W=3.84u L=720n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR11_1 Biasn CR11_1
.end
