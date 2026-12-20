* ALIGN circuit single_ended_two_stage_LG_pnmos_cr16_1
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=5.76u L=360n
MM2 net12 net20 vdd! vdd! PMOS W=720n L=250n
MM9 net9 net12 vdd! vdd! PMOS W=1.92u L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=7.68u L=180n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=720n L=360n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=130n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6 Voutp net9 gnd! gnd! NMOS W=1.44u L=500n
.ENDS

.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS

.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 390
RR1 Vbiasp gnd! 2.7k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=480n L=360n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end
