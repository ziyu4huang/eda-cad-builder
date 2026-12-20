* complex_subckt_internal_compound_099
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_npmos_cr12_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=3.84u L=360n
MM2 net12 net20 vdd! vdd! PMOS W=1.92u L=500n
MM5 Voutp net16 vdd! vdd! PMOS W=360n L=360n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=250n
MM3 net16 Vinp net15 gnd! NMOS W=7.68u L=360n
MM0 net12 Vinn net15 gnd! NMOS W=480n L=360n
MM4 net15 net12 gnd! gnd! NMOS W=5.76u L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=3.84u L=360n
L100 net12 Voutp 47n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=130n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=180n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=180n
R100 Vbiasp neta 1k
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM1 net10 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
M101 Vbiasn net10 vdd! vdd! PMOS w=0.8u l=0.24u
RRF vdd! Vbiasn 18k
RR0 vdd! net10 220
M100 gnd! vdd! gnd! gnd! NMOS w=1u l=2.4e-7
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end
