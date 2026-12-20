* complex_subckt_internal_compound_082
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_nmos_l1_cr4_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=480n L=500n
MM7 Voutn net9 gnd! gnd! NMOS W=7.68u L=1u
MM3 net20 Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 net11 Vinn net16 gnd! NMOS W=3.84u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 net9 net11 vdd! vdd! PMOS W=5.76u L=360n
MM5 Voutn net20 vdd! vdd! PMOS W=5.76u L=1u
MM1 net20 net20 vdd! vdd! PMOS W=960n L=360n
MM2 net11 net11 vdd! vdd! PMOS W=5.76u L=180n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=180n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=500n
MM9 net024 net024 net023 gnd! NMOS W=2.88u L=130n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=960n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
