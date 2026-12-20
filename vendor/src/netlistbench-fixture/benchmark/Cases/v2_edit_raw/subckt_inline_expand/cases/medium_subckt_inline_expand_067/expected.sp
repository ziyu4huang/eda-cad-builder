* medium_subckt_inline_expand_067
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr11_1.sp
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.44u L=180n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 150
MM1 net9 Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 net9 net9 vdd! vdd! PMOS W=5.76u L=500n
MM2 Vbiasn net9 vdd! vdd! PMOS W=3.84u L=250n
.ENDS
MM3_sub1 Voutn Vinp net16 gnd! NMOS W=7.68u L=1u
MM0_sub1 Voutp Vinn net16 gnd! NMOS W=720n L=130n
MM4_sub1 net16 LG_Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM6_sub1 Voutp LG_Vbiasp2 net22 vdd! PMOS W=360n L=1u
MM5_sub1 Voutn LG_Vbiasp2 net21 vdd! PMOS W=1.92u L=500n
MM1_sub1 net21 LG_Vbiasp1 vdd! vdd! PMOS W=2.88u L=180n
MM2_sub1 net22 LG_Vbiasp1 vdd! vdd! PMOS W=480n L=250n
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR11_1 Biasn CR11_1
.end
