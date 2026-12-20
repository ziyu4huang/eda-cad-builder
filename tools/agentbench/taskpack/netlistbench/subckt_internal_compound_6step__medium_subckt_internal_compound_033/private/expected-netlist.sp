* medium_subckt_internal_compound_033
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=250n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=130n
MM5 net11 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1 Voutp net17 net20 gnd! NMOS W=960n L=250n
MM0 net13 net17 net19 gnd! NMOS W=360n L=1u
MM9 net20 net13 gnd! gnd! NMOS W=3.84u L=130n
MM8 net19 net13 gnd! gnd! NMOS W=5.76u L=360n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM8 ctrl_c738a6 Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM10 Vbiasn Biasp ctrl_c738a6 vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=1u
M100 net010 Vbiasn gnd! gnd! NMOS w=0.35u l=0.5u
MM3 Vbiasp ctrl_80ac5f vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! ctrl_a4d2f7 PMOS W=7.68u L=180n
RR0 Vbiasn net010 8.2k
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end
