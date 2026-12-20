* medium_subckt_internal_compound_014
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 ctrl_104e96 Vinp net14 gnd! NMOS W=7.68u L=1u
MM0 Voutp Vinn net14 gnd! NMOS w=0.000004 L=130n
C100 gnd! Vbiasn 100p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 68k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
