* medium_subckt_internal_compound_033
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=250n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=130n
MM5 net11 net20 vdd! vdd! PMOS W=720n L=360n
M100 Voutp net17 net20 gnd! PMOS w=8u l=2.4e-7
MM0 net13 net17 net19 gnd! NMOS W=360n L=1u
MM9 net20 net13 gnd! gnd! NMOS W=3.84u L=130n
MM8 net19 net13 gnd! gnd! NMOS W=5.76u L=360n
I100 net19 net20 DC 35u
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS w=2u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp vdd! gnd! gnd! NMOS W=1.44u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=2.88u L=180n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=2e-6 l=0.35u
RR0 Vbiasn net010 8.2k
C100 vdd! gnd! 100p
L100 net010 vdd! 10n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end
