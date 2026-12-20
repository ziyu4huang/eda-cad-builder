* medium_subckt_port_swap_025
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr9_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=360n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasp Vbiasn
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=130n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 68k
RRF vdd! Vbiasn 1.8k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=960n L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasp LG_Vbiasn LG_npmos
xibCR9_1 Biasn CR9_1
.end
