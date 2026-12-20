* medium_subckt_interface_compound_001
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_cr14_2.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=1.44u L=500n
MM9 net21 net12 gnd! gnd! NMOS W=1.44u L=250n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=480n L=250n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=1.92u L=250n
MM3 net32 Vinp net10 gnd! NMOS W=360n L=360n
MM0 net26 Vinn net10 gnd! NMOS W=3.84u L=1u
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=480n L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=5.76u L=360n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=5.76u L=1u
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=3.84u L=500n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=3.84u L=360n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=7.68u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
RR0 Vbiasn net010 3.9k
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_002
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr9_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM3 net011 Vinp net16 gnd! NMOS W=3.84u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=2.88u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=250n
MM1 net011 net07 vdd! vdd! PMOS W=5.76u L=130n
MM2 net07 net07 vdd! vdd! PMOS W=1.44u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=360n L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=250n
MM0 neta neta vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 680
RRF vdd! Vbiasn 2.2k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_interface_compound_003
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr12_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=480n L=1u
MM0 Voutp Vinn net16 gnd! NMOS W=7.68u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=720n L=180n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=1.92u L=180n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=2.88u L=130n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=1.44u L=360n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM1 net10 Vbiasn gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=480n L=360n
RRF vdd! Vbiasn 150
RR0 vdd! net10 820
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_004
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr15_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.44u L=180n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 100
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_005
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr5_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=960n L=180n
MM0 net11 Vinn net13 gnd! NMOS W=1.92u L=1u
MM4 net13 Vbiasn gnd! gnd! NMOS W=720n L=180n
MM6 net11 net18 net19 vdd! PMOS W=1.44u L=720n
MM5 Voutp net18 net20 vdd! PMOS W=3.84u L=360n
MM1 net20 net11 vdd! vdd! PMOS W=2.88u L=1u
MM2 net19 net11 vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=960n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_interface_compound_006
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr2_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=360n L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=5.76u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM10 neta Biasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=1u
MM0 neta neta vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 1k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=360n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end

* medium_subckt_interface_compound_007
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr1_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=960n L=130n
MM6 net13 Vinp net11 net18 PMOS W=960n L=250n
MM5 net11 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Voutp net17 net20 gnd! NMOS W=480n L=250n
MM0 net13 net17 net19 gnd! NMOS W=2.88u L=1u
MM9 net20 net13 gnd! gnd! NMOS W=7.68u L=500n
MM8 net19 net13 gnd! gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end

* medium_subckt_interface_compound_008
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=960n L=500n
MM6 net13 Vinp net11 net18 PMOS W=7.68u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM1 Voutp net17 net20 gnd! NMOS W=720n L=130n
MM0 net13 net17 net19 gnd! NMOS W=720n L=720n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=1.92u L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 120
MM1 net9 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 net9 net9 vdd! vdd! PMOS W=480n L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=360n L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_interface_compound_009
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_4_cr2_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=7.68u L=1u
MM8 net12 net12 gnd! gnd! NMOS W=1.44u L=360n
MM7 Voutp Vinn net10 net14 PMOS W=3.84u L=250n
MM6 net12 Vinp net10 net14 PMOS W=360n L=360n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 3.3k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=500n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_010
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr7_1.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=130n
MM0 net11 Vinn net13 gnd! NMOS W=480n L=180n
MM4 net13 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM6 net11 net18 net19 vdd! PMOS W=720n L=360n
MM5 Voutp net18 net20 vdd! PMOS W=1.92u L=720n
MM1 net20 net11 vdd! vdd! PMOS W=720n L=500n
MM2 net19 net11 vdd! vdd! PMOS W=960n L=130n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=180n
MM0 neta neta vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 330
RR0 vdd! net7 1k
RRF vdd! Vbiasn 470
MM1 net7 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end

