* complex_subckt_port_swap_084
* source_path=corpus/db/complex/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinp Vinn Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=1.92u L=360n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=480n L=1u
MM9 net10 net14 gnd! gnd! NMOS W=960n L=130n
MM8 net013 net14 gnd! gnd! NMOS W=960n L=250n
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM7 Voutp Vinn net12 net19 PMOS W=3.84u L=180n
MM6 net14 Vinp net12 net19 PMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=3.84u L=500n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=1u
MM8 net025 net010 net023 gnd! NMOS W=360n L=180n
MM9 net024 net024 net023 gnd! NMOS W=5.76u L=130n
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=360n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp Vinp Vinn Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end
