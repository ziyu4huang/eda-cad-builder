* medium_subckt_internal_compound_055
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr3_2.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 Voutp Vinn net16 gnd! NMOS W=720n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=1u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=2.88u L=250n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=480n L=500n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=7.68u L=250n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=960n L=180n
M100 net8 Vbiasp2 vdd! vdd! NMOS w=1u l=0.5u
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS w=0.000001 L=1u
RR0 net15 gnd! 10k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=1u
V100 vdd! net15 DC 1.8
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR3_2 Biasn Vbiasp CR3_2
.end
