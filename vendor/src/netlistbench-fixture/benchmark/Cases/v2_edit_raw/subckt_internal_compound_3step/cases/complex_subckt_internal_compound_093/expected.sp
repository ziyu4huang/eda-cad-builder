* complex_subckt_internal_compound_093
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=480n L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=1.44u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 net22 Vinp net21 gnd! NMOS W=5.76u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=360n
MM4 net21 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM10 neta Biasn gnd! gnd! NMOS W=3.84u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=180n
M100 vdd! Vbiasp neta vdd! PMOS w=2e-6 l=0.18u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
M100 Vbiasn Vbiasp vdd! vdd! PMOS w=0.35u l=0.24u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