* medium_subckt_interface_compound_011
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr6_3.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=360n L=500n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=130n
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=250n
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=180n
MM7 net9 net9 gnd! gnd! NMOS W=3.84u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=720n L=500n
MM0 net12 Vinn net15 gnd! NMOS W=960n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=1.44u L=180n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=2.88u L=360n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=960n L=360n
MM5 net15 net15 gnd! gnd! NMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* medium_subckt_interface_compound_012
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
RR0 Vbiasn net010 1k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_013
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinn Vinp Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=7.68u L=130n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=480n L=720n
MM9 net10 net14 gnd! gnd! NMOS W=360n L=130n
MM8 net013 net14 gnd! gnd! NMOS W=3.84u L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM7 Voutp Vinn net12 net19 PMOS W=960n L=720n
MM6 net14 Vinp net12 net19 PMOS W=360n L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=3.84u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=720n L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp Vinn Vinp Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_014
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 net011 Vinp net16 gnd! NMOS W=7.68u L=180n
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM1 net011 net07 vdd! vdd! PMOS W=2.88u L=360n
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=1.92u L=720n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=360n
MM4 net15 net014 gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_015
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr16_1.sp
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinn Vinp Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=1.92u L=720n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=5.76u L=180n
MM9 net10 net14 gnd! gnd! NMOS W=480n L=130n
MM8 net013 net14 gnd! gnd! NMOS W=720n L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=360n L=180n
MM7 Voutp Vinn net12 net19 PMOS W=7.68u L=1u
MM6 net14 Vinp net12 net19 PMOS W=1.92u L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=7.68u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=720n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 10k
RR1 Vbiasp gnd! 3.9k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp Vinn Vinp Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_interface_compound_016
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=360n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_017
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr12_1.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=480n L=1u
MM0 net11 Vinn net13 gnd! NMOS W=480n L=130n
MM4 net13 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM6 net11 net18 net19 vdd! PMOS W=2.88u L=250n
MM5 Voutp net18 net20 vdd! PMOS W=5.76u L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.44u L=1u
MM2 net19 net11 vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=360n
MM0 neta neta vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasn net10 vdd! vdd! PMOS W=2.88u L=360n
RRF vdd! Vbiasn 390
RR0 vdd! net10 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_018
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr12_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM3 net011 Vinp net16 gnd! NMOS W=720n L=720n
MM0 net07 Vinn net16 gnd! NMOS W=1.44u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM1 net011 net07 vdd! vdd! PMOS W=960n L=1u
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=130n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=1u
MM0 neta neta vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM1 net10 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM2 Vbiasn net10 vdd! vdd! PMOS W=7.68u L=500n
RRF vdd! Vbiasn 680
RR0 vdd! net10 27k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_019
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_cr5_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=1u
MM8 net12 net12 gnd! gnd! NMOS W=360n L=500n
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=130n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=360n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=180n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=2.88u L=500n
MM4 net15 net014 gnd! gnd! NMOS W=480n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_interface_compound_020
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr13_1.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=1.92u L=180n
MM0 Voutp Vinn net16 gnd! NMOS W=3.84u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=1.92u L=360n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=960n L=130n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=3.84u L=360n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=360n L=250n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_interface_compound_021
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 net011 Vinp net16 gnd! NMOS W=480n L=130n
MM0 net07 Vinn net16 gnd! NMOS W=960n L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM1 net011 net07 vdd! vdd! PMOS W=5.76u L=180n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=180n
MM5 Voutn net011 vdd! vdd! PMOS W=1.92u L=130n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_022
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr3_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 net22 Vinp net21 gnd! NMOS W=480n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
RR0 net15 gnd! 680
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_interface_compound_023
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr15_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 net011 Vinp net16 gnd! NMOS W=7.68u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=130n
MM1 net011 net07 vdd! vdd! PMOS W=2.88u L=180n
MM2 net07 net07 vdd! vdd! PMOS W=960n L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=2.88u L=130n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 1k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_024
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_cr15_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=2.88u L=250n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=130n
MM9 net9 net12 vdd! vdd! PMOS W=960n L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=130n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=720n
MM3 net16 Vinp net15 gnd! NMOS W=1.92u L=130n
MM0 net12 Vinn net15 gnd! NMOS W=5.76u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM6 Voutp net9 gnd! gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 3.3k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_025
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=1.92u L=250n
MM9 net21 net12 gnd! gnd! NMOS W=3.84u L=500n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=5.76u L=500n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=7.68u L=360n
MM3 net32 Vinp net10 gnd! NMOS W=2.88u L=360n
MM0 net26 Vinn net10 gnd! NMOS W=5.76u L=250n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=360n L=720n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=7.68u L=720n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=3.84u L=250n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=360n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_026
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr14_2.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=5.76u L=250n
MM3 net29 Vinp net12 net22 PMOS W=1.92u L=1u
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=480n L=180n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=2.88u L=360n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=360n L=130n
MM2 net25 net16 vdd! vdd! PMOS W=480n L=500n
MM1 net24 net16 vdd! vdd! PMOS W=1.44u L=250n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=2.88u L=720n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=360n L=180n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=360n L=500n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=960n L=500n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=2.88u L=360n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
RR0 Vbiasn net010 2.2k
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_027
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr16_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=2.88u L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=180n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 39k
RR1 Vbiasp gnd! 33k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_interface_compound_028
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr15_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=180n
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.44u L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=7.68u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 8.2k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_029
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_interface_compound_030
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr5_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=2.88u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=360n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_031
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr1_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=720n L=250n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=130n
MM7 net9 Vinn net13 net22 PMOS W=960n L=180n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=180n
MM5 net13 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=360n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=250n
MM9 net9 net9 gnd! gnd! NMOS W=720n L=500n
MM8 net15 net15 gnd! gnd! NMOS W=2.88u L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 1.5k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end

* medium_subckt_interface_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=1.92u L=180n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=3.84u L=1u
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM11 net33 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net38 Vinn net33 net39 PMOS W=1.44u L=360n
MM7 net35 Vinp net33 net39 PMOS W=360n L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=360n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
RR0 Vbiasn net010 820
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_033
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr13_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=720n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_interface_compound_034
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pmos_l1_cr2_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=960n L=720n
MM2 net12 net20 vdd! vdd! PMOS W=720n L=1u
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=250n
MM5 Voutp net16 vdd! vdd! PMOS W=360n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=960n L=1u
MM3 net16 Vinp net15 gnd! NMOS W=5.76u L=180n
MM0 net12 Vinn net15 gnd! NMOS W=480n L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=1.92u L=720n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 150
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.92u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_035
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr11_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=180n
MM0 net07 Vinn net16 gnd! NMOS W=1.44u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM1 net011 net07 vdd! vdd! PMOS W=360n L=250n
MM2 net07 net07 vdd! vdd! PMOS W=480n L=130n
MM5 Voutn net011 vdd! vdd! PMOS W=720n L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=480n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=360n L=1u
MM0 neta neta vdd! vdd! PMOS W=3.84u L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 220
MM1 net9 Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 net9 net9 vdd! vdd! PMOS W=5.76u L=130n
MM2 Vbiasn net9 vdd! vdd! PMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_interface_compound_036
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=720n
MM4 net15 net014 gnd! gnd! NMOS W=5.76u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_037
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.44u L=360n
MM6 Voutn Vinp net12 net16 PMOS W=2.88u L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=480n L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
RR0 Vbiasn net010 39k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_038
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
MM7 Voutn net9 gnd! gnd! NMOS W=3.84u L=250n
MM3 net20 Vinp net16 gnd! NMOS W=960n L=360n
MM0 net11 Vinn net16 gnd! NMOS W=5.76u L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM6 net9 net11 vdd! vdd! PMOS W=7.68u L=720n
MM5 Voutn net20 vdd! vdd! PMOS W=960n L=500n
MM1 net20 net20 vdd! vdd! PMOS W=2.88u L=720n
MM2 net11 net11 vdd! vdd! PMOS W=360n L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=2.88u L=360n
RRF vdd! Vbiasn 22k
RR0 vdd! net10 56k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_039
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr14_2.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=7.68u L=360n
MM0 Voutp Vinn net16 gnd! NMOS W=1.44u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=360n L=720n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=960n L=1u
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=3.84u L=180n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=960n L=360n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=1.44u L=360n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=480n L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
RR0 Vbiasn net010 82k
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR14_2 Biasn Vbiasp CR14_2
.end

