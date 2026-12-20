* medium_subckt_port_swap_013
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_cr15_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=360n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM1 Voutp net17 net20 gnd! NMOS W=5.76u L=180n
MM0 net13 net17 net19 gnd! NMOS W=960n L=500n
MM9 net20 net13 gnd! gnd! NMOS W=720n L=720n
MM8 net19 net13 gnd! gnd! NMOS W=480n L=250n
.ENDS
.SUBCKT LG_pnmos Vbiasp Vbiasn Biasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 39k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos LG_Vbiasp LG_Vbiasn Biasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end
