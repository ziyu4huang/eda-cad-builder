* medium_subckt_internal_compound_012
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_4_cr3_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=1.44u L=130n
MM0 net11 Vinn net13 gnd! NMOS W=480n L=360n
MM4 net13 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM6 net11 net18 net19 vdd! PMOS W=960n L=180n
MM5 Voutp net18 net20 net20 PMOS W=7.68u L=250n
MM1 net20 net11 vdd! vdd! PMOS W=720n L=1u
MM2 net19 net11 vdd! vdd! PMOS W=1.44u L=720n
V100 net18 gnd! DC 1.8
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=8u l=2.4e-7
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
RR0 net15 gnd! 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end
