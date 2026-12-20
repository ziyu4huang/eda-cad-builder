* medium_subckt_inline_expand_532
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=130n
MM8 net12 net12 gnd! gnd! NMOS W=1.44u L=250n
MM7 Voutp Vinn net10 net14 PMOS W=2.88u L=130n
MM6 net12 Vinp net10 net14 PMOS W=2.88u L=500n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 100
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 net9 net9 vdd! vdd! PMOS W=480n L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=720n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
