* medium_subckt_internal_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr6_3.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.44u L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=2.88u l=0.00000035
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=180n
MM8 net6 net6 gnd! gnd! NMOS w=1e-6 L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
M100 Vbiasp Biasp Vbiasp gnd! NMOS w=2e-6 l=0.18u
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=960n L=130n
MM5 net15 net15 gnd! gnd! NMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
M100 Vbiasp Vbiasn2 vdd! vdd! PMOS w=0.5u l=0.18u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end
