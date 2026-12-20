* medium_subckt_internal_compound_005
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=500n
M100 net07 Vinn net16 gnd! PMOS w=4u l=0.18u
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=250n
MM2 net07 net16 vdd! vdd! PMOS W=1.44u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=500n
CC0 Voutn net011 1p
I100 Vinn Vinp DC 35u
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
M100 Vbiasp Vbiasn gnd! gnd! PMOS w=1u l=2.4e-7
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM0 neta neta vdd! vdd! PMOS w=0.0000005 L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
M100 Vbiasp Vbiasp vdd! vdd! NMOS w=0.35u l=0.24u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
