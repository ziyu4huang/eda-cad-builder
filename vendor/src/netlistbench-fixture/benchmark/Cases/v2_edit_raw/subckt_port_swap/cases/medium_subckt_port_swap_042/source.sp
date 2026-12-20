* medium_subckt_port_swap_042
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr12_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=480n L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.92u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=7.68u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=360n
MM0 neta neta vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM1 net10 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=7.68u L=500n
RRF vdd! Vbiasn 27k
RR0 vdd! net10 2.7k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
