* ALIGN circuit single_ended_current_mirror_LG_npmos_cr9_1
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=480n L=130n
MM7 Voutn net9 gnd! gnd! NMOS W=720n L=1u
MM3 net20 Vinp net16 gnd! NMOS W=360n L=500n
MM0 net11 Vinn net16 gnd! NMOS W=7.68u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM6 net9 net11 vdd! vdd! PMOS W=960n L=1u
MM5 Voutn net20 vdd! vdd! PMOS W=1.92u L=720n
MM1 net20 net20 vdd! vdd! PMOS W=1.92u L=180n
MM2 net11 net11 vdd! vdd! PMOS W=7.68u L=500n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=1u
MM0 neta neta vdd! vdd! PMOS W=480n L=500n
.ENDS

.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 68k
RRF vdd! Vbiasn 33k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=480n L=720n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end
