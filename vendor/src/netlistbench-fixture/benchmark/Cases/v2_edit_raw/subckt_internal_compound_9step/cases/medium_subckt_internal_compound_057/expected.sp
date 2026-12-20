* medium_subckt_internal_compound_057
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=960n l=3.5e-7
MM3 net29 Vinp net12 net22 PMOS W=1.44u L=180n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=360n L=250n
M100 net16 Vbiasp2 net25 vdd! NMOS w=0.8u l=0.5u
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=480n L=180n
MM2 net25 net16 vdd! vdd! PMOS W=5.76u L=180n
MM1 net24 net16 ctrl_6ff8bd vdd! PMOS W=5.76u L=180n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=1.92u L=1u
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=360n L=1u
MM8 net16 Vbiasn2 net29 gnd! NMOS W=1.92u L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=5.76u L=360n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=250n
M100 Vbiasn2 Biasp vdd! vdd! PMOS w=4u l=2.4e-7
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn Vbiasn gnd! NMOS W=3.84u L=250n
M100 Vbiasn Vbiasn gnd! gnd! PMOS w=8u l=0.18u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u l=0.0000005
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
V100 Vbiasn 0 DC 0.9
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end
