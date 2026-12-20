* medium_subckt_internal_compound_037
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_l1_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
M100 Voutp net15 vdd! vdd! PMOS w=8u l=0.24u
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM2 net15 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=180n
M101 Voutp Vbiasn gnd! gnd! PMOS w=4u l=0.35u
MM3 net22 Vinp net21 gnd! NMOS W=1.92u L=360n
M102 net15 Vinn net21 gnd! PMOS w=0.5u l=0.24u
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=180n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
CC1 Voutp net15 1p
V100 Voutn net22 0.9
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS w=0.000002 L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM0 Vbiasn Vbiasn gnd! gnd! NMOS w=0.000001 L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=0.000002 L=500n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=0.5u l=0.35u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
