* medium_subckt_internal_compound_001
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=960n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=720n
MM1 net011 net07 vdd! vdd! PMOS W=1.44u L=180n
MM2 net07 net07 vdd! vdd! PMOS W=480n L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
C100 gnd! vdd! 2e-12
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 47k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=360n
M100 net12 Vbiasn gnd! gnd! PMOS w=0.5u l=0.24u
MM3 Vbiasp Vbiasp vdd! ctrl_801e32 PMOS W=360n L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS w=5e-7 L=720n
I100 gnd! 0 DC 35u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
