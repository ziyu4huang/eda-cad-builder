* medium_subckt_internal_compound_062
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=960n L=1u
MM9 net38 net35 gnd! gnd! NMOS W=720n L=180n
MM8 net35 net35 gnd! gnd! NMOS W=480n L=720n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM11 net33 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM10 net38 Vinn net33 net39 PMOS W=960n L=1u
MM7 net35 Vinp net33 net39 PMOS W=960n L=250n
CC2 Voutp net38 0.000000000002
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM10 vdd! Biasn gnd! gnd! NMOS W=480n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 150
RR0 vdd! net7 1.2k
RRF vdd! Vbiasn 560
MM1 net7 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
M100 net7 Vbiasn gnd! 0 NMOS w=0.5u l=2.4e-7
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end
