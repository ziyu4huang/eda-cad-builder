* medium_subckt_internal_compound_036
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_cr15_1.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=360n L=130n
MM3 net29 Vinp net12 net22 PMOS W=960n L=720n
MM0 net12 Vbiasp1 vdd! net16 PMOS W=1.44u L=720n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=960n L=180n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=480n L=360n
MM2 net25 net16 vdd! vdd! PMOS W=7.68u L=250n
MM1 net24 net16 vdd! vdd! PMOS W=2.88u L=360n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=480n L=130n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=2.88u L=1u
MM8 net16 Vbiasn2 net29 gnd! NMOS W=360n L=250n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=480n L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=1.44u L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=720n l=0.35u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 1.5k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
V100 Vbiasp 0 DC 1.2
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR15_1 Biasp CR15_1
.end
