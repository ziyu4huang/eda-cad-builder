* complex_subckt_internal_compound_079
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_4_cr5_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
M100 Voutp Vinp net13 gnd! NMOS w=0.8u l=0.5u
MM0 net11 Vinn net13 gnd! NMOS w=1u L=500n
MM4 net13 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM6 net11 net18 net19 vdd! PMOS W=1.44u L=720n
MM5 Voutp net18 net20 vdd! PMOS W=960n L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.92u L=250n
MM2 net19 net11 vdd! vdd! PMOS W=2.88u L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=720n
MM4 net15 net014 gnd! gnd! NMOS W=480n L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
M100 net014 net014 net014 0 NMOS w=2e-6 l=0.18u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end
