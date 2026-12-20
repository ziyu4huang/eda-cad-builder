* medium_subckt_internal_compound_066
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn ctrl_1928c4 gnd! gnd! NMOS W=2.88u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM1 net011 net07 vdd! vdd! PMOS W=360n L=130n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=180n
MM5 Voutn net011 vdd! vdd! PMOS W=7.68u L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=500n
R100 Biasp gnd! 2e4
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS w=5e-7 L=360n
RR0 Vbiasn net010 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end
