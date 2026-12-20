* complex_subckt_port_swap_095
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=130n
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=250n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=5.76u L=250n
MM8 net025 net010 net023 gnd! NMOS W=480n L=180n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=500n
MM7 net010 net010 net025 gnd! NMOS W=960n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end
