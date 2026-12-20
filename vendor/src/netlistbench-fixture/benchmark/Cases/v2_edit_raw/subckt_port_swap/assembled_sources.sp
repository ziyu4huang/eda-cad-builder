* medium_subckt_port_swap_001
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr2_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 net011 Vinp net16 gnd! NMOS W=3.84u L=360n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=500n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=720n
MM2 net07 net07 vdd! vdd! PMOS W=5.76u L=250n
MM5 Voutn net011 vdd! vdd! PMOS W=2.88u L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 82k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=1u
MM0 net12 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_port_swap_002
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr3_2.sp
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=1.44u L=360n
MM0 Voutp Vinn net16 gnd! NMOS W=720n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=960n L=1u
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=2.88u L=250n
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=480n L=500n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=7.68u L=250n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT LG_load_biasp_LV Biasn Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=960n L=180n
MM3 net8 Vbiasp2 vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasp2 Vbiasp2 net8 vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
RR0 net15 gnd! 10k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=3.84u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp_LV Biasn LG_Vbiasp2 LG_load_biasp_LV
xibCR3_2 Biasn Vbiasp CR3_2
.end

* medium_subckt_port_swap_003
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_npmos_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=3.84u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=5.76u L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=360n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=2.88u L=360n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 net010 Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=250n
RR0 Vbiasn net010 820
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Biasn Vbiasp CR14_2
.end

* medium_subckt_port_swap_004
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr16_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=7.68u L=500n
MM9 net38 net35 gnd! gnd! NMOS W=1.92u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=1.92u L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM11 net33 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net38 Vinn net33 net39 PMOS W=3.84u L=130n
MM7 net35 Vinp net33 net39 PMOS W=5.76u L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=1u
MM8 net6 net6 gnd! gnd! NMOS W=480n L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 5.6k
RR1 Vbiasp gnd! 390
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_005
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr12_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=360n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=720n
MM5 net11 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Voutp net17 net20 gnd! NMOS W=1.44u L=360n
MM0 net13 net17 net19 gnd! NMOS W=2.88u L=1u
MM9 net20 net13 gnd! gnd! NMOS W=1.92u L=180n
MM8 net19 net13 gnd! gnd! NMOS W=960n L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM1 net10 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasn net10 vdd! vdd! PMOS W=720n L=1u
RRF vdd! Vbiasn 1.8k
RR0 vdd! net10 12k
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR12_1 Biasn CR12_1
.end

* medium_subckt_port_swap_006
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr16_1.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=360n L=1u
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=1.44u L=500n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=480n L=720n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=360n L=500n
MM5 net13 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM7 Voutp1 Vinn net13 net20 PMOS W=720n L=360n
MM6 Voutp2 Vinp net13 net20 PMOS W=360n L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=720n L=500n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 3.3k
RR1 Vbiasp gnd! 22k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=3.84u L=180n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_007
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr9_1.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=360n L=130n
MM6 Voutn Vinp net12 net16 PMOS W=1.44u L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 56k
RRF vdd! Vbiasn 8.2k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_port_swap_008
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

* medium_subckt_port_swap_009
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM1 net011 net07 vdd! vdd! PMOS W=1.92u L=360n
MM2 net07 net07 vdd! vdd! PMOS W=360n L=360n
MM5 Voutn net011 vdd! vdd! PMOS W=480n L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 12k
RR0 vdd! net7 39k
RRF vdd! Vbiasn 27k
MM1 net7 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end

* medium_subckt_port_swap_010
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr2_2.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=480n L=250n
MM6 net13 Vinp net11 net18 PMOS W=3.84u L=180n
MM5 net11 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Voutp net17 net20 gnd! NMOS W=720n L=1u
MM0 net13 net17 net19 gnd! NMOS W=960n L=500n
MM9 net20 net13 gnd! gnd! NMOS W=5.76u L=250n
MM8 net19 net13 gnd! gnd! NMOS W=360n L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 22k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.92u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 net12 Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_port_swap_011
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=500n
MM2 net17 net17 vdd! vdd! PMOS W=720n L=1u
MM7 net9 Vinn net13 net22 PMOS W=360n L=720n
MM6 net15 Vinp net13 net22 PMOS W=960n L=180n
MM5 net13 Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=1u
MM9 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=1.44u L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_port_swap_012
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

* medium_subckt_port_swap_013
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_cr15_1.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=3.84u L=360n
MM6 net13 Vinp net11 net18 PMOS W=1.44u L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM1 Voutp net17 net20 gnd! NMOS W=5.76u L=180n
MM0 net13 net17 net19 gnd! NMOS W=960n L=500n
MM9 net20 net13 gnd! gnd! NMOS W=720n L=720n
MM8 net19 net13 gnd! gnd! NMOS W=480n L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 39k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_014
* source_path=corpus/db/medium/align_single_ended_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=1u
MM0 Vbiasp Vinn net16 gnd! NMOS W=5.76u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=500n
RR0 net15 gnd! 560
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_015
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr5_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=480n L=360n
MM6 Voutn Vinp net12 net16 PMOS W=7.68u L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=720n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=7.68u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_port_swap_016
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_cr3_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=720n L=720n
MM0 net11 Vinn net13 gnd! NMOS W=1.44u L=130n
MM4 net13 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 net11 net18 net19 vdd! PMOS W=7.68u L=1u
MM5 Voutp net18 net20 vdd! PMOS W=3.84u L=250n
MM1 net20 net11 vdd! vdd! PMOS W=1.44u L=720n
MM2 net19 net11 vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=2.88u L=360n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
RR0 net15 gnd! 12k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_017
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr7_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=3.84u L=500n
MM2 net12 net20 vdd! vdd! PMOS W=720n L=180n
MM9 net9 net12 vdd! vdd! PMOS W=2.88u L=720n
MM5 Voutp net16 vdd! vdd! PMOS W=1.92u L=720n
MM7 net9 net9 gnd! gnd! NMOS W=5.76u L=130n
MM3 net16 Vinp net15 gnd! NMOS W=7.68u L=130n
MM0 net12 Vinn net15 gnd! NMOS W=960n L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM6 Voutp net9 gnd! gnd! NMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 470
RR0 vdd! net7 120
RRF vdd! Vbiasn 8.2k
MM1 net7 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=720n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end

