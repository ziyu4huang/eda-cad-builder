* medium_subckt_inline_expand_009
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr6_3.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=3.84u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=1u
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
MM2_sub1 Biasp Biasn2 Biasn1 gnd! NMOS W=5.76u L=1u
MM0_sub1 Biasn2 Biasn1 gnd! gnd! NMOS W=2.88u L=500n
MM4_sub1 Biasn1 net15 gnd! gnd! NMOS W=2.88u L=180n
MM5_sub1 net15 net15 gnd! gnd! NMOS W=2.88u L=360n
MM3_sub1 Biasp Biasp vdd! vdd! PMOS W=7.68u L=250n
MM1_sub1 Biasn2 Biasp vdd! vdd! PMOS W=360n L=360n
MM6_sub1 net15 Biasp vdd! vdd! PMOS W=7.68u L=720n
.end
