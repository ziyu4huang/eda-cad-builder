* medium_subckt_internal_compound_020
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr3_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=1u
MM2 net17 net17 vdd! vdd! PMOS W=7.68u L=500n
MM7 net9 Vinn net13 net22 PMOS W=1.44u L=250n
MM6 net15 Vinp net13 net22 PMOS W=5.76u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=5.76u L=130n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=130n
MM8 net15 net15 gnd! gnd! NMOS W=720n L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! Vbiasn NMOS W=1.92u L=500n
MM10 Vbiasp Biasn Vbiasn gnd! NMOS W=2.88u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u l=5e-7
I100 Biasn gnd! DC 5e-5
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
RR0 net15 gnd! 33k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=720n
I100 Vbiasp net15 DC 75u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR3_2 Biasn Vbiasp CR3_2
.end
