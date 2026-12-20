* medium_subckt_internal_compound_022
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr1_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=480n L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=720n L=1u
MM3 net20 Vinp net16 gnd! NMOS w=2u L=180n
MM0 net11 Vinn net16 gnd! NMOS W=720n L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n l=3.5e-7
MM6 net9 vdd! vdd! vdd! PMOS W=1.44u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=180n
MM1 net20 net20 vdd! vdd! PMOS W=5.76u l=0.5u
MM2 net11 net11 vdd! vdd! PMOS w=0.0000005 L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 Biasn Biasn gnd! gnd! NMOS W=1.44u L=1u
M100 Vbiasn Vbiasp vdd! vdd! PMOS w=0.35u l=2.4e-7
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR1_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
R100 vdd! Vbiasn 2e4
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end
