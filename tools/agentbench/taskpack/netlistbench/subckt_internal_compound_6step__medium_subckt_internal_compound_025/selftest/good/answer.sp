* medium_subckt_internal_compound_025
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_cr5_2.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=2.88u L=250n
MM0 net13 Vinn net11 gnd! NMOS W=1.44u L=250n
MM4 net11 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM6 net13 Vbiasp2 net016 vdd! PMOS W=2.88u L=180n
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=3.84u L=130n
MM1 net014 net13 vdd! vdd! PMOS W=5.76u L=720n
MM2 net016 net13 vdd! vdd! PMOS w=1e-6 L=250n
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=5.76u L=500n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=480n L=500n
M100 Vbiasp1 Vbiasp1 vdd! vdd! PMOS w=0.8u l=0.24u
C100 Vbiasp1 Vbiasp2 3p
M101 Vbiasp1 Biasn vdd! vdd! PMOS w=4u l=0.35u
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=360n L=500n
M100 net15 net014 gnd! gnd! NMOS w=0.5u l=0.35u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
C100 Vbiasn Vbiasp 3p
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR5_2 Biasn Vbiasp CR5_2
.end
