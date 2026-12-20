* medium_subckt_port_swap_006
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr16_1.sp
.SUBCKT fully_differential_cascode_pmos Vinn Vbiasn2 Vbiasp Vbiasn1 Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=360n L=1u
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=1.44u L=500n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=480n L=720n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=360n L=500n
MM5 net13 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM7 Voutp1 Vinn net13 net20 PMOS W=720n L=360n
MM6 Voutp2 Vinp net13 net20 PMOS W=360n L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=720n L=500n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 3.3k
RR1 Vbiasp gnd! 22k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=3.84u L=180n
.ENDS
xiota Vinn LG_Vbiasn2 LG_Vbiasp LG_Vbiasn1 Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR16_1 Biasp CR16_1
.end
