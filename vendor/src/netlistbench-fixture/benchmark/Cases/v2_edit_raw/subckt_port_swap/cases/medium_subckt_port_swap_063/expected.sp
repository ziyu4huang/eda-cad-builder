* medium_subckt_port_swap_063
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=960n L=250n
MM2 net17 net17 vdd! vdd! PMOS W=2.88u L=130n
MM7 net9 Vinn net13 net22 PMOS W=720n L=130n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM1 Voutp net9 gnd! gnd! NMOS W=960n L=130n
MM0 net17 net15 gnd! gnd! NMOS W=960n L=720n
MM9 net9 net9 gnd! gnd! NMOS W=7.68u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=360n L=360n
.ENDS
.SUBCKT LG_pmos Vbiasp Biasn
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 100
MM1 net9 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=480n L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos LG_Vbiasp Biasn LG_pmos
xibCR11_1 Biasn CR11_1
.end
