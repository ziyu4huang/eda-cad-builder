* medium_subckt_internal_compound_035
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=720n l=0.00000024
MM6 Voutn Vinp net12 net16 PMOS W=1.92u L=1u
M100 net12 Vbiasp vdd! vdd! PMOS w=4u l=2.4e-7
MM9 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=1u
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=8u l=2.4e-7
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 vdd! Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u l=0.5u
RR0 Vbiasn net010 1.5k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end
