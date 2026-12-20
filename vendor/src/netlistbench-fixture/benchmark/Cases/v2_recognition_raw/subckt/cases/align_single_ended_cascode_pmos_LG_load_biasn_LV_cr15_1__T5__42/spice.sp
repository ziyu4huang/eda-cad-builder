* ALIGN circuit single_ended_cascode_pmos_LG_load_biasn_LV_cr15_1
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=3.84u L=500n
MM3 net29 Vinp net12 net22 PMOS W=1.92u L=180n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=1.44u L=130n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=3.84u L=720n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=1.44u L=360n
MM2 net25 net16 vdd! vdd! PMOS W=960n L=250n
MM1 net24 net16 vdd! vdd! PMOS W=720n L=130n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=7.68u L=500n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=480n L=360n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=1.44u L=250n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=360n L=360n
.ENDS

.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=360n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=480n L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS

.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 15k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
.ENDS

xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR15_1 Biasp CR15_1
.end