* medium_subckt_interface_compound_040
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pmos_cr11_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM5 Voutn net22 vdd! vdd! PMOS W=1.44u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=1u
MM0 net15 Vinn net21 gnd! NMOS W=3.84u L=1u
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 560
MM1 net9 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM3 net9 net9 vdd! vdd! PMOS W=360n L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=3.84u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_interface_compound_041
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr2_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.44u L=500n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=500n
MM7 net9 Vinn net13 net22 PMOS W=1.92u L=500n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=5.76u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=2.88u L=1u
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=500n
MM8 net15 net15 gnd! gnd! NMOS W=1.92u L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 1.8k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end

* medium_subckt_interface_compound_042
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_npmos_cr1_1.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=7.68u L=1u
MM6 Voutn Vinp net12 net16 PMOS W=3.84u L=360n
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=720n L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=500n
MM0 neta neta vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 8.2k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR1_1 Biasn CR1_1
.end

* medium_subckt_interface_compound_043
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr9_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=360n L=500n
MM8 net12 net12 gnd! gnd! NMOS W=7.68u L=1u
MM7 Voutp Vinn net10 net14 PMOS W=7.68u L=500n
MM6 net12 Vinp net10 net14 PMOS W=1.92u L=360n
MM5 net10 Vbiasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=180n
MM0 neta neta vdd! vdd! PMOS W=720n L=180n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 47k
RRF vdd! Vbiasn 3.9k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=1.92u L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_interface_compound_044
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_cr13_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=720n L=180n
MM8 net12 net12 gnd! gnd! NMOS W=5.76u L=500n
MM7 Voutp Vinn net10 net14 PMOS W=7.68u L=360n
MM6 net12 Vinp net10 net14 PMOS W=360n L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_interface_compound_045
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_4_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=180n
MM0 net07 Vinn net16 gnd! NMOS W=3.84u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=500n
MM2 net07 net07 vdd! vdd! PMOS W=960n L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=1u
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 56k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_046
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr13_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=5.76u L=250n
MM9 net38 net35 gnd! gnd! NMOS W=3.84u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=960n L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM11 net33 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM10 net38 Vinn net33 net39 PMOS W=720n L=720n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_047
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=960n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=720n
MM1 net011 net07 vdd! vdd! PMOS W=1.44u L=180n
MM2 net07 net07 vdd! vdd! PMOS W=480n L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 47k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end

* medium_subckt_interface_compound_048
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr14_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=360n L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 net010 Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
RR0 Vbiasn net010 47k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_049
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=3.84u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 3.3k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.44u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 net12 Vbiasp vdd! vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_050
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr14_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.92u L=720n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
RR0 Vbiasn net010 12k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end

* medium_subckt_interface_compound_051
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr3_2.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=1.44u L=180n
MM0 net13 Vinn net11 gnd! NMOS W=480n L=250n
MM4 net11 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM6 net13 Vbiasp2 net016 vdd! PMOS W=960n L=130n
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=2.88u L=130n
MM1 net014 net13 vdd! vdd! PMOS W=480n L=500n
MM2 net016 net13 vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.92u L=180n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=480n L=130n
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
RR0 net15 gnd! 820
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR3_2 Biasn Vbiasp CR3_2
.end

* medium_subckt_interface_compound_052
* source_path=corpus/db/medium/align_single_ended_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=3.84u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=2.88u L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
RR0 Vbiasn net010 1k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_053
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr6_3.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=130n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=360n L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=960n L=180n
MM5 net15 net15 gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* medium_subckt_interface_compound_054
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=500n
MM6 net13 Vinp net11 net18 PMOS W=960n L=130n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Voutp net17 net20 gnd! NMOS W=2.88u L=720n
MM0 net13 net17 net19 gnd! NMOS W=480n L=1u
MM9 net20 net13 gnd! gnd! NMOS W=960n L=180n
MM8 net19 net13 gnd! gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_interface_compound_055
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr1_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=480n L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=720n L=1u
MM3 net20 Vinp net16 gnd! NMOS W=960n L=180n
MM0 net11 Vinn net16 gnd! NMOS W=720n L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM6 net9 net11 vdd! vdd! PMOS W=1.44u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=180n
MM1 net20 net20 vdd! vdd! PMOS W=5.76u L=130n
MM2 net11 net11 vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 2.7k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end

* medium_subckt_interface_compound_056
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=2.88u L=180n
MM6 Voutn Vinp net12 net16 PMOS W=960n L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=720n L=250n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=960n L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
RR0 Vbiasn net010 820
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_interface_compound_057
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=960n L=720n
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM1 net011 net07 vdd! vdd! PMOS W=1.44u L=500n
MM2 net07 net07 vdd! vdd! PMOS W=480n L=130n
MM5 Voutn net011 vdd! vdd! PMOS W=360n L=250n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM1 net10 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=3.84u L=500n
RRF vdd! Vbiasn 12k
RR0 vdd! net10 390
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_058
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_cr7_1.sp
.SUBCKT single_ended_telescopic Vbiasn Vbiasp2 Vinn Vinp Voutp
MM3 Voutp Vinp net11 gnd! NMOS W=480n L=250n
MM0 net13 Vinn net11 gnd! NMOS W=3.84u L=360n
MM4 net11 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM6 net13 Vbiasp2 net016 vdd! PMOS W=1.92u L=130n
MM5 Voutp Vbiasp2 net014 vdd! PMOS W=360n L=250n
MM1 net014 net13 vdd! vdd! PMOS W=5.76u L=180n
MM2 net016 net13 vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=480n L=720n
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=7.68u L=250n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=1.92u L=360n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 330
RR0 vdd! net7 3.9k
RRF vdd! Vbiasn 39k
MM1 net7 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp2 Vinn Vinp Voutp single_ended_telescopic
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR7_1 Biasn CR7_1
.end

