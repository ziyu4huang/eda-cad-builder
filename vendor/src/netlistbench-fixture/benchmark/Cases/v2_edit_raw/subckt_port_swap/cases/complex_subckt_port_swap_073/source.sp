* complex_subckt_port_swap_073
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr2_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=1.44u L=720n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=720n L=360n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=720n L=500n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=360n L=500n
MM2 net37 net12 vdd! vdd! PMOS W=2.88u L=360n
MM1 net36 net23 vdd! vdd! PMOS W=3.84u L=500n
MM6 net35 net12 vdd! vdd! PMOS W=3.84u L=500n
MM5 net34 net23 vdd! vdd! PMOS W=720n L=180n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=480n L=1u
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=960n L=180n
MM3 net23 Vinp net17 gnd! NMOS W=1.92u L=250n
MM0 net12 Vinn net17 gnd! NMOS W=1.44u L=720n
MM4 net17 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM8 net33 net10 gnd! gnd! NMOS W=480n L=720n
MM7 net31 net10 gnd! gnd! NMOS W=5.76u L=720n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=960n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=5.76u L=500n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 18k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
