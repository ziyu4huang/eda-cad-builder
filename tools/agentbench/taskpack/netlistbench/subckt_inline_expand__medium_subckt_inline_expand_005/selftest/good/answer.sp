* medium_subckt_inline_expand_005
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=130n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
RR0_sub1 Biasn gnd! 68k
MM2_sub1 Biasp net12 Biasn gnd! NMOS W=720n L=360n
MM0_sub1 net12 Biasn gnd! gnd! NMOS W=7.68u L=180n
MM3_sub1 Biasp Biasp vdd! vdd! PMOS W=7.68u L=500n
MM1_sub1 net12 Biasp vdd! vdd! PMOS W=360n L=180n
.end
