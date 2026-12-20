* ALIGN circuit single_ended_two_stage_LG_npmos_cr3_2
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=960n L=130n
MM2 net12 net20 vdd! vdd! PMOS W=2.88u L=180n
MM9 net9 net12 vdd! vdd! PMOS W=5.76u L=500n
MM5 Voutp net16 vdd! vdd! PMOS W=1.92u L=250n
MM7 net9 net9 gnd! gnd! NMOS W=2.88u L=1u
MM3 net16 Vinp net15 gnd! NMOS W=1.92u L=180n
MM0 net12 Vinn net15 gnd! NMOS W=480n L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=1.92u L=360n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=1u
MM0 neta neta vdd! vdd! PMOS W=960n L=130n
.ENDS

.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=1u
RR0 net15 gnd! 100
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=250n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR3_2 Biasn Vbiasp CR3_2
.end
