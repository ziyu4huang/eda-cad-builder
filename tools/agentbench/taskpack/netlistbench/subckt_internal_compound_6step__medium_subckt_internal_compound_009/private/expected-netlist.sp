* medium_subckt_internal_compound_009
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr5_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=720n L=130n
MM6 net13 Vinp net11 Vinp PMOS W=1.44u L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM1 Voutp net17 net20 gnd! NMOS W=480n L=360n
MM0 net13 net17 net19 Voutp NMOS W=480n L=250n
MM9 net20 net13 gnd! gnd! NMOS W=5.76u l=0.00000024
MM8 net11 net13 gnd! gnd! NMOS W=5.76u L=360n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n l=1.8e-7
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=360n L=720n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
L100 Vbiasp vdd! 47n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Biasn Vbiasp CR5_2
.end
