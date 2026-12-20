* medium_subckt_port_swap_049
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr3_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=1u
RR0 net15 gnd! 47k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end
