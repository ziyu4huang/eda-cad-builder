* medium_subckt_port_swap_053
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=500n
MM4 net15 net014 gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end
