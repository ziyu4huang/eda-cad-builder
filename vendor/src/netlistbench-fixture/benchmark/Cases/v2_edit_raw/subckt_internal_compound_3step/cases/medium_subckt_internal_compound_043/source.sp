* medium_subckt_internal_compound_043
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr5_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=720n L=130n
MM6 Voutn Vinp net12 net16 PMOS W=480n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=360n L=500n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=5.76u L=1u
MM4 net15 net014 gnd! gnd! NMOS W=5.76u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end
