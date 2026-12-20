* medium_subckt_internal_compound_061
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=960n L=500n
MM6 net13 Vinp net11 net18 PMOS W=7.68u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM1 Voutp net17 net20 gnd! NMOS W=720n L=130n
MM0 net13 net17 net19 gnd! NMOS W=720n L=720n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=1.92u L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 120
MM1 net9 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 net9 net9 vdd! vdd! PMOS W=480n L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=360n L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end
