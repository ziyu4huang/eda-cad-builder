* medium_subckt_port_swap_030
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 net011 Vinp net16 gnd! NMOS W=360n L=1u
MM0 net07 Vinn net16 gnd! NMOS W=7.68u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM1 net011 net07 vdd! vdd! PMOS W=960n L=1u
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=720n L=720n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=360n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end