* medium_subckt_interface_compound_059
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr13_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=2.88u L=720n
MM2 net12 net20 vdd! vdd! PMOS W=480n L=130n
MM9 net9 net12 vdd! vdd! PMOS W=960n L=180n
MM5 Voutp net16 vdd! vdd! PMOS W=7.68u L=360n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM3 net16 Vinp net15 gnd! NMOS W=2.88u L=1u
MM0 net12 Vinn net15 gnd! NMOS W=1.44u L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=180n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_060
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=1.92u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=2.88u L=130n
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=1u
MM6 net12 Vinp net10 net14 PMOS W=5.76u L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 1k
RR0 vdd! net7 68k
RRF vdd! Vbiasn 220
MM1 net7 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end

* medium_subckt_interface_compound_061
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pmos_l1_cr15_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=360n L=250n
MM7 Voutn net9 gnd! gnd! NMOS W=2.88u L=720n
MM3 net20 Vinp net16 gnd! NMOS W=3.84u L=360n
MM0 net11 Vinn net16 gnd! NMOS W=720n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 net9 net11 vdd! vdd! PMOS W=7.68u L=180n
MM5 Voutn net20 vdd! vdd! PMOS W=1.92u L=180n
MM1 net20 net20 vdd! vdd! PMOS W=1.44u L=180n
MM2 net11 net11 vdd! vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 680
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_062
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_cr2_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=360n L=360n
MM6 net13 Vinp net11 net18 PMOS W=5.76u L=1u
MM5 net11 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 Voutp net17 net20 gnd! NMOS W=5.76u L=130n
MM0 net13 net17 net19 gnd! NMOS W=720n L=180n
MM9 net20 net13 gnd! gnd! NMOS W=5.76u L=360n
MM8 net19 net13 gnd! gnd! NMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 1.5k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.92u L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_063
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=130n
MM2 net17 net17 vdd! vdd! PMOS W=960n L=250n
MM7 net9 Vinn net13 net22 PMOS W=960n L=180n
MM6 net15 Vinp net13 net22 PMOS W=480n L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=3.84u L=250n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=1u
MM8 net15 net15 gnd! gnd! NMOS W=480n L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 3.3k
MM1 net9 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 net9 net9 vdd! vdd! PMOS W=7.68u L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_interface_compound_064
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr13_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=720n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=130n
MM7 Voutp Vinn net10 net14 PMOS W=480n L=1u
MM6 net12 Vinp net10 net14 PMOS W=1.44u L=720n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_interface_compound_065
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr15_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=7.68u L=180n
MM0 Vbiasp Vinn net16 gnd! NMOS W=480n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 22k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_interface_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr5_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=2.88u L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=360n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM10 neta Biasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=180n
MM0 neta neta vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_067
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_cr3_2.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=2.88u L=360n
MM9 net21 net12 gnd! gnd! NMOS W=1.44u L=250n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=720n L=130n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=360n L=1u
MM3 net32 Vinp net10 gnd! NMOS W=720n L=130n
MM0 net26 Vinn net10 gnd! NMOS W=2.88u L=360n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=360n L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=1.92u L=180n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=960n L=250n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=2.88u L=500n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=1.44u L=720n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
RR0 net15 gnd! 150
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_interface_compound_068
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr2_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=7.68u L=360n
MM2 net12 net20 vdd! vdd! PMOS W=1.92u L=130n
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=180n
MM5 Voutp net16 vdd! vdd! PMOS W=3.84u L=500n
MM7 net9 net9 gnd! gnd! NMOS W=7.68u L=130n
MM3 net16 Vinp net15 gnd! NMOS W=960n L=720n
MM0 net12 Vinn net15 gnd! NMOS W=1.92u L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=2.88u L=720n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 27k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_069
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr9_1.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=5.76u L=500n
MM0 net11 Vinn net13 gnd! NMOS W=960n L=250n
MM4 net13 Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM6 net11 net18 net19 vdd! PMOS W=2.88u L=1u
MM5 Voutp net18 net20 vdd! PMOS W=2.88u L=360n
MM1 net20 net11 vdd! vdd! PMOS W=720n L=720n
MM2 net19 net11 vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM10 neta Biasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=250n
MM0 neta neta vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 33k
RRF vdd! Vbiasn 220
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_interface_compound_070
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr3_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=960n L=130n
MM8 net12 net12 gnd! gnd! NMOS W=720n L=130n
MM7 Voutp Vinn net10 net14 PMOS W=1.44u L=720n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=360n
MM5 net10 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=360n
MM0 neta neta vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
RR0 net15 gnd! 39k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR3_2 Biasn Vbiasp CR3_2
.end

* medium_subckt_interface_compound_071
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_cr16_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=7.68u L=500n
MM8 net12 net12 gnd! gnd! NMOS W=480n L=1u
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=720n
MM6 net12 Vinp net10 net14 PMOS W=5.76u L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 56k
RR1 Vbiasp gnd! 3.3k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_interface_compound_072
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr2_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=360n L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=1.92u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 27k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_073
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_cr5_2.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=5.76u L=250n
MM0 Voutp Vinn net16 gnd! NMOS W=360n L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=1.92u L=500n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=7.68u L=250n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=480n L=1u
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=1.92u L=360n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=3.84u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.92u L=720n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_interface_compound_074
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr12_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=360n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=250n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn net10 vdd! vdd! PMOS W=5.76u L=250n
RRF vdd! Vbiasn 6.8k
RR0 vdd! net10 150
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_interface_compound_075
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr3_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
RR0 net15 gnd! 330
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_interface_compound_076
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_cr5_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=360n L=250n
MM2 net12 net20 vdd! vdd! PMOS W=960n L=1u
MM9 net9 net12 vdd! vdd! PMOS W=3.84u L=500n
MM5 Voutp net16 vdd! vdd! PMOS W=360n L=250n
MM7 net9 net9 gnd! gnd! NMOS W=720n L=1u
MM3 net16 Vinp net15 gnd! NMOS W=1.44u L=500n
MM0 net12 Vinn net15 gnd! NMOS W=720n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=360n
MM6 Voutp net9 gnd! gnd! NMOS W=480n L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=7.68u L=250n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_interface_compound_077
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr3_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=960n L=500n
MM0 Vbiasp Vinn net16 gnd! NMOS W=3.84u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
RR0 net15 gnd! 1.8k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_interface_compound_078
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=130n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 68k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=360n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_interface_compound_079
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr3_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM3 net011 Vinp net16 gnd! NMOS W=720n L=250n
MM0 net07 Vinn net16 gnd! NMOS W=7.68u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM1 net011 net07 vdd! vdd! PMOS W=5.76u L=130n
MM2 net07 net07 vdd! vdd! PMOS W=1.44u L=130n
MM5 Voutn net011 vdd! vdd! PMOS W=5.76u L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
RR0 net15 gnd! 1k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_interface_compound_080
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr14_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=480n L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=500n
RR0 Vbiasn net010 1.8k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end

