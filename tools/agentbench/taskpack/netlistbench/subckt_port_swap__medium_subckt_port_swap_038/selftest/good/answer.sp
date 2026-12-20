* medium_subckt_port_swap_038
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_4_cr15_1.sp
.SUBCKT single_ended_pmos Vinp Vinn Vbiasp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=250n
MM8 net12 net12 gnd! gnd! NMOS W=480n L=1u
MM7 Voutp Vinn net10 net14 PMOS W=3.84u L=130n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=130n
MM5 net10 Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 820
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
xiota Vinp Vinn LG_Vbiasp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR15_1 Biasp CR15_1
.end
