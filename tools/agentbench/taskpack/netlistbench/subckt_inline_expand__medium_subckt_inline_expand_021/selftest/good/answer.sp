* medium_subckt_inline_expand_021
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr11_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=360n L=1u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 82k
MM1 net9 Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM3 net9 net9 vdd! vdd! PMOS W=1.92u L=360n
MM2 Vbiasn net9 vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
MM4_sub1 LG_Vbiasp LG_Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM2_sub1 LG_Vbiasn LG_Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM10_sub1 neta Biasn gnd! gnd! NMOS W=960n L=130n
MM3_sub1 LG_Vbiasp LG_Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1_sub1 LG_Vbiasn neta vdd! vdd! PMOS W=1.92u L=720n
MM0_sub1 neta neta vdd! vdd! PMOS W=5.76u L=180n
xibCR11_1 Biasn CR11_1
.end