* complex_subckt_interface_compound_081
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_npmos_cr7_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=960n L=720n
MM2 net12 net20 vdd! vdd! PMOS W=480n L=500n
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=360n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=960n L=360n
MM3 net16 Vinp net15 gnd! NMOS W=480n L=360n
MM0 net12 Vinn net15 gnd! NMOS W=480n L=360n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM6 Voutp net9 gnd! gnd! NMOS W=5.76u L=360n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=180n
MM0 neta neta vdd! vdd! PMOS W=360n L=720n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 270
RR0 vdd! net7 82k
RRF vdd! Vbiasn 330
MM1 net7 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR7_1 Biasn CR7_1
.end

* complex_subckt_interface_compound_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr14_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=480n L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=3.84u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=130n
MM0 net15 Vinn net21 gnd! NMOS W=3.84u L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=130n
MM0 net010 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=720n
RR0 Vbiasn net010 33k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end

* complex_subckt_interface_compound_083
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr14_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.92u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=7.68u L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=360n
MM0 net15 Vinn net21 gnd! NMOS W=480n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
RR0 Vbiasn net010 68k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end

* complex_subckt_interface_compound_084
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_npmos_cr13_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=2.88u L=250n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=720n L=180n
MM7 Voutp net19 net21 gnd! NMOS W=360n L=250n
MM3 net23 Vinp net15 gnd! NMOS W=960n L=130n
MM0 net21 Vinn net15 gnd! NMOS W=360n L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutn net24 net25 vdd PMOS W=7.68u L=360n
MM5 Voutp net20 net12 vdd PMOS W=1.92u L=360n
MM1 net25 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM10 neta Biasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=720n
MM0 neta neta vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end

* complex_subckt_interface_compound_085
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr16_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=180n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=3.84u L=130n
MM7 Voutp net19 net21 gnd! NMOS W=360n L=720n
MM3 net23 Vinp net15 gnd! NMOS W=720n L=1u
MM0 net21 Vinn net15 gnd! NMOS W=7.68u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutn net24 net25 vdd PMOS W=3.84u L=130n
MM5 Voutp net20 net12 vdd PMOS W=360n L=720n
MM1 net25 Vbiasp vdd! vdd! PMOS W=360n L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 470
RR1 Vbiasp gnd! 680
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=2.88u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end

* complex_subckt_interface_compound_086
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr14_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=2.88u L=360n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=480n L=130n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=720n L=360n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=1.92u L=180n
MM2 net37 net12 vdd! vdd! PMOS W=2.88u L=180n
MM1 net36 net23 vdd! vdd! PMOS W=3.84u L=360n
MM6 net35 net12 vdd! vdd! PMOS W=360n L=250n
MM5 net34 net23 vdd! vdd! PMOS W=360n L=500n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=1.92u L=720n
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=1.44u L=360n
MM3 net23 Vinp net17 gnd! NMOS W=3.84u L=1u
MM0 net12 Vinn net17 gnd! NMOS W=360n L=720n
MM4 net17 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM8 net33 net10 gnd! gnd! NMOS W=7.68u L=500n
MM7 net31 net10 gnd! gnd! NMOS W=1.44u L=250n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=1.44u L=130n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=5.76u L=1u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
RR0 Vbiasn net010 560
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR14_2 Biasn Biasp CR14_2
.end

* complex_subckt_interface_compound_087
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr6_3.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=250n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.44u L=720n
MM7 Voutp net19 net21 gnd! NMOS W=7.68u L=500n
MM3 net23 Vinp net15 gnd! NMOS W=5.76u L=180n
MM0 net21 Vinn net15 gnd! NMOS W=960n L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM6 Voutn net24 net25 vdd PMOS W=960n L=1u
MM5 Voutp net20 net12 vdd PMOS W=720n L=720n
MM1 net25 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=720n L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=360n L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=720n L=130n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=3.84u L=360n
MM5 net15 net15 gnd! gnd! NMOS W=7.68u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM6 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_088
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr12_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=130n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM1 net10 Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM2 Vbiasn net10 vdd! vdd! PMOS W=5.76u L=720n
RRF vdd! Vbiasn 330
RR0 vdd! net10 270
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end

* complex_subckt_interface_compound_089
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_cr5_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.44u L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 net22 Vinp net21 gnd! NMOS W=3.84u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=720n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=130n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* complex_subckt_interface_compound_090
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_l1_cr9_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=1u
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.92u L=500n
MM7 Voutp net19 net21 gnd! NMOS W=1.92u L=130n
MM3 net23 Vinp net15 gnd! NMOS W=480n L=360n
MM0 net21 Vinn net15 gnd! NMOS W=360n L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM6 Voutn net24 net25 vdd PMOS W=960n L=130n
MM5 Voutp net20 net12 vdd PMOS W=2.88u L=250n
MM1 net25 Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=480n L=250n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 560
RRF vdd! Vbiasn 330
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=1.92u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR9_1 Biasn CR9_1
.end

