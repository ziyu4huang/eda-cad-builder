* medium_subckt_port_swap_020
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr15_1.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=7.68u L=180n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=5.76u L=1u
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=7.68u L=130n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=2.88u L=180n
MM5 net13 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM7 Voutp1 Vinn net13 net20 PMOS W=360n L=500n
MM6 Voutp2 Vinp net13 net20 PMOS W=960n L=180n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=960n L=360n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=360n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 22k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR15_1 Biasp CR15_1
.end
