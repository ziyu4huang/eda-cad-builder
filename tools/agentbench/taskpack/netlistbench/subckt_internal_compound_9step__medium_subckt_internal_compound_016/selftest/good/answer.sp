* medium_subckt_internal_compound_016
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_cr7_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=2.88u L=130n
MM0 Voutp Vinn net16 gnd! NMOS W=1.92u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=1.44u l=0.00000018
MM2 net22 Vbiasp1 vdd! vdd! PMOS w=0.5u L=720n
M100 Voutp Vbiasn Vinp 0 NMOS w=2e-6 l=2.4e-7
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn vdd! gnd! NMOS W=360n L=360n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=480n L=1u
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=720n L=360n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 47k
RR0 vdd! Vbiasn 470
RRF vdd! Vbiasn 18k
MM1 net7 Vbiasn gnd! gnd! NMOS W=720n l=2.4e-7
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u l=3.5e-7
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR7_1 Biasn CR7_1
.end