* complex_subckt_interface_compound_091
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=7.68u L=130n
MM7 Voutn net9 gnd! gnd! NMOS W=720n L=500n
MM3 net20 Vinp net16 gnd! NMOS W=960n L=500n
MM0 net11 Vinn net16 gnd! NMOS W=960n L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM6 net9 net11 vdd! vdd! PMOS W=1.44u L=360n
MM5 Voutn net20 vdd! vdd! PMOS W=1.44u L=500n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=500n
MM2 net11 net11 vdd! vdd! PMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=720n L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=960n L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=7.68u L=720n
MM5 net15 net15 gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM6 net15 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_092
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_l1_cr6_3.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=3.84u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=7.68u L=360n
MM7 Voutp net19 net21 gnd! NMOS W=960n L=180n
MM3 net23 Vinp net15 gnd! NMOS W=2.88u L=1u
MM0 net21 Vinn net15 gnd! NMOS W=360n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM6 Voutn net24 net25 vdd PMOS W=3.84u L=180n
MM5 Voutp net20 net12 vdd PMOS W=2.88u L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=720n L=250n
MM2 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=7.68u L=180n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=360n L=1u
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=2.88u L=180n
MM5 net15 net15 gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_093
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr3_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=5.76u L=360n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=2.88u L=250n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=720n L=360n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=7.68u L=500n
MM2 net37 net12 vdd! vdd! PMOS W=1.44u L=1u
MM1 net36 net23 vdd! vdd! PMOS W=1.92u L=360n
MM6 net35 net12 vdd! vdd! PMOS W=7.68u L=500n
MM5 net34 net23 vdd! vdd! PMOS W=360n L=720n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=480n L=130n
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=720n L=130n
MM3 net23 Vinp net17 gnd! NMOS W=5.76u L=250n
MM0 net12 Vinn net17 gnd! NMOS W=7.68u L=130n
MM4 net17 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM8 net33 net10 gnd! gnd! NMOS W=1.44u L=500n
MM7 net31 net10 gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=720n L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
RR0 net15 gnd! 120
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_interface_compound_094
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr4_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=480n L=1u
MM7 Voutp net19 net21 gnd! NMOS W=480n L=250n
MM3 net23 Vinp net15 gnd! NMOS W=480n L=500n
MM0 net21 Vinn net15 gnd! NMOS W=960n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM6 Voutn net24 net25 vdd PMOS W=1.44u L=1u
MM5 Voutp net20 net12 vdd PMOS W=480n L=720n
MM1 net25 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=720n L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=180n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=250n
MM9 net024 net024 net023 gnd! NMOS W=360n L=130n
MM7 net010 net010 net025 gnd! NMOS W=360n L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM0 Vbiasp net025 gnd! gnd! NMOS W=3.84u L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR4_2 Biasn Vbiasp CR4_2
.end

* complex_subckt_interface_compound_095
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=250n
MM0 net15 Vinn net21 gnd! NMOS W=720n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 270
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=180n
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_interface_compound_096
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pmos_l1_cr4_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=720n L=500n
MM2 net12 net20 vdd! vdd! PMOS W=960n L=180n
MM9 net9 net12 vdd! vdd! PMOS W=5.76u L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=720n
MM7 net9 net9 gnd! gnd! NMOS W=720n L=130n
MM3 net16 Vinp net15 gnd! NMOS W=2.88u L=500n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM6 Voutp net9 gnd! gnd! NMOS W=480n L=180n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.92u L=130n
MM8 net025 net010 net023 gnd! NMOS W=5.76u L=130n
MM9 net024 net024 net023 gnd! NMOS W=720n L=720n
MM7 net010 net010 net025 gnd! NMOS W=2.88u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.92u L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_interface_compound_097
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_npmos_cr4_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=130n
MM0 net07 Vinn net16 gnd! NMOS W=960n L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=250n
MM1 net011 net07 vdd! vdd! PMOS W=1.44u L=360n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=2.88u L=130n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=1u
MM0 neta neta vdd! vdd! PMOS W=480n L=1u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=500n
MM8 net025 net010 net023 gnd! NMOS W=720n L=360n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=500n
MM7 net010 net010 net025 gnd! NMOS W=360n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=7.68u L=720n
MM10 net024 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR4_2 Biasn Vbiasp CR4_2
.end

* complex_subckt_interface_compound_098
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=960n L=720n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=720n L=130n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=720n L=500n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=2.88u L=250n
MM2 net37 net12 vdd! vdd! PMOS W=5.76u L=360n
MM1 net36 net23 vdd! vdd! PMOS W=7.68u L=180n
MM6 net35 net12 vdd! vdd! PMOS W=1.44u L=720n
MM5 net34 net23 vdd! vdd! PMOS W=960n L=720n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=720n L=180n
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=1.44u L=1u
MM3 net23 Vinp net17 gnd! NMOS W=1.44u L=360n
MM0 net12 Vinn net17 gnd! NMOS W=7.68u L=360n
MM4 net17 Vbiasn gnd! gnd! NMOS W=360n L=360n
MM8 net33 net10 gnd! gnd! NMOS W=3.84u L=1u
MM7 net31 net10 gnd! gnd! NMOS W=1.44u L=180n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=5.76u L=1u
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* complex_subckt_interface_compound_099
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr3_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=720n L=1u
MM2 net12 net20 vdd! vdd! PMOS W=7.68u L=720n
MM9 net9 net12 vdd! vdd! PMOS W=480n L=130n
MM5 Voutp net16 vdd! vdd! PMOS W=1.44u L=720n
MM7 net9 net9 gnd! gnd! NMOS W=360n L=250n
MM3 net16 Vinp net15 gnd! NMOS W=3.84u L=180n
MM0 net12 Vinn net15 gnd! NMOS W=5.76u L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=720n L=500n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=960n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
RR0 net15 gnd! 1.5k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_interface_compound_100
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=5.76u L=180n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=3.84u L=130n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=5.76u L=250n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=3.84u L=250n
MM2 net37 net12 vdd! vdd! PMOS W=1.92u L=180n
MM1 net36 net23 vdd! vdd! PMOS W=1.92u L=1u
MM6 net35 net12 vdd! vdd! PMOS W=3.84u L=360n
MM5 net34 net23 vdd! vdd! PMOS W=960n L=180n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=2.88u L=130n
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=3.84u L=180n
MM3 net23 Vinp net17 gnd! NMOS W=7.68u L=720n
MM0 net12 Vinn net17 gnd! NMOS W=3.84u L=130n
MM4 net17 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM8 net33 net10 gnd! gnd! NMOS W=2.88u L=180n
MM7 net31 net10 gnd! gnd! NMOS W=2.88u L=360n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=1.92u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=250n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=720n L=500n
MM8 net025 net010 net023 gnd! NMOS W=720n L=130n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=360n
MM7 net010 net010 net025 gnd! NMOS W=360n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=360n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_interface_compound_101
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr5_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=960n L=130n
MM2 net17 net17 vdd! vdd! PMOS W=480n L=180n
MM7 net9 Vinn net13 net22 PMOS W=960n L=250n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=130n
MM5 net13 Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Voutp net9 gnd! gnd! NMOS W=1.92u L=250n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=720n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=250n
MM8 net15 net15 gnd! gnd! NMOS W=3.84u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=1u
MM8 net6 net6 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=5.76u L=130n
MM4 net15 net014 gnd! gnd! NMOS W=720n L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end

