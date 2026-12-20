* medium_subckt_internal_compound_013
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
M101 Voutp net38 gnd! gnd! NMOS w=2e-6 l=2.4e-7
MM9 net38 net35 gnd! gnd! NMOS W=960n L=130n
MM8 net35 net35 gnd! gnd! NMOS W=2.88u L=130n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM10 net38 ctrl_ffac8d net33 net39 PMOS W=2.88u L=360n
M100 net35 Vinp net33 net39 NMOS w=4u l=0.5u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Biasn gnd! gnd! NMOS W=1.92u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=130n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=0.35u l=0.35u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n l=0.00000024
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 ctrl_fe7c44 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
V100 vdd! net15 DC 0.9
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end
