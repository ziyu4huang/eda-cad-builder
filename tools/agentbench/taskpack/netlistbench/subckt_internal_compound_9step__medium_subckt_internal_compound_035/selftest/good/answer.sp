* medium_subckt_internal_compound_035
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=720n L=130n
MM6 Voutn Vinp net12 net16 PMOS W=1.92u L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
L100 Vinn net16 100n
R100 vdd! Vinp 1k
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM10 Vbiasp ctrl_d5574f gnd! gnd! NMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
L100 vdd! gnd! 10n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 vdd! Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 net010 ctrl_4e4a50 gnd! gnd! NMOS W=1.92u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
RR0 Vbiasn net010 15000
V100 gnd! net010 DC 1.2
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
