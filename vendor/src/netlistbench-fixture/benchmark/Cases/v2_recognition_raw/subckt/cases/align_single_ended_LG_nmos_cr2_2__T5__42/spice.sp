* ALIGN circuit single_ended_LG_nmos_cr2_2
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.44u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.92u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS

.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 4.7k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
