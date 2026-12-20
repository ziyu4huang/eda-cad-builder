* medium_subckt_port_swap_010
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr2_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vinn Vbiasp Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=480n L=250n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Voutp net17 net20 gnd! NMOS W=720n L=1u
MM0 net13 net17 net19 gnd! NMOS W=960n L=500n
MM9 net20 net13 gnd! gnd! NMOS W=5.76u L=250n
MM8 net19 net13 gnd! gnd! NMOS W=360n L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 22k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.92u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 net12 Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS
xiota Vinn LG_Vbiasp Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
