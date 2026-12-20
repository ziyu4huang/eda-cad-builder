* complex_subckt_internal_compound_071
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_npmos_cr5_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 net011 Vinp net16 gnd! NMOS W=3.84u L=360n
M100 net07 Vinn net16 gnd! NMOS w=1u l=0.35u
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=360n
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=500n
MM5 Voutn net011 ctrl_7689cf vdd! PMOS W=480n L=360n
CC0 Voutn ctrl_7689cf 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=130n
MM0 neta neta vdd! vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=3.84u L=250n
M101 Vbiasp Vbiasn net15 gnd! NMOS w=4u l=0.18u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=0.000001 L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
M100 Vbiasn net014 Vbiasn gnd! NMOS w=1u l=0.35u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end
