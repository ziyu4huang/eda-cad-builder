* medium_subckt_port_swap_007
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr9_1.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=360n L=130n
MM6 Voutn Vinp net12 net16 PMOS W=1.44u L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 56k
RRF vdd! Vbiasn 8.2k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR9_1 Biasn CR9_1
.end
