* medium_subckt_internal_compound_023
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_cr2_2.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=720n L=500n
MM9 net21 net12 gnd! gnd! NMOS W=3.84u L=1u
MM8 net12 Vbiasn2 net27 gnd! NMOS W=960n L=1u
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=360n l=0.00000024
MM3 net32 Vinp net10 gnd! NMOS W=360n L=1u
MM0 net26 Vinn net10 gnd! NMOS W=3.84u L=720n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=7.68u L=180n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=480n L=250n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=7.68u L=360n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=960n L=250n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=960n L=130n
L100 Vinn vdd! 47n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=130n
V100 gnd! vdd! DC 1.8
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 2.7k
MM2 Vbiasp ctrl_86f0c1 Vbiasn gnd! NMOS W=480n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
