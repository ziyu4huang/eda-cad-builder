* medium_subckt_internal_compound_047
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr7_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=180n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=250n
MM5 net11 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM1 Voutp net17 net20 gnd! NMOS W=2.88u L=500n
MM0 net13 net17 net19 gnd! NMOS W=5.76u L=180n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 neta Biasn gnd! gnd! NMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=250n
MM0 neta neta vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 47k
RR0 vdd! net7 180
RRF vdd! Vbiasn 56k
MM1 net7 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end
