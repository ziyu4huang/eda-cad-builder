* medium_subckt_port_swap_003
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_npmos_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasp Vbiasn Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=3.84u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=5.76u L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=360n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 net010 Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=250n
RR0 Vbiasn net010 820
.ENDS
xiota LG_Vbiasp LG_Vbiasn Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
