* medium_subckt_port_swap_061
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasp Vbiasn
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=1u
MM0 neta neta vdd! vdd! PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=7.68u L=500n
MM4 net15 net014 gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasp LG_Vbiasn LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end
