* medium_subckt_internal_compound_040
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_cr2_2.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=2.88u L=720n
MM0 net13 Vinn net11 gnd! NMOS W=3.84u L=500n
MM6 net13 Vbiasp2 net016 vdd! PMOS W=5.76u L=130n
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=2.88u L=250n
MM1 net014 net13 vdd! vdd! PMOS W=1.92u L=360n
MM2 net016 net13 vdd! vdd! PMOS W=2.88u L=720n
R100 Vinp net13 17
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=5.76u L=1u
MM3 Vbiasp1 Vbiasp1 vdd! ctrl_3f98fc PMOS W=3.84u L=720n
V100 Vbiasp2 Vbiasp1 DC 0.6
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 56k
MM2 Vbiasp net12 Vbiasn gnd! NMOS w=5e-7 L=1u
M100 net12 Vbiasn gnd! gnd! NMOS w=2e-6 l=0.35u
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
