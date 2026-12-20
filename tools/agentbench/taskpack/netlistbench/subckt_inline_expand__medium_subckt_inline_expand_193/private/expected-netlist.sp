* medium_subckt_inline_expand_193
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=360n
.ENDS
MM3_sub1 Voutp Vinp net16 gnd! NMOS W=960n L=500n
MM0_sub1 Vbiasp Vinn net16 gnd! NMOS W=7.68u L=130n
MM4_sub1 net16 LG_Vbiasn gnd! gnd! NMOS W=720n L=720n
MM1_sub1 Voutp Vbiasp vdd! vdd! PMOS W=720n L=130n
MM2_sub1 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
