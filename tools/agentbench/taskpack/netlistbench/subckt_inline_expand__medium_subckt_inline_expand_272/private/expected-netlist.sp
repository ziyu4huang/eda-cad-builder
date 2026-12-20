* medium_subckt_inline_expand_272
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
MM8_sub1 net9 net9 gnd! gnd! NMOS W=960n L=1u
MM7_sub1 Voutn net9 gnd! gnd! NMOS W=2.88u L=500n
MM3_sub1 net20 Vinp net16 gnd! NMOS W=2.88u L=720n
MM0_sub1 net11 Vinn net16 gnd! NMOS W=720n L=360n
MM4_sub1 net16 LG_Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM6_sub1 net9 net11 vdd! vdd! PMOS W=720n L=500n
MM5_sub1 Voutn net20 vdd! vdd! PMOS W=3.84u L=180n
MM1_sub1 net20 net20 vdd! vdd! PMOS W=360n L=180n
MM2_sub1 net11 net11 vdd! vdd! PMOS W=1.44u L=720n
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
