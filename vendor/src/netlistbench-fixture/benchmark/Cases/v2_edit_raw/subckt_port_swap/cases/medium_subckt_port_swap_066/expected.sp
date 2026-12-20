* medium_subckt_port_swap_066
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Voutp Vinp Vinn
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=500n
MM6 net13 Vinp net11 net18 PMOS W=960n L=130n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Voutp net17 net20 gnd! NMOS W=2.88u L=720n
MM0 net13 net17 net19 gnd! NMOS W=480n L=1u
MM9 net20 net13 gnd! gnd! NMOS W=960n L=180n
MM8 net19 net13 gnd! gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
xiota LG_Vbiasp Voutp Vinp Vinn single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
