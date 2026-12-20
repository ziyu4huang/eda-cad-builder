* medium_subckt_port_swap_064
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=720n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasp Vbiasn
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM1 net10 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=960n L=720n
RRF vdd! Vbiasn 12k
RR0 vdd! net10 6.8k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasp LG_Vbiasn LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end
