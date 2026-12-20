* medium_subckt_internal_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=720n L=360n
MM6 Voutn Vinp net12 net16 PMOS W=3.84u L=250n
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=960n L=500n
I100 Vinn Vbiasn DC 5e-5
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS w=0.000004 L=180n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=0.35u l=2.4e-7
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 12k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n l=3.5e-7
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
