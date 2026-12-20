* medium_subckt_port_swap_018
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr9_1.sp
.SUBCKT single_ended Vinp Vinn Vbiasn Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=360n
MM0 Vbiasp Vinn net16 gnd! NMOS W=480n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM10 neta Biasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=130n
MM0 neta neta vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 150
RRF vdd! Vbiasn 1.2k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=360n
.ENDS
xiota Vinp Vinn LG_Vbiasn Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end
