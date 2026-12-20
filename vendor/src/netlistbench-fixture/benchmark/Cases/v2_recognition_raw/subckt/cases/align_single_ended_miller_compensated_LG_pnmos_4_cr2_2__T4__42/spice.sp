* ALIGN circuit single_ended_miller_compensated_LG_pnmos_4_cr2_2
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=180n
MM0 net07 Vinn net16 gnd! NMOS W=3.84u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=500n
MM2 net07 net07 vdd! vdd! PMOS W=960n L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=1u
CC0 Voutn net011 1p
.ENDS

.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=360n
.ENDS

.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 56k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
