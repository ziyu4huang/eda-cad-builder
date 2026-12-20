* medium_subckt_internal_compound_005
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 net011 Vinp net16 gnd! NMOS W=7.68u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=7.68u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=250n
MM2 net07 net07 vdd! vdd! PMOS W=1.44u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=130n
M100 neta neta vdd! vdd! NMOS w=8u l=0.24u
R100 Biasn vdd! 10k
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u l=0.24u
M101 Vbiasn Vbiasn gnd! gnd! PMOS w=1u l=0.18u
MM3 Vbiasp vdd! vdd! vdd! PMOS W=1.92u L=360n
M100 Vbiasn Vbiasp vdd! vdd! NMOS w=0.5u l=2.4e-7
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
