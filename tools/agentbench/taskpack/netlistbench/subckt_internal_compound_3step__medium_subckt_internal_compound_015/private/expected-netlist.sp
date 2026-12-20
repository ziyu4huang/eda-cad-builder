* medium_subckt_internal_compound_015
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=1.92u L=500n
MM2 net12 net20 vdd! vdd! PMOS W=1.44u L=250n
MM9 net9 net12 vdd! vdd! PMOS W=360n L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=7.68u L=500n
MM7 net9 net9 gnd! gnd! NMOS W=360n L=720n
MM3 net16 Vinp net15 gnd! NMOS W=360n L=250n
MM0 net12 Vinn net15 gnd! NMOS W=1.44u L=130n
MM4 Vinn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=7.68u L=500n
M100 net15 gnd! net15 vdd! PMOS w=1u l=2.4e-7
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! PMOS w=4u l=0.35u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM1 net10 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=2.88u L=180n
RRF vdd! Vbiasn 27k
RR0 vdd! net10 150
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end
