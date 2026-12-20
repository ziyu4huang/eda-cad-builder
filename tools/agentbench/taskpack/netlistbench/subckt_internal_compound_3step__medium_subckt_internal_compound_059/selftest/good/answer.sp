* medium_subckt_internal_compound_059
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=480n L=500n
MM6 net13 Vinp net11 net18 PMOS W=7.68u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Voutp net17 net20 gnd! NMOS W=1.44u L=130n
MM0 net13 net17 net19 gnd! NMOS W=480n L=360n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=130n
MM8 net19 net13 gnd! gnd! NMOS W=720n L=250n
M100 Voutp Voutp Voutp gnd! NMOS w=2e-6 l=0.35u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS w=1u L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR0 vdd! net7 82k
RRF vdd! Vbiasn 1.5k
MM1 net7 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end
