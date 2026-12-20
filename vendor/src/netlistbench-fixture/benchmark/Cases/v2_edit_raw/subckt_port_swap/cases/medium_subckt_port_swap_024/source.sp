* medium_subckt_port_swap_024
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=250n
MM0 net07 Vinn net16 gnd! NMOS W=3.84u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM1 net011 net07 vdd! vdd! PMOS W=480n L=500n
MM2 net07 net07 vdd! vdd! PMOS W=960n L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=3.84u L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
RR0 Vbiasn net010 8.2k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end
