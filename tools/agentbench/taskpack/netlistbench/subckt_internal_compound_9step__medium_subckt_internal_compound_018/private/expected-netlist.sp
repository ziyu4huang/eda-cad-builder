* medium_subckt_internal_compound_018
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=500n
I100 Vbiasn 0 DC 20u
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=1u
M102 net6 net6 gnd! gnd! PMOS w=0.5u l=0.18u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
M101 net6 Biasp vdd! vdd! NMOS w=1u l=2.4e-7
V100 Vbiasn Biasp DC 1.8
M100 net6 gnd! Biasp 0 NMOS w=2e-6 l=0.18u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u l=3.5e-7
MM0 Vbiasn Vbiasn gnd! gnd! NMOS w=2e-6 L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end
