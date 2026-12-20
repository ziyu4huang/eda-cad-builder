* ALIGN circuit single_ended_current_mirror_pmos_LG_pmos_cr1_1
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=1u
MM2 net17 net17 vdd! vdd! PMOS W=2.88u L=1u
MM7 net9 Vinn net13 net22 PMOS W=1.92u L=720n
MM6 net15 Vinp net13 net22 PMOS W=480n L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=180n
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=130n
MM9 net9 net9 gnd! gnd! NMOS W=3.84u L=720n
MM8 net15 net15 gnd! gnd! NMOS W=360n L=720n
.ENDS

.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=360n
.ENDS

.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 1k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR1_1 Biasn CR1_1
.end
