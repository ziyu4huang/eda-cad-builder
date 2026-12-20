* medium_subckt_port_swap_001
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 net011 Vinp net16 gnd! NMOS W=3.84u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=720n
MM2 net07 net07 vdd! vdd! PMOS W=5.76u L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=2.88u L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 82k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=1u
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
