* complex_subckt_port_swap_071
* source_path=corpus/db/complex/align_single_ended_cascode_pmos_LG_load_biasn_cr4_2.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=7.68u L=180n
MM3 net29 Vinp net12 net22 PMOS W=480n L=180n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=960n L=250n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=360n L=500n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=2.88u L=180n
MM2 net25 net16 vdd! vdd! PMOS W=7.68u L=1u
MM1 net24 net16 vdd! vdd! PMOS W=1.92u L=720n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=360n L=1u
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=1.44u L=360n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=720n L=720n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=2.88u L=180n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=480n L=250n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=360n L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=960n L=130n
MM8 net025 net010 net023 gnd! NMOS W=360n L=1u
MM9 net024 net024 net023 gnd! NMOS W=720n L=250n
MM7 net010 net010 net025 gnd! NMOS W=5.76u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR4_2 Biasn Biasp CR4_2
.end
