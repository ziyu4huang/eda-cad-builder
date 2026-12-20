* ALIGN circuit single_ended_telescopic_pmos_LG_load_biasn_LV_cr14_2
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinn Vinp Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=360n L=720n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=720n L=250n
MM9 net10 net14 gnd! gnd! NMOS W=3.84u L=360n
MM8 net013 net14 gnd! gnd! NMOS W=5.76u L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM7 Voutp Vinn net12 net19 PMOS W=3.84u L=130n
MM6 net14 Vinp net12 net19 PMOS W=720n L=1u
.ENDS

.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.92u L=250n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.44u L=1u
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
RR0 Vbiasn net010 1k
.ENDS

xiota LG_Vbiasn2 LG_Vbiasp Vinn Vinp Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR14_2 Biasn Biasp CR14_2
.end
