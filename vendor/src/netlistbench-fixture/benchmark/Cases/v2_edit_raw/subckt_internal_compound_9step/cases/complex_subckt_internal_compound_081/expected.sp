* complex_subckt_internal_compound_081
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr5_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.44u l=0.00000024
M100 Voutn net9 gnd! gnd! NMOS w=0.5u l=0.35u
MM3 net20 Vinp net16 gnd! NMOS W=960n L=250n
MM0 net11 Vinn net16 gnd! NMOS W=7.68u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM6 net9 net11 vdd! vdd! PMOS W=480n L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=7.68u L=720n
MM1 net20 net20 vdd! vdd! PMOS W=360n L=500n
MM2 net11 net11 vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn ctrl_14304f gnd! gnd! NMOS W=360n L=130n
MM0 Vbiasp net6 gnd! Vbiasp NMOS W=5.76u L=360n
MM8 ctrl_14304f net6 gnd! gnd! NMOS W=1.92u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS w=4e-6 L=130n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=4u l=0.24u
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=5.76u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM6 gnd! Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
L100 net014 0 1n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end
