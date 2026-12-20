* medium_subckt_port_swap_062
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_npmos_cr11_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=1.92u L=360n
MM9 net38 net35 gnd! gnd! NMOS W=480n L=180n
MM8 net35 net35 gnd! gnd! NMOS W=480n L=130n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM11 net33 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM10 net38 Vinn net33 net39 PMOS W=720n L=360n
MM7 net35 Vinp net33 net39 PMOS W=480n L=500n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=960n L=130n
MM0 neta neta vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 2.2k
MM1 net9 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=3.84u L=250n
MM2 Vbiasn net9 vdd! vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR11_1 Biasn CR11_1
.end