* complex_subckt_interface_compound_102
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_nmos_l1_cr4_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net12 net20 vdd! vdd! PMOS W=960n L=250n
MM9 net9 net12 vdd! vdd! PMOS W=3.84u L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=3.84u L=360n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=480n L=360n
MM0 net12 Vinn net15 gnd! NMOS W=960n L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM6 Voutp net9 gnd! gnd! NMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.92u L=250n
MM8 net025 net010 net023 gnd! NMOS W=2.88u L=720n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=720n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=960n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end

* complex_subckt_interface_compound_103
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr3_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=5.76u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=360n L=130n
MM3 net20 Vinp net16 gnd! NMOS W=1.44u L=500n
MM0 net11 Vinn net16 gnd! NMOS W=7.68u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM6 net9 net11 vdd! vdd! PMOS W=1.92u L=180n
MM5 Voutn net20 vdd! vdd! PMOS W=3.84u L=500n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=1u
MM2 net11 net11 vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
RR0 net15 gnd! 4.7k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_interface_compound_104
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_4_cr5_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=960n L=720n
MM0 net11 Vinn net13 gnd! NMOS W=3.84u L=500n
MM4 net13 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM6 net11 net18 net19 vdd! PMOS W=1.44u L=720n
MM5 Voutp net18 net20 vdd! PMOS W=960n L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.92u L=250n
MM2 net19 net11 vdd! vdd! PMOS W=2.88u L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=720n
MM4 net15 net014 gnd! gnd! NMOS W=480n L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end

* complex_subckt_interface_compound_105
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr6_3.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=3.84u L=1u
MM2 net17 net17 vdd! vdd! PMOS W=480n L=250n
MM7 net9 Vinn net13 net22 PMOS W=720n L=720n
MM6 net15 Vinp net13 net22 PMOS W=7.68u L=500n
MM5 net13 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=720n L=130n
MM0 net17 net15 gnd! gnd! NMOS W=2.88u L=180n
MM9 net9 net9 gnd! gnd! NMOS W=960n L=720n
MM8 net15 net15 gnd! gnd! NMOS W=1.92u L=130n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=1u
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=130n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=5.76u L=360n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=480n L=1u
MM5 net15 net15 gnd! gnd! NMOS W=1.92u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM6 net15 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_106
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_nmos_l1_cr4_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=720n L=180n
MM3 net011 Vinp net16 gnd! NMOS W=360n L=130n
MM0 net07 Vinn net16 gnd! NMOS W=360n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=720n
MM2 net07 net07 vdd! vdd! PMOS W=2.88u L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=480n L=360n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=480n L=720n
MM8 net025 net010 net023 gnd! NMOS W=960n L=1u
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=130n
MM7 net010 net010 net025 gnd! NMOS W=480n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end

* complex_subckt_interface_compound_107
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr6_3.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=2.88u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=130n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=3.84u L=180n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=5.76u L=180n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=5.76u L=180n
MM5 net15 net15 gnd! gnd! NMOS W=5.76u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_108
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=1.44u L=180n
MM2 net12 net20 vdd! vdd! PMOS W=5.76u L=130n
MM9 net9 net12 vdd! vdd! PMOS W=1.44u L=180n
MM5 Voutp net16 vdd! vdd! PMOS W=7.68u L=130n
MM7 net9 net9 gnd! gnd! NMOS W=720n L=500n
MM3 net16 Vinp net15 gnd! NMOS W=360n L=250n
MM0 net12 Vinn net15 gnd! NMOS W=3.84u L=360n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=960n L=360n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=480n L=250n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=2.88u L=360n
MM5 net15 net15 gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_109
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr3_2.sp
.SUBCKT single_ended_cascode_current_mirror_pmos Vbiasn2 Vbiasp Vbiasp2 Vinn
MM14 net025 net012 vdd! vdd! PMOS W=1.44u L=360n
MM13 net024 net012 vdd! vdd! PMOS W=480n L=500n
MM3 Voutp Vbiasp2 net025 vdd! PMOS W=360n L=130n
MM2 net012 Vbiasp2 net024 vdd! PMOS W=480n L=130n
MM7 net11 Vinn net14 net27 PMOS W=1.92u L=130n
MM6 net16 Vinp net14 net27 PMOS W=720n L=500n
MM5 net14 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM12 net29 net11 gnd! gnd! NMOS W=1.44u L=720n
MM11 net32 net16 gnd! gnd! NMOS W=5.76u L=250n
MM10 net33 net11 gnd! gnd! NMOS W=480n L=180n
MM4 net26 net16 gnd! gnd! NMOS W=5.76u L=360n
MM1 Voutp Vbiasn2 net29 gnd! NMOS W=720n L=180n
MM0 net012 Vbiasn2 net32 gnd! NMOS W=360n L=500n
MM9 net11 Vbiasn2 net33 gnd! NMOS W=1.44u L=720n
MM8 net16 Vbiasn2 net26 gnd! NMOS W=3.84u L=180n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=2.88u L=720n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
RR0 net15 gnd! 100
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=500n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp LG_Vbiasp2 Vinn single_ended_cascode_current_mirror_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_interface_compound_110
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr7_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=2.88u L=180n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=2.88u L=130n
MM7 Voutp net19 net21 gnd! NMOS W=7.68u L=1u
MM3 net23 Vinp net15 gnd! NMOS W=7.68u L=500n
MM0 net21 Vinn net15 gnd! NMOS W=2.88u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 Voutn net24 net25 vdd PMOS W=2.88u L=1u
MM5 Voutp net20 net12 vdd PMOS W=2.88u L=360n
MM1 net25 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM2 net12 Vbiasp vdd! vdd! PMOS W=720n L=500n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 33k
RR0 vdd! net7 270
RRF vdd! Vbiasn 390
MM1 net7 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR7_1 Biasn CR7_1
.end

