* medium_subckt_internal_compound_025
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_cr5_2.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM4 net11 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
M100 net13 Vbiasp2 net016 vdd! PMOS w=0.5u l=0.5u
M101 Voutp Vbiasp2 net014 vdd! NMOS w=0.8u l=2.4e-7
MM1 net014 net13 vdd! vdd! PMOS W=5.76u l=0.18u
C100 gnd! net014 2e-12
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! Biasn NMOS W=5.76u L=500n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=480n L=500n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=360n L=500n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS w=5e-7 L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR5_2 Biasn Vbiasp CR5_2
.end
