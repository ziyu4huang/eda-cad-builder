* medium_subckt_port_swap_029
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_npmos_cr13_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=3.84u L=1u
MM7 Voutn net9 gnd! gnd! NMOS W=360n L=360n
MM3 net20 Vinp net16 gnd! NMOS W=1.44u L=250n
MM0 net11 Vinn net16 gnd! NMOS W=5.76u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM6 net9 net11 vdd! vdd! PMOS W=1.92u L=180n
MM5 Voutn net20 vdd! vdd! PMOS W=960n L=500n
MM1 net20 net20 vdd! vdd! PMOS W=3.84u L=360n
MM2 net11 net11 vdd! vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=500n
MM0 neta neta vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end
