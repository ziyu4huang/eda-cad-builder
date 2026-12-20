* medium_subckt_internal_compound_027
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=1u
MM9 net9 net12 vdd! vdd! PMOS W=3.84u L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM3 net16 Vinp net15 gnd! NMOS W=5.76u L=360n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=180n
I100 Vinp gnd! DC 5e-5
C100 net12 Vinp 3p
R100 Vinp net12 2e4
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
M100 Vbiasp Biasn gnd! gnd! NMOS w=4u l=0.24u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasn Vbiasn Vbiasn gnd! NMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
M100 Vbiasn Vbiasp vdd! vdd! PMOS w=1u l=2.4e-7
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
