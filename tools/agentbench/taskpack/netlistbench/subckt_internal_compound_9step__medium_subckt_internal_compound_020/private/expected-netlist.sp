* medium_subckt_internal_compound_020
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr3_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM2 net17 net17 vdd! vdd! PMOS W=7.68u L=500n
MM7 net9 Vinn net13 net22 PMOS W=1.44u L=250n
MM6 ctrl_e4303d Vinp net13 net22 PMOS W=5.76u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=1u
M101 net17 net15 gnd! gnd! NMOS w=2e-6 l=0.5u
MM9 net9 net9 gnd! gnd! NMOS W=360n L=130n
MM8 net15 net15 gnd! gnd! NMOS w=0.000002 L=500n
M100 Vinn Vinp gnd! vdd! PMOS w=0.5u l=0.35u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=0.8u l=2.4e-7
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
M101 Biasn gnd! Vbiasp vdd! PMOS w=0.5u l=2.4e-7
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=8u l=0.24u
RR0 net15 gnd! 33k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS w=4u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR3_2 Biasn Vbiasp CR3_2
.end
