* medium_subckt_port_swap_057
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=130n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM1 net011 net07 vdd! vdd! PMOS W=480n L=180n
MM2 net07 net07 vdd! vdd! PMOS W=5.76u L=360n
MM5 Voutn net011 vdd! vdd! PMOS W=7.68u L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR14_2 Vbiasp Vbiasn
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=250n
RR0 Vbiasn net010 8.2k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasp Biasn CR14_2
.end