* medium_subckt_port_swap_018
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr9_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=360n
MM0 Vbiasp Vinn net16 gnd! NMOS W=480n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM10 neta Biasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=130n
MM0 neta neta vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 150
RRF vdd! Vbiasn 1.2k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_port_swap_019
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.44u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=360n L=500n
MM3 net20 Vinp net16 gnd! NMOS W=2.88u L=1u
MM0 net11 Vinn net16 gnd! NMOS W=720n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6 net9 net11 vdd! vdd! PMOS W=360n L=360n
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=130n
MM1 net20 net20 vdd! vdd! PMOS W=2.88u L=180n
MM2 net11 net11 vdd! vdd! PMOS W=1.92u L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
RR0 Vbiasn net010 22k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_port_swap_020
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr15_1.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=7.68u L=180n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=5.76u L=1u
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=7.68u L=130n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=2.88u L=180n
MM5 net13 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM7 Voutp1 Vinn net13 net20 PMOS W=360n L=500n
MM6 Voutp2 Vinp net13 net20 PMOS W=960n L=180n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=960n L=360n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=360n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 22k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_021
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr14_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=3.84u L=180n
MM2 net17 net17 vdd! vdd! PMOS W=960n L=180n
MM7 net9 Vinn net13 net22 PMOS W=3.84u L=250n
MM6 net15 Vinp net13 net22 PMOS W=360n L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Voutp net9 gnd! gnd! NMOS W=1.92u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=250n
MM9 net9 net9 gnd! gnd! NMOS W=1.92u L=360n
MM8 net15 net15 gnd! gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
RR0 Vbiasn net010 100k
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR14_2 Biasn Vbiasp CR14_2
.end

* medium_subckt_port_swap_022
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=7.68u L=720n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=7.68u L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM11 net33 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM10 net38 Vinn net33 net39 PMOS W=720n L=720n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=1u
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
RR0 net15 gnd! 100k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_023
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr11_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 820
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=1.44u L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=1.44u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_port_swap_024
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=250n
MM0 net07 Vinn net16 gnd! NMOS W=3.84u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM1 net011 net07 vdd! vdd! PMOS W=480n L=500n
MM2 net07 net07 vdd! vdd! PMOS W=960n L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=3.84u L=180n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
RR0 Vbiasn net010 8.2k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_port_swap_025
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr9_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=360n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=5.76u L=130n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 68k
RRF vdd! Vbiasn 1.8k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=960n L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_port_swap_026
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 470
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=1.44u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end

* medium_subckt_port_swap_027
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=180n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=360n
MM4 net15 net014 gnd! gnd! NMOS W=2.88u L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_port_swap_028
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr9_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.92u L=720n
MM7 Voutn net9 gnd! gnd! NMOS W=1.92u L=500n
MM3 net20 Vinp net16 gnd! NMOS W=480n L=180n
MM0 net11 Vinn net16 gnd! NMOS W=480n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM6 net9 net11 vdd! vdd! PMOS W=5.76u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=3.84u L=250n
MM1 net20 net20 vdd! vdd! PMOS W=360n L=720n
MM2 net11 net11 vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 2.7k
RRF vdd! Vbiasn 270
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR9_1 Biasn CR9_1
.end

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

* medium_subckt_port_swap_030
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr5_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 net011 Vinp net16 gnd! NMOS W=360n L=1u
MM0 net07 Vinn net16 gnd! NMOS W=7.68u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM1 net011 net07 vdd! vdd! PMOS W=960n L=1u
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=720n L=720n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=360n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_port_swap_031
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

* medium_subckt_port_swap_032
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_cr15_1.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=360n L=130n
MM3 net29 Vinp net12 net22 PMOS W=960n L=720n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=1.44u L=720n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=960n L=180n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=480n L=360n
MM2 net25 net16 vdd! vdd! PMOS W=7.68u L=250n
MM1 net24 net16 vdd! vdd! PMOS W=2.88u L=360n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=480n L=130n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=2.88u L=1u
MM8 net16 Vbiasn2 net29 gnd! NMOS W=360n L=250n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=480n L=500n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=1.44u L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=720n L=250n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 1.5k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_033
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pmos_l1_cr3_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=360n L=500n
MM0 net11 Vinn net13 gnd! NMOS W=2.88u L=720n
MM4 net13 Vbiasn gnd! gnd! NMOS W=960n L=130n
MM6 net11 net18 net19 vdd! PMOS W=3.84u L=250n
MM5 Voutp net18 net20 vdd! PMOS W=480n L=500n
MM1 net20 net11 vdd! vdd! PMOS W=1.44u L=180n
MM2 net19 net11 vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
RR0 net15 gnd! 5.6k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_034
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

