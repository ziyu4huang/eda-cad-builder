* complex_subckt_internal_compound_098
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr16_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! ctrl_907a92 PMOS W=720n L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=130n
M100 Voutp Vbiasn gnd! gnd! PMOS w=8u l=2.4e-7
MM3 net22 Vinp net21 gnd! NMOS W=960n L=1u
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=180n
MM4 net21 ctrl_907a92 gnd! gnd! NMOS W=480n L=1u
M101 Voutn Vbiasn gnd! gnd! PMOS w=0.35u l=0.18u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
I100 Voutn Vbiasp DC 20u
V100 net21 Voutp DC 0.6
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 56k
RR1 Vbiasp gnd! 10k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end
