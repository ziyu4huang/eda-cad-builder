* medium_subckt_internal_compound_024
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr13_1.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM6 Voutn ctrl_5bbd56 net12 net16 PMOS W=480n L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
M100 vdd! gnd! Vbiasp vdd! PMOS w=1u l=0.35u
V100 Vinn net12 DC 1.2
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=500n
M100 Vbiasn Vbiasp vdd! vdd! PMOS w=0.35u l=0.24u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
I100 gnd! Biasn DC 20u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u l=0.00000035
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn Vbiasp vdd! gnd! PMOS W=480n L=500n
L100 vdd! Vbiasp 10n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
