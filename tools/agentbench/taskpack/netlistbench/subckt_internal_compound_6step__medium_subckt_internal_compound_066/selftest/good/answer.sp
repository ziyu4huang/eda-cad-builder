* medium_subckt_internal_compound_066
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=500n
M100 net16 Vbiasn gnd! gnd! PMOS w=0.5u l=0.18u
MM1 net011 net07 vdd! ctrl_732270 PMOS W=360n L=130n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=180n
MM5 Voutn net011 vdd! vdd! PMOS W=7.68u L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u l=1.8e-7
MM10 Vbiasn Biasp vdd! ctrl_c1abf8 PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! net010 NMOS W=2.88u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u l=1.8e-7
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
RR0 Vbiasn net010 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end
