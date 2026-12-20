* medium_subckt_internal_compound_028
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=360n L=500n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=500n
MM7 Voutp Vinn net10 net14 PMOS W=3.84u L=180n
MM6 net12 Vinp net10 net14 PMOS W=960n L=130n
MM5 net10 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
M100 Vbiasp Vbiasn gnd! gnd! NMOS w=8u l=0.5u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=2u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u l=0.00000035
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=180n
RR0 net15 gnd! 220
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n l=0.0000005
MM2 Vbiasp ctrl_25e715 net15 gnd! NMOS W=360n L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end
