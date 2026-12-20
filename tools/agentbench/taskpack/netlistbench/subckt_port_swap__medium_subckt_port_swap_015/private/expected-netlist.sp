* medium_subckt_port_swap_015
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr5_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vinp Vinn Vbiasp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=480n L=360n
MM6 Voutn Vinp net12 net16 PMOS W=7.68u L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=720n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=7.68u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Vinp Vinn LG_Vbiasp Voutn Voutp fully_differential_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end
