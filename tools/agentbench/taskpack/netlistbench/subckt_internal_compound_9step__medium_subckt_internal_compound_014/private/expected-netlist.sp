* medium_subckt_internal_compound_014
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS w=1u L=180n
M100 Voutp Vbiasp vdd! vdd! PMOS w=0.8u l=0.5u
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM0 Voutp Vinn net14 gnd! NMOS w=1u L=130n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Biasp gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 68k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS w=4e-6 L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u l=0.24u
M100 Vbiasn Vbiasp Vbiasp vdd! PMOS w=2e-6 l=2.4e-7
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
