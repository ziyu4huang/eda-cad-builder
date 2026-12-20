* medium_subckt_internal_compound_065
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_cr16_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
M100 Voutp net12 gnd! gnd! PMOS w=0.35u l=0.24u
MM8 net12 net12 gnd! gnd! NMOS W=480n L=1u
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=720n
MM6 net12 Vinp net10 net14 PMOS W=5.76u L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=130n
C100 Vbiasn gnd! 3p
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 56k
RR1 Vbiasp gnd! 3.3k
MM2 Vbiasp Vbiasp ctrl_05c58b vdd! PMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end
