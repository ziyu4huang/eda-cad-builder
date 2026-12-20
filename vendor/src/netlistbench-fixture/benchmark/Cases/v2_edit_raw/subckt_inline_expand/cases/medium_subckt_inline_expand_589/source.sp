* medium_subckt_inline_expand_589
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr11_1.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=720n L=1u
MM0 net13 Vinn net11 gnd! NMOS W=2.88u L=500n
MM4 net11 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM6 net13 Vbiasp2 net016 vdd! PMOS W=2.88u L=1u
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=1.92u L=130n
MM1 net014 net13 vdd! vdd! PMOS W=720n L=1u
MM2 net016 net13 vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.44u L=130n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=2.88u L=130n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 47k
MM1 net9 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 net9 net9 vdd! vdd! PMOS W=2.88u L=250n
MM2 Vbiasn net9 vdd! vdd! PMOS W=1.44u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR11_1 Biasn CR11_1
.end
