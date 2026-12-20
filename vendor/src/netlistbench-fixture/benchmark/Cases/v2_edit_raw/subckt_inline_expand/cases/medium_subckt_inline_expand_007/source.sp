* medium_subckt_inline_expand_007
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr4_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=180n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=360n L=360n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=180n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=250n
MM7 net010 net010 net025 gnd! NMOS W=3.84u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=2.88u L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR4_2 Biasn Biasp CR4_2
.end
