* medium_subckt_internal_compound_010
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=360n L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=5.76u L=500n
MM3 net20 Vinp net16 gnd! NMOS W=360n L=720n
MM0 net11 Vinn net16 gnd! NMOS W=7.68u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM6 net9 net11 vdd! vdd! PMOS W=720n L=720n
MM5 Voutn net20 vdd! vdd! PMOS W=5.76u L=130n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=130n
MM2 net11 net11 vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM0 Vbiasp Biasn vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 1.8k
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 net9 net9 vdd! vdd! PMOS W=7.68u L=250n
M100 Vbiasn net9 vdd! vdd! PMOS w=8u l=0.5u
V100 gnd! 0 DC 1.2
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
