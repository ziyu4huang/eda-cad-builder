* medium_subckt_port_swap_068
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_cr9_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=1.44u L=720n
MM9 net38 net35 gnd! gnd! NMOS W=2.88u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=5.76u L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM11 net33 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM10 net38 Vinn net33 net39 PMOS W=5.76u L=180n
MM7 net35 Vinp net33 net39 PMOS W=3.84u L=180n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pmos Vbiasp Biasn
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 1.2k
RRF vdd! Vbiasn 33k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos LG_Vbiasp Biasn LG_pmos
xibCR9_1 Biasn CR9_1
.end