* medium_subckt_port_swap_035
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_LV_cr16_1.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=480n L=500n
MM9 net21 net12 gnd! gnd! NMOS W=720n L=720n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=3.84u L=360n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=960n L=1u
MM3 net32 Vinp net10 gnd! NMOS W=960n L=360n
MM0 net26 Vinn net10 gnd! NMOS W=360n L=500n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=5.76u L=1u
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=2.88u L=130n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=1.44u L=180n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=960n L=130n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=3.84u L=130n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=960n L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=720n L=500n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 3.9k
RR1 Vbiasp gnd! 5.6k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=3.84u L=360n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_036
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr14_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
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
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_port_swap_037
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=180n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=2.88u L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_port_swap_038
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_4_cr15_1.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=250n
MM8 net12 net12 gnd! gnd! NMOS W=480n L=1u
MM7 Voutp Vinn net10 net14 PMOS W=3.84u L=130n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=130n
MM5 net10 Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 820
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_039
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr14_2.sp
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=2.88u L=1u
MM8 net12 net12 gnd! gnd! NMOS W=3.84u L=1u
MM7 Voutp Vinn net10 net14 PMOS W=960n L=720n
MM6 net12 Vinp net10 net14 PMOS W=7.68u L=130n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
RR0 Vbiasn net010 100
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR14_2 Biasn Vbiasp CR14_2
.end

* medium_subckt_port_swap_040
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

* medium_subckt_port_swap_041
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

* medium_subckt_port_swap_043
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr11_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=2.88u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 4.7k
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 net9 net9 vdd! vdd! PMOS W=960n L=180n
MM2 Vbiasn net9 vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_port_swap_044
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_npmos_cr9_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=1.44u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=1.92u L=500n
MM7 net9 Vinn net13 net22 PMOS W=2.88u L=500n
MM6 net15 Vinp net13 net22 PMOS W=960n L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 Voutp net9 gnd! gnd! NMOS W=2.88u L=250n
MM0 net17 net15 gnd! gnd! NMOS W=720n L=1u
MM9 net9 net9 gnd! gnd! NMOS W=960n L=250n
MM8 net15 net15 gnd! gnd! NMOS W=1.44u L=360n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM10 neta Biasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=960n L=180n
MM0 neta neta vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 39k
RRF vdd! Vbiasn 680
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=480n L=180n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_port_swap_045
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_cr16_1.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=360n L=250n
MM9 net21 net12 gnd! gnd! NMOS W=5.76u L=1u
MM8 net12 Vbiasn2 net27 gnd! NMOS W=360n L=180n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=1.92u L=130n
MM3 net32 Vinp net10 gnd! NMOS W=5.76u L=500n
MM0 net26 Vinn net10 gnd! NMOS W=960n L=1u
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=2.88u L=720n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=480n L=180n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=3.84u L=720n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=360n L=720n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=360n L=1u
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=5.76u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 82k
RR1 Vbiasp gnd! 1k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=720n L=500n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_046
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr4_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.44u L=130n
MM6 Voutn Vinp net12 net16 PMOS W=720n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=960n L=360n
MM8 net025 net010 net023 gnd! NMOS W=7.68u L=130n
MM9 net024 net024 net023 gnd! NMOS W=3.84u L=720n
MM7 net010 net010 net025 gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=360n
MM10 net024 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end

* medium_subckt_port_swap_047
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr13_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=7.68u L=180n
MM2 net17 net17 vdd! vdd! PMOS W=1.44u L=720n
MM7 net9 Vinn net13 net22 PMOS W=960n L=250n
MM6 net15 Vinp net13 net22 PMOS W=7.68u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=480n L=180n
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_port_swap_048
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pmos_l1_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=480n L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=180n
MM0 net15 Vinn net21 gnd! NMOS W=7.68u L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=720n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_port_swap_049
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr3_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=1u
RR0 net15 gnd! 47k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_050
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pnmos_4_cr15_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=360n L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=7.68u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=1.92u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=960n L=1u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 47k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_051
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr14_2.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=1.44u L=500n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=2.88u L=360n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=960n L=130n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=7.68u L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=720n L=180n
MM7 Voutp1 Vinn net13 net20 PMOS W=720n L=130n
MM6 Voutp2 Vinp net13 net20 PMOS W=1.44u L=360n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=2.88u L=500n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=960n L=500n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
RR0 Vbiasn net010 1.2k
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_port_swap_052
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr15_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=500n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=180n
MM8 net35 net35 gnd! gnd! NMOS W=480n L=250n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM11 net33 Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net38 Vinn net33 net39 PMOS W=7.68u L=130n
MM7 net35 Vinp net33 net39 PMOS W=2.88u L=360n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 2.7k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR15_1 Biasp CR15_1
.end

* medium_subckt_port_swap_053
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=720n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=480n L=500n
MM4 net15 net014 gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=720n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM6 net014 Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_port_swap_054
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_cr16_1.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=3.84u L=180n
MM7 Voutn net9 gnd! gnd! NMOS W=5.76u L=1u
MM3 net20 Vinp net16 gnd! NMOS W=960n L=130n
MM0 net11 Vinn net16 gnd! NMOS W=480n L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM6 net9 net11 vdd! vdd! PMOS W=5.76u L=1u
MM5 Voutn net20 vdd! vdd! PMOS W=360n L=500n
MM1 net20 net20 vdd! vdd! PMOS W=960n L=360n
MM2 net11 net11 vdd! vdd! PMOS W=2.88u L=130n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 33k
RR1 Vbiasp gnd! 18k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=720n L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_055
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_nmos_l1_cr13_1.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=1u
MM9 net9 net12 vdd! vdd! PMOS W=3.84u L=1u
MM5 Voutp net16 vdd! vdd! PMOS W=480n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=1u
MM3 net16 Vinp net15 gnd! NMOS W=5.76u L=360n
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=180n
MM6 Voutp net9 gnd! gnd! NMOS W=720n L=180n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR13_2 Biasn Vbiasp CR13_2
.end

