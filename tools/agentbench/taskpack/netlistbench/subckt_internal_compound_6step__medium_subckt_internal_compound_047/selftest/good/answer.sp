* medium_subckt_internal_compound_047
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr7_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=250n
M100 net11 Vbiasp vdd! vdd! NMOS w=8u l=2.4e-7
MM1 Voutp net17 net20 gnd! NMOS W=2.88u L=500n
MM0 net13 net17 net19 gnd! NMOS W=5.76u L=180n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
M100 Vbiasp Vbiasn gnd! gnd! PMOS w=0.5u l=0.24u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u l=0.00000035
MM10 neta Biasn gnd! gnd! NMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=250n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 47k
RR0 vdd! net7 180
RRF vdd! Vbiasn 56k
MM1 ctrl_74f790 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end
