* medium_subckt_inline_expand_617
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
MM1_sub1 net16 net20 vdd! vdd! PMOS W=360n L=360n
MM2_sub1 net12 net20 vdd! vdd! PMOS W=3.84u L=250n
MM9_sub1 net9 net12 vdd! vdd! PMOS W=5.76u L=130n
MM5_sub1 Voutp net16 vdd! vdd! PMOS W=1.92u L=720n
MM7_sub1 net9 net9 gnd! gnd! NMOS W=1.92u L=360n
MM3_sub1 net16 Vinp net15 gnd! NMOS W=5.76u L=360n
MM0_sub1 net12 Vinn net15 gnd! NMOS W=1.92u L=250n
MM4_sub1 net15 LG_Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6_sub1 Voutp net9 gnd! gnd! NMOS W=2.88u L=500n
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
