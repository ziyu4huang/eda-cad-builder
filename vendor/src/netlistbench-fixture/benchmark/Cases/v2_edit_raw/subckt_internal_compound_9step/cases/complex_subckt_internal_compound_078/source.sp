* complex_subckt_internal_compound_078
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_npmos_cr5_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=7.68u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=360n L=180n
MM7 net9 Vinn net13 net22 PMOS W=5.76u L=360n
MM6 net15 Vinp net13 net22 PMOS W=2.88u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=130n
MM9 net9 net9 gnd! gnd! NMOS W=960n L=180n
MM8 net15 net15 gnd! gnd! NMOS W=960n L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=130n
MM0 neta neta vdd! vdd! PMOS W=360n L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.92u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end
