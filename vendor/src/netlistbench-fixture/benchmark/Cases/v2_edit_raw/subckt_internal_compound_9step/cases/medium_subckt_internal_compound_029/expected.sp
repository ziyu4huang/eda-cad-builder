* medium_subckt_internal_compound_029
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr2_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp ctrl_fd0891 gnd! NMOS W=360n L=1u
MM0 Vinn Vinn net16 gnd! NMOS W=7.68u L=180n
MM1 Voutp Vbiasp vdd! vdd! PMOS w=0.5u L=130n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=0.5u l=0.24u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasp net6 vdd! PMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp net6 vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 5.6k
M100 Vbiasp net12 Vbiasn gnd! NMOS w=1u l=0.24u
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1 net12 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
