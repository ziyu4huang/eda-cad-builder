* medium_subckt_internal_compound_063
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_npmos_cr2_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=360n
MM9 net38 net35 gnd! gnd! NMOS W=960n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=720n L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM10 net38 Vinn net33 net39 PMOS W=2.88u L=250n
CC2 Voutp net38 1p
L100 Vbiasp net33 100n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM10 neta Biasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 vdd! neta vdd! vdd! PMOS W=2.88u L=360n
MM0 neta neta vdd! vdd! PMOS W=5.76u L=250n
L100 gnd! neta 100n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
V100 Vbiasn gnd! 0.6
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=2.88u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=130n
M100 Vbiasp Vbiasp vdd! gnd! NMOS w=2e-6 l=0.18u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
