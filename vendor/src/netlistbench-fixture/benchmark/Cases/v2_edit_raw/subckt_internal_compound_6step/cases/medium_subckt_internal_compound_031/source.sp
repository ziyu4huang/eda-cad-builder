* medium_subckt_internal_compound_031
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=720n
MM4 net15 net014 gnd! gnd! NMOS W=5.76u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end
