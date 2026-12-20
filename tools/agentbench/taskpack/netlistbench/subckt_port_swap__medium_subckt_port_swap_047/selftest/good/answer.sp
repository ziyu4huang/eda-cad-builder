* medium_subckt_port_swap_047
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr13_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=7.68u L=180n
MM2 net17 net17 vdd! vdd! PMOS W=1.44u L=720n
MM7 net9 Vinn net13 net22 PMOS W=960n L=250n
MM6 net15 Vinp net13 net22 PMOS W=7.68u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=480n L=180n
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_pmos Vbiasp Biasn
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos LG_Vbiasp Biasn LG_pmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
