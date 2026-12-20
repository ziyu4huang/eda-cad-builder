* complex_subckt_internal_compound_072
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.92u L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=5.76u L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=1.92u L=500n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM10 neta Biasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=1u
MM0 neta neta vdd! vdd! PMOS W=7.68u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 150
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
