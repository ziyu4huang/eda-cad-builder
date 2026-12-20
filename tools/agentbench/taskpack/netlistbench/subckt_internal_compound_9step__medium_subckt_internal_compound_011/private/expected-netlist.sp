* medium_subckt_internal_compound_011
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=960n L=500n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=500n
MM7 Voutp net10 net10 net14 PMOS W=960n L=180n
M100 net12 Vinp net10 net14 PMOS w=4u l=2.4e-7
MM5 net10 Vbiasp vdd! vdd! PMOS W=360n L=360n
R100 Voutp gnd! 10k
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Vbiasp gnd! gnd! NMOS W=1.44u L=1u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 180
MM1 net9 Vbiasn gnd! vdd! NMOS W=960n L=1u
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=4u l=0.35u
MM3 net9 net9 vdd! ctrl_c8d1b1 PMOS W=360n L=720n
MM2 Vbiasn gnd! vdd! vdd! PMOS W=2.88u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end