* medium_subckt_port_swap_056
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

* medium_subckt_port_swap_057
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM3 net011 Vinp net16 gnd! NMOS W=2.88u L=130n
MM0 net07 Vinn net16 gnd! NMOS W=720n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM1 net011 net07 vdd! vdd! PMOS W=480n L=180n
MM2 net07 net07 vdd! vdd! PMOS W=5.76u L=360n
MM5 Voutn net011 vdd! vdd! PMOS W=7.68u L=500n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=250n
RR0 Vbiasn net010 8.2k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end

* medium_subckt_port_swap_058
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr2_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=3.84u L=1u
MM9 net38 net35 gnd! gnd! NMOS W=1.44u L=180n
MM8 net35 net35 gnd! gnd! NMOS W=1.92u L=720n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM11 net33 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM10 net38 Vinn net33 net39 PMOS W=360n L=720n
MM7 net35 Vinp net33 net39 PMOS W=720n L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 68k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* medium_subckt_port_swap_059
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr16_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM5 Voutn net22 vdd! vdd! PMOS W=480n L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM3 net22 Vinp net21 gnd! NMOS W=720n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=720n L=130n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=720n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 3.9k
RR1 Vbiasp gnd! 82k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=5.76u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end

* medium_subckt_port_swap_060
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr4_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=360n L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=960n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=1.44u L=500n
MM8 net025 net010 net023 gnd! NMOS W=7.68u L=180n
MM9 net024 net024 net023 gnd! NMOS W=2.88u L=500n
MM7 net010 net010 net025 gnd! NMOS W=7.68u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=130n
MM10 net024 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR4_2 Biasn Vbiasp CR4_2
.end

* medium_subckt_port_swap_061
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=480n L=1u
MM0 neta neta vdd! vdd! PMOS W=7.68u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=7.68u L=500n
MM4 net15 net014 gnd! gnd! NMOS W=3.84u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* medium_subckt_port_swap_062
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_npmos_cr11_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=1.92u L=360n
MM9 net38 net35 gnd! gnd! NMOS W=480n L=180n
MM8 net35 net35 gnd! gnd! NMOS W=480n L=130n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM11 net33 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM10 net38 Vinn net33 net39 PMOS W=720n L=360n
MM7 net35 Vinp net33 net39 PMOS W=480n L=500n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM10 neta Biasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=960n L=130n
MM0 neta neta vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 2.2k
MM1 net9 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=3.84u L=250n
MM2 Vbiasn net9 vdd! vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_port_swap_063
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr11_1.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=960n L=250n
MM2 net17 net17 vdd! vdd! PMOS W=2.88u L=130n
MM7 net9 Vinn net13 net22 PMOS W=720n L=130n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM1 Voutp net9 gnd! gnd! NMOS W=960n L=130n
MM0 net17 net15 gnd! gnd! NMOS W=960n L=720n
MM9 net9 net9 gnd! gnd! NMOS W=7.68u L=1u
MM8 net15 net15 gnd! gnd! NMOS W=360n L=360n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 100
MM1 net9 Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=480n L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=480n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR11_1 Biasn CR11_1
.end

* medium_subckt_port_swap_064
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr12_1.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=720n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=720n
MM4 net16 Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM1 net10 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=960n L=720n
RRF vdd! Vbiasn 12k
RR0 vdd! net10 6.8k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end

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
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=360n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_port_swap_066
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

* medium_subckt_port_swap_067
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_cr3_2.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=3.84u L=250n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=5.76u L=130n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=2.88u L=500n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=1.44u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM7 Voutp1 Vinn net13 net20 PMOS W=2.88u L=720n
MM6 Voutp2 Vinp net13 net20 PMOS W=360n L=250n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=7.68u L=180n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=2.88u L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
RR0 net15 gnd! 6.8k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=360n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_068
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pmos_cr9_1.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=1.44u L=720n
MM9 net38 net35 gnd! gnd! NMOS W=2.88u L=250n
MM8 net35 net35 gnd! gnd! NMOS W=5.76u L=360n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM11 net33 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM10 net38 Vinn net33 net39 PMOS W=5.76u L=180n
MM7 net35 Vinp net33 net39 PMOS W=3.84u L=180n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 1.2k
RRF vdd! Vbiasn 33k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=3.84u L=130n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR9_1 Biasn CR9_1
.end

* medium_subckt_port_swap_069
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr3_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=360n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
RR0 net15 gnd! 390
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end

* medium_subckt_port_swap_070
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_cr5_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=480n L=130n
MM0 Vbiasp Vinn net16 gnd! NMOS W=2.88u L=360n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=130n
MM4 net15 net014 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM6 net014 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR5_2 Biasn Biasp CR5_2
.end

