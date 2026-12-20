* medium_subckt_port_swap_054
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_cr16_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=3.84u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=5.76u L=1u
MM3 net20 Vinp net16 gnd! NMOS W=960n L=130n
MM0 net11 Vinn net16 gnd! NMOS W=480n L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM6 net9 net11 vdd! vdd! PMOS W=5.76u L=1u
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=500n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=360n
MM2 net11 net11 vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_nmos Vbiasn Biasp
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 33k
RR1 Vbiasp gnd! 18k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=720n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos LG_Vbiasn Biasp LG_nmos
xibCR16_1 Biasp CR16_1
.end
