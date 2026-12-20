* medium_subckt_internal_compound_052
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
RR0 Vbiasn net010 1k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end
