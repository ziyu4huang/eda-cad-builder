* complex_subckt_internal_compound_097
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_nmos_l1_cr4_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 Vinp vdd! vdd! PMOS W=480n L=360n
MM2 net12 net20 vdd! vdd! PMOS W=960n L=250n
MM9 net9 net12 vdd! vdd! PMOS W=3.84u L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=3.84u L=360n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=480n L=360n
MM0 net12 Vinn net15 gnd! NMOS W=960n L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutp net9 gnd! gnd! NMOS W=5.76u L=250n
C100 Voutp Vbiasn 100p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=1u l=0.5u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.92u L=250n
MM8 net025 net010 net023 gnd! NMOS W=2.88u L=720n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=720n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=960n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
