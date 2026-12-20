* medium_subckt_port_swap_067
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_cr3_2.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=3.84u L=250n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=5.76u L=130n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=2.88u L=500n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=1.44u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM7 Voutp1 Vinn net13 net20 PMOS W=2.88u L=720n
MM6 Voutp2 Vinp net13 net20 PMOS W=360n L=250n
.ENDS
.SUBCKT LG_load_biasn Biasp Vbiasn2 Vbiasn1
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=7.68u L=180n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=2.88u L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
RR0 net15 gnd! 6.8k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=360n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn LG_Vbiasn2 LG_Vbiasn1 Biasp LG_load_biasn
xibCR3_2 Biasn Biasp CR3_2
.end
