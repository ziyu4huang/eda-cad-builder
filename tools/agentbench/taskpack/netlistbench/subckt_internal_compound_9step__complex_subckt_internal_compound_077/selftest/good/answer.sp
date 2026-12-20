* complex_subckt_internal_compound_077
* source_path=corpus/db/complex/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr4_2.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=2.88u L=1u
MM0 Vbiasp Vbiasn2 net18 gnd! NMOS W=360n L=180n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=3.84u L=500n
MM8 net17 Vbiasn1 gnd! Vbiasn2 NMOS W=720n L=250n
M100 net13 Vbiasp vdd! vdd! NMOS w=8u l=0.24u
MM7 Voutp1 Vinn net13 net20 PMOS W=2.88u L=720n
MM6 Voutp2 Vinp net13 net20 PMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n l=1.8e-7
M100 Vbiasn2 Vbiasn2 net9 gnd! PMOS w=0.5u l=2.4e-7
MM14 Vbiasn2 Vbiasn2 vdd! vdd! PMOS W=720n L=500n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=360n L=360n
MM9 net024 net024 net023 gnd! NMOS W=480n L=500n
MM7 net010 net010 net025 gnd! NMOS W=5.76u L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM0 Vbiasp net025 gnd! ctrl_4bc08d NMOS W=7.68u L=360n
MM10 net024 Vbiasp vdd! Vbiasn PMOS W=5.76u L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end
