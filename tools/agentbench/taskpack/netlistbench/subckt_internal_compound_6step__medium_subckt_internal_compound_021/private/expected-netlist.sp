* medium_subckt_internal_compound_021
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
MM7 Voutn net9 gnd! gnd! NMOS W=3.84u L=250n
MM3 net20 Vinp net16 gnd! NMOS W=960n L=360n
MM0 net11 Vinn net16 gnd! NMOS W=5.76u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM6 net9 vdd! vdd! vdd! PMOS W=7.68u L=720n
MM5 Voutn net20 vdd! vdd! PMOS W=960n L=500n
MM1 net20 net20 vdd! vdd! PMOS W=2.88u L=720n
MM2 net11 net11 vdd! vdd! PMOS W=360n L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u l=5e-7
M100 Vbiasn net10 vdd! vdd! NMOS w=0.5u l=0.24u
RRF vdd! Vbiasn 22k
RR0 Vbiasn net10 56k
V100 vdd! gnd! DC 0.9
L100 net10 0 47n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end
