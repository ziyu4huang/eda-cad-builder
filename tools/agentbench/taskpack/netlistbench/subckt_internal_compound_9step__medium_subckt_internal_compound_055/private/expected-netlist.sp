* medium_subckt_internal_compound_055
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr3_2.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 Voutp Vinn net16 gnd! NMOS W=720n L=180n
M101 net16 Vbiasn gnd! gnd! PMOS w=4u l=0.35u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=2.88u L=250n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=480n L=500n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=7.68u L=250n
M100 net22 Vbiasp1 vdd! vdd! NMOS w=0.5u l=2.4e-7
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=960n l=2.4e-7
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n l=0.00000024
RR0 net15 gnd! 4700
MM0 Vbiasn ctrl_e347c3 gnd! gnd! NMOS W=2.88u L=360n
M100 Vbiasp Vbiasn net15 gnd! PMOS w=1u l=0.24u
I100 Vbiasn 0 DC 20u
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR3_2 Biasn Vbiasp CR3_2
.end
