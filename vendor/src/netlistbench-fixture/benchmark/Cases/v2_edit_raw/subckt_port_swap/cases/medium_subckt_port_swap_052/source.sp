* medium_subckt_port_swap_052
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr15_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=500n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=180n
MM8 net35 net35 gnd! gnd! NMOS W=480n L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM11 net33 Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net38 Vinn net33 net39 PMOS W=7.68u L=130n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=360n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 2.7k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end
