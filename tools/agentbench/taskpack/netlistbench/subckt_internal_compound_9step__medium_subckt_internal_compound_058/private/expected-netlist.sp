* medium_subckt_internal_compound_058
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr15_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=130n
MM1 net22 Vbiasp ctrl_04e6e5 vdd! PMOS W=7.68u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM3 net22 Vbiasn net21 gnd! NMOS W=7.68u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=720n L=180n
MM4 net21 Vbiasn ctrl_04e6e5 gnd! NMOS W=1.44u L=720n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=720n L=720n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
C100 vdd! 0 2e-12
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS w=0.5u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=1u
I100 vdd! Biasp DC 20u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 1.5e+4
L100 gnd! Vbiasp 47n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR15_1 Biasp CR15_1
.end
