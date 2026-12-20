* complex_subckt_internal_compound_074
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_cascode_current_mirror_pmos Vbiasn2 Vbiasp Vbiasp2 Vinn
MM14 net025 net012 vdd! vdd! PMOS W=7.68u L=130n
MM13 net024 net012 vdd! vdd! PMOS W=3.84u L=250n
MM3 Voutp Vbiasp2 net025 vdd! PMOS W=5.76u L=720n
MM2 net012 Vbiasp2 net024 vdd! PMOS W=1.44u L=500n
MM7 net11 Vinn net14 net27 PMOS W=5.76u L=250n
MM6 net16 Vinp net14 net27 PMOS W=2.88u l=0.00000018
MM5 net14 Vbiasp vdd! vdd! PMOS W=720n L=250n
MM12 net29 net11 gnd! gnd! NMOS W=3.84u L=360n
MM11 net32 net16 gnd! gnd! NMOS W=2.88u L=180n
MM10 net33 net11 gnd! gnd! NMOS W=960n L=130n
MM4 net26 net16 gnd! gnd! NMOS W=7.68u L=250n
MM1 Voutp Vbiasn2 net29 gnd! NMOS W=480n L=500n
MM0 net012 Vbiasn2 net32 gnd! NMOS W=360n L=720n
MM9 net11 Vbiasn2 net33 gnd! NMOS W=5.76u L=130n
MM8 net16 Vbiasn2 net26 gnd! NMOS W=1.92u l=5e-7
I100 net33 net29 DC 5e-5
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=360n L=180n
MM15 Vbiasn2 Vbiasn2 net9 0 NMOS W=480n L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=480n L=720n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=130n
MM9 net024 net024 net023 net023 NMOS W=720n L=1u
MM7 net010 net010 net025 gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=7.68u L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=4u l=0.5u
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp LG_Vbiasp2 Vinn single_ended_cascode_current_mirror_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end
