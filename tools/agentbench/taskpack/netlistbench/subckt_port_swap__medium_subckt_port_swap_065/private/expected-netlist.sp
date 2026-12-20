* medium_subckt_port_swap_065
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_cr13_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=3.84u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=7.68u L=180n
MM7 Voutp Vinn net10 net14 PMOS W=7.68u L=500n
MM6 net12 Vinp net10 net14 PMOS W=480n L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=1u
MM8 net6 net6 gnd! gnd! NMOS W=720n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasp Vbiasn
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasp Biasn CR13_2
.end