* complex_subckt_port_swap_071
* source_path=corpus/db/complex/align_single_ended_cascode_pmos_LG_load_biasn_cr4_2.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=7.68u L=180n
MM3 net29 Vinp net12 net22 PMOS W=480n L=180n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=960n L=250n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=360n L=500n
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=2.88u L=180n
MM2 net25 net16 vdd! vdd! PMOS W=7.68u L=1u
MM1 net24 net16 vdd! vdd! PMOS W=1.92u L=720n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=360n L=1u
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=1.44u L=360n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=720n L=720n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=2.88u L=180n
.ENDS
.SUBCKT LG_load_biasn Vbiasn1 Vbiasn2 Biasp
MM15 Vbiasn2 Vbiasn2 Vbiasn1 gnd! NMOS W=480n L=250n
MM13 Vbiasn1 Vbiasn1 gnd! gnd! NMOS W=360n L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=960n L=130n
MM8 net025 net010 net023 gnd! NMOS W=360n L=1u
MM9 net024 net024 net023 gnd! NMOS W=720n L=250n
MM7 net010 net010 net025 gnd! NMOS W=5.76u L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn Biasp LG_Vbiasn1 LG_Vbiasn2 LG_load_biasn
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_072
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=1.92u L=720n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=2.88u L=1u
MM7 Voutp net19 net21 gnd! NMOS W=360n L=250n
MM3 net23 Vinp net15 gnd! NMOS W=3.84u L=500n
MM0 net21 Vinn net15 gnd! NMOS W=360n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM6 Voutn net24 net25 vdd PMOS W=960n L=1u
MM5 Voutp net20 net12 vdd PMOS W=3.84u L=180n
MM1 net25 Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM2 net12 Vbiasp vdd! vdd! PMOS W=720n L=500n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

* complex_subckt_port_swap_073
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr2_2.sp
.SUBCKT single_ended_cascode_current_mirror Vbiasn Vbiasn2 Vbiasp2 Vinn Vinp
MM12 net12 Vbiasp2 net37 vdd! PMOS W=1.44u L=720n
MM11 net23 Vbiasp2 net36 vdd! PMOS W=720n L=360n
MM10 net10 Vbiasp2 net35 vdd! PMOS W=720n L=500n
MM9 Voutn Vbiasp2 net34 vdd! PMOS W=360n L=500n
MM2 net37 net12 vdd! vdd! PMOS W=2.88u L=360n
MM1 net36 net23 vdd! vdd! PMOS W=3.84u L=500n
MM6 net35 net12 vdd! vdd! PMOS W=3.84u L=500n
MM5 net34 net23 vdd! vdd! PMOS W=720n L=180n
MM14 net10 Vbiasn2 net33 gnd! NMOS W=480n L=1u
MM13 Voutn Vbiasn2 net31 gnd! NMOS W=960n L=180n
MM3 net23 Vinp net17 gnd! NMOS W=1.92u L=250n
MM0 net12 Vinn net17 gnd! NMOS W=1.44u L=720n
MM4 net17 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM8 net33 net10 gnd! gnd! NMOS W=480n L=720n
MM7 net31 net10 gnd! gnd! NMOS W=5.76u L=720n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=960n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=5.76u L=500n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 18k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=7.68u L=720n
MM0 net12 Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasn2 LG_Vbiasp2 Vinn Vinp single_ended_cascode_current_mirror
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_port_swap_074
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=360n L=360n
MM2 net17 net17 vdd! vdd! PMOS W=3.84u L=130n
MM7 net9 Vinn net13 net22 PMOS W=480n L=180n
MM6 net15 Vinp net13 net22 PMOS W=1.44u L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM1 Voutp net9 gnd! gnd! NMOS W=7.68u L=1u
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=720n
MM9 net9 net9 gnd! gnd! NMOS W=2.88u L=130n
MM8 net15 net15 gnd! gnd! NMOS W=960n L=1u
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=130n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.92u L=500n
MM5 net15 net15 gnd! gnd! NMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_port_swap_075
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_cr4_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=1.92u L=180n
MM0 net11 Vinn net13 gnd! NMOS W=720n L=360n
MM4 net13 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM6 net11 net18 net19 vdd! PMOS W=7.68u L=180n
MM5 Voutp net18 net20 vdd! PMOS W=7.68u L=500n
MM1 net20 net11 vdd! vdd! PMOS W=5.76u L=500n
MM2 net19 net11 vdd! vdd! PMOS W=720n L=1u
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=960n L=1u
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=5.76u L=720n
MM8 net025 net010 net023 gnd! NMOS W=480n L=180n
MM9 net024 net024 net023 gnd! NMOS W=1.92u L=1u
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=180n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_076
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr2_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=1.44u L=250n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=960n L=1u
MM7 Voutp net19 net21 gnd! NMOS W=3.84u L=250n
MM3 net23 Vinp net15 gnd! NMOS W=1.92u L=250n
MM0 net21 Vinn net15 gnd! NMOS W=2.88u L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 Voutn net24 net25 vdd PMOS W=7.68u L=500n
MM5 Voutp net20 net12 vdd PMOS W=3.84u L=500n
MM1 net25 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 180
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_port_swap_077
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr6_3.sp
.SUBCKT single_ended_low_voltage_cascode_pmos Vbiasp Vinn Vinp Voutp
MM7 Voutp Vinn net11 net18 PMOS W=2.88u L=360n
MM6 net13 Vinp net11 net18 PMOS W=960n L=500n
MM5 net11 Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Voutp net17 net20 gnd! NMOS W=360n L=130n
MM0 net13 net17 net19 gnd! NMOS W=360n L=180n
MM9 net20 net13 gnd! gnd! NMOS W=1.44u L=1u
MM8 net19 net13 gnd! gnd! NMOS W=360n L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=500n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=1.92u L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=5.76u L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=7.68u L=1u
MM5 net15 net15 gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=960n L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_low_voltage_cascode_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_port_swap_078
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr5_2.sp
.SUBCKT single_ended_cascode_current_mirror_pmos Vbiasn2 Vbiasp Vbiasp2 Vinn
MM14 net025 net012 vdd! vdd! PMOS W=720n L=250n
MM13 net024 net012 vdd! vdd! PMOS W=7.68u L=130n
MM3 Voutp Vbiasp2 net025 vdd! PMOS W=2.88u L=130n
MM2 net012 Vbiasp2 net024 vdd! PMOS W=480n L=180n
MM7 net11 Vinn net14 net27 PMOS W=2.88u L=130n
MM6 net16 Vinp net14 net27 PMOS W=3.84u L=500n
MM5 net14 Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM12 net29 net11 gnd! gnd! NMOS W=2.88u L=500n
MM11 net32 net16 gnd! gnd! NMOS W=7.68u L=1u
MM10 net33 net11 gnd! gnd! NMOS W=3.84u L=720n
MM4 net26 net16 gnd! gnd! NMOS W=720n L=360n
MM1 Voutp Vbiasn2 net29 gnd! NMOS W=960n L=180n
MM0 net012 Vbiasn2 net32 gnd! NMOS W=480n L=500n
MM9 net11 Vbiasn2 net33 gnd! NMOS W=1.44u L=720n
MM8 net16 Vbiasn2 net26 gnd! NMOS W=3.84u L=130n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=3.84u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=3.84u L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=720n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.92u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp LG_Vbiasp2 Vinn single_ended_cascode_current_mirror_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR5_2 Biasn Biasp CR5_2
.end

