* medium_subckt_internal_compound_021
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
M100 Voutn net9 gnd! gnd! PMOS w=0.5u l=0.24u
M102 net11 Vinn net16 gnd! NMOS w=2e-6 l=0.5u
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
M103 net9 net11 vdd! vdd! NMOS w=0.8u l=0.24u
M101 Voutn net20 vdd! vdd! PMOS w=4u l=2.4e-7
MM1 net20 net20 vdd! vdd! PMOS W=2.88u L=720n
MM2 net11 net11 vdd! vdd! PMOS W=360n L=500n
I100 Vinn 0 DC 5e-5
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u l=2.4e-7
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn Vbiasn gnd! NMOS W=5.76u L=1u
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=2.88u L=360n
RRF vdd! Vbiasn 22k
RR0 gnd! net10 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end
