* medium_subckt_port_swap_039
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr14_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=2.88u L=1u
MM8 net12 net12 gnd! gnd! NMOS W=3.84u L=1u
MM7 Voutp Vinn net10 net14 PMOS W=960n L=720n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=130n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
RR0 Vbiasn net010 100
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
