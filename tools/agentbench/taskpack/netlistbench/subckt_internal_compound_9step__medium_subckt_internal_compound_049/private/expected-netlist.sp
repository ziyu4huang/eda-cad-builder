* medium_subckt_internal_compound_049
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pnmos_cr15_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 Voutn vdd! PMOS W=360n L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
M100 net15 Vbiasp vdd! vdd! NMOS w=8u l=2.4e-7
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS w=1e-6 L=720n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=360n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=500n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=720n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS w=0.000004 L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
M100 net6 Biasp vdd! vdd! PMOS w=0.8u l=0.35u
C100 Vbiasn gnd! 2e-12
.ENDS
.SUBCKT CR15_1 Vbiasp
MM2 Vbiasp Vbiasp vdd! ctrl_642d67 PMOS W=5.76u L=130n
M100 ctrl_642d67 vdd! ctrl_642d67 0 NMOS w=4u l=0.35u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end
