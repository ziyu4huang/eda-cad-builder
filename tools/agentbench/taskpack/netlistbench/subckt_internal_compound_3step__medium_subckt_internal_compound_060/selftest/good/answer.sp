* medium_subckt_internal_compound_060
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr16_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=180n
MM0 net07 Vinn net16 gnd! NMOS W=360n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM1 net011 net07 vdd! vdd! PMOS W=960n L=130n
MM2 net07 net07 vdd! vdd! PMOS W=5.76u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=250n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=720n l=0.00000024
C100 vdd! Vbiasn 100p
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 270
RR1 Vbiasp gnd! 68k
MM2 Vbiasp ctrl_0c5e55 net6 vdd! PMOS W=5.76u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end
