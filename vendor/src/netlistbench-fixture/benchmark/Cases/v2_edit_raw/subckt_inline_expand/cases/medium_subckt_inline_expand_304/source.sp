* medium_subckt_inline_expand_304
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=130n
MM2 net17 net17 vdd! vdd! PMOS W=960n L=250n
MM7 net9 Vinn net13 net22 PMOS W=960n L=180n
MM6 net15 Vinp net13 net22 PMOS W=480n L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=3.84u L=250n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=1u
MM8 net15 net15 gnd! gnd! NMOS W=480n L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 3.3k
MM1 net9 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 net9 net9 vdd! vdd! PMOS W=7.68u L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
