* complex_subckt_internal_compound_070
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=5.76u L=180n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=3.84u L=130n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=5.76u L=250n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=3.84u L=250n
M100 net37 net12 vdd! vdd! NMOS w=4u l=0.18u
MM1 net36 net23 vdd! vdd! PMOS W=1.92u L=1u
MM6 net35 net12 vdd! vdd! PMOS W=3.84u L=360n
MM5 net34 net23 vdd! vdd! PMOS w=5e-7 L=180n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=2.88u L=130n
MM13 Voutn Vbiasn2 net31 Voutn NMOS W=3.84u L=180n
MM3 net23 Vinp net17 gnd! NMOS W=7.68u L=720n
MM0 net12 Vinn net17 gnd! NMOS W=3.84u L=130n
MM4 net17 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM8 net33 net10 gnd! gnd! NMOS W=2.88u L=180n
MM7 ctrl_459364 net10 gnd! gnd! NMOS W=2.88u L=360n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
M101 net9 Vbiasn2 gnd! gnd! NMOS w=2e-6 l=0.24u
M100 Vbiasn2 Vbiasn2 net9 gnd! NMOS w=2e-6 l=0.24u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u l=0.0000005
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=500n
MM8 net025 net010 net023 gnd! NMOS W=720n L=130n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=360n
MM7 net010 net010 net025 gnd! NMOS W=360n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=360n L=360n
M100 net024 Vbiasp vdd! vdd! NMOS w=8u l=0.24u
MM4 net010 Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u l=3.5e-7
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end
