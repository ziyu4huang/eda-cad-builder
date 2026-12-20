* medium_subckt_port_swap_014
* source_path=corpus/db/medium/align_single_ended_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=5.76u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=500n
RR0 net15 gnd! 560
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end
