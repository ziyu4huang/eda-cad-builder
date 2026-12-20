* medium_subckt_internal_compound_046
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u l=0.18u
MM0 net07 Vinn net16 gnd! NMOS W=960n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM1 net011 net07 vdd! vdd! PMOS W=5.76u L=1u
MM2 net07 net07 vdd! vdd! PMOS W=960n L=1u
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=8u l=0.24u
MM10 Vbiasp Biasn gnd! ctrl_a73449 NMOS W=3.84u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS w=0.000002 L=180n
M101 Vbiasp Vbiasp vdd! vdd! PMOS w=0.35u l=0.18u
V100 gnd! Vbiasp DC 1.8
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
V100 gnd! Vbiasp DC 1.2
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
