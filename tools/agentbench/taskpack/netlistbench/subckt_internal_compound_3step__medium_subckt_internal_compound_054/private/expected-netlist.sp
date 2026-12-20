* medium_subckt_internal_compound_054
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM10 neta Biasn gnd! neta NMOS W=3.84u L=1u
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=8u l=0.24u
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=250n
MM0 neta neta vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 390
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=360n
M100 vdd! gnd! net12 0 NMOS w=2e-6 l=0.35u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
