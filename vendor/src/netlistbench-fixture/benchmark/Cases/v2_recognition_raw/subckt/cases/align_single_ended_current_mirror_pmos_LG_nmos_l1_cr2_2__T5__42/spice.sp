* ALIGN circuit single_ended_current_mirror_pmos_LG_nmos_l1_cr2_2
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.44u L=500n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=500n
MM7 net9 Vinn net13 net22 PMOS W=1.92u L=500n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=2.88u L=1u
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=500n
MM8 net15 net15 gnd! gnd! NMOS W=1.92u L=500n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 1.8k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
