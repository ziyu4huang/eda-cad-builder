* medium_subckt_inline_expand_022
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr12_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=360n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn net10 vdd! vdd! PMOS W=5.76u L=250n
RRF vdd! Vbiasn 6.8k
RR0 vdd! net10 150
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
