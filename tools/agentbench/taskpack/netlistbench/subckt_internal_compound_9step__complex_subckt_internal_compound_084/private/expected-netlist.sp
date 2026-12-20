* complex_subckt_internal_compound_084
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr14_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=960n L=250n
MM2 net12 net20 vdd! vdd! PMOS W=720n l=0.00000024
MM9 net9 net12 vdd! vdd! PMOS W=1.92u l=0.0000005
MM5 Voutp net16 vdd! vdd! PMOS W=5.76u L=1u
MM7 net9 net9 gnd! gnd! NMOS W=360n L=720n
MM3 net16 Vinp net15 gnd! NMOS W=720n L=180n
MM0 net12 Vinn net15 gnd! NMOS W=2.88u L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM8 net6 net6 gnd! vdd! NMOS W=5.76u L=1u
MM2 Vbiasn ctrl_38dbfb vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=720n l=0.18u
R100 Vbiasn Biasp 4.7k
M100 Vbiasn vdd! Biasp vdd! PMOS w=2e-6 l=0.35u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS w=1u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
RR0 Vbiasn net010 3.3k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end
