* complex_subckt_port_swap_077
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=2.88u L=360n
MM6 net13 Vinp net11 net18 PMOS W=960n L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Voutp net17 net20 gnd! NMOS W=360n L=130n
MM0 net13 net17 net19 gnd! NMOS W=360n L=180n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=360n L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasp Vbiasn
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=1.92u L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=5.76u L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=7.68u L=1u
MM5 net15 net15 gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=960n L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos_4 Biasp LG_Vbiasp LG_Vbiasn LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end
