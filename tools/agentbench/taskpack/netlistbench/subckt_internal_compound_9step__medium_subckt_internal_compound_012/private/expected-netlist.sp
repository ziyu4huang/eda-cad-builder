* medium_subckt_internal_compound_012
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_4_cr3_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=1.44u L=130n
MM0 net11 Vinn net13 gnd! NMOS W=480n L=360n
MM4 net13 Vbiasn gnd! gnd! NMOS W=1.44u l=0.00000018
MM6 net11 net18 net19 vdd! PMOS W=960n L=180n
MM5 Voutp net18 net20 vdd! PMOS W=7.68u L=250n
MM1 net20 net11 vdd! vdd! PMOS W=720n L=1u
MM2 net19 net11 vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 Vbiasp gnd! gnd! gnd! NMOS W=7.68u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM10 net6 Biasp vdd! ctrl_250f7d PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=0.000002 L=180n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=0.35u l=0.35u
RR0 net15 gnd! 1e+4
MM2 Vbiasp Vbiasp net15 gnd! NMOS W=2.88u L=360n
V100 Vbiasp gnd! DC 0.9
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end
