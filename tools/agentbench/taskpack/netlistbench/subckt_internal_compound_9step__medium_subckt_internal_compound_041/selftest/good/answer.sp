* medium_subckt_internal_compound_041
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=3.84u L=360n
MM9 vdd! net35 gnd! gnd! NMOS W=480n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=720n L=180n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM10 net38 Vinn net33 net39 PMOS W=720n L=500n
CC2 Voutp net38 4e-13
L100 net39 Voutp 47n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n l=0.24u
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=130n
M100 Vbiasp Vbiasn net15 gnd! NMOS w=0.35u l=0.18u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=250n
V100 net014 0 DC 1.2
R100 net15 Vbiasn 1k
L100 net15 0 47n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end
