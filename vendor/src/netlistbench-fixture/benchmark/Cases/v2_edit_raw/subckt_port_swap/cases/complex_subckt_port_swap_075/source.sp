* complex_subckt_port_swap_075
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_cr4_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=1.92u L=180n
MM0 net11 Vinn net13 gnd! NMOS W=720n L=360n
MM4 net13 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM6 net11 net18 net19 vdd! PMOS W=7.68u L=180n
MM5 Voutp net18 net20 vdd! PMOS W=7.68u L=500n
MM1 net20 net11 vdd! vdd! PMOS W=5.76u L=500n
MM2 net19 net11 vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=5.76u L=720n
MM8 net025 net010 net023 gnd! NMOS W=480n L=180n
MM9 net024 net024 net023 gnd! NMOS W=1.92u L=1u
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=180n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end
