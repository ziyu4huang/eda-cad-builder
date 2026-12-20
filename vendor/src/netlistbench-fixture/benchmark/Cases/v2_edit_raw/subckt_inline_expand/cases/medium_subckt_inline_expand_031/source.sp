* medium_subckt_inline_expand_031
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr11_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 4.7k
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 net9 net9 vdd! vdd! PMOS W=960n L=180n
MM2 Vbiasn net9 vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end
