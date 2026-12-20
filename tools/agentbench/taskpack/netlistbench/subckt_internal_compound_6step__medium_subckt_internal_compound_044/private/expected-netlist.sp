* medium_subckt_internal_compound_044
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n l=0.00000035
MM2 Voutp Vbiasp vdd! vdd! PMOS W=720n L=1u
M100 net14 Vbiasn gnd! gnd! NMOS w=0.5u l=0.5u
MM3 Voutn Vinp net14 gnd! NMOS w=0.5u L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=250n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=500n
M100 neta neta vdd! vdd! NMOS w=1u l=2.4e-7
I100 Biasn 0 DC 20u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
I100 Vbiasn 0 DC 5e-5
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
