* complex_subckt_port_swap_088
* source_path=corpus/db/complex/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr6_3.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=1.44u L=180n
MM3 net29 Vinp net12 net22 PMOS W=480n L=250n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=5.76u L=720n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=1.92u L=1u
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=960n L=250n
MM2 net25 net16 vdd! vdd! PMOS W=360n L=720n
MM1 net24 net16 vdd! vdd! PMOS W=480n L=500n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=360n L=720n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=1.92u L=360n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=960n L=360n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=7.68u L=250n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=1.44u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=1u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=960n L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=480n L=500n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.44u L=130n
MM5 net15 net15 gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end
