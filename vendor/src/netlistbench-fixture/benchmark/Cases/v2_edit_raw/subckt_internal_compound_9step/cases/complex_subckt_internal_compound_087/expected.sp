* complex_subckt_internal_compound_087
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=960n L=180n
MM9 net21 net12 gnd! gnd! NMOS W=480n L=720n
MM7 Voutn Vbiasn2 net21 gnd! NMOS w=0.5u L=720n
MM3 net32 Vinp net10 gnd! NMOS W=960n L=250n
MM0 net26 Vinn net10 gnd! NMOS W=480n L=130n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=960n L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=2.88u L=720n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=2.88u L=500n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=3.84u L=130n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=720n L=180n
C100 Vbiasp1 vdd! 100p
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS w=0.000001 L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=480n l=2.4e-7
MM8 net025 net010 net023 gnd! NMOS W=360n L=130n
MM9 net024 net024 net023 gnd! NMOS W=960n L=500n
MM7 net010 net010 net025 gnd! NMOS W=720n l=0.0000005
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=180n
M100 net024 Vbiasp vdd! vdd! PMOS w=8u l=0.5u
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.44u l=0.00000035
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end
