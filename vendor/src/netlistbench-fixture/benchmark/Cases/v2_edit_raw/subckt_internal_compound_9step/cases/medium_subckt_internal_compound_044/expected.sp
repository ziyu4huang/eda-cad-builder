* medium_subckt_internal_compound_044
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! Vbiasn PMOS W=360n L=130n
MM2 Voutp Vbiasp Voutp vdd! PMOS W=720n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=130n
M100 Voutp Vinn net14 gnd! NMOS w=1u l=0.18u
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
M100 neta Biasn gnd! gnd! NMOS w=8u l=0.18u
MM3 ctrl_0931b2 Vbiasp vdd! vdd! PMOS W=5.76u L=130n
M101 Vbiasn neta vdd! vdd! NMOS w=8u l=0.24u
MM0 neta neta vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n l=1.8e-7
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u l=0.00000024
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
