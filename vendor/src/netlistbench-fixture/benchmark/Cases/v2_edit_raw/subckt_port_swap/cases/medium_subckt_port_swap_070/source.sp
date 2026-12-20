* medium_subckt_port_swap_070
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr5_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=480n L=130n
MM0 Vbiasp Vinn net16 gnd! NMOS W=2.88u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=130n
MM4 net15 net014 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end
