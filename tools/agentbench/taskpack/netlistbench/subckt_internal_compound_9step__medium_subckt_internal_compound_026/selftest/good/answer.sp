* medium_subckt_internal_compound_026
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr15_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
M100 Voutp Vinp net16 gnd! NMOS w=1u l=0.35u
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=360n
M101 net16 Vbiasn gnd! gnd! PMOS w=2e-6 l=0.18u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n l=0.00000024
MM2 Vbiasp Vbiasn vdd! vdd! PMOS W=7.68u L=180n
I100 Vbiasp gnd! DC 5e-5
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR15_1 Vbiasp
MM2 Vbiasp ctrl_34909a vdd! vdd! PMOS W=2.88u L=360n
M100 vdd! Vbiasp gnd! vdd! PMOS w=1u l=0.35u
C100 vdd! Vbiasp 100p
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR15_1 Biasp CR15_1
.end
