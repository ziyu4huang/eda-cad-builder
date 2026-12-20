* medium_subckt_internal_compound_008
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=960n L=180n
MM9 net38 net35 gnd! gnd! NMOS W=720n l=0.5u
MM8 net35 net35 gnd! gnd! NMOS W=960n L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM11 net33 Vbiasp vdd! vdd! PMOS W=360n L=130n
MM10 net38 net35 net33 net39 PMOS W=1.44u L=1u
MM7 net35 Vinp net33 net39 PMOS W=960n l=0.00000024
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS w=0.000002 L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
M100 Vbiasp Vbiasn Vbiasp vdd! PMOS w=0.5u l=0.18u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 180
MM1 net9 Vbiasn gnd! gnd! NMOS W=360n L=180n
M100 Vbiasn Vbiasn gnd! gnd! PMOS w=4u l=0.35u
MM2 Vbiasn net9 vdd! vdd! PMOS W=1.92u L=180n
M101 vdd! gnd! vdd! gnd! NMOS w=4u l=0.35u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