* complex_subckt_interface_compound_111
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=360n L=130n
MM2 net12 net20 vdd! vdd! PMOS W=480n L=180n
MM9 net9 net12 vdd! vdd! PMOS W=360n L=720n
MM5 Voutp net16 vdd! vdd! PMOS W=3.84u L=360n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=250n
MM3 net16 Vinp net15 gnd! NMOS W=3.84u L=180n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=130n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM6 Voutp net9 gnd! gnd! NMOS W=7.68u L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.92u L=720n
MM8 net025 net010 net023 gnd! NMOS W=1.92u L=130n
MM9 net024 net024 net023 gnd! NMOS W=480n L=360n
MM7 net010 net010 net025 gnd! NMOS W=3.84u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_interface_compound_112
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr3_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM5 Voutn net22 vdd! vdd! PMOS W=5.76u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=7.68u L=130n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=720n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=1.44u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=1u
MM0 neta neta vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=130n
RR0 net15 gnd! 27k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR3_2 Biasn Vbiasp CR3_2
.end

* complex_subckt_interface_compound_113
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_pnmos_cr4_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM3 net011 Vinp net16 gnd! NMOS W=720n L=360n
MM0 net07 Vinn net16 gnd! NMOS W=1.44u L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM1 net011 net07 vdd! vdd! PMOS W=480n L=250n
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=1u
MM5 Voutn net011 vdd! vdd! PMOS W=720n L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=130n
MM8 net025 net010 net023 gnd! NMOS W=480n L=180n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=180n
MM7 net010 net010 net025 gnd! NMOS W=960n L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=2.88u L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=720n L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_interface_compound_114
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr2_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=3.84u L=250n
MM7 Voutp net19 net21 gnd! NMOS W=2.88u L=500n
MM3 net23 Vinp net15 gnd! NMOS W=2.88u L=180n
MM0 net21 Vinn net15 gnd! NMOS W=7.68u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM6 Voutn net24 net25 vdd PMOS W=2.88u L=180n
MM5 Voutp net20 net12 vdd PMOS W=360n L=720n
MM1 net25 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 3.9k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=720n L=360n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM1 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_interface_compound_115
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr3_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=130n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=2.88u L=720n
MM7 Voutp net19 net21 gnd! NMOS W=1.92u L=500n
MM3 net23 Vinp net15 gnd! NMOS W=960n L=130n
MM0 net21 Vinn net15 gnd! NMOS W=720n L=360n
MM4 net15 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 Voutn net24 net25 vdd PMOS W=3.84u L=360n
MM5 Voutp net20 net12 vdd PMOS W=360n L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM2 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
RR0 net15 gnd! 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_interface_compound_116
* source_path=corpus/db/complex/align_single_ended_pmos_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=7.68u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=3.84u L=130n
MM7 Voutp Vinn net10 net14 PMOS W=480n L=180n
MM6 net12 Vinp net10 net14 PMOS W=480n L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.44u L=1u
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=250n
MM9 net024 net024 net023 gnd! NMOS W=1.92u L=360n
MM7 net010 net010 net025 gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=960n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_interface_compound_117
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_cr5_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=720n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM1 Voutp net17 net20 gnd! NMOS W=960n L=720n
MM0 net13 net17 net19 gnd! NMOS W=5.76u L=720n
MM9 net20 net13 gnd! gnd! NMOS W=3.84u L=360n
MM8 net19 net13 gnd! gnd! NMOS W=480n L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=360n L=1u
MM4 net15 net014 gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end

* complex_subckt_interface_compound_118
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=130n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=250n
MM0 net15 Vinn net21 gnd! NMOS W=3.84u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=360n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 220
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=5.76u L=1u
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_interface_compound_119
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_cr6_3.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=2.88u L=250n
MM2 net12 net20 vdd! vdd! PMOS W=960n L=130n
MM9 net9 net12 vdd! vdd! PMOS W=1.92u L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=360n L=130n
MM7 net9 net9 gnd! gnd! NMOS W=7.68u L=250n
MM3 net16 Vinp net15 gnd! NMOS W=7.68u L=130n
MM0 net12 Vinn net15 gnd! NMOS W=720n L=180n
MM4 net15 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM6 Voutp net9 gnd! gnd! NMOS W=1.92u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=130n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=500n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=720n L=1u
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=3.84u L=130n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.44u L=500n
MM5 net15 net15 gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=360n L=250n
MM6 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_interface_compound_120
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_l1_cr16_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=360n L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=360n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=480n L=500n
MM7 Voutp net19 net21 gnd! NMOS W=360n L=1u
MM3 net23 Vinp net15 gnd! NMOS W=1.92u L=250n
MM0 net21 Vinn net15 gnd! NMOS W=1.44u L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM6 Voutn net24 net25 vdd PMOS W=3.84u L=360n
MM5 Voutp net20 net12 vdd PMOS W=360n L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM2 net12 Vbiasp vdd! vdd! PMOS W=480n L=250n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 5.6k
RR1 Vbiasp gnd! 33k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=3.84u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR16_1 Biasp CR16_1
.end
