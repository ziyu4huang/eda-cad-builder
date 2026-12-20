* medium_subckt_port_swap_005
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr12_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Voutp Vinp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=360n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=720n
MM5 net11 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Voutp net17 net20 gnd! NMOS W=1.44u L=360n
MM0 net13 net17 net19 gnd! NMOS W=2.88u L=1u
MM9 net20 net13 gnd! gnd! NMOS W=1.92u L=180n
MM8 net19 net13 gnd! gnd! NMOS W=960n L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasn net10 vdd! vdd! PMOS W=720n L=1u
RRF vdd! Vbiasn 1.8k
RR0 vdd! net10 12k
.ENDS
xiota LG_Vbiasp Vinn Voutp Vinp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR12_1 Biasn CR12_1
.end
