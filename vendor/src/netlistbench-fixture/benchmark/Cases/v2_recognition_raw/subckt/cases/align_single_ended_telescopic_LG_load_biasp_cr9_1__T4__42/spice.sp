* ALIGN circuit single_ended_telescopic_LG_load_biasp_cr9_1
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=720n L=360n
MM0 net13 Vinn net11 gnd! NMOS W=960n L=500n
MM4 net11 Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM6 net13 Vbiasp2 net016 vdd! PMOS W=3.84u L=360n
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=480n L=720n
MM1 net014 net13 vdd! vdd! PMOS W=3.84u L=720n
MM2 net016 net13 vdd! vdd! PMOS W=960n L=1u
.ENDS

.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=2.88u L=180n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=7.68u L=360n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=360n L=250n
.ENDS

.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 820
RRF vdd! Vbiasn 2.7k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=720n L=360n
.ENDS

xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR9_1 Biasn CR9_1
.end
