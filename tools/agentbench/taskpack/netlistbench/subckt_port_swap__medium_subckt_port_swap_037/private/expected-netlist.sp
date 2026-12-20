* medium_subckt_port_swap_037
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=180n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasp Vbiasn
MM5 net014 net014 gnd! gnd! NMOS W=2.88u L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Vbiasp Biasn CR5_2
.end
