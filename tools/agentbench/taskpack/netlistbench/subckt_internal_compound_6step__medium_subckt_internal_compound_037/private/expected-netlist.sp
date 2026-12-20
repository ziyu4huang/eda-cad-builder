* medium_subckt_internal_compound_037
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_l1_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=480n L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM2 net15 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM3 net22 Vinp net21 gnd! NMOS W=1.92u L=360n
MM0 net15 Vinn net21 gnd! NMOS W=7.68u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
I100 Vbiasn 0 DC 35u
R100 Vbiasp Biasn 1k
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u l=0.0000005
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=2e-6 l=2.4e-7
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
