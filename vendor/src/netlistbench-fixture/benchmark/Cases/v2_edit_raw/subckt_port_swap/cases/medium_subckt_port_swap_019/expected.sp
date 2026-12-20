* medium_subckt_port_swap_019
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.44u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=360n L=500n
MM3 net20 Vinp net16 gnd! NMOS W=2.88u L=1u
MM0 net11 Vinn net16 gnd! NMOS W=720n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6 net9 net11 vdd! vdd! PMOS W=360n L=360n
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=130n
MM1 net20 net20 vdd! vdd! PMOS W=2.88u L=180n
MM2 net11 net11 vdd! vdd! PMOS W=1.92u L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasp Vbiasn
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
RR0 Vbiasn net010 22k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasp Biasn CR14_2
.end
