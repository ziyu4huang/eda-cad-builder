* complex_subckt_port_swap_091
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended_current_mirror_pmos Voutp Vinn Vinp Vbiasp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=720n
MM2 net17 net17 vdd! vdd! PMOS W=480n L=130n
MM7 net9 Vinn net13 net22 PMOS W=7.68u L=250n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=130n
MM0 net17 net15 gnd! gnd! NMOS W=480n L=360n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=720n
MM8 net15 net15 gnd! gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=130n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
xiota Voutp Vinn Vinp LG_Vbiasp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end