* complex_subckt_port_swap_079
* source_path=corpus/db/complex/align_single_ended_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=360n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=720n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=7.68u L=360n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=180n
MM9 net024 net024 net023 gnd! NMOS W=480n L=130n
MM7 net010 net010 net025 gnd! NMOS W=2.88u L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM0 Vbiasp net025 gnd! gnd! NMOS W=5.76u L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_080
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.92u L=500n
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=720n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=720n L=130n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=1u
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=360n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=360n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 100
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=960n L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

* complex_subckt_port_swap_081
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr4_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=360n L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM5 Voutn net22 vdd! vdd! PMOS W=360n L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=720n L=500n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=180n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=7.68u L=180n
MM8 net025 net010 net023 gnd! NMOS W=2.88u L=1u
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=130n
MM7 net010 net010 net025 gnd! NMOS W=2.88u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=5.76u L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_082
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

* complex_subckt_port_swap_083
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr9_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=2.88u L=250n
MM1 net22 Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM5 Voutn net22 vdd! vdd! PMOS W=2.88u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 net22 Vinp net21 gnd! NMOS W=7.68u L=130n
MM0 net15 Vinn net21 gnd! NMOS W=7.68u L=360n
MM4 net21 Vbiasn gnd! gnd! NMOS W=720n L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=960n L=130n
MM0 neta neta vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 820
RRF vdd! Vbiasn 5.6k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=360n L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR9_1 Biasn CR9_1
.end

* complex_subckt_port_swap_084
* source_path=corpus/db/complex/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr4_2.sp
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinn Vinp Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=1.92u L=360n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=480n L=1u
MM9 net10 net14 gnd! gnd! NMOS W=960n L=130n
MM8 net013 net14 gnd! gnd! NMOS W=960n L=250n
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM7 Voutp Vinn net12 net19 PMOS W=3.84u L=180n
MM6 net14 Vinp net12 net19 PMOS W=7.68u L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=480n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=3.84u L=500n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=1u
MM8 net025 net010 net023 gnd! NMOS W=360n L=180n
MM9 net024 net024 net023 gnd! NMOS W=5.76u L=130n
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=360n L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp Vinn Vinp Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_085
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_cr3_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=500n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.92u L=180n
MM7 Voutp net19 net21 gnd! NMOS W=3.84u L=360n
MM3 net23 Vinp net15 gnd! NMOS W=480n L=500n
MM0 net21 Vinn net15 gnd! NMOS W=3.84u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM6 Voutn net24 net25 vdd PMOS W=480n L=180n
MM5 Voutp net20 net12 vdd PMOS W=960n L=130n
MM1 net25 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM2 net12 Vbiasp vdd! vdd! PMOS W=960n L=130n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=130n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
RR0 net15 gnd! 3.3k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_port_swap_086
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
MM7 Voutn net9 gnd! gnd! NMOS W=5.76u L=130n
MM3 net20 Vinp net16 gnd! NMOS W=1.44u L=720n
MM0 net11 Vinn net16 gnd! NMOS W=3.84u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM6 net9 net11 vdd! vdd! PMOS W=480n L=500n
MM5 Voutn net20 vdd! vdd! PMOS W=1.44u L=130n
MM1 net20 net20 vdd! vdd! PMOS W=720n L=130n
MM2 net11 net11 vdd! vdd! PMOS W=960n L=180n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM0 Vbiasp net6 gnd! gnd! NMOS W=7.68u L=250n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=480n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM0 net010 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
RR0 Vbiasn net010 22k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end

