* medium_subckt_internal_compound_036
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_cr15_1.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM3 net29 Vinp net12 net22 PMOS W=960n L=720n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=1.44u L=720n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=960n l=0.24u
MM5 Vbiasp2 Vbiasp2 net24 vdd! PMOS W=480n L=360n
M100 net24 net16 vdd! vdd! NMOS w=0.5u l=0.35u
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=480n L=130n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=2.88u L=1u
M101 net16 Vbiasn2 net29 gnd! PMOS w=0.8u l=0.5u
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=480n L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS w=4e-6 L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=720n L=250n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR15_1 Vbiasp
L100 Vbiasp gnd! 1n
MM2 Vbiasp 0 vdd! vdd! PMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR15_1 Biasp CR15_1
.end
