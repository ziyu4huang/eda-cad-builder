* medium_subckt_internal_compound_032
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr14_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
M102 net16 net20 vdd! vdd! NMOS w=2e-6 l=0.5u
MM2 net12 net20 vdd! vdd! PMOS W=2.88u L=130n
MM9 net9 net12 gnd! vdd! PMOS W=1.44u L=360n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=250n
M100 net16 Vinp net15 gnd! PMOS w=0.8u l=0.18u
MM0 net12 Vinn net15 gnd! NMOS W=720n L=250n
M101 net15 Vbiasn gnd! gnd! NMOS w=0.5u l=0.35u
MM6 Voutp net9 gnd! gnd! NMOS W=960n L=360n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=180n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=0.35u l=2.4e-7
RR0 Vbiasn net010 5.6k
L100 net010 gnd! 1n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end
