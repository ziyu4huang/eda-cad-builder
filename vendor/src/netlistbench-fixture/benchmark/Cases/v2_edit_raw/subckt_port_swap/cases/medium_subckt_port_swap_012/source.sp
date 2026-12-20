* medium_subckt_port_swap_012
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr16_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=2.88u L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=180n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 39k
RR1 Vbiasp gnd! 33k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end
