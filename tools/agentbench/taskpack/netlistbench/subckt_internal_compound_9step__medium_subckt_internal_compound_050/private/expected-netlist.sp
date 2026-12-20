* medium_subckt_internal_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
M100 Voutn Vinp net12 net16 NMOS w=0.35u l=0.24u
MM5 net12 Vbiasp vdd! vdd! PMOS w=4e-6 L=1u
I100 vdd! net12 DC 20u
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn ctrl_d4ff86 gnd! NMOS W=720n L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=720n L=720n
M100 Vbiasn vdd! Vbiasp vdd! PMOS w=2e-6 l=0.18u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 2e+4
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=1u
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
