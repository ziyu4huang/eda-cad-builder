* complex_subckt_internal_compound_091
* source_path=corpus/db/complex/align_single_ended_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=360n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=7.68u L=360n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=180n
MM9 net024 net024 net023 gnd! NMOS W=480n L=130n
MM7 net010 net010 net025 gnd! NMOS W=2.88u L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=5.76u L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end
