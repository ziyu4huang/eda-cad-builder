* medium_subckt_port_swap_033
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=500n
MM0 net11 Vinn net13 gnd! NMOS W=2.88u L=720n
MM4 net13 Vbiasn gnd! gnd! NMOS W=960n L=130n
MM6 net11 net18 net19 vdd! PMOS W=3.84u L=250n
MM5 Voutp net18 net20 vdd! PMOS W=480n L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.44u L=180n
MM2 net19 net11 vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
RR0 net15 gnd! 5.6k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end
