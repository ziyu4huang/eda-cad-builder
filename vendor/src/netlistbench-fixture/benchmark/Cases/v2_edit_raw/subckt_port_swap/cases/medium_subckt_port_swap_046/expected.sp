* medium_subckt_port_swap_046
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.44u L=130n
MM6 Voutn Vinp net12 net16 PMOS W=720n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
.ENDS
.SUBCKT LG_nmos_l1 Vbiasp Vbiasn Biasn
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=960n L=360n
MM8 net025 net010 net023 gnd! NMOS W=7.68u L=130n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=720n
MM7 net010 net010 net025 gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 LG_Vbiasp LG_Vbiasn Biasn LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
