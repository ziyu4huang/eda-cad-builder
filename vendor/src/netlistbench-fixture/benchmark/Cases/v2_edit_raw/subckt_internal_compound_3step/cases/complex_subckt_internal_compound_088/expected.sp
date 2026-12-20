* complex_subckt_internal_compound_088
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_npmos_cr12_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.44u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=500n
MM7 net9 net22 net13 net22 PMOS W=7.68u L=180n
MM6 net15 Vinp net13 net22 PMOS W=7.68u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=180n
MM0 net17 net15 gnd! gnd! NMOS W=360n L=1u
MM9 net9 net9 gnd! gnd! NMOS W=2.88u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=960n L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
M100 neta Biasn gnd! gnd! PMOS w=0.8u l=0.5u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=180n
MM0 neta neta vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS w=4e-6 L=130n
MM1 net10 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM2 Vbiasn net10 vdd! vdd! PMOS W=720n L=250n
RRF vdd! Vbiasn 8.2k
RR0 vdd! net10 6.8k
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
