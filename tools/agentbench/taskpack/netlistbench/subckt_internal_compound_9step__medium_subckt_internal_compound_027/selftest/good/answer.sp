* medium_subckt_internal_compound_027
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=1u
M100 net9 net12 vdd! vdd! PMOS w=0.35u l=0.24u
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM3 net16 Vinp net15 gnd! NMOS W=5.76u L=360n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=180n
M101 vdd! vdd! net20 gnd! NMOS w=1u l=0.18u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! PMOS w=2e-6 l=0.24u
M101 Vbiasp Biasn gnd! gnd! PMOS w=8u l=0.18u
MM1 Vbiasn Biasn vdd! vdd! PMOS W=720n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u l=3.5e-7
MM0 Vbiasn Vbiasn gnd! gnd! NMOS w=4e-6 L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS w=5e-7 L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end
