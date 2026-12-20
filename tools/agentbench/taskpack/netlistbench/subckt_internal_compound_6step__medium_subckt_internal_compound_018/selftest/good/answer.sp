* medium_subckt_internal_compound_018
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=500n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u l=0.00000018
MM8 net6 net6 gnd! gnd! NMOS W=7.68u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
M100 Vbiasp Vbiasn gnd! gnd! NMOS w=0.35u l=0.5u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=0.5u L=720n
MM1 Vbiasn Vbiasn vdd! vdd! PMOS W=720n L=130n
M101 Vbiasp Vbiasp gnd! gnd! NMOS w=4u l=0.18u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end
