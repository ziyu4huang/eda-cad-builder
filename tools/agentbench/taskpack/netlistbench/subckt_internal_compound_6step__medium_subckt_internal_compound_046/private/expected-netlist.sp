* medium_subckt_internal_compound_046
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=960n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM1 net011 net07 vdd! vdd! PMOS W=5.76u L=1u
MM2 net07 net07 vdd! vdd! PMOS W=960n L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! ctrl_4d57e6 NMOS W=480n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=500n
M100 net010 Vbiasn gnd! gnd! PMOS w=1u l=0.35u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
M101 Vbiasn Vbiasp vdd! vdd! PMOS w=2e-6 l=0.5u
RR0 Vbiasn net010 100
I100 Vbiasp net010 DC 5e-5
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
