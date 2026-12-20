* medium_subckt_port_swap_004
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr16_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=7.68u L=500n
MM9 net38 net35 gnd! gnd! NMOS W=1.92u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=1.92u L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net38 Vinn net33 net39 PMOS W=3.84u L=130n
MM7 net35 Vinp net33 net39 PMOS W=5.76u L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=1u
MM8 net6 net6 gnd! gnd! NMOS W=480n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 5.6k
RR1 Vbiasp gnd! 390
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end
