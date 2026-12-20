* ALIGN circuit single_ended_two_stage_LG_pmos_l1_cr3_2
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=3.84u L=180n
MM2 net12 net20 vdd! vdd! PMOS W=480n L=180n
MM9 net9 net12 vdd! vdd! PMOS W=480n L=500n
MM5 Voutp net16 vdd! vdd! PMOS W=960n L=360n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
MM3 net16 Vinp net15 gnd! NMOS W=1.44u L=250n
MM0 net12 Vinn net15 gnd! NMOS W=1.44u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=7.68u L=720n
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS

.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
RR0 net15 gnd! 82k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=180n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end
