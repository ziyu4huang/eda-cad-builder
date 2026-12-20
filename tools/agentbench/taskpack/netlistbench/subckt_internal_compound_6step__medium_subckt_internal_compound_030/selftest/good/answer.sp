* medium_subckt_internal_compound_030
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr16_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=5.76u L=1u
MM6 net13 Vinp net11 net18 PMOS W=720n L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Voutp net17 net20 gnd! NMOS W=360n L=180n
MM0 net13 net17 net19 gnd! NMOS W=1.44u L=360n
MM9 net20 net13 gnd! gnd! NMOS W=7.68u L=130n
MM8 net19 net13 gnd! gnd! NMOS W=360n L=130n
R100 net17 net11 1k
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
M100 Vbiasn Vbiasn gnd! gnd! NMOS w=0.35u l=0.35u
MM0 Vbiasp net6 gnd! gnd! NMOS w=2e-6 L=360n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 20k
MM2 Vbiasp ctrl_f25930 net6 vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end
