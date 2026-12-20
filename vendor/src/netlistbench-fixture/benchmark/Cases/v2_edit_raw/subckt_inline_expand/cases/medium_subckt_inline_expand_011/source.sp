* medium_subckt_inline_expand_011
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr12_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=720n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM1 net10 Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=3.84u L=360n
RRF vdd! Vbiasn 1k
RR0 vdd! net10 390
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end
