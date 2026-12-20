* medium_subckt_internal_compound_004
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr2_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=720n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=130n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM1 Voutp net17 net20 gnd! NMOS W=3.84u L=1u
MM0 net13 net17 net19 gnd! NMOS W=3.84u L=360n
MM9 net20 net13 gnd! gnd! NMOS W=960n L=180n
MM8 net19 net13 gnd! gnd! NMOS W=7.68u L=720n
I100 net13 net20 DC 75u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
M101 Vbiasp Biasn gnd! gnd! NMOS w=2e-6 l=0.24u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=8u l=0.24u
I100 vdd! gnd! DC 5e-5
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 5.6k
MM2 Vbiasp net12 Vbiasn gnd! NMOS w=4u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 net12 net12 vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
