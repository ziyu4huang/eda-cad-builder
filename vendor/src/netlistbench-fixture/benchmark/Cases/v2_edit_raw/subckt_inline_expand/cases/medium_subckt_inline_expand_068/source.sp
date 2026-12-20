* medium_subckt_inline_expand_068
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr12_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=480n L=1u
MM0 Voutp Vinn net16 gnd! NMOS W=7.68u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=720n L=180n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=1.92u L=180n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=2.88u L=130n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=1.44u L=360n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM1 net10 Vbiasn gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=480n L=360n
RRF vdd! Vbiasn 150
RR0 vdd! net10 820
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR12_1 Biasn CR12_1
.end
