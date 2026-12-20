* medium_subckt_internal_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr6_3.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.44u L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS w=5e-7 L=180n
MM0 Vbiasp ctrl_c9b41a gnd! gnd! NMOS W=3.84u L=180n
M100 net6 net6 gnd! gnd! NMOS w=0.8u l=0.18u
MM3 Vbiasp Vbiasp vdd! Vbiasn PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u l=0.00000018
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=960n L=130n
MM5 net15 net15 gnd! gnd! NMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS w=0.5u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
V100 Vbiasn2 0 DC 1.2
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end
