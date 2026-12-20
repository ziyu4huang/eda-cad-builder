* medium_subckt_port_swap_056
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr3_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 net22 Vinp net21 gnd! NMOS W=480n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos Vbiasn Biasp
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
RR0 net15 gnd! 680
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos LG_Vbiasn Biasp LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end
