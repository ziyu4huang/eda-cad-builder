* medium_subckt_inline_expand_338
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
MM3_sub1 Voutp Vinp net13 gnd! NMOS W=2.88u L=250n
MM0_sub1 net11 Vinn net13 gnd! NMOS W=720n L=500n
MM4_sub1 net13 LG_Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM6_sub1 net11 net18 net19 vdd! PMOS W=1.92u L=1u
MM5_sub1 Voutp net18 net20 vdd! PMOS W=480n L=1u
MM1_sub1 net20 net11 vdd! vdd! PMOS W=960n L=130n
MM2_sub1 net19 net11 vdd! vdd! PMOS W=7.68u L=180n
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
