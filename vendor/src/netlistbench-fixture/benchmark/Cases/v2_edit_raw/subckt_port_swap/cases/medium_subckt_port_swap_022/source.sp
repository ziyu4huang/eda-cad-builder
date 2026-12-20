* medium_subckt_port_swap_022
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=7.68u L=720n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=7.68u L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM11 net33 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM10 net38 Vinn net33 net39 PMOS W=720n L=720n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
RR0 net15 gnd! 100k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end
