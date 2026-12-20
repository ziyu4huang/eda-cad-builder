* medium_subckt_port_swap_021
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr14_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=3.84u L=180n
MM2 net17 net17 vdd! vdd! PMOS W=960n L=180n
MM7 net9 Vinn net13 net22 PMOS W=3.84u L=250n
MM6 net15 Vinp net13 net22 PMOS W=360n L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Voutp net9 gnd! gnd! NMOS W=1.92u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=250n
MM9 net9 net9 gnd! gnd! NMOS W=1.92u L=360n
MM8 net15 net15 gnd! gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
RR0 Vbiasn net010 100k
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
