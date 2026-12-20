* medium_subckt_internal_compound_011
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=960n L=500n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=500n
MM7 Voutp Vinn net10 net14 PMOS W=960n L=180n
MM6 net12 Vinp net10 net14 PMOS W=720n L=180n
MM5 net10 Vbiasp vdd! vdd! PMOS W=360n L=360n
M100 Voutp net14 Vinn vdd! PMOS w=2e-6 l=0.18u
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn ctrl_87fd81 gnd! NMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 180
MM1 net9 Vbiasn gnd! gnd! NMOS W=960n l=0.00000035
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 net9 net9 vdd! vdd! PMOS W=360n L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=2.88u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end
