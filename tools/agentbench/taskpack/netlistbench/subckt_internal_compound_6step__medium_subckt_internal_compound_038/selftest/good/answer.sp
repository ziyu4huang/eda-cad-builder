* medium_subckt_internal_compound_038
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr7_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
M100 Voutn Vbiasp vdd! vdd! PMOS w=0.5u l=0.18u
MM2 Voutp Vbiasp vdd! gnd! PMOS W=720n L=250n
M101 net14 Vbiasn gnd! gnd! PMOS w=2e-6 l=0.24u
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=720n
L100 Vinp Vbiasn 1n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
M100 neta Biasn gnd! gnd! PMOS w=0.5u l=0.5u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=360n
MM0 neta neta vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 820
RR0 vdd! net7 39k
RRF vdd! Vbiasn 18k
MM1 net7 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
M100 Vbiasn Vbiasn net7 gnd! NMOS w=4u l=2.4e-7
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end
