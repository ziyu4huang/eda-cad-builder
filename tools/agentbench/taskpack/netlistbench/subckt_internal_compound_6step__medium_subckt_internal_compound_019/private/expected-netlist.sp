* medium_subckt_internal_compound_019
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr9_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=720n L=720n
M100 Voutp Vinn net16 gnd! NMOS w=1u l=0.24u
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=720n L=720n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=720n L=250n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=2.88u L=130n
C100 Vbiasn Voutp 100p
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=360n L=720n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=5.76u L=500n
M100 gnd! net8 net8 0 NMOS w=4u l=0.35u
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 10k
RRF vdd! gnd! 120
M100 Vbiasn Vbiasn net05 gnd! PMOS w=2e-6 l=0.24u
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR9_1 Biasn CR9_1
.end
