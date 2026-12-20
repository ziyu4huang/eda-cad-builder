* medium_subckt_port_swap_009
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM1 net011 net07 vdd! vdd! PMOS W=1.92u L=360n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=360n
MM5 Voutn net011 vdd! vdd! PMOS W=480n L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Vbiasn Biasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 12k
RR0 vdd! net7 39k
RRF vdd! Vbiasn 27k
MM1 net7 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 LG_Vbiasn Biasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end
