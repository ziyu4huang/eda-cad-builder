* medium_subckt_internal_compound_048
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_cr2_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.92u L=500n
MM7 Voutn net9 gnd! gnd! NMOS W=720n L=130n
MM3 net20 Vinp net16 gnd! NMOS W=2.88u L=720n
MM0 net11 Vinn net16 gnd! NMOS W=480n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM6 net9 net11 vdd! vdd! PMOS W=720n L=360n
MM5 Voutn net20 vdd! vdd! PMOS W=3.84u L=500n
MM1 net20 net20 vdd! vdd! PMOS W=3.84u L=130n
MM2 net11 net11 vdd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 220
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM1 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
