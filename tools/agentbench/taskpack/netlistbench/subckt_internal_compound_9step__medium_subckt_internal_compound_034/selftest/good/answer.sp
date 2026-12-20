* medium_subckt_internal_compound_034
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr3_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! Vbiasp NMOS W=3.84u L=130n
MM9 ctrl_19695b net35 gnd! gnd! NMOS W=480n L=360n
M100 net35 net35 gnd! gnd! NMOS w=0.8u l=0.24u
MM12 net39 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM11 net33 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM10 net38 Vinn net33 net39 PMOS W=5.76u L=500n
MM7 net35 Vinp net33 net39 PMOS W=1.92u L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS w=1e-6 L=360n
M100 Vbiasp net6 gnd! gnd! NMOS w=4u l=2.4e-7
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=130n
M101 Vbiasn Vbiasp vdd! vdd! NMOS w=0.8u l=0.5u
RR0 net15 gnd! 56k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
M100 Vbiasp Vbiasn net15 gnd! PMOS w=0.35u l=0.5u
L100 gnd! vdd! 100n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end
