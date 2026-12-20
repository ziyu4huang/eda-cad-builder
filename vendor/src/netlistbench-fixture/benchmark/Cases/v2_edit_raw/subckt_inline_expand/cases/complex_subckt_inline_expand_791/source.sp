* complex_subckt_inline_expand_791
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_cascode_current_mirror_pmos Vbiasn2 Vbiasp Vbiasp2 Vinn
MM14 net025 net012 vdd! vdd! PMOS W=5.76u L=250n
MM13 net024 net012 vdd! vdd! PMOS W=3.84u L=1u
MM3 Voutp Vbiasp2 net025 vdd! PMOS W=720n L=1u
MM2 net012 Vbiasp2 net024 vdd! PMOS W=2.88u L=130n
MM7 net11 Vinn net14 net27 PMOS W=1.92u L=250n
MM6 net16 Vinp net14 net27 PMOS W=2.88u L=250n
MM5 net14 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM12 net29 net11 gnd! gnd! NMOS W=3.84u L=1u
MM11 net32 net16 gnd! gnd! NMOS W=480n L=720n
MM10 net33 net11 gnd! gnd! NMOS W=7.68u L=130n
MM4 net26 net16 gnd! gnd! NMOS W=1.92u L=360n
MM1 Voutp Vbiasn2 net29 gnd! NMOS W=1.92u L=130n
MM0 net012 Vbiasn2 net32 gnd! NMOS W=3.84u L=180n
MM9 net11 Vbiasn2 net33 gnd! NMOS W=5.76u L=250n
MM8 net16 Vbiasn2 net26 gnd! NMOS W=2.88u L=720n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=720n L=130n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=480n L=360n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp LG_Vbiasp2 Vinn single_ended_cascode_current_mirror_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end
