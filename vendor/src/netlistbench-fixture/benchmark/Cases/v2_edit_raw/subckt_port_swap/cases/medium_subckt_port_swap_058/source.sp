* medium_subckt_port_swap_058
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr2_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=3.84u L=1u
MM9 net38 net35 gnd! gnd! NMOS W=1.44u L=180n
MM8 net35 net35 gnd! gnd! NMOS W=1.92u L=720n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM11 net33 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM10 net38 Vinn net33 net39 PMOS W=360n L=720n
MM7 net35 Vinp net33 net39 PMOS W=720n L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 68k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
