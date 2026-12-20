* complex_subckt_port_swap_092
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_npmos_cr14_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=720n L=720n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=180n
MM9 net9 net12 vdd! vdd! PMOS W=960n L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=960n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=360n L=1u
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM6 Voutp net9 gnd! gnd! NMOS W=1.92u L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=720n L=130n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasp Vbiasn
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
RR0 Vbiasn net010 39k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Vbiasp Biasn CR14_2
.end
