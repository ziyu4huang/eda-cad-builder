* complex_subckt_port_swap_090
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_npmos_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vinn Vbiasp Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=250n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=7.68u L=720n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM11 net33 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net38 Vinn net33 net39 PMOS W=2.88u L=720n
MM7 net35 Vinp net33 net39 PMOS W=5.76u L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 neta Biasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=720n L=130n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=960n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota Vinn LG_Vbiasp Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end
