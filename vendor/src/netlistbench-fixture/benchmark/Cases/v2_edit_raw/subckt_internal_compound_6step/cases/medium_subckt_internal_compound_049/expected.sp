* medium_subckt_internal_compound_049
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pnmos_cr15_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS w=4u L=500n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=360n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=720n
CC1 Voutp net15 1p
I100 Voutn net22 5e-5
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=130n
V100 vdd! Vbiasp DC 0.6
M100 Vbiasp net6 net6 gnd! NMOS w=2e-6 l=0.35u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 10000
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end
