* medium_subckt_internal_compound_063
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_npmos_cr2_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=360n
MM9 net38 net35 gnd! gnd! NMOS W=960n L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM10 net38 Vinn net33 net39 PMOS W=2.88u L=250n
MM7 net35 Vinp net33 net39 PMOS W=3.84u L=720n
CC2 Voutp net38 1p
I100 net39 gnd! DC 20u
R100 Vinp net39 17
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=720n l=0.00000018
M101 Vbiasn Vbiasn gnd! gnd! NMOS w=8u l=0.5u
MM10 neta Biasn gnd! gnd! NMOS W=720n L=500n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=8u l=0.24u
MM0 neta neta ctrl_fbfece vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 470
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=2.88u L=180n
MM0 net12 Vbiasp gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
