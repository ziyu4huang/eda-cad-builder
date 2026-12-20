* medium_subckt_internal_compound_032
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr14_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=360n L=500n
MM2 net12 net20 vdd! vdd! PMOS W=2.88u L=130n
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=5.76u L=180n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=250n
MM3 net16 Vinp net15 gnd! NMOS W=1.44u L=360n
MM0 net12 Vinn net15 gnd! NMOS W=720n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM6 Voutp net9 gnd! gnd! NMOS W=960n L=360n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn gnd! gnd! gnd! NMOS W=3.84u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
C100 Vbiasn net010 1p
R100 vdd! Vbiasn 1k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end
