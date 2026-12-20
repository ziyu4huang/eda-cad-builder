* medium_subckt_port_swap_017
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=3.84u L=500n
MM2 net12 net20 vdd! vdd! PMOS W=720n L=180n
MM9 net9 net12 vdd! vdd! PMOS W=2.88u L=720n
MM5 Voutp net16 vdd! vdd! PMOS W=1.92u L=720n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
MM3 net16 Vinp net15 gnd! NMOS W=7.68u L=130n
MM0 net12 Vinn net15 gnd! NMOS W=960n L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM6 Voutp net9 gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Vbiasn Biasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 470
RR0 vdd! net7 120
RRF vdd! Vbiasn 8.2k
MM1 net7 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 LG_Vbiasn Biasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end
