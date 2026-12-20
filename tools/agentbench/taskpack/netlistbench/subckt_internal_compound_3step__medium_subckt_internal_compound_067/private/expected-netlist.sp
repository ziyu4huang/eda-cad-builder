* medium_subckt_internal_compound_067
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=130n
MM0 net07 Vinn net16 gnd! NMOS W=360n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=130n
M100 net011 net07 vdd! vdd! PMOS w=0.5u l=2.4e-7
MM2 net07 net07 vdd! vdd! PMOS W=960n L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=720n L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 56k
MM2 Vbiasp net12 Vbiasn gnd! NMOS w=0.000002 L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 net12 Vbiasp net12 vdd! PMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
