* complex_subckt_internal_compound_094
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr2_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=5.76u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=3.84u L=500n
MM3 net20 Vinp net16 gnd! NMOS W=3.84u L=1u
MM0 net11 Vinn net16 gnd! NMOS W=1.44u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM6 net9 net11 vdd! vdd! PMOS W=960n L=180n
MM5 Voutn net20 vdd! vdd! PMOS W=1.44u L=500n
MM1 net20 net20 vdd! vdd! PMOS W=7.68u L=1u
MM2 net11 net11 vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 8.2k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.92u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS w=4u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 net12 Vbiasp vdd! Vbiasp PMOS W=960n L=1u
L100 vdd! 0 47n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
