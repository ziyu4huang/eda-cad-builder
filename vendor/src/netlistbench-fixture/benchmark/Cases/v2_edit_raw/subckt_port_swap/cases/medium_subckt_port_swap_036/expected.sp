* medium_subckt_port_swap_036
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr14_2.sp
.SUBCKT single_ended Vbiasn Vinn Voutp Vinp
MM3 Voutp Vinp net16 gnd! NMOS W=960n L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.44u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
RR0 Vbiasn net010 180
.ENDS
xiota LG_Vbiasn Vinn Voutp Vinp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end
