* ALIGN circuit single_ended_cascode_LG_load_biasn_cr14_2
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=1.44u L=500n
MM9 net21 net12 gnd! gnd! NMOS W=1.44u L=250n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=480n L=250n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=1.92u L=250n
MM3 net32 Vinp net10 gnd! NMOS W=360n L=360n
MM0 net26 Vinn net10 gnd! NMOS W=3.84u L=1u
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=480n L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=5.76u L=360n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=5.76u L=1u
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=3.84u L=500n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=3.84u L=500n
.ENDS

.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=3.84u L=360n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=7.68u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
RR0 Vbiasn net010 3.9k
.ENDS

xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR14_2 Biasn Biasp CR14_2
.end
