* medium_subckt_internal_compound_041
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=3.84u L=360n
MM9 net38 net35 gnd! gnd! NMOS W=480n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=720n L=180n
MM12 Voutp 0 vdd! vdd! PMOS W=7.68u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM10 net38 Vinn net33 net39 PMOS W=720n L=500n
MM7 net35 Vinp net33 net39 PMOS W=1.92u L=720n
CC2 Voutp net38 1p
M100 Vinp net39 net38 vdd! PMOS w=2e-6 l=2.4e-7
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
M100 Vbiasp Vbiasn gnd! gnd! PMOS w=0.5u l=2.4e-7
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=250n
M100 net15 vdd! Vbiasn vdd! PMOS w=1u l=0.18u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end
