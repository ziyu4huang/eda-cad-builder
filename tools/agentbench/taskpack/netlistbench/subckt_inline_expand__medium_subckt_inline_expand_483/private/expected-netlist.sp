* medium_subckt_inline_expand_483
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 180
MM1 net9 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 net9 net9 vdd! vdd! PMOS W=2.88u L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=1.92u L=180n
.ENDS
MM13_sub1 Voutp net38 gnd! gnd! NMOS W=960n L=180n
MM9_sub1 net38 net35 gnd! gnd! NMOS W=720n L=250n
MM8_sub1 net35 net35 gnd! gnd! NMOS W=960n L=360n
MM12_sub1 Voutp LG_Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM11_sub1 net33 LG_Vbiasp vdd! vdd! PMOS W=360n L=130n
MM10_sub1 net38 Vinn net33 net39 PMOS W=1.44u L=1u
MM7_sub1 net35 Vinp net33 net39 PMOS W=960n L=130n
CC2_sub1 Voutp net38 1p
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
