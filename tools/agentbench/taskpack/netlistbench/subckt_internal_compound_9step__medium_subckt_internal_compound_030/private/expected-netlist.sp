* medium_subckt_internal_compound_030
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr16_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
M100 Voutp Vinn net11 net18 PMOS w=4u l=0.24u
MM6 net13 Vinp net11 net18 PMOS W=720n L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Voutp net17 net20 gnd! NMOS w=5e-7 L=180n
M101 net20 net13 gnd! gnd! NMOS w=8u l=0.5u
MM8 net19 net13 gnd! gnd! NMOS W=360n L=130n
M102 net19 Vinn vdd! gnd! NMOS w=1u l=2.4e-7
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=0.8u l=0.24u
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=360n
MM8 net6 net6 gnd! vdd! NMOS W=3.84u L=180n
MM2 Vbiasn Vbiasp gnd! vdd! PMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 330
RR1 Vbiasp gnd! 47k
MM2 gnd! Vbiasp net6 vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end