* complex_subckt_port_swap_087
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_cr14_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=360n L=360n
MM2 net17 net17 vdd! vdd! PMOS W=2.88u L=500n
MM7 net9 Vinn net13 net22 PMOS W=480n L=130n
MM6 net15 Vinp net13 net22 PMOS W=1.44u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM1 Voutp net9 gnd! gnd! NMOS W=720n L=720n
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=250n
MM9 net9 net9 gnd! gnd! NMOS W=5.76u L=720n
MM8 net15 net15 gnd! gnd! NMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.92u L=180n
MM8 net6 net6 gnd! gnd! NMOS W=1.44u L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=250n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=720n
RR0 Vbiasn net010 180
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR14_2 Biasn Biasp CR14_2
.end

* complex_subckt_port_swap_088
* source_path=corpus/db/complex/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr6_3.sp
.SUBCKT single_ended_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp
MM4 net28 Vinn net12 net22 PMOS W=1.44u L=180n
MM3 net29 Vinp net12 net22 PMOS W=480n L=250n
MM0 net12 Vbiasp1 vdd! vdd! PMOS W=5.76u L=720n
MM6 net16 Vbiasp2 net25 vdd! PMOS W=1.92u L=1u
MM5 Voutp Vbiasp2 net24 vdd! PMOS W=960n L=250n
MM2 net25 net16 vdd! vdd! PMOS W=360n L=720n
MM1 net24 net16 vdd! vdd! PMOS W=480n L=500n
MM10 net29 Vbiasn1 gnd! gnd! NMOS W=360n L=720n
MM9 net28 Vbiasn1 gnd! gnd! NMOS W=1.92u L=360n
MM8 net16 Vbiasn2 net29 gnd! NMOS W=960n L=360n
MM7 Voutp Vbiasn2 net28 gnd! NMOS W=7.68u L=250n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=1.44u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=1u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=960n L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=480n L=500n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.44u L=130n
MM5 net15 net15 gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp single_ended_cascode_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_port_swap_089
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr4_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=1u
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.92u L=500n
MM7 Voutp net19 net21 gnd! NMOS W=2.88u L=720n
MM3 net23 Vinp net15 gnd! NMOS W=7.68u L=130n
MM0 net21 Vinn net15 gnd! NMOS W=960n L=1u
MM4 net15 Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM6 Voutn net24 net25 vdd PMOS W=360n L=360n
MM5 Voutp net20 net12 vdd PMOS W=1.92u L=250n
MM1 net25 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=360n L=500n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=360n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=130n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=360n L=500n
MM8 net025 net010 net023 gnd! NMOS W=3.84u L=130n
MM9 net024 net024 net023 gnd! NMOS W=1.44u L=130n
MM7 net010 net010 net025 gnd! NMOS W=1.44u L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.44u L=720n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_090
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_npmos_cr5_2.sp
.SUBCKT single_ended_miller_compensated_pmos Vbiasp Vinn Vinp Voutp
MM13 Voutp net38 gnd! gnd! NMOS W=2.88u L=250n
MM9 net38 net35 gnd! gnd! NMOS W=360n L=360n
MM8 net35 net35 gnd! gnd! NMOS W=7.68u L=720n
MM12 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=360n
MM11 net33 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM10 net38 Vinn net33 net39 PMOS W=2.88u L=720n
MM7 net35 Vinp net33 net39 PMOS W=5.76u L=130n
CC2 Voutp net38 1p
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=1u
MM10 neta Biasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=720n L=130n
MM0 neta neta vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=960n L=180n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_miller_compensated_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* complex_subckt_port_swap_091
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr5_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=480n L=720n
MM2 net17 net17 vdd! vdd! PMOS W=480n L=130n
MM7 net9 Vinn net13 net22 PMOS W=7.68u L=250n
MM6 net15 Vinp net13 net22 PMOS W=3.84u L=250n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=130n
MM0 net17 net15 gnd! gnd! NMOS W=480n L=360n
MM9 net9 net9 gnd! gnd! NMOS W=360n L=720n
MM8 net15 net15 gnd! gnd! NMOS W=7.68u L=130n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=130n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

* complex_subckt_port_swap_092
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_npmos_cr14_2.sp
.SUBCKT single_ended_two_stage Vbiasn Vinn Vinp Voutp
MM1 net16 net20 vdd! vdd! PMOS W=720n L=720n
MM2 net12 net20 vdd! vdd! PMOS W=3.84u L=180n
MM9 net9 net12 vdd! vdd! PMOS W=960n L=360n
MM5 Voutp net16 vdd! vdd! PMOS W=960n L=500n
MM7 net9 net9 gnd! gnd! NMOS W=1.92u L=180n
MM3 net16 Vinp net15 gnd! NMOS W=360n L=1u
MM0 net12 Vinn net15 gnd! NMOS W=7.68u L=720n
MM4 net15 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM6 Voutp net9 gnd! gnd! NMOS W=1.92u L=180n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM1 Vbiasn neta vdd! vdd! PMOS W=720n L=130n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
RR0 Vbiasn net010 39k
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_two_stage
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Biasn Vbiasp CR14_2
.end

* complex_subckt_port_swap_093
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_npmos_cr5_2.sp
.SUBCKT single_ended_current_mirror_pmos Vbiasp Vinn Vinp Voutp
MM3 Voutp net17 vdd! vdd! PMOS W=7.68u L=130n
MM2 net17 net17 vdd! vdd! PMOS W=360n L=180n
MM7 net9 Vinn net13 net22 PMOS W=5.76u L=360n
MM6 net15 Vinp net13 net22 PMOS W=2.88u L=720n
MM5 net13 Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 Voutp net9 gnd! gnd! NMOS W=1.44u L=720n
MM0 net17 net15 gnd! gnd! NMOS W=1.44u L=130n
MM9 net9 net9 gnd! gnd! NMOS W=960n L=180n
MM8 net15 net15 gnd! gnd! NMOS W=960n L=500n
.ENDS
.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM10 neta Biasn gnd! gnd! NMOS W=5.76u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn neta vdd! vdd! PMOS W=7.68u L=130n
MM0 neta neta vdd! vdd! PMOS W=360n L=720n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.92u L=180n
MM4 net15 net014 gnd! gnd! NMOS W=960n L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS
xiota LG_Vbiasp Vinn Vinp Voutp single_ended_current_mirror_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

