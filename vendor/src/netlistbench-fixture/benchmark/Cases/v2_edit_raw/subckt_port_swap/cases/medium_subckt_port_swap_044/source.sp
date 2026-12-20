* medium_subckt_port_swap_044
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_npmos_cr9_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.44u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=1.92u L=500n
MM7 net9 Vinn net13 net22 PMOS W=2.88u L=500n
MM6 net15 Vinp net13 net22 PMOS W=960n L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 Voutp net9 gnd! gnd! NMOS W=2.88u L=250n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=1u
MM9 net9 net9 gnd! gnd! NMOS W=960n L=250n
MM8 net15 net15 gnd! gnd! NMOS W=1.44u L=360n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=960n L=180n
MM0 neta neta vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 39k
RRF vdd! Vbiasn 680
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=480n L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end
