* medium_subckt_port_swap_060
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr4_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.44u L=500n
MM8 net025 net010 net023 gnd! NMOS W=7.68u L=180n
MM9 net024 net024 net023 gnd! NMOS W=2.88u L=500n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=130n
MM10 net024 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR4_2 Biasn Vbiasp CR4_2
.end