* complex_subckt_port_swap_094
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr3_2.sp
.SUBCKT single_ended_current_mirror Vbiasn Vinn Vinp Voutn
MM8 net9 net9 gnd! gnd! NMOS W=1.92u L=360n
MM7 Voutn net9 gnd! gnd! NMOS W=3.84u L=1u
MM3 net20 Vinp net16 gnd! NMOS W=720n L=130n
MM0 net11 Vinn net16 gnd! NMOS W=2.88u L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM6 net9 net11 vdd! vdd! PMOS W=3.84u L=130n
MM5 Voutn net20 vdd! vdd! PMOS W=720n L=1u
MM1 net20 net20 vdd! vdd! PMOS W=480n L=360n
MM2 net11 net11 vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=3.84u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=720n
RR0 net15 gnd! 1k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=360n L=360n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_current_mirror
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_port_swap_095
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_pnmos_4_cr4_2.sp
.SUBCKT single_ended_miller_compensated Vbiasn Vinn Vinp Voutn
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=720n
MM3 net011 Vinp net16 gnd! NMOS W=1.44u L=1u
MM0 net07 Vinn net16 gnd! NMOS W=1.92u L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=180n
MM1 net011 net07 vdd! vdd! PMOS W=3.84u L=130n
MM2 net07 net07 vdd! vdd! PMOS W=3.84u L=720n
MM5 Voutn net011 vdd! vdd! PMOS W=960n L=250n
CC0 Voutn net011 1p
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=720n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=480n L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=720n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=5.76u L=250n
MM8 net025 net010 net023 gnd! NMOS W=480n L=180n
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=500n
MM7 net010 net010 net025 gnd! NMOS W=960n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM0 Vbiasp net025 gnd! gnd! NMOS W=720n L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM4 net010 Vbiasp vdd! vdd! PMOS W=2.88u L=130n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutn single_ended_miller_compensated
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR4_2 Biasn Biasp CR4_2
.end

* complex_subckt_port_swap_096
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.44u L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM5 Voutn net22 vdd! vdd! PMOS W=7.68u L=500n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 680
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=480n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end

* complex_subckt_port_swap_097
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr6_3.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=5.76u L=180n
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM5 Voutn net22 vdd! vdd! PMOS W=960n L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 net22 Vinp net21 gnd! NMOS W=2.88u L=180n
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=500n
MM4 net21 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=720n L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=1u
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=480n L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=720n L=130n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=2.88u L=250n
MM5 net15 net15 gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

* complex_subckt_port_swap_098
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr3_2.sp
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n L=130n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=360n L=180n
.ENDS
.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=2.88u L=250n
MM7 Voutp net19 net21 gnd! NMOS W=360n L=130n
MM3 net23 Vinp net15 gnd! NMOS W=5.76u L=1u
MM0 net21 Vinn net15 gnd! NMOS W=720n L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM6 Voutn net24 net25 vdd PMOS W=960n L=180n
MM5 Voutp net20 net12 vdd PMOS W=7.68u L=1u
MM1 net25 Vbiasp vdd! vdd! PMOS W=720n L=360n
MM2 net12 Vbiasp vdd! vdd! PMOS W=480n L=1u
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM0 Vbiasp net6 gnd! gnd! NMOS W=360n L=1u
MM8 net6 net6 gnd! gnd! NMOS W=360n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
RR0 net15 gnd! 82k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR3_2 Biasn Biasp CR3_2
.end

* complex_subckt_port_swap_099
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=3.84u L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM5 Voutn net22 vdd! vdd! PMOS W=1.92u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 net22 Vinp net21 gnd! NMOS W=1.44u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=1.44u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=360n L=250n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=960n L=360n
MM8 net6 net6 gnd! gnd! NMOS W=3.84u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

* complex_subckt_port_swap_100
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_l1_cr4_2.sp
.SUBCKT single_ended_low_voltage_cascode_current_mirror Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net13 gnd! NMOS W=960n L=180n
MM0 net11 Vinn net13 gnd! NMOS W=7.68u L=130n
MM4 net13 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM6 net11 net18 net19 vdd! PMOS W=720n L=360n
MM5 Voutp net18 net20 vdd! PMOS W=1.44u L=1u
MM1 net20 net11 vdd! vdd! PMOS W=360n L=180n
MM2 net19 net11 vdd! vdd! PMOS W=720n L=720n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
.ENDS
.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=360n L=130n
MM8 net025 net010 net023 gnd! NMOS W=480n L=500n
MM9 net024 net024 net023 gnd! NMOS W=5.76u L=1u
MM7 net010 net010 net025 gnd! NMOS W=960n L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasp net025 gnd! gnd! NMOS W=1.44u L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=480n L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
.ENDS
xiota LG_Vbiasn Vinn Vinp Voutp single_ended_low_voltage_cascode_current_mirror
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR4_2 Biasn Vbiasp CR4_2
.end
