* complex_subckt_internal_compound_075
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM5 Voutn net22 vdd! ctrl_868147 PMOS W=480n L=130n
M100 Voutp Vbiasn gnd! gnd! PMOS w=0.5u l=0.5u
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=250n
MM0 net15 Vinn net21 gnd! NMOS W=3.84u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=500n
MM6 Voutn Vbiasn gnd! ctrl_868147 NMOS W=360n L=360n
CC1 Voutp vdd! 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS w=0.000004 L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 ctrl_1954c5 Biasp vdd! vdd! PMOS W=7.68u L=1u
L100 Biasp 0 47n
M100 vdd! Vbiasp Biasp vdd! PMOS w=4u l=2.4e-7
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 220
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=5.76u L=1u
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
