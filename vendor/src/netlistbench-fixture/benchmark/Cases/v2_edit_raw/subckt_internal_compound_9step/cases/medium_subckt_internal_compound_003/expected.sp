* medium_subckt_internal_compound_003
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr2_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Voutp net12 net16 PMOS W=5.76u L=360n
MM6 Voutn Vinp net12 net16 PMOS W=360n l=0.24u
M101 net12 Vbiasp vdd! vdd! PMOS w=0.8u l=0.18u
MM9 Voutp Vbiasn gnd! Vbiasn NMOS W=360n L=500n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
M100 vdd! Vbiasn Vbiasn gnd! NMOS w=2e-6 l=2.4e-7
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=1u
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=4u l=0.18u
R100 vdd! 0 17
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 1.5k
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! gnd! PMOS W=2.88u L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
