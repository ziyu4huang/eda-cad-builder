* medium_subckt_port_swap_026
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 470
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.44u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
