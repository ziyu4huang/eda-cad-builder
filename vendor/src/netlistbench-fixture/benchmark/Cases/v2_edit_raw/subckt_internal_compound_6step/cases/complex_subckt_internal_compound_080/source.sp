* complex_subckt_internal_compound_080
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr4_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.92u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=480n L=1u
MM7 net9 Vinn net13 net22 PMOS W=3.84u L=360n
MM6 net15 Vinp net13 net22 PMOS W=5.76u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=1.92u L=500n
MM0 net17 net15 gnd! gnd! NMOS W=3.84u L=360n
MM9 net9 net9 gnd! gnd! NMOS W=480n L=720n
MM8 net15 net15 gnd! gnd! NMOS W=360n L=1u
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=1u
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=7.68u L=180n
MM8 net025 net010 net023 gnd! NMOS W=360n L=360n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=130n
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=360n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR4_2 Biasn Biasp CR4_2
.end
