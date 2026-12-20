* ALIGN circuit single_ended_current_mirror_LG_npmos_cr14_2
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=7.68u L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=960n L=180n
MM3 net20 Vinp net16 gnd! NMOS W=360n L=720n
MM0 net11 Vinn net16 gnd! NMOS W=960n L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 net9 net11 vdd! vdd! PMOS W=960n L=1u
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=720n
MM1 net20 net20 vdd! vdd! PMOS W=7.68u L=250n
MM2 net11 net11 vdd! vdd! PMOS W=360n L=130n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
MM10 neta Biasn gnd! gnd! NMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=360n
MM0 neta neta vdd! vdd! PMOS W=7.68u L=720n
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
RR0 Vbiasn net010 4.7k
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
