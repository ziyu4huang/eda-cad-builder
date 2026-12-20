* medium_subckt_port_swap_034
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr12_1.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=480n L=1u
MM0 net11 Vinn net13 gnd! NMOS W=480n L=130n
MM4 net13 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM6 net11 net18 net19 vdd! PMOS W=2.88u L=250n
MM5 Voutp net18 net20 vdd! PMOS W=5.76u L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.44u L=1u
MM2 net19 net11 vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=360n
MM0 neta neta vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=2.88u L=360n
RRF vdd! Vbiasn 390
RR0 vdd! net10 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
