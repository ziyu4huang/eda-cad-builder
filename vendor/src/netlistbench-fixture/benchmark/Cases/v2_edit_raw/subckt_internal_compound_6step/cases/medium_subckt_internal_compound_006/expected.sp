* medium_subckt_internal_compound_006
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM4 net14 ctrl_a91364 gnd! gnd! NMOS W=1.44u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=720n
L100 Biasp Vbiasn 47n
R100 Biasp Vbiasp 2e4
C100 Vbiasp Biasp 0.4p
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 220
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=5.76u L=500n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS w=1e-6 L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
