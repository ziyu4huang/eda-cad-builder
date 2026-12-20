* medium_subckt_inline_expand_260
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=5.76u L=360n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=250n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
MM4_sub1 net28 Vinn net12 net22 PMOS W=960n L=1u
MM3_sub1 net29 Vinp net12 net22 PMOS W=1.44u L=180n
MM0_sub1 net12 LG_Vbiasp1 vdd! vdd! PMOS W=360n L=250n
MM6_sub1 net16 LG_Vbiasp2 net25 vdd! PMOS W=1.44u L=250n
MM5_sub1 Voutp LG_Vbiasp2 net24 vdd! PMOS W=480n L=180n
MM2_sub1 net25 net16 vdd! vdd! PMOS W=5.76u L=180n
MM1_sub1 net24 net16 vdd! vdd! PMOS W=5.76u L=180n
MM10_sub1 net29 LG_Vbiasn1 gnd! gnd! NMOS W=1.92u L=1u
MM9_sub1 net28 LG_Vbiasn1 gnd! gnd! NMOS W=360n L=1u
MM8_sub1 net16 LG_Vbiasn2 net29 gnd! NMOS W=1.92u L=500n
MM7_sub1 Voutp LG_Vbiasn2 net28 gnd! NMOS W=3.84u L=130n
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end
