* medium_subckt_internal_compound_026
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr15_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.44u L=180n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM1 Voutp Vbiasp Voutp vdd! PMOS W=360n L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
L100 net16 vdd! 1n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn vdd! gnd! NMOS W=1.92u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=720n
I100 Biasp vdd! DC 5e-5
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp vdd! 100
MM2 Vbiasp gnd! vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR15_1 Biasp CR15_1
.end
