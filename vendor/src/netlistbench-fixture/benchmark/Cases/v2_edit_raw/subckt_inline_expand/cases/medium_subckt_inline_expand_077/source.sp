* medium_subckt_inline_expand_077
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_cr11_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=960n L=180n
MM0 Voutp Vinn net16 gnd! NMOS W=360n L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=3.84u L=130n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=480n L=180n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=1.92u L=180n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=2.88u L=250n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=720n L=250n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 470
MM1 net9 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 net9 net9 vdd! vdd! PMOS W=3.84u L=250n
MM2 Vbiasn net9 vdd! vdd! PMOS W=720n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR11_1 Biasn CR11_1
.end
