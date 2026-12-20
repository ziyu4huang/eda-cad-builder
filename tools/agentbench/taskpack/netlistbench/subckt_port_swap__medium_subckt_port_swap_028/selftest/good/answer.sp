* medium_subckt_port_swap_028
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr9_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Voutn Vinp Vinn
MM8 net9 net9 gnd! gnd! NMOS W=1.92u L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=1.92u L=500n
MM3 net20 Vinp net16 gnd! NMOS W=480n L=180n
MM0 net11 Vinn net16 gnd! NMOS W=480n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM6 net9 net11 vdd! vdd! PMOS W=5.76u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=3.84u L=250n
MM1 net20 net20 vdd! vdd! PMOS W=360n L=720n
MM2 net11 net11 vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 2.7k
RRF vdd! Vbiasn 270
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Voutn Vinp Vinn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR9_1 Biasn CR9_1
.end
