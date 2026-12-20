* medium_subckt_inline_expand_436
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM3 net011 Vinp net16 gnd! NMOS W=1.92u L=720n
MM0 net07 Vinn net16 gnd! NMOS W=3.84u L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM1 net011 net07 vdd! vdd! PMOS W=960n L=360n
MM2 net07 net07 vdd! vdd! PMOS W=1.92u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=360n L=130n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
