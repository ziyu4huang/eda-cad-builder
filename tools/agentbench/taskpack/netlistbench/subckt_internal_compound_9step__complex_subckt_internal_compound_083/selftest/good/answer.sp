* complex_subckt_internal_compound_083
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.44u L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM5 Voutn ctrl_c98478 vdd! vdd! PMOS W=7.68u L=500n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net22 Vinp ctrl_448245 gnd! NMOS W=1.44u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM10 Vbiasp Biasn vdd! gnd! NMOS W=1.44u L=360n
C100 Vbiasn Biasn 2e-12
I100 gnd! vdd! DC 20u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 680
MM2 Vbiasp net12 Vbiasn gnd! NMOS w=0.000001 L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
