* medium_subckt_port_swap_031
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr7_1.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Voutp Vinp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=130n
MM0 net11 Vinn net13 gnd! NMOS W=480n L=180n
MM4 net13 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM6 net11 net18 net19 vdd! PMOS W=720n L=360n
MM5 Voutp net18 net20 vdd! PMOS W=1.92u L=720n
MM1 net20 net11 vdd! vdd! PMOS W=720n L=500n
MM2 net19 net11 vdd! vdd! PMOS W=960n L=130n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=180n
MM0 neta neta vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 330
RR0 vdd! net7 1k
RRF vdd! Vbiasn 470
MM1 net7 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn Vinn Voutp Vinp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end
