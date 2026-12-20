* medium_subckt_internal_compound_010
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! vdd! NMOS W=360n L=720n
MM7 Voutn net9 gnd! Vinp NMOS W=5.76u L=500n
MM3 net20 Vinp net16 gnd! NMOS W=360n L=720n
MM0 net11 Vinn net16 gnd! NMOS W=7.68u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM6 net9 net11 vdd! vdd! PMOS W=720n L=720n
MM5 0 net20 vdd! vdd! PMOS W=5.76u L=130n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=130n
MM2 net11 net11 vdd! vdd! PMOS W=3.84u L=360n
M100 net20 Voutn net11 vdd! PMOS w=4u l=0.18u
C100 net11 net9 2e-12
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Biasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM10 Biasn Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=0.5u l=0.5u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 1.8k
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 net9 net9 vdd! vdd! PMOS W=7.68u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end
