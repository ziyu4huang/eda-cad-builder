* medium_compound_001
* source_path=corpus/db/medium/2066.sp
M0 VOUT1 net1005 VSS VSS NMOS W=1.44u L=180n
M1 net011 VIN1 net16 VSS NMOS W=1.92u L=180n
M2 net07 VIN2 net16 VSS NMOS W=960n L=250n
M3 net16 net1005 VSS VSS NMOS W=1.44u L=360n
M4 net011 net07 VDD VDD PMOS W=7.68u L=180n
M5 net07 net07 VDD VDD PMOS W=1.92u L=360n
M6 VOUT1 net011 VDD VDD PMOS W=3.84u L=250n
C0 VOUT1 net011 50f
M7 net1005 net1005 VSS VSS NMOS W=2.88u L=720n
M8 VB1 net6 VSS VSS NMOS W=480n L=1u
M9 net6 net6 VSS VSS NMOS W=360n L=360n
M10 net1005 VB1 VDD VDD PMOS W=960n L=180n
M11 VB1 VB1 VDD VDD PMOS W=360n L=720n
M12 net6 net1006 VDD VDD PMOS W=480n L=1u
M13 net1006 VB2 VSS VSS NMOS W=2.88u L=720n
M14 VB2 VB2 VSS VSS NMOS W=480n L=500n
M15 net1006 net1006 VDD VDD PMOS W=7.68u L=720n
M16 VB2 net1006 VDD VDD PMOS W=5.76u L=130n
.end

* medium_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.44u L=1u
M1 net3 net4 net2 gnd! NMOS W=1.92u L=180n
M2 net2 net5 gnd! gnd! NMOS W=480n L=1u
M3 net0 net3 vdd! vdd! PMOS W=720n L=180n
M4 net3 net3 vdd! vdd! PMOS W=720n L=720n
M5 net5 net5 gnd! gnd! NMOS W=480n L=130n
M6 net5 net6 vdd! vdd! PMOS W=480n L=180n
M7 net6 net7 net8 gnd! NMOS W=960n L=130n
M8 net7 net8 gnd! gnd! NMOS W=360n L=180n
M9 net6 net6 vdd! vdd! PMOS W=960n L=1u
M10 net7 net6 vdd! vdd! PMOS W=2.88u L=180n
.end

* medium_compound_003
* source_path=corpus/db/medium/1163.sp
M3 net12 net7 VDD VDD PMOS W=2.88u L=1u
M0 net16 net8 VDD VDD PMOS W=2.88u L=720n
L7 net10 net7 68n
L6 net12 net10 22n
L5 net6 net7 10n
L4 net15 net6 1n
L3 net10 net8 22n
L2 net13 net10 100n
L1 net6 net8 33n
L0 net16 net6 22n
C7 net7 VSS 10p
C6 net12 VSS 50f
C5 net7 VSS 20f
C4 net15 VSS 10p
C3 net8 VSS 20f
C2 net13 VSS 10f
C1 net8 VSS 50f
C0 net16 VSS 1p
M2 net15 net7 VSS VSS NMOS W=5.76u L=130n
M1 net13 net8 VSS VSS NMOS W=1.44u L=500n
.end

* medium_compound_004
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=500n
M1 net2 net1 vdd! vdd! PMOS W=360n L=720n
M2 net3 net4 gnd! gnd! NMOS W=2.88u L=500n
M3 net0 net5 net3 gnd! NMOS W=480n L=180n
M4 net2 net6 net3 gnd! NMOS W=7.68u L=130n
M5 net4 net4 gnd! gnd! NMOS W=5.76u L=130n
M6 net1 net7 gnd! gnd! NMOS W=480n L=250n
M7 net7 net7 gnd! gnd! NMOS W=1.92u L=500n
M8 net4 net1 vdd! vdd! PMOS W=360n L=130n
M9 net1 net1 vdd! vdd! PMOS W=3.84u L=360n
M10 net7 net8 vdd! vdd! PMOS W=360n L=180n
M11 net8 net9 gnd! gnd! NMOS W=1.44u L=130n
M12 net10 net9 gnd! gnd! NMOS W=5.76u L=500n
M13 net8 net8 vdd! vdd! PMOS W=3.84u L=720n
M14 net9 net8 vdd! vdd! PMOS W=480n L=500n
.end

* medium_compound_005
* source_path=corpus/db/medium/336.sp
M4 VOUT1 VIN2 IB2 VDD PMOS W=360n L=250n
M3 VOUT2 VIN1 IB2 VDD PMOS W=2.88u L=720n
M7 net048 VIN2 IB1 VDD PMOS W=3.84u L=180n
M5 VOUT2 VB1 VDD VDD PMOS W=3.84u L=360n
M6 net046 VIN1 IB1 VDD PMOS W=360n L=180n
M0 VOUT1 VB1 VDD VDD PMOS W=960n L=1u
M10 VOUT2 net048 VSS VSS NMOS W=1.92u L=1u
M1 net048 VB1 VSS VSS NMOS W=480n L=500n
M8 net046 VB1 VSS VSS NMOS W=3.84u L=130n
M2 VOUT1 net046 VSS VSS NMOS W=480n L=360n
.end

* medium_compound_006
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=130n
M1 net3 net1 net4 gnd! NMOS W=480n L=720n
M2 net4 net0 gnd! gnd! NMOS W=360n L=130n
M3 net2 net0 gnd! gnd! NMOS W=3.84u L=1u
M4 net5 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net3 net7 net5 net8 PMOS W=960n L=720n
M6 net0 net9 net5 net8 PMOS W=360n L=500n
M7 net10 net11 gnd! gnd! NMOS W=3.84u L=720n
M8 net11 net11 net10 gnd! NMOS W=720n L=130n
M9 net11 net1 vdd! vdd! PMOS W=1.44u L=250n
M10 net11 net12 gnd! gnd! NMOS W=5.76u L=180n
M11 net12 net12 gnd! gnd! NMOS W=3.84u L=500n
M12 net11 net11 vdd! vdd! PMOS W=7.68u L=720n
M13 net12 net11 vdd! vdd! PMOS W=2.88u L=720n
.end

* medium_compound_007
* source_path=corpus/db/medium/3103.sp
M0 VOUT1 VSS net11 VSS NMOS W=960n L=250n
M1 net13 net12 net11 VSS NMOS W=3.84u L=250n
M2 net11 VB1 VSS VSS NMOS W=1.92u L=720n
M3 net13 net1002 net016 VDD PMOS W=720n L=180n
M4 VOUT1 net1002 net014 VDD PMOS W=720n L=180n
M5 net014 net13 VDD VDD PMOS W=960n L=130n
M6 net016 net13 VDD VDD PMOS W=5.76u L=250n
M7 net1002 net1007 VSS VSS NMOS W=3.84u L=720n
M8 net8 net1002 VDD VDD PMOS W=7.68u L=500n
M9 net1002 net1002 net8 VDD PMOS W=7.68u L=720n
R0 net1007 net7 82k
R1 VDD net7 680
R2 VDD net1007 150
M10 net7 net1007 VSS VSS NMOS W=480n L=250n
M11 net1007 net1007 VSS VSS NMOS W=2.88u L=250n
M12 VIN1 VCLK1 net11 VSS NMOS W=360n L=130n
M13 net11 VCLK2 net12 VSS NMOS W=3.84u L=180n
C0 net12 VOUT1 10p
C1 net11 VSS 20f
.end

* medium_compound_008
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=130n
M1 net1 net1 vdd! vdd! PMOS W=720n L=250n
M2 net2 net3 net4 net5 PMOS W=5.76u L=360n
M3 net6 net7 net4 net5 PMOS W=3.84u L=1u
M4 net4 net8 vdd! vdd! PMOS W=360n L=500n
M5 net0 net2 gnd! gnd! NMOS W=960n L=720n
M6 net1 net6 gnd! gnd! NMOS W=480n L=1u
M7 net2 net2 gnd! gnd! NMOS W=7.68u L=180n
M8 net6 net6 gnd! gnd! NMOS W=5.76u L=500n
M9 net8 net9 gnd! gnd! NMOS W=5.76u L=250n
M10 net9 net9 gnd! gnd! NMOS W=5.76u L=720n
M11 net8 net8 vdd! vdd! PMOS W=360n L=360n
M12 net9 net10 vdd! vdd! PMOS W=7.68u L=130n
M13 net10 net11 gnd! gnd! NMOS W=720n L=720n
M14 net12 net11 gnd! gnd! NMOS W=960n L=250n
M15 net10 net10 vdd! vdd! PMOS W=2.88u L=250n
M16 net11 net10 vdd! vdd! PMOS W=1.92u L=180n
.end

* medium_compound_009
* source_path=corpus/db/medium/1385.sp
M0 net27 net12 VSS VSS NMOS W=360n L=180n
M1 net21 net12 VSS VSS NMOS W=2.88u L=720n
M2 net12 net1003 net27 VSS NMOS W=5.76u L=360n
M3 net20 net1003 net21 VSS NMOS W=7.68u L=180n
M4 net32 net20 net10 VSS NMOS W=480n L=1u
M5 net26 net13 net10 VSS NMOS W=1.44u L=1u
M6 net10 VB2 VSS VSS NMOS W=5.76u L=180n
M7 net12 VB3 net26 VDD PMOS W=720n L=720n
M8 net20 VB3 net32 VDD PMOS W=7.68u L=500n
M9 net32 VB1 VDD VDD PMOS W=1.92u L=130n
M10 net26 VB1 VDD VDD PMOS W=7.68u L=720n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=130n
M12 net1003 net1003 net9 VSS NMOS W=3.84u L=1u
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=360n
R0 VB4 VSS 150
M14 net1006 net12 VB4 VSS NMOS W=480n L=1u
M15 net12 VB4 VSS VSS NMOS W=7.68u L=1u
M16 net1006 net1006 VDD VDD PMOS W=7.68u L=360n
M17 net12 net1006 VDD VDD PMOS W=960n L=500n
C0 VOUT1 VSS 100f
C1 VIN1 VSS 2p
M18 net13 net20 VOUT1 VOUT1 PMOS W=5.76u L=130n
M19 net10 VCONT1 VIN1 VIN1 PMOS W=960n L=130n
M20 net13 VCONT3 VSS VSS NMOS W=360n L=180n
M21 net10 VCONT2 VSS VSS NMOS W=1.92u L=130n
L0 net10 net13 15n
.end

* medium_compound_010
* source_path=corpus/db/medium/2092.sp
M0 VOUT1 net38 VSS VSS NMOS W=3.84u L=250n
M1 net38 net35 VSS VSS NMOS W=5.76u L=720n
M2 net35 net35 VSS VSS NMOS W=2.88u L=250n
M3 VOUT1 net1004 VDD VDD PMOS W=720n L=1u
M4 net33 net1004 VDD VDD PMOS W=5.76u L=250n
M5 net38 VIN2 net33 net39 PMOS W=720n L=720n
M6 net35 VIN1 net33 net39 PMOS W=7.68u L=130n
C0 VOUT1 net38 10f
M7 net1004 net1007 VSS VSS NMOS W=1.44u L=180n
M8 net1004 net1004 VDD VDD PMOS W=1.92u L=500n
M9 net1007 net1007 VSS VSS NMOS W=7.68u L=500n
M10 net10 net1007 VSS VSS NMOS W=3.84u L=720n
M11 net1007 net10 VDD VDD PMOS W=7.68u L=1u
R0 VDD net1007 3.3k
R1 VDD net10 68k
.end

* medium_compound_011
* source_path=corpus/db/medium/1162.sp
M1 net15 net14 VSS VSS NMOS W=2.88u L=720n
L2 net12 net15 15n
L1 net14 net16 33n
L0 net16 net15 6.8n
C3 net12 net14 100f
C2 net12 net15 1p
C1 net14 net16 20f
C0 net16 net15 1p
M0 net16 net12 VDD VDD PMOS W=1.44u L=130n
.end

* medium_compound_012
* source_path=corpus/db/medium/1092.sp
M5 net21 VRF2 IB1 VSS NMOS W=360n L=500n
M4 net17 VRF1 IB1 VSS NMOS W=960n L=1u
M3 VOUT1 VLO2 net21 VSS NMOS W=1.92u L=500n
M2 VOUT2 VLO1 net21 VSS NMOS W=720n L=180n
M1 VOUT2 VLO2 net17 VSS NMOS W=7.68u L=1u
M0 VOUT1 VLO1 net17 VSS NMOS W=1.92u L=130n
R5 VB1 VLO2 1.2k
R4 VLO1 VB1 100k
R3 VB2 VRF2 22k
R2 VRF1 VB2 1.8k
R1 VDD VOUT2 270
R0 VDD VOUT1 68k
.end

* medium_compound_013
* source_path=corpus/db/medium/1122.sp
L5 VDD VOUT3 3.3n
L4 VOUT4 VDD 4.7n
L1 VOUT2 VDD 3.3n
L0 VDD VOUT1 2n
C11 net22 VSS 200f
C10 VOUT4 net22 10f
C9 net18 VSS 100f
C8 VOUT3 net18 1p
C7 VCONT2 VOUT4 50f
C6 VCONT2 VOUT3 100f
C5 net14 VSS 10p
C4 VOUT2 net14 200f
C3 net11 VSS 10f
C2 VOUT1 net11 1p
C1 VCONT1 VOUT2 20f
C0 VCONT1 VOUT1 10p
M7 net22 VOUT1 IB2 VSS NMOS W=3.84u L=360n
M6 net18 VOUT2 IB2 VSS NMOS W=2.88u L=1u
M5 VOUT4 VOUT3 net22 VSS NMOS W=2.88u L=180n
M4 VOUT3 VOUT4 net18 VSS NMOS W=5.76u L=130n
M3 net14 VOUT4 IB1 VSS NMOS W=1.44u L=1u
M2 net11 VOUT3 IB1 VSS NMOS W=480n L=130n
M1 VOUT2 VOUT1 net14 VSS NMOS W=1.44u L=250n
M0 VOUT1 VOUT2 net11 VSS NMOS W=3.84u L=1u
.end

* medium_compound_014
* source_path=corpus/db/medium/3185.sp
M0 net27 net12 VSS VSS NMOS W=1.92u L=250n
M1 net21 net12 VSS VSS NMOS W=360n L=250n
M2 net12 net1003 net27 VSS NMOS W=480n L=130n
M3 VOUT1 net1003 net21 VSS NMOS W=720n L=500n
M4 net32 VSS net10 VSS NMOS W=7.68u L=720n
M5 net26 net23 net10 VSS NMOS W=360n L=360n
M6 net10 VB2 VSS VSS NMOS W=720n L=250n
M7 net12 VB3 net26 VDD PMOS W=360n L=130n
M8 VOUT1 VB3 net32 VDD PMOS W=3.84u L=500n
M9 net32 VB1 VDD VDD PMOS W=960n L=250n
M10 net26 VB1 VDD VDD PMOS W=480n L=180n
M11 net9 net1003 VSS VSS NMOS W=720n L=500n
M12 net1003 net1003 net9 VSS NMOS W=360n L=250n
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=360n
M14 net1006 VB4 VSS VSS NMOS W=960n L=130n
M15 VB4 VB4 VSS VSS NMOS W=1.92u L=500n
M16 net1006 net1006 VDD VDD PMOS W=2.88u L=1u
M17 VB4 net1006 VDD VDD PMOS W=1.44u L=250n
M18 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=720n
M19 net22 VCLK2 net23 VSS NMOS W=1.92u L=360n
M20 net22 VCLK1 VSS VSS NMOS W=5.76u L=130n
M21 net21 VCLK2 VSS VSS NMOS W=2.88u L=360n
C0 net23 VOUT1 5p
C1 net22 net21 2p
.end

* medium_compound_015
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=1u
M1 net2 net1 vdd! vdd! PMOS W=720n L=500n
M2 net3 net4 gnd! gnd! NMOS W=1.44u L=250n
M3 net0 net5 net3 gnd! NMOS W=5.76u L=1u
M4 net2 net6 net3 gnd! NMOS W=3.84u L=720n
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=180n
M6 net1 net7 gnd! gnd! NMOS W=720n L=130n
M7 net4 net1 vdd! vdd! PMOS W=480n L=500n
M8 net1 net1 vdd! vdd! PMOS W=7.68u L=250n
M9 net8 net7 gnd! gnd! NMOS W=360n L=500n
M10 net9 net7 gnd! gnd! NMOS W=720n L=180n
M11 net8 net8 vdd! vdd! PMOS W=5.76u L=720n
M12 net7 net8 vdd! vdd! PMOS W=960n L=360n
.end

* medium_compound_016
* source_path=corpus/db/medium/2877.sp
M0 VOUT1 VSS net13 VSS NMOS W=480n L=130n
M1 net11 net12 net13 VSS NMOS W=3.84u L=1u
M2 net13 net1005 VSS VSS NMOS W=480n L=500n
M3 net11 net18 net19 VDD PMOS W=720n L=250n
M4 VOUT1 net18 net20 VDD PMOS W=1.92u L=180n
M5 net20 net11 VDD VDD PMOS W=3.84u L=1u
M6 net19 net11 VDD VDD PMOS W=480n L=130n
M7 net1005 net1005 VSS VSS NMOS W=720n L=250n
M8 VB1 net6 VSS VSS NMOS W=1.92u L=250n
M9 net6 net6 VSS VSS NMOS W=3.84u L=130n
M10 net1005 VB1 VDD VDD PMOS W=3.84u L=130n
M11 VB1 VB1 VDD VDD PMOS W=720n L=360n
M12 net6 net1006 VDD VDD PMOS W=480n L=500n
R0 VB2 VSS 6.8k
M13 net1006 net12 VB2 VSS NMOS W=2.88u L=500n
M14 net12 VB2 VSS VSS NMOS W=5.76u L=130n
M15 net1006 net1006 VDD VDD PMOS W=1.44u L=720n
M16 net12 net1006 VDD VDD PMOS W=960n L=250n
M17 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=180n
M18 net11 VCLK2 net12 VSS NMOS W=5.76u L=1u
C0 net12 VOUT1 2p
C1 net11 VSS 1p
.end

* medium_compound_017
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=1u
M1 net1 net1 vdd! vdd! PMOS W=2.88u L=1u
M2 net2 net3 net4 net5 PMOS W=1.92u L=720n
M3 net6 net7 net4 net5 PMOS W=480n L=720n
M4 net4 net8 vdd! vdd! PMOS W=3.84u L=130n
M5 net0 net2 gnd! gnd! NMOS W=1.44u L=180n
M6 net1 net6 gnd! gnd! NMOS W=1.44u L=130n
M7 net2 net2 gnd! gnd! NMOS W=3.84u L=720n
M8 net6 net6 gnd! gnd! NMOS W=360n L=720n
M9 net8 net9 gnd! gnd! NMOS W=960n L=500n
M10 net8 net8 vdd! vdd! PMOS W=720n L=360n
M11 net9 net9 gnd! gnd! NMOS W=1.44u L=360n
.end

* medium_compound_018
* source_path=corpus/db/medium/2916.sp
M0 VOUT1 net12 net11 net18 PMOS W=1.92u L=720n
M1 net13 VSS net11 net18 PMOS W=480n L=360n
M2 net11 net1004 VDD VDD PMOS W=960n L=500n
M3 VOUT1 net17 net20 VSS NMOS W=3.84u L=130n
M4 net13 net17 net19 VSS NMOS W=1.92u L=250n
M5 net20 net13 VSS VSS NMOS W=360n L=500n
M6 net19 net13 VSS VSS NMOS W=2.88u L=360n
M7 net1004 VB1 VSS VSS NMOS W=7.68u L=250n
M8 VB1 VB1 VSS VSS NMOS W=360n L=500n
M9 net1004 net1004 VDD VDD PMOS W=2.88u L=130n
M10 VB1 net1006 VDD VDD PMOS W=1.44u L=500n
R0 net1006 VSS 100
M11 net1006 net1006 VDD VDD PMOS W=5.76u L=180n
M12 VIN1 VCLK1 net11 VSS NMOS W=720n L=360n
M13 net11 VCLK2 net12 VSS NMOS W=1.44u L=130n
C0 net12 VOUT1 2p
C1 net11 VSS 500f
.end

* medium_compound_019
* source_path=corpus/db/medium/1136.sp
M1 net18 net5 VDD VDD PMOS W=7.68u L=360n
M0 net5 net18 VDD VDD PMOS W=1.92u L=1u
L0 net5 net18 6.8n
C3 IB1 VSS 200f
C2 net18 net7 2p
C1 net5 net13 50f
C0 net18 net5 50f
M3 net18 net13 IB1 VSS NMOS W=3.84u L=360n
M2 net5 net7 IB1 VSS NMOS W=720n L=180n
R1 VB1 net13 270
R0 net7 VB1 180
.end

* medium_compound_020
* source_path=corpus/db/medium/2327.sp
M0 net9 net9 VSS VSS NMOS W=2.88u L=130n
M1 net14 net9 VSS VSS NMOS W=480n L=720n
M2 net20 VREF1 net16 VSS NMOS W=2.88u L=720n
M3 net11 net38 net16 VSS NMOS W=1.92u L=180n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=360n
M5 net9 net11 VDD VDD PMOS W=960n L=130n
M6 net14 net20 VDD VDD PMOS W=960n L=180n
M7 net20 net20 VDD VDD PMOS W=360n L=250n
M8 net11 net11 VDD VDD PMOS W=2.88u L=250n
M9 net1005 net1005 VSS VSS NMOS W=2.88u L=250n
M10 net1005 net1006 VDD VDD PMOS W=360n L=500n
R0 net1006 VSS 10k
M11 net1006 net1006 VDD VDD PMOS W=720n L=500n
R1 VOUT1 VSS 180
R2 net44 VSS 47k
R3 net38 VSS 180
R4 VOUT1 net38 68k
C0 VOUT1 net44 500f
M12 net30 net16 VSS VSS NMOS W=5.76u L=250n
M13 net24 net14 IB1 IB1 NMOS W=960n L=720n
M14 VDD net17 net30 VSS NMOS W=7.68u L=500n
M15 net16 net16 VSS VSS NMOS W=7.68u L=360n
M16 VIN1 net30 VOUT1 VOUT1 NMOS W=3.84u L=130n
M17 VSS IB1 net30 VSS PMOS W=720n L=1u
M18 net30 net24 VDD VDD PMOS W=360n L=500n
M19 net24 net24 VDD VDD PMOS W=960n L=130n
M20 net16 net14 net17 VDD PMOS W=1.44u L=180n
M21 net17 VB1 VDD VDD PMOS W=1.44u L=360n
.end

* medium_compound_021
* source_path=corpus/db/medium/2833.sp
M0 VOUT1 VSS net13 VSS NMOS W=720n L=130n
M1 net11 net12 net13 VSS NMOS W=960n L=360n
M2 net13 net1005 VSS VSS NMOS W=1.44u L=250n
M3 net11 net18 net19 VDD PMOS W=5.76u L=500n
M4 VOUT1 net18 net20 VDD PMOS W=960n L=720n
M5 net20 net11 VDD VDD PMOS W=720n L=500n
M6 net19 net11 VDD VDD PMOS W=3.84u L=180n
M7 net1005 net1005 VSS VSS NMOS W=1.92u L=720n
M8 net1005 net1006 VDD VDD PMOS W=720n L=250n
M9 net1006 VB1 VSS VSS NMOS W=2.88u L=180n
M10 net010 VB1 VSS VSS NMOS W=1.44u L=360n
M11 net1006 net1006 VDD VDD PMOS W=1.44u L=180n
M12 VB1 net1006 VDD VDD PMOS W=2.88u L=720n
R0 VB1 net010 390
M13 VIN1 VCLK1 net11 VSS NMOS W=960n L=250n
M14 net11 VCLK2 net12 VSS NMOS W=3.84u L=720n
C0 net12 VOUT1 100f
C1 net11 VSS 20f
.end

* medium_compound_022
* source_path=corpus/db/medium/1460.sp
M0 net20 net17 VDD VDD PMOS W=720n L=500n
M1 net17 net17 VDD VDD PMOS W=7.68u L=360n
M2 net9 net13 net13 net22 PMOS W=1.44u L=360n
M3 net15 net20 net13 net22 PMOS W=5.76u L=1u
M4 net13 net1004 VDD VDD PMOS W=1.92u L=500n
M5 net20 net9 VSS VSS NMOS W=360n L=500n
M6 net17 net15 VSS VSS NMOS W=3.84u L=250n
M7 net9 net9 VSS VSS NMOS W=480n L=720n
M8 net15 net15 VSS VSS NMOS W=3.84u L=250n
M9 VB1 VB1 VSS VSS NMOS W=960n L=1u
M10 net1004 net1007 VSS VSS NMOS W=3.84u L=130n
M11 VB1 net1004 VDD VDD PMOS W=5.76u L=250n
M12 net1004 net1004 VDD VDD PMOS W=720n L=1u
M13 VB2 net1007 VSS VSS NMOS W=1.92u L=1u
M14 net010 net1007 VSS VSS NMOS W=1.44u L=180n
M15 VB2 VB2 VDD VDD PMOS W=2.88u L=360n
M16 net1007 VB2 VDD VDD PMOS W=2.88u L=130n
R0 net1007 net010 390
C0 VOUT1 VSS 20f
C1 VIN1 VSS 500f
M17 net13 net20 VOUT1 VOUT1 PMOS W=3.84u L=500n
M18 net10 VCONT1 VIN1 VIN1 PMOS W=960n L=250n
M19 net13 VCONT3 VSS VSS NMOS W=5.76u L=720n
M20 net10 VCONT2 VSS VSS NMOS W=3.84u L=720n
L0 net10 net13 10n
.end

* medium_compound_023
* source_path=corpus/db/medium/2966.sp
M0 VOUT1 net1005 VSS VSS NMOS W=1.44u L=360n
M1 net011 VSS net16 VSS NMOS W=360n L=180n
M2 net07 net12 net16 VSS NMOS W=2.88u L=130n
M3 net16 net1005 VSS VSS NMOS W=480n L=500n
M4 net011 net07 VDD VDD PMOS W=1.92u L=130n
M5 net07 net07 VDD VDD PMOS W=480n L=250n
M6 VOUT1 net011 VDD VDD PMOS W=720n L=500n
C0 VOUT1 net011 50f
M7 VB1 net1005 VSS VSS NMOS W=5.76u L=360n
M8 net1005 net1005 VSS VSS NMOS W=2.88u L=130n
M9 VB1 VB1 VDD VDD PMOS W=3.84u L=130n
M10 net1005 net1006 VDD VDD PMOS W=7.68u L=720n
R0 VDD net6 82k
R1 net1006 VSS 180
M11 net1006 net1006 net6 VDD PMOS W=2.88u L=720n
M12 VIN1 VCLK1 net11 VSS NMOS W=720n L=360n
M13 net11 VCLK2 net12 VSS NMOS W=5.76u L=500n
C1 net12 VOUT1 500f
C2 net11 VSS 50f
.end

* medium_compound_024
* source_path=corpus/db/medium/2670.sp
M0 net28 net12 net12 net22 PMOS W=1.44u L=250n
M1 net29 VSS net12 net22 PMOS W=1.44u L=180n
M2 net12 VB1 VDD VDD PMOS W=480n L=360n
M3 net16 VB2 net25 VDD PMOS W=3.84u L=500n
M4 VOUT1 VB2 net24 VDD PMOS W=960n L=360n
M5 net25 net16 VDD VDD PMOS W=7.68u L=180n
M6 net24 net16 VDD VDD PMOS W=360n L=360n
M7 net29 net1001 VSS VSS NMOS W=7.68u L=720n
M8 net28 net1001 VSS VSS NMOS W=720n L=360n
M9 net16 net1003 net29 VSS NMOS W=7.68u L=720n
M10 VOUT1 net1003 net28 VSS NMOS W=360n L=180n
M11 net1003 net1003 net1001 VSS NMOS W=1.44u L=1u
M12 net1001 net1001 VSS VSS NMOS W=7.68u L=720n
M13 net1003 net1006 VDD VDD PMOS W=1.44u L=720n
M14 net1006 net1006 VDD VDD PMOS W=3.84u L=720n
M15 VB3 net1006 VDD VDD PMOS W=960n L=1u
R0 net15 VSS 470
M16 VB3 VB3 VSS VSS NMOS W=2.88u L=1u
M17 net1006 VB3 net15 VSS NMOS W=720n L=360n
M18 VIN1 VCLK1 net11 VSS NMOS W=960n L=130n
M19 net11 VCLK2 net12 VSS NMOS W=1.44u L=1u
C0 net12 VOUT1 1p
C1 net11 VSS 100f
.end

* medium_compound_025
* source_path=corpus/db/medium/2428.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=1u
M1 net9 net9 VSS VSS NMOS W=720n L=500n
M2 net20 VREF1 net16 VSS NMOS W=720n L=360n
M3 net11 net9 net16 VSS NMOS W=1.92u L=130n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=180n
M5 net9 net11 VDD VDD PMOS W=360n L=180n
M6 net9 net20 VDD VDD PMOS W=7.68u L=720n
M7 net20 net20 VDD VDD PMOS W=3.84u L=720n
M8 net11 net11 VDD VDD PMOS W=1.92u L=720n
M9 net1005 net1005 VSS VSS NMOS W=1.92u L=720n
M10 VB1 net1007 VSS VSS NMOS W=480n L=500n
M11 net1005 VB1 VDD VDD PMOS W=5.76u L=130n
M12 VB1 VB1 VDD VDD PMOS W=960n L=360n
R0 VDD net1007 3.3k
M13 net1007 net1007 VSS VSS NMOS W=2.88u L=250n
M14 VOUT2 net12 VOUT1 VDD PMOS W=5.76u L=180n
M15 VOUT1 VOUT2 VIN1 VDD PMOS W=360n L=130n
M16 net25 net9 net28 VDD PMOS W=1.92u L=250n
M17 net28 VB2 VIN1 VDD PMOS W=960n L=130n
M18 net12 net12 net29 VDD PMOS W=480n L=130n
M19 net29 net9 VIN1 VDD PMOS W=2.88u L=720n
M20 VOUT2 net25 VSS VSS NMOS W=7.68u L=360n
M21 VOUT2 VB3 VSS VSS NMOS W=7.68u L=720n
M22 net25 net25 VSS VSS NMOS W=960n L=720n
M23 net12 VB3 VSS VSS NMOS W=960n L=180n
.end

* medium_compound_026
* source_path=corpus/db/medium/2445.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=360n
M1 net9 net9 VSS VSS NMOS W=720n L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=1u
M3 net11 net9 net16 VSS NMOS W=3.84u L=360n
M4 net16 net1005 VSS VSS NMOS W=720n L=360n
M5 net9 net11 VDD VDD PMOS W=7.68u L=500n
M6 net9 net20 VDD VDD PMOS W=7.68u L=250n
M7 net20 net20 VDD VDD PMOS W=480n L=250n
M8 net11 net11 VDD VDD PMOS W=480n L=720n
M9 VB1 net1005 VSS VSS NMOS W=2.88u L=130n
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=1u
M11 neta net1007 VSS VSS NMOS W=1.92u L=360n
M12 VB1 VB1 VDD VDD PMOS W=960n L=130n
M13 net1005 neta VDD VDD PMOS W=7.68u L=360n
M14 neta neta VDD VDD PMOS W=480n L=180n
R0 net05 VSS 270
R1 VDD net1007 3.9k
M15 net1007 net1007 net05 VSS NMOS W=960n L=720n
M16 VOUT2 net12 VOUT1 VDD PMOS W=1.92u L=250n
M17 VOUT1 VOUT2 VIN1 VDD PMOS W=1.44u L=180n
M18 net25 net9 net28 VDD PMOS W=1.44u L=180n
M19 net28 VB2 VIN1 VDD PMOS W=1.92u L=720n
M20 net12 net12 net29 VDD PMOS W=5.76u L=180n
M21 net29 net9 VIN1 VDD PMOS W=360n L=360n
M22 VOUT2 net25 VSS VSS NMOS W=3.84u L=1u
M23 VOUT2 VB3 VSS VSS NMOS W=720n L=1u
M24 net25 net25 VSS VSS NMOS W=1.44u L=500n
M25 net12 VB3 VSS VSS NMOS W=3.84u L=720n
.end

* medium_compound_027
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=500n
M1 net1 net1 gnd! gnd! NMOS W=7.68u L=130n
M2 net0 net2 net3 net4 PMOS W=960n L=250n
M3 net1 net5 net3 net4 PMOS W=1.44u L=180n
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=1u
M5 net6 net7 gnd! gnd! NMOS W=5.76u L=720n
M6 net7 net7 gnd! gnd! NMOS W=5.76u L=180n
M7 net6 net6 vdd! vdd! PMOS W=7.68u L=250n
M8 net7 net8 vdd! vdd! PMOS W=960n L=500n
M9 net9 net10 net11 gnd! NMOS W=5.76u L=180n
M10 net12 net13 net9 gnd! NMOS W=480n L=360n
M11 net10 net10 net9 gnd! NMOS W=5.76u L=250n
M12 net13 net13 net12 gnd! NMOS W=3.84u L=130n
M13 net11 net11 gnd! gnd! NMOS W=2.88u L=500n
M14 net8 net12 gnd! gnd! NMOS W=1.92u L=500n
M15 net10 net8 vdd! vdd! PMOS W=7.68u L=1u
M16 net13 net8 vdd! vdd! PMOS W=1.44u L=1u
M17 net11 net8 vdd! vdd! PMOS W=720n L=130n
M18 net8 net8 vdd! vdd! PMOS W=5.76u L=360n
.end

* medium_compound_028
* source_path=corpus/db/medium/2810.sp
M0 VOUT1 VSS net16 VSS NMOS W=360n L=1u
M1 net1004 net12 net16 VSS NMOS W=360n L=500n
M2 net16 net1005 VSS VSS NMOS W=960n L=720n
M3 VOUT1 net1004 VDD VDD PMOS W=360n L=500n
M4 net1004 net1004 VDD VDD PMOS W=360n L=130n
M5 net1004 net1005 VSS VSS NMOS W=960n L=130n
M6 net1005 net1005 VSS VSS NMOS W=5.76u L=130n
M7 neta net1007 VSS VSS NMOS W=3.84u L=130n
M8 net1004 net1004 VDD VDD PMOS W=360n L=250n
M9 net1005 neta VDD VDD PMOS W=360n L=1u
M10 neta neta VDD VDD PMOS W=1.92u L=130n
M11 net023 net024 net1007 VSS NMOS W=960n L=250n
M12 net025 net010 net023 VSS NMOS W=7.68u L=250n
M13 net024 net024 net023 VSS NMOS W=1.44u L=720n
M14 net010 net010 net025 VSS NMOS W=7.68u L=500n
M15 net1007 net1007 VSS VSS NMOS W=1.92u L=500n
M16 VB1 net025 VSS VSS NMOS W=480n L=360n
M17 net024 VB1 VDD VDD PMOS W=1.44u L=360n
M18 net010 VB1 VDD VDD PMOS W=3.84u L=1u
M19 net1007 VB1 VDD VDD PMOS W=3.84u L=250n
M20 VB1 VB1 VDD VDD PMOS W=2.88u L=250n
M21 VIN1 VCLK1 net11 VSS NMOS W=960n L=1u
M22 net11 VCLK2 net12 VSS NMOS W=720n L=720n
C0 net12 VOUT1 100f
C1 net11 VSS 1p
.end

* medium_compound_029
* source_path=corpus/db/medium/3112.sp
M0 net14 net1003 net013 VSS NMOS W=960n L=130n
M1 VOUT1 net1003 net10 VSS NMOS W=960n L=180n
M2 net10 net14 VSS VSS NMOS W=480n L=720n
M3 net013 net14 VSS VSS NMOS W=1.92u L=360n
M4 net12 VB1 VDD VDD PMOS W=3.84u L=180n
M5 VOUT1 net12 net12 net19 PMOS W=960n L=720n
M6 net14 VSS net12 net19 PMOS W=480n L=180n
M7 net9 net1003 VSS VSS NMOS W=3.84u L=180n
M8 net1003 net1003 net9 VSS NMOS W=7.68u L=250n
M9 net1003 net1006 VDD VDD PMOS W=3.84u L=1u
M10 net014 net014 VSS VSS NMOS W=360n L=720n
M11 net15 net014 VSS VSS NMOS W=720n L=720n
M12 net1006 VB2 net15 VSS NMOS W=480n L=720n
M13 VB2 VB2 VSS VSS NMOS W=960n L=720n
M14 net014 net1006 VDD VDD PMOS W=360n L=500n
M15 net1006 net1006 VDD VDD PMOS W=2.88u L=130n
M16 VB2 net1006 VDD VDD PMOS W=3.84u L=500n
M17 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=250n
M18 net11 VCLK2 net12 VSS NMOS W=3.84u L=360n
C0 net12 VOUT1 200f
C1 net11 VSS 500f
.end

* medium_compound_030
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=180n
M1 net1 net1 vdd! vdd! PMOS W=1.92u L=360n
M2 net2 net3 net4 net5 PMOS W=7.68u L=250n
M3 net6 net7 net4 net5 PMOS W=7.68u L=360n
M4 net4 net8 vdd! vdd! PMOS W=3.84u L=1u
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 net6 gnd! gnd! NMOS W=2.88u L=360n
M7 net2 net2 gnd! gnd! NMOS W=7.68u L=360n
M8 net6 net6 gnd! gnd! NMOS W=5.76u L=180n
M9 net9 net9 gnd! gnd! NMOS W=7.68u L=250n
M10 net8 net10 gnd! gnd! NMOS W=2.88u L=720n
M11 net10 net10 gnd! gnd! NMOS W=5.76u L=500n
M12 net9 net8 vdd! vdd! PMOS W=5.76u L=250n
M13 net8 net8 vdd! vdd! PMOS W=360n L=720n
M14 net10 net11 vdd! vdd! PMOS W=7.68u L=180n
M15 net11 net11 net12 vdd! PMOS W=2.88u L=250n
.end

* medium_compound_031
* source_path=corpus/db/medium/2219.sp
M0 net28 net7 net12 net22 PMOS W=1.44u L=720n
M1 net29 VREF1 net12 net22 PMOS W=5.76u L=180n
M2 net12 VB1 VDD VDD PMOS W=480n L=720n
M3 net16 VB2 net25 VDD PMOS W=2.88u L=130n
M4 net10 VB2 net24 VDD PMOS W=720n L=130n
M5 net25 net16 VDD VDD PMOS W=5.76u L=1u
M6 net24 net16 VDD VDD PMOS W=720n L=1u
M7 net29 net1001 VSS VSS NMOS W=1.44u L=250n
M8 net28 net1001 VSS VSS NMOS W=3.84u L=250n
M9 net16 net1003 net29 VSS NMOS W=960n L=180n
M10 net10 net1003 net28 VSS NMOS W=2.88u L=250n
M11 net1003 net1003 net1001 VSS NMOS W=360n L=130n
M12 net1001 net1001 VSS VSS NMOS W=2.88u L=1u
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=500n
R0 net1006 VSS 470
M14 net1006 net1006 VDD VDD PMOS W=3.84u L=180n
M15 VIN1 net10 VOUT1 VOUT1 NMOS W=5.76u L=130n
R1 net11 VSS 680
R2 net7 VSS 15k
R3 VOUT1 net7 12k
C0 VOUT1 net11 2p
.end

* medium_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=720n
M1 net1 net2 gnd! gnd! NMOS W=480n L=720n
M2 net2 net2 gnd! gnd! NMOS W=5.76u L=500n
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=500n
M4 net4 net3 vdd! vdd! PMOS W=5.76u L=180n
M5 net1 net5 net4 net6 PMOS W=1.44u L=250n
M6 net2 net7 net4 net6 PMOS W=1.92u L=250n
M7 net8 net8 gnd! gnd! NMOS W=360n L=180n
M8 net3 net9 gnd! gnd! NMOS W=3.84u L=250n
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 net8 net3 vdd! vdd! PMOS W=5.76u L=720n
M11 net3 net3 vdd! vdd! PMOS W=5.76u L=500n
M12 net9 net10 vdd! vdd! PMOS W=3.84u L=360n
M13 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M14 net11 net11 gnd! gnd! NMOS W=3.84u L=720n
M15 net10 net10 vdd! vdd! PMOS W=7.68u L=250n
M16 net11 net10 vdd! vdd! PMOS W=2.88u L=250n
.end

* medium_compound_033
* source_path=corpus/db/medium/1822.sp
M0 net9 net9 VSS VSS NMOS W=480n L=720n
M1 VOUT1 net9 VSS VSS NMOS W=1.44u L=1u
M2 net20 VIN1 net16 VSS NMOS W=360n L=250n
M3 net11 VIN2 net16 VSS NMOS W=5.76u L=1u
M4 net16 net1005 VSS VSS NMOS W=5.76u L=500n
M5 net9 net11 VDD VDD PMOS W=7.68u L=130n
M6 VOUT1 net20 VDD VDD PMOS W=1.44u L=250n
M7 net20 net20 VDD VDD PMOS W=720n L=250n
M8 net11 net11 VDD VDD PMOS W=1.92u L=720n
M9 net1005 net1005 VSS VSS NMOS W=480n L=180n
M10 VB1 net1007 VSS VSS NMOS W=720n L=720n
M11 net1005 VB1 VDD VDD PMOS W=7.68u L=180n
M12 VB1 VB1 VDD VDD PMOS W=2.88u L=130n
M13 net014 net014 VSS VSS NMOS W=3.84u L=720n
M14 net15 net014 VSS VSS NMOS W=7.68u L=500n
M15 VB2 net1007 net15 VSS NMOS W=480n L=250n
M16 net1007 net1007 VSS VSS NMOS W=1.92u L=180n
M17 net014 VB2 VDD VDD PMOS W=360n L=250n
M18 VB2 VB2 VDD VDD PMOS W=720n L=130n
M19 net1007 VB2 VDD VDD PMOS W=480n L=1u
.end

* medium_compound_034
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=500n
M1 net1 net1 vdd! vdd! PMOS W=720n L=1u
M2 net2 net3 net4 net5 PMOS W=360n L=720n
M3 net6 net7 net4 net5 PMOS W=960n L=180n
M4 net4 net8 vdd! vdd! PMOS W=480n L=180n
M5 net0 net2 gnd! gnd! NMOS W=1.44u L=720n
M6 net1 net6 gnd! gnd! NMOS W=720n L=1u
M7 net2 net2 gnd! gnd! NMOS W=1.92u L=1u
M8 net6 net6 gnd! gnd! NMOS W=1.44u L=500n
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=500n
M11 net10 net10 gnd! gnd! NMOS W=480n L=360n
M12 net9 net8 vdd! vdd! PMOS W=720n L=180n
M13 net8 net8 vdd! vdd! PMOS W=720n L=720n
M14 net10 net11 vdd! vdd! PMOS W=960n L=360n
M15 net11 net12 gnd! gnd! NMOS W=2.88u L=720n
M16 net12 net12 gnd! gnd! NMOS W=7.68u L=360n
M17 net11 net11 vdd! vdd! PMOS W=480n L=360n
M18 net12 net11 vdd! vdd! PMOS W=3.84u L=720n
.end

* medium_compound_035
* source_path=corpus/db/medium/1036.sp
M11 net24 VREF1 VSS VSS NMOS W=480n L=180n
M10 net2 VREF2 VSS VSS NMOS W=3.84u L=360n
M9 net24 VIN2 VSS VSS NMOS W=1.44u L=130n
M8 net2 VIN1 VSS VSS NMOS W=1.44u L=360n
M7 net25 VOUT2 net24 VSS NMOS W=480n L=360n
M6 net26 VOUT1 net2 VSS NMOS W=1.44u L=180n
M5 VOUT1 VCLK1 net25 VSS NMOS W=960n L=360n
M4 VOUT2 VCLK1 net26 VSS NMOS W=1.44u L=180n
M3 VOUT1 VCLK1 VDD VDD PMOS W=480n L=360n
M2 VOUT1 VOUT2 VDD VDD PMOS W=1.44u L=360n
M1 VOUT2 VOUT1 VDD VDD PMOS W=480n L=720n
M0 VOUT2 VCLK1 VDD VDD PMOS W=1.92u L=130n
.end

* medium_compound_036
* source_path=corpus/db/medium/925.sp
M2 net21 VB1 VDD VDD PMOS W=5.76u L=130n
M1 VOUT2 VB1 VDD VDD PMOS W=960n L=1u
M0 VOUT1 VB1 VDD VDD PMOS W=2.88u L=1u
M10 net24 VCM2 VSS VSS NMOS W=5.76u L=130n
M9 net24 VCM1 VSS VSS NMOS W=5.76u L=130n
M8 net21 net21 net24 VSS NMOS W=360n L=360n
M7 net14 VOUT2 VSS VSS NMOS W=480n L=250n
M6 net14 VOUT1 VSS VSS NMOS W=720n L=500n
M5 net15 net21 net14 VSS NMOS W=5.76u L=250n
M4 VOUT2 VIN2 net15 VSS NMOS W=720n L=720n
M3 VOUT1 VIN1 net15 VSS NMOS W=7.68u L=500n
.end

* medium_compound_037
* source_path=corpus/db/medium/2987.sp
M0 VOUT1 net38 VSS VSS NMOS W=5.76u L=180n
M1 net38 net35 VSS VSS NMOS W=720n L=250n
M2 net35 net35 VSS VSS NMOS W=720n L=500n
M3 VOUT1 net1004 VDD VDD PMOS W=3.84u L=130n
M4 net33 net1004 VDD VDD PMOS W=2.88u L=250n
M5 net38 net12 net33 net39 PMOS W=1.44u L=180n
M6 net35 VSS net33 net39 PMOS W=5.76u L=180n
C0 VOUT1 net38 10f
M7 VB1 VB1 VSS VSS NMOS W=360n L=130n
M8 net1004 net1007 VSS VSS NMOS W=7.68u L=360n
M9 VB1 net1004 VDD VDD PMOS W=720n L=360n
M10 net1004 net1004 VDD VDD PMOS W=720n L=500n
M11 VB2 VB2 VDD VDD PMOS W=360n L=720n
M12 net1007 VB2 VDD VDD PMOS W=7.68u L=500n
R0 net15 VSS 220
M13 net1007 net1007 VSS VSS NMOS W=2.88u L=180n
M14 VB2 net1007 net15 VSS NMOS W=5.76u L=360n
M15 VIN1 VCLK1 net11 VSS NMOS W=720n L=360n
M16 net11 VCLK2 net12 VSS NMOS W=960n L=360n
C1 net12 VOUT1 10f
C2 net11 VSS 100f
.end

* medium_compound_038
* source_path=corpus/db/medium/1118.sp
L1 VDD VOUT1 22n
L0 VOUT2 VDD 4.7n
M5 IB1 IB1 net7 net7 NMOS W=3.84u L=360n
M4 net15 IB1 VSS VSS NMOS W=3.84u L=500n
M3 VOUT2 VOUT1 net15 VSS NMOS W=1.92u L=130n
M2 VOUT1 VOUT2 net15 VSS NMOS W=960n L=180n
M1 VB1 VOUT1 VB1 VSS NMOS W=7.68u L=180n
M0 VB1 VOUT2 VB1 VSS NMOS W=960n L=360n
C0 net15 net7 2p
.end

* medium_compound_039
* source_path=corpus/db/medium/2571.sp
M0 net27 net12 VSS VSS NMOS W=1.44u L=360n
M1 net21 net12 VSS VSS NMOS W=960n L=250n
M2 net12 net1003 net27 VSS NMOS W=360n L=250n
M3 net8 net1003 net21 VSS NMOS W=5.76u L=250n
M4 net32 VREF1 net10 VSS NMOS W=1.92u L=130n
M5 net26 net20 net10 VSS NMOS W=3.84u L=250n
M6 net10 VB2 VSS VSS NMOS W=7.68u L=1u
M7 net12 VB3 net26 VDD PMOS W=3.84u L=360n
M8 net8 VB3 net32 VDD PMOS W=2.88u L=130n
M9 net32 VB1 VDD VDD PMOS W=1.44u L=1u
M10 net26 VB1 VDD VDD PMOS W=3.84u L=720n
M11 net9 net1003 VSS VSS NMOS W=480n L=500n
M12 net1003 net1003 net9 VSS NMOS W=3.84u L=720n
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=1u
R0 VDD net6 560
R1 net1006 VSS 270
M14 net1006 net1006 net6 VDD PMOS W=960n L=720n
M15 net21 net8 VOUT1 VDD PMOS W=960n L=360n
M16 VOUT1 net12 VDD VDD PMOS W=960n L=1u
M17 net12 VB4 VDD VDD PMOS W=1.92u L=720n
M18 net21 VB6 VSS VSS NMOS W=720n L=180n
M19 net12 VB5 net21 VSS NMOS W=360n L=1u
R2 net20 VSS 560
R3 VOUT1 net20 4.7k
C0 net8 VSS 1p
C1 net12 VOUT1 100f
.end

* medium_compound_040
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=720n
M1 net3 net4 net2 gnd! NMOS W=3.84u L=720n
M2 net2 net5 gnd! gnd! NMOS W=1.44u L=500n
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=130n
M4 net3 net3 vdd! vdd! PMOS W=360n L=130n
M5 net5 net5 gnd! gnd! NMOS W=2.88u L=250n
M6 net6 net7 gnd! gnd! NMOS W=360n L=1u
M7 net5 net6 vdd! vdd! PMOS W=720n L=130n
M8 net6 net6 vdd! vdd! PMOS W=5.76u L=360n
M9 net8 net7 gnd! gnd! NMOS W=2.88u L=360n
M10 net9 net7 gnd! gnd! NMOS W=1.44u L=360n
M11 net8 net8 vdd! vdd! PMOS W=3.84u L=500n
M12 net7 net8 vdd! vdd! PMOS W=2.88u L=500n
.end

* medium_compound_041
* source_path=corpus/db/medium/1788.sp
M0 net27 net12 VSS VSS NMOS W=7.68u L=1u
M1 net21 net12 VSS VSS NMOS W=3.84u L=360n
M2 net12 net1003 net27 VSS NMOS W=2.88u L=720n
M3 VOUT1 net1003 net21 VSS NMOS W=1.92u L=250n
M4 net32 VIN1 net10 VSS NMOS W=2.88u L=250n
M5 net26 VIN2 net10 VSS NMOS W=480n L=130n
M6 net10 net1001 VSS VSS NMOS W=5.76u L=500n
M7 net12 VB2 net26 VDD PMOS W=3.84u L=130n
M8 VOUT1 VB2 net32 VDD PMOS W=960n L=500n
M9 net32 VB1 VDD VDD PMOS W=1.44u L=180n
M10 net26 VB1 VDD VDD PMOS W=7.68u L=360n
M11 net1003 net1003 net1001 VSS NMOS W=960n L=130n
M12 net1001 net1001 VSS VSS NMOS W=360n L=500n
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=250n
M14 net1006 net1006 VDD VDD PMOS W=720n L=500n
M15 VB3 net1006 VDD VDD PMOS W=960n L=720n
R0 net15 VSS 8.2k
M16 VB3 VB3 VSS VSS NMOS W=720n L=360n
M17 net1006 VB3 net15 VSS NMOS W=960n L=720n
.end

* medium_compound_042
* source_path=corpus/db/medium/2938.sp
M0 VOUT1 net1005 VSS VSS NMOS W=5.76u L=180n
M1 net011 VSS net16 VSS NMOS W=7.68u L=180n
M2 net07 net12 net16 VSS NMOS W=480n L=720n
M3 net16 net1005 VSS VSS NMOS W=720n L=1u
M4 net011 net07 VDD VDD PMOS W=360n L=130n
M5 net07 net07 VDD VDD PMOS W=1.92u L=500n
M6 VOUT1 net011 VDD VDD PMOS W=480n L=1u
C0 VOUT1 net011 5p
M7 net1005 net1005 VSS VSS NMOS W=7.68u L=360n
M8 net1005 net1006 VDD VDD PMOS W=1.44u L=130n
M9 net023 net024 VB1 VSS NMOS W=480n L=720n
M10 net025 net010 net023 VSS NMOS W=960n L=130n
M11 net024 net024 net023 VSS NMOS W=2.88u L=500n
M12 net010 net010 net025 VSS NMOS W=960n L=500n
M13 VB1 VB1 VSS VSS NMOS W=2.88u L=360n
M14 net1006 net025 VSS VSS NMOS W=1.44u L=250n
M15 net024 net1006 VDD VDD PMOS W=360n L=250n
M16 net010 net1006 VDD VDD PMOS W=360n L=180n
M17 VB1 net1006 VDD VDD PMOS W=360n L=360n
M18 net1006 net1006 VDD VDD PMOS W=1.92u L=500n
M19 VIN1 VCLK1 net11 VSS NMOS W=7.68u L=500n
M20 net11 VCLK2 net12 VSS NMOS W=720n L=500n
C1 net12 VOUT1 20f
C2 net11 VSS 50f
.end

* medium_compound_043
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=180n
M1 net2 net1 vdd! vdd! PMOS W=1.92u L=360n
M2 net3 net4 gnd! gnd! NMOS W=960n L=720n
M3 net0 net5 net3 gnd! NMOS W=7.68u L=1u
M4 net2 net6 net3 gnd! NMOS W=720n L=130n
M5 net4 net4 gnd! gnd! NMOS W=360n L=180n
M6 net4 net7 vdd! vdd! PMOS W=480n L=500n
M7 net7 net8 net9 gnd! NMOS W=720n L=360n
M8 net8 net9 gnd! gnd! NMOS W=7.68u L=180n
M9 net7 net7 vdd! vdd! PMOS W=7.68u L=500n
M10 net8 net7 vdd! vdd! PMOS W=360n L=180n
.end

* medium_compound_044
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n L=720n
M1 net2 net3 net4 gnd! NMOS W=720n L=720n
M2 net5 net6 net4 gnd! NMOS W=1.44u L=500n
M3 net4 net1 gnd! gnd! NMOS W=2.88u L=500n
M4 net2 net5 vdd! vdd! PMOS W=720n L=130n
M5 net5 net5 vdd! vdd! PMOS W=480n L=720n
M6 net0 net2 vdd! vdd! PMOS W=3.84u L=500n
M7 net7 net1 gnd! gnd! NMOS W=7.68u L=500n
M8 net1 net1 gnd! gnd! NMOS W=1.92u L=180n
M9 net7 net7 vdd! vdd! PMOS W=1.44u L=360n
M10 net1 net8 vdd! vdd! PMOS W=720n L=130n
M11 net8 net9 net10 gnd! NMOS W=2.88u L=250n
M12 net9 net10 gnd! gnd! NMOS W=960n L=500n
M13 net10 net11 gnd! gnd! NMOS W=7.68u L=720n
M14 net11 net11 gnd! gnd! NMOS W=960n L=360n
M15 net8 net8 vdd! vdd! PMOS W=1.44u L=500n
M16 net9 net8 vdd! vdd! PMOS W=480n L=1u
M17 net11 net8 vdd! vdd! PMOS W=1.92u L=250n
.end

* medium_compound_045
* source_path=corpus/db/medium/2730.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=250n
M1 VOUT1 net9 VSS VSS NMOS W=1.92u L=180n
M2 net20 VSS net16 VSS NMOS W=1.44u L=180n
M3 net11 net12 net16 VSS NMOS W=720n L=130n
M4 net16 net1005 VSS VSS NMOS W=360n L=180n
M5 net9 net11 VDD VDD PMOS W=360n L=1u
M6 VOUT1 net20 VDD VDD PMOS W=2.88u L=250n
M7 net20 net20 VDD VDD PMOS W=360n L=180n
M8 net11 net11 VDD VDD PMOS W=2.88u L=500n
M9 net1005 net1005 VSS VSS NMOS W=720n L=500n
M10 VB1 net6 VSS VSS NMOS W=5.76u L=720n
M11 net6 net6 VSS VSS NMOS W=3.84u L=720n
M12 net1005 VB1 VDD VDD PMOS W=480n L=720n
M13 VB1 VB1 VDD VDD PMOS W=360n L=500n
M14 net6 net1006 VDD VDD PMOS W=360n L=1u
M15 net1006 net1006 VDD VDD PMOS W=720n L=360n
M16 VB2 net1006 VDD VDD PMOS W=480n L=720n
R0 net15 VSS 22k
M17 VB2 VB2 VSS VSS NMOS W=360n L=1u
M18 net1006 VB2 net15 VSS NMOS W=480n L=180n
M19 VIN1 VCLK1 net11 VSS NMOS W=360n L=360n
M20 net11 VCLK2 net12 VSS NMOS W=960n L=250n
C0 net12 VOUT1 20f
C1 net11 VSS 10p
.end

* medium_compound_046
* source_path=corpus/db/medium/1813.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=360n
M1 VOUT1 net9 VSS VSS NMOS W=5.76u L=130n
M2 net20 VIN1 net16 VSS NMOS W=3.84u L=500n
M3 net11 VIN2 net16 VSS NMOS W=2.88u L=360n
M4 net16 net1005 VSS VSS NMOS W=480n L=250n
M5 net9 net11 VDD VDD PMOS W=2.88u L=500n
M6 VOUT1 net20 VDD VDD PMOS W=7.68u L=500n
M7 net20 net20 VDD VDD PMOS W=480n L=180n
M8 net11 net11 VDD VDD PMOS W=7.68u L=720n
M9 net1005 net1005 VSS VSS NMOS W=5.76u L=360n
M10 net1005 net1006 VDD VDD PMOS W=1.92u L=180n
M11 net014 net014 VSS VSS NMOS W=360n L=360n
M12 net15 net014 VSS VSS NMOS W=7.68u L=720n
M13 net1006 VB1 net15 VSS NMOS W=7.68u L=360n
M14 VB1 VB1 VSS VSS NMOS W=720n L=360n
M15 net014 net1006 VDD VDD PMOS W=5.76u L=500n
M16 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M17 VB1 net1006 VDD VDD PMOS W=720n L=250n
.end

* medium_compound_047
* source_path=corpus/db/medium/3434.sp
M0 VOUT1 net23 net11 net18 PMOS W=3.84u L=250n
M1 net13 VSS net11 net18 PMOS W=720n L=130n
M2 net11 net1004 VDD VDD PMOS W=480n L=1u
M3 VOUT1 net17 net20 VSS NMOS W=360n L=130n
M4 net13 net17 net19 VSS NMOS W=960n L=720n
M5 net20 net13 VSS VSS NMOS W=7.68u L=250n
M6 net19 net13 VSS VSS NMOS W=720n L=720n
M7 net1004 net1007 VSS VSS NMOS W=720n L=720n
M8 net1004 net1004 VDD VDD PMOS W=3.84u L=500n
M9 VB1 VB1 VDD VDD PMOS W=2.88u L=500n
M10 net1007 VB1 VDD VDD PMOS W=960n L=180n
R0 net15 VSS 82k
M11 net1007 net1007 VSS VSS NMOS W=1.44u L=1u
M12 VB1 net1007 net15 VSS NMOS W=480n L=250n
M13 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=130n
M14 net22 VCLK2 net23 VSS NMOS W=720n L=1u
M15 net22 VCLK1 VSS VSS NMOS W=360n L=360n
M16 net21 VCLK2 VSS VSS NMOS W=360n L=1u
C0 net23 VOUT1 2p
C1 net22 net21 10p
.end

* medium_compound_048
* source_path=corpus/db/medium/2885.sp
M0 VOUT1 net12 net11 net18 PMOS W=7.68u L=130n
M1 net13 VSS net11 net18 PMOS W=960n L=130n
M2 net11 net1004 VDD VDD PMOS W=1.92u L=130n
M3 VOUT1 net17 net20 VSS NMOS W=960n L=720n
M4 net13 net17 net19 VSS NMOS W=1.92u L=720n
M5 net20 net13 VSS VSS NMOS W=360n L=500n
M6 net19 net13 VSS VSS NMOS W=960n L=720n
M7 VB1 VB1 VSS VSS NMOS W=2.88u L=360n
M8 net1004 net1007 VSS VSS NMOS W=1.92u L=250n
M9 VB1 net1004 VDD VDD PMOS W=5.76u L=180n
M10 net1004 net1004 VDD VDD PMOS W=3.84u L=720n
R0 VDD net1007 820
M11 net1007 net1007 VSS VSS NMOS W=5.76u L=1u
M12 VIN1 VCLK1 net11 VSS NMOS W=360n L=720n
M13 net11 VCLK2 net12 VSS NMOS W=2.88u L=500n
C0 net12 VOUT1 200f
C1 net11 VSS 1p
.end

* medium_compound_049
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr12_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=2.88u L=500n
M1 net3 net4 net2 gnd! NMOS W=2.88u L=1u
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=180n
M3 net3 net6 net7 vdd! PMOS W=360n L=360n
M4 net0 net6 net8 vdd! PMOS W=480n L=500n
M5 net8 net3 vdd! vdd! PMOS W=1.92u L=720n
M6 net7 net3 vdd! vdd! PMOS W=960n L=180n
M7 net6 net9 gnd! gnd! NMOS W=960n L=720n
M8 net10 net6 vdd! vdd! PMOS W=5.76u L=360n
M9 net6 net6 net10 vdd! PMOS W=3.84u L=360n
M10 net9 net9 gnd! gnd! NMOS W=720n L=1u
M11 net11 net9 gnd! gnd! NMOS W=960n L=1u
M12 net9 net11 vdd! vdd! PMOS W=1.92u L=360n
.end

* medium_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr3_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=960n L=1u
M1 net4 net5 net2 net3 PMOS W=1.44u L=500n
M2 net2 net6 vdd! vdd! PMOS W=480n L=180n
M3 net0 net7 gnd! gnd! NMOS W=3.84u L=180n
M4 net4 net7 gnd! gnd! NMOS W=720n L=500n
M5 net7 net7 gnd! gnd! NMOS W=5.76u L=360n
M6 net6 net8 gnd! gnd! NMOS W=960n L=1u
M7 net7 net6 vdd! vdd! PMOS W=360n L=1u
M8 net6 net6 vdd! vdd! PMOS W=2.88u L=180n
M9 net9 net9 vdd! vdd! PMOS W=480n L=250n
M10 net8 net9 vdd! vdd! PMOS W=1.44u L=360n
M11 net8 net8 gnd! gnd! NMOS W=1.44u L=250n
M12 net9 net8 net10 gnd! NMOS W=360n L=500n
.end

* medium_compound_051
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr14_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=1.44u L=360n
M1 net4 net5 net2 net3 PMOS W=2.88u L=720n
M2 net2 net6 vdd! vdd! PMOS W=480n L=360n
M3 net0 net7 gnd! gnd! NMOS W=480n L=720n
M4 net4 net7 gnd! gnd! NMOS W=1.44u L=180n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=360n
M6 net6 net8 gnd! gnd! NMOS W=7.68u L=180n
M7 net8 net8 gnd! gnd! NMOS W=1.44u L=720n
M8 net7 net6 vdd! vdd! PMOS W=2.88u L=500n
M9 net6 net6 vdd! vdd! PMOS W=3.84u L=500n
M10 net8 net9 vdd! vdd! PMOS W=960n L=130n
M11 net9 net10 gnd! gnd! NMOS W=480n L=500n
M12 net11 net10 gnd! gnd! NMOS W=5.76u L=500n
M13 net9 net9 vdd! vdd! PMOS W=5.76u L=250n
M14 net10 net9 vdd! vdd! PMOS W=480n L=360n
.end

* medium_compound_052
* source_path=corpus/db/medium/2430.sp
M0 net9 net9 VSS VSS NMOS W=2.88u L=720n
M1 net9 net9 VSS VSS NMOS W=360n L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=1u
M3 net11 net9 net16 VSS NMOS W=480n L=500n
M4 net16 net1005 VSS VSS NMOS W=480n L=500n
M5 net9 net11 VDD VDD PMOS W=360n L=180n
M6 net9 net20 VDD VDD PMOS W=1.92u L=1u
M7 net20 net20 VDD VDD PMOS W=960n L=180n
M8 net11 net11 VDD VDD PMOS W=5.76u L=360n
M9 net1005 net1005 VSS VSS NMOS W=3.84u L=720n
M10 VB1 net1007 VSS VSS NMOS W=5.76u L=250n
M11 net1005 VB1 VDD VDD PMOS W=480n L=720n
M12 VB1 VB1 VDD VDD PMOS W=480n L=180n
M13 VB2 VB2 VDD VDD PMOS W=2.88u L=250n
M14 net1007 VB2 VDD VDD PMOS W=480n L=500n
R0 net15 VSS 2.2k
M15 net1007 net1007 VSS VSS NMOS W=1.92u L=720n
M16 VB2 net1007 net15 VSS NMOS W=2.88u L=1u
M17 VOUT2 net12 VOUT1 VDD PMOS W=960n L=130n
M18 VOUT1 VOUT2 VIN1 VDD PMOS W=7.68u L=360n
M19 net25 net9 net28 VDD PMOS W=3.84u L=720n
M20 net28 VB4 VIN1 VDD PMOS W=5.76u L=250n
M21 net12 net12 net29 VDD PMOS W=1.92u L=720n
M22 net29 net9 VIN1 VDD PMOS W=3.84u L=720n
M23 VOUT2 net25 VSS VSS NMOS W=1.92u L=250n
M24 VOUT2 VB3 VSS VSS NMOS W=720n L=500n
M25 net25 net25 VSS VSS NMOS W=480n L=250n
M26 net12 VB3 VSS VSS NMOS W=2.88u L=720n
.end

* medium_compound_053
* source_path=corpus/db/medium/1853.sp
M0 VOUT1 net17 VDD VDD PMOS W=1.44u L=360n
M1 net17 net17 VDD VDD PMOS W=3.84u L=720n
M2 net9 VIN2 net13 net22 PMOS W=1.92u L=130n
M3 net15 VIN1 net13 net22 PMOS W=1.92u L=130n
M4 net13 net1004 VDD VDD PMOS W=3.84u L=250n
M5 VOUT1 net9 VSS VSS NMOS W=1.92u L=500n
M6 net17 net15 VSS VSS NMOS W=1.44u L=180n
M7 net9 net9 VSS VSS NMOS W=960n L=500n
M8 net15 net15 VSS VSS NMOS W=480n L=180n
M9 VB1 VB1 VSS VSS NMOS W=7.68u L=1u
M10 net1004 net1007 VSS VSS NMOS W=1.92u L=720n
M11 VB1 net1004 VDD VDD PMOS W=960n L=500n
M12 net1004 net1004 VDD VDD PMOS W=960n L=500n
R0 net1007 VSS 39k
M13 VB2 net12 net1007 VSS NMOS W=360n L=250n
M14 net12 net1007 VSS VSS NMOS W=960n L=500n
M15 VB2 VB2 VDD VDD PMOS W=720n L=130n
M16 net12 VB2 VDD VDD PMOS W=3.84u L=500n
.end

* medium_compound_054
* source_path=corpus/db/medium/2249.sp
M0 net9 net9 VSS VSS NMOS W=480n L=130n
M1 net10 net9 VSS VSS NMOS W=3.84u L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=720n
M3 net11 net7 net16 VSS NMOS W=7.68u L=130n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=130n
M5 net9 net11 VDD VDD PMOS W=3.84u L=720n
M6 net10 net20 VDD VDD PMOS W=960n L=720n
M7 net20 net20 VDD VDD PMOS W=1.92u L=1u
M8 net11 net11 VDD VDD PMOS W=7.68u L=500n
M9 net1005 net1005 VSS VSS NMOS W=960n L=130n
M10 VB1 net1007 VSS VSS NMOS W=5.76u L=1u
M11 net1005 VB1 VDD VDD PMOS W=2.88u L=180n
M12 VB1 VB1 VDD VDD PMOS W=360n L=130n
R0 net1007 VSS 820
M13 VB2 net12 net1007 VSS NMOS W=5.76u L=1u
M14 net12 net1007 VSS VSS NMOS W=1.44u L=250n
M15 VB2 VB2 VDD VDD PMOS W=960n L=1u
M16 net12 VB2 VDD VDD PMOS W=360n L=500n
M17 VIN1 net10 VOUT1 VOUT1 NMOS W=480n L=180n
R1 net11 VSS 8.2k
R2 net7 VSS 3.3k
R3 VOUT1 net7 120
C0 VOUT1 net11 500f
.end

* medium_compound_055
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=1u
M1 net1 net1 gnd! gnd! NMOS W=3.84u L=250n
M2 net0 net2 net3 net4 PMOS W=3.84u L=180n
M3 net1 net5 net3 net4 PMOS W=480n L=130n
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=500n
M5 net6 net7 gnd! gnd! NMOS W=960n L=500n
M6 net7 net7 gnd! gnd! NMOS W=5.76u L=180n
M7 net8 net9 gnd! gnd! NMOS W=7.68u L=180n
M8 net6 net6 vdd! vdd! PMOS W=360n L=130n
M9 net7 net8 vdd! vdd! PMOS W=7.68u L=250n
M10 net8 net8 vdd! vdd! PMOS W=480n L=250n
M11 net10 net11 net9 gnd! NMOS W=720n L=130n
M12 net11 net9 gnd! gnd! NMOS W=1.92u L=1u
M13 net10 net10 vdd! vdd! PMOS W=960n L=720n
M14 net11 net10 vdd! vdd! PMOS W=960n L=720n
.end

* medium_compound_056
* source_path=corpus/db/medium/362.sp
M7 net12 net12 VSS VSS NMOS W=480n L=360n
M6 VOUT1 net12 VSS VSS NMOS W=360n L=500n
M3 VDD VIN1 IB1 VSS NMOS W=480n L=720n
M1 VDD VIN2 IB2 VSS NMOS W=7.68u L=130n
R3 IB4 net9 5.6k
R2 net9 IB3 470
R0 net9 IB1 12k
R1 IB2 net9 330
M2 VOUT1 VREF1 IB5 VDD PMOS W=360n L=720n
M0 net12 net9 IB5 VDD PMOS W=3.84u L=130n
M5 VSS VIN1 IB3 VDD PMOS W=5.76u L=130n
M4 VSS VIN2 IB4 VDD PMOS W=720n L=720n
.end

* medium_compound_057
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=7.68u L=500n
M1 net2 net1 vdd! vdd! PMOS W=480n L=1u
M2 net3 net2 vdd! vdd! PMOS W=2.88u L=1u
M3 net4 net0 vdd! vdd! PMOS W=960n L=500n
M4 net3 net3 gnd! gnd! NMOS W=1.44u L=500n
M5 net0 net5 net6 gnd! NMOS W=3.84u L=500n
M6 net2 net7 net6 gnd! NMOS W=960n L=500n
M7 net6 net8 gnd! gnd! NMOS W=720n L=1u
M8 net4 net3 gnd! gnd! NMOS W=480n L=720n
M9 net8 net8 gnd! gnd! NMOS W=1.92u L=130n
M10 net9 net10 gnd! gnd! NMOS W=1.44u L=130n
M11 net10 net10 gnd! gnd! NMOS W=1.92u L=130n
M12 net8 net9 vdd! vdd! PMOS W=960n L=250n
M13 net9 net9 vdd! vdd! PMOS W=3.84u L=180n
M14 net10 net11 vdd! vdd! PMOS W=360n L=360n
M15 net11 net11 vdd! vdd! PMOS W=480n L=720n
.end

* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=180n
M1 net2 net1 vdd! vdd! PMOS W=360n L=250n
M2 net3 net4 gnd! gnd! NMOS W=5.76u L=250n
M3 net0 net5 net3 gnd! NMOS W=720n L=1u
M4 net2 net6 net3 gnd! NMOS W=720n L=720n
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=360n
M6 net1 net7 gnd! gnd! NMOS W=720n L=1u
M7 net4 net1 vdd! vdd! PMOS W=5.76u L=180n
M8 net1 net1 vdd! vdd! PMOS W=7.68u L=500n
M9 net7 net7 gnd! gnd! NMOS W=5.76u L=250n
.end

* medium_compound_059
* source_path=corpus/db/medium/1077.sp
M6 VOUT1 net120 VSS VSS NMOS W=360n L=500n
M5 VOUT1 VOUT2 VSS VSS NMOS W=7.68u L=1u
M4 VOUT2 VOUT1 VSS VSS NMOS W=360n L=1u
M3 VOUT2 net97 VSS VSS NMOS W=1.44u L=130n
M10 net120 VIN1 net125 VSS NMOS W=480n L=360n
M9 net97 VIN2 net126 VSS NMOS W=1.92u L=1u
M15 net125 net97 net103 VSS NMOS W=360n L=720n
M14 net126 net120 net103 VSS NMOS W=960n L=130n
M11 net103 VCLK1 VSS VSS NMOS W=1.44u L=180n
M21 net120 VCLK1 VDD VDD PMOS W=960n L=500n
M20 net97 VCLK1 VDD VDD PMOS W=2.88u L=500n
M19 net120 VCLK2 net107 VDD PMOS W=1.44u L=130n
M18 net97 VCLK2 net117 VDD PMOS W=1.92u L=180n
M0 net104 VCLK2 VDD VDD PMOS W=1.44u L=180n
M2 VOUT1 VOUT2 net104 VDD PMOS W=480n L=500n
M1 VOUT2 VOUT1 net104 VDD PMOS W=360n L=500n
M13 net107 VCLK1 VDD VDD PMOS W=1.44u L=720n
M12 net117 VCLK1 VDD VDD PMOS W=960n L=180n
M8 net107 net97 VDD VDD PMOS W=360n L=500n
M7 net117 net120 VDD VDD PMOS W=1.92u L=720n
.end

* medium_compound_060
* source_path=corpus/db/medium/2823.sp
M0 VOUT1 VSS net16 VSS NMOS W=7.68u L=1u
M1 net1004 net12 net16 VSS NMOS W=720n L=720n
M2 net16 net1005 VSS VSS NMOS W=720n L=130n
M3 VOUT1 net1004 VDD VDD PMOS W=7.68u L=250n
M4 net1004 net1004 VDD VDD PMOS W=720n L=1u
M5 net1005 net1005 VSS VSS NMOS W=360n L=250n
M6 net1004 net6 VSS VSS NMOS W=7.68u L=130n
M7 net6 net6 VSS VSS NMOS W=360n L=250n
M8 net1005 net1004 VDD VDD PMOS W=720n L=130n
M9 net1004 net1004 VDD VDD PMOS W=1.44u L=130n
M10 net6 net1006 VDD VDD PMOS W=5.76u L=1u
M11 net1006 VB1 VSS VSS NMOS W=1.44u L=130n
M12 VB1 VB1 VSS VSS NMOS W=2.88u L=1u
M13 net1006 net1006 VDD VDD PMOS W=5.76u L=130n
M14 VB1 net1006 VDD VDD PMOS W=3.84u L=360n
M15 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=130n
M16 net11 VCLK2 net12 VSS NMOS W=360n L=720n
C0 net12 VOUT1 500f
C1 net11 VSS 2p
.end

* medium_compound_061
* source_path=corpus/db/medium/2139.sp
M0 VOUT1 net12 VSS VSS NMOS W=720n L=500n
M1 net12 net12 VSS VSS NMOS W=3.84u L=1u
M2 VOUT1 VIN2 net10 net14 PMOS W=7.68u L=130n
M3 net12 VIN1 net10 net14 PMOS W=480n L=1u
M4 net10 net1004 VDD VDD PMOS W=1.92u L=180n
M5 net1004 net1007 VSS VSS NMOS W=3.84u L=130n
M6 net1004 net1004 VDD VDD PMOS W=1.44u L=500n
M7 VB1 net1007 VSS VSS NMOS W=1.44u L=360n
M8 net1007 net1007 VSS VSS NMOS W=7.68u L=360n
M9 VB1 VB1 VDD VDD PMOS W=960n L=180n
M10 net1007 VB1 VDD VDD PMOS W=1.44u L=360n
.end

* medium_compound_062
* source_path=corpus/db/medium/2799.sp
M0 VOUT1 VSS net16 VSS NMOS W=1.92u L=720n
M1 net1004 net12 net16 VSS NMOS W=1.44u L=500n
M2 net16 net1005 VSS VSS NMOS W=7.68u L=500n
M3 VOUT1 net1004 VDD VDD PMOS W=480n L=720n
M4 net1004 net1004 VDD VDD PMOS W=3.84u L=180n
M5 net1005 net1005 VSS VSS NMOS W=480n L=360n
M6 net1004 net1007 VSS VSS NMOS W=3.84u L=360n
M7 net1005 net1004 VDD VDD PMOS W=2.88u L=180n
M8 net1004 net1004 VDD VDD PMOS W=360n L=500n
M9 net023 net024 net1007 VSS NMOS W=720n L=1u
M10 net025 net010 net023 VSS NMOS W=1.92u L=180n
M11 net024 net024 net023 VSS NMOS W=720n L=180n
M12 net010 net010 net025 VSS NMOS W=5.76u L=250n
M13 net1007 net1007 VSS VSS NMOS W=5.76u L=360n
M14 VB1 net025 VSS VSS NMOS W=5.76u L=500n
M15 net024 VB1 VDD VDD PMOS W=1.44u L=1u
M16 net010 VB1 VDD VDD PMOS W=960n L=180n
M17 net1007 VB1 VDD VDD PMOS W=7.68u L=360n
M18 VB1 VB1 VDD VDD PMOS W=480n L=1u
M19 VIN1 VCLK1 net11 VSS NMOS W=5.76u L=130n
M20 net11 VCLK2 net12 VSS NMOS W=7.68u L=500n
C0 net12 VOUT1 5p
C1 net11 VSS 1p
.end

* medium_compound_063
* source_path=corpus/db/medium/2058.sp
M0 VOUT1 net1005 VSS VSS NMOS W=1.44u L=360n
M1 net011 VIN1 net16 VSS NMOS W=480n L=360n
M2 net07 VIN2 net16 VSS NMOS W=480n L=1u
M3 net16 net1005 VSS VSS NMOS W=5.76u L=360n
M4 net011 net07 VDD VDD PMOS W=1.92u L=720n
M5 net07 net07 VDD VDD PMOS W=360n L=1u
M6 VOUT1 net011 VDD VDD PMOS W=480n L=720n
C0 VOUT1 net011 100f
M7 VB1 net1005 VSS VSS NMOS W=480n L=360n
M8 net1005 net1005 VSS VSS NMOS W=2.88u L=250n
M9 VB1 VB1 VDD VDD PMOS W=480n L=720n
M10 net1005 net1006 VDD VDD PMOS W=1.92u L=1u
M11 net1006 VB2 VSS VSS NMOS W=360n L=360n
M12 VB2 VB2 VSS VSS NMOS W=2.88u L=720n
M13 net1006 net1006 VDD VDD PMOS W=1.92u L=250n
M14 VB2 net1006 VDD VDD PMOS W=480n L=250n
.end

* medium_compound_064
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M1 net1 net1 vdd! vdd! PMOS W=360n L=720n
M2 net2 net3 net4 net5 PMOS W=1.92u L=130n
M3 net6 net7 net4 net5 PMOS W=3.84u L=250n
M4 net4 net8 vdd! vdd! PMOS W=360n L=180n
M5 net0 net2 gnd! gnd! NMOS W=720n L=360n
M6 net1 net6 gnd! gnd! NMOS W=5.76u L=360n
M7 net2 net2 gnd! gnd! NMOS W=5.76u L=500n
M8 net6 net6 gnd! gnd! NMOS W=7.68u L=1u
M9 net8 net9 gnd! gnd! NMOS W=720n L=500n
M10 net8 net8 vdd! vdd! PMOS W=960n L=180n
M11 net10 net11 net9 gnd! NMOS W=960n L=360n
M12 net11 net9 gnd! gnd! NMOS W=1.92u L=360n
M13 net10 net10 vdd! vdd! PMOS W=2.88u L=720n
M14 net11 net10 vdd! vdd! PMOS W=2.88u L=500n
.end

* medium_compound_065
* source_path=corpus/db/medium/3008.sp
M0 VOUT1 net38 VSS VSS NMOS W=5.76u L=250n
M1 net38 net35 VSS VSS NMOS W=7.68u L=360n
M2 net35 net35 VSS VSS NMOS W=7.68u L=180n
M3 VOUT1 net1004 VDD VDD PMOS W=480n L=250n
M4 net33 net1004 VDD VDD PMOS W=7.68u L=1u
M5 net38 net12 net33 net39 PMOS W=7.68u L=180n
M6 net35 VSS net33 net39 PMOS W=7.68u L=360n
C0 VOUT1 net38 50f
M7 net1004 net1007 VSS VSS NMOS W=1.92u L=360n
M8 net1004 net1004 VDD VDD PMOS W=360n L=500n
R0 net1007 VSS 1k
M9 VB1 net12 net1007 VSS NMOS W=480n L=130n
M10 net12 net1007 VSS VSS NMOS W=1.44u L=500n
M11 VB1 VB1 VDD VDD PMOS W=7.68u L=250n
M12 net12 VB1 VDD VDD PMOS W=2.88u L=250n
M13 VIN1 VCLK1 net11 VSS NMOS W=480n L=500n
M14 net11 VCLK2 net12 VSS NMOS W=720n L=360n
C1 net12 VOUT1 200f
C2 net11 VSS 2p
.end

* medium_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=2.88u L=500n
M1 net3 net4 net2 gnd! NMOS W=720n L=250n
M2 net2 net5 gnd! gnd! NMOS W=360n L=1u
M3 net0 net3 vdd! vdd! PMOS W=480n L=360n
M4 net3 net3 vdd! vdd! PMOS W=1.92u L=360n
M5 net5 net5 gnd! gnd! NMOS W=480n L=720n
M6 net6 net7 gnd! gnd! NMOS W=960n L=500n
M7 net5 net6 vdd! vdd! PMOS W=360n L=250n
M8 net6 net6 vdd! vdd! PMOS W=1.44u L=1u
M9 net8 net9 net7 gnd! NMOS W=960n L=720n
M10 net10 net11 net8 gnd! NMOS W=7.68u L=720n
M11 net9 net9 net8 gnd! NMOS W=2.88u L=130n
M12 net11 net11 net10 gnd! NMOS W=3.84u L=180n
M13 net7 net7 gnd! gnd! NMOS W=2.88u L=250n
M14 net12 net10 gnd! gnd! NMOS W=720n L=1u
M15 net9 net12 vdd! vdd! PMOS W=960n L=360n
M16 net11 net12 vdd! vdd! PMOS W=480n L=130n
M17 net7 net12 vdd! vdd! PMOS W=1.44u L=500n
M18 net12 net12 vdd! vdd! PMOS W=480n L=720n
.end

* medium_compound_067
* source_path=corpus/db/medium/3098.sp
M0 VOUT1 VSS net11 VSS NMOS W=360n L=1u
M1 net13 net12 net11 VSS NMOS W=7.68u L=130n
M2 net11 VB1 VSS VSS NMOS W=360n L=360n
M3 net13 net1002 net016 VDD PMOS W=2.88u L=500n
M4 VOUT1 net1002 net014 VDD PMOS W=480n L=360n
M5 net014 net13 VDD VDD PMOS W=960n L=1u
M6 net016 net13 VDD VDD PMOS W=2.88u L=500n
M7 net1002 net1007 VSS VSS NMOS W=480n L=1u
M8 net8 net1002 VDD VDD PMOS W=2.88u L=500n
M9 net1002 net1002 net8 VDD PMOS W=480n L=500n
R0 VDD net1007 33k
M10 net1007 net1007 VSS VSS NMOS W=5.76u L=720n
M11 VIN1 VCLK1 net11 VSS NMOS W=7.68u L=1u
M12 net11 VCLK2 net12 VSS NMOS W=480n L=360n
C0 net12 VOUT1 200f
C1 net11 VSS 10p
.end

* complex_compound_068
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 net2 vdd! PMOS W=1.44u L=720n
M1 net3 net1 net4 vdd! PMOS W=720n L=360n
M2 net5 net1 net6 vdd! PMOS W=720n L=500n
M3 net7 net1 net8 vdd! PMOS W=360n L=500n
M4 net2 net0 vdd! vdd! PMOS W=2.88u L=360n
M5 net4 net3 vdd! vdd! PMOS W=3.84u L=500n
M6 net6 net0 vdd! vdd! PMOS W=3.84u L=500n
M7 net8 net3 vdd! vdd! PMOS W=720n L=180n
M8 net5 net9 net10 gnd! NMOS W=480n L=1u
M9 net7 net9 net11 gnd! NMOS W=960n L=180n
M10 net3 net12 net13 gnd! NMOS W=1.92u L=250n
M11 net0 net14 net13 gnd! NMOS W=1.44u L=720n
M12 net13 net15 gnd! gnd! NMOS W=480n L=720n
M13 net10 net5 gnd! gnd! NMOS W=480n L=720n
M14 net11 net5 gnd! gnd! NMOS W=5.76u L=720n
M15 net16 net17 gnd! gnd! NMOS W=960n L=250n
M16 net17 net17 net16 gnd! NMOS W=5.76u L=500n
M17 net17 net9 vdd! vdd! PMOS W=960n L=500n
M18 net17 net18 net19 gnd! NMOS W=7.68u L=720n
M19 net18 net19 gnd! gnd! NMOS W=960n L=250n
M20 net17 net17 vdd! vdd! PMOS W=5.76u L=130n
M21 net18 net17 vdd! vdd! PMOS W=960n L=180n
.end

* complex_compound_069
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=500n
M1 net2 net1 vdd! vdd! PMOS W=3.84u L=360n
M2 net3 net4 net0 vdd! PMOS W=360n L=1u
M3 net1 net4 net2 vdd! PMOS W=5.76u L=360n
M4 net5 net6 net7 net8 PMOS W=1.92u L=180n
M5 net9 net10 net7 net8 PMOS W=960n L=180n
M6 net7 net11 vdd! vdd! PMOS W=1.44u L=360n
M7 net12 net5 gnd! gnd! NMOS W=1.92u L=500n
M8 net13 net9 gnd! gnd! NMOS W=360n L=360n
M9 net14 net5 gnd! gnd! NMOS W=360n L=180n
M10 net15 net9 gnd! gnd! NMOS W=1.92u L=180n
M11 net3 net16 net12 gnd! NMOS W=3.84u L=1u
M12 net1 net16 net13 gnd! NMOS W=1.92u L=130n
M13 net5 net16 net14 gnd! NMOS W=3.84u L=720n
M14 net9 net16 net15 gnd! NMOS W=360n L=180n
M15 net17 net18 gnd! gnd! NMOS W=7.68u L=180n
M16 net18 net18 net17 gnd! NMOS W=360n L=720n
M17 net18 net16 vdd! vdd! PMOS W=960n L=250n
M18 net18 net19 net20 gnd! NMOS W=7.68u L=500n
M19 net19 net20 gnd! gnd! NMOS W=480n L=360n
M20 net18 net18 vdd! vdd! PMOS W=3.84u L=180n
M21 net19 net18 vdd! vdd! PMOS W=5.76u L=130n
.end

* complex_compound_070
* source_path=corpus/db/complex/align_fully_differential_cascode_pmos_LG_load_biasn_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=3.84u L=500n
M1 net3 net1 net4 gnd! NMOS W=480n L=500n
M2 net4 net5 gnd! gnd! NMOS W=1.44u L=500n
M3 net2 net5 gnd! gnd! NMOS W=1.44u L=360n
M4 net6 net7 vdd! vdd! PMOS W=360n L=130n
M5 net3 net8 net6 net9 PMOS W=1.92u L=720n
M6 net0 net10 net6 net9 PMOS W=1.92u L=1u
M7 net5 net5 net11 gnd! NMOS W=3.84u L=130n
M8 net11 net11 gnd! gnd! NMOS W=2.88u L=360n
M9 net5 net1 vdd! vdd! PMOS W=480n L=720n
M10 net12 net13 net14 gnd! NMOS W=3.84u L=1u
M11 net15 net16 net12 gnd! NMOS W=960n L=360n
M12 net13 net13 net12 gnd! NMOS W=960n L=720n
M13 net16 net16 net15 gnd! NMOS W=960n L=720n
M14 net14 net14 gnd! gnd! NMOS W=720n L=180n
M15 net11 net15 gnd! gnd! NMOS W=3.84u L=500n
M16 net13 net11 vdd! vdd! PMOS W=960n L=500n
M17 net16 net11 vdd! vdd! PMOS W=720n L=1u
M18 net14 net11 vdd! vdd! PMOS W=2.88u L=720n
M19 net11 net11 vdd! vdd! PMOS W=5.76u L=720n
.end

* complex_compound_071
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr3_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=2.88u L=360n
M1 net3 net4 net5 gnd! NMOS W=1.44u L=180n
M2 net2 net6 net7 gnd! NMOS W=360n L=130n
M3 net5 net8 net7 gnd! NMOS W=1.44u L=720n
M4 net7 net9 gnd! gnd! NMOS W=1.92u L=130n
M5 net0 net10 net11 vdd PMOS W=2.88u L=720n
M6 net3 net12 net13 vdd PMOS W=1.92u L=500n
M7 net11 net14 vdd! vdd! PMOS W=960n L=130n
M8 net13 net14 vdd! vdd! PMOS W=720n L=360n
M9 net10 net15 vdd! vdd! PMOS W=3.84u L=250n
M10 net12 net15 vdd! vdd! PMOS W=3.84u L=360n
M11 net16 net17 gnd! gnd! NMOS W=360n L=1u
M12 net10 net11 net16 gnd! NMOS W=7.68u L=500n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=360n
M14 net4 net18 vdd! vdd! PMOS W=1.92u L=360n
M15 net1 net18 vdd! vdd! PMOS W=5.76u L=180n
M16 net19 net20 gnd! gnd! NMOS W=720n L=180n
M17 net4 net5 net19 gnd! NMOS W=960n L=1u
M18 net1 net2 net19 gnd! NMOS W=1.44u L=720n
M19 net9 net9 gnd! gnd! NMOS W=360n L=1u
M20 net14 net21 gnd! gnd! NMOS W=480n L=250n
M21 net21 net21 gnd! gnd! NMOS W=1.44u L=360n
M22 net9 net14 vdd! vdd! PMOS W=960n L=1u
M23 net14 net14 vdd! vdd! PMOS W=7.68u L=130n
M24 net21 net22 vdd! vdd! PMOS W=3.84u L=1u
M25 net22 net22 vdd! vdd! PMOS W=480n L=130n
M26 net23 net22 vdd! vdd! PMOS W=360n L=360n
M27 net23 net23 gnd! gnd! NMOS W=720n L=130n
M28 net22 net23 net24 gnd! NMOS W=3.84u L=1u
.end

* complex_compound_072
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr5_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=3.84u L=130n
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=180n
M2 net2 net3 net4 gnd! NMOS W=1.92u L=360n
M3 net5 net6 net4 gnd! NMOS W=1.44u L=250n
M4 net4 net7 gnd! gnd! NMOS W=2.88u L=500n
M5 net0 net5 vdd! vdd! PMOS W=5.76u L=1u
M6 net1 net2 vdd! vdd! PMOS W=480n L=180n
M7 net2 net2 vdd! vdd! PMOS W=960n L=250n
M8 net5 net5 vdd! vdd! PMOS W=3.84u L=250n
M9 net7 net7 gnd! gnd! NMOS W=360n L=360n
M10 net8 net9 gnd! gnd! NMOS W=720n L=360n
M11 net9 net9 gnd! gnd! NMOS W=960n L=720n
M12 net7 net8 vdd! vdd! PMOS W=720n L=250n
M13 net8 net8 vdd! vdd! PMOS W=5.76u L=250n
M14 net9 net10 vdd! vdd! PMOS W=480n L=250n
M15 net11 net11 gnd! gnd! NMOS W=3.84u L=1u
M16 net12 net11 gnd! gnd! NMOS W=5.76u L=360n
M17 net10 net13 net12 gnd! NMOS W=480n L=720n
M18 net13 net13 gnd! gnd! NMOS W=7.68u L=500n
M19 net11 net10 vdd! vdd! PMOS W=480n L=720n
M20 net10 net10 vdd! vdd! PMOS W=7.68u L=720n
M21 net13 net10 vdd! vdd! PMOS W=7.68u L=180n
.end

* complex_compound_073
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr6_3_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=250n
M1 net2 net3 vdd! vdd! PMOS W=960n L=360n
M2 net1 net3 vdd! vdd! PMOS W=1.44u L=130n
M3 net4 net2 vdd! vdd! PMOS W=3.84u L=360n
M4 net0 net5 gnd! gnd! NMOS W=720n L=720n
M5 net2 net6 net7 gnd! NMOS W=960n L=250n
M6 net1 net8 net7 gnd! NMOS W=480n L=250n
M7 net7 net5 gnd! gnd! NMOS W=720n L=180n
M8 net4 net5 gnd! gnd! NMOS W=7.68u L=500n
M9 net5 net5 gnd! gnd! NMOS W=360n L=130n
M10 net3 net9 gnd! gnd! NMOS W=5.76u L=130n
M11 net9 net9 gnd! gnd! NMOS W=1.92u L=250n
M12 net5 net3 vdd! vdd! PMOS W=7.68u L=1u
M13 net3 net3 vdd! vdd! PMOS W=720n L=130n
M14 net9 net10 vdd! vdd! PMOS W=480n L=1u
M15 net10 net11 net12 gnd! NMOS W=3.84u L=720n
M16 net11 net12 gnd! gnd! NMOS W=360n L=720n
M17 net12 net13 gnd! gnd! NMOS W=480n L=250n
M18 net13 net13 gnd! gnd! NMOS W=2.88u L=250n
M19 net10 net10 vdd! vdd! PMOS W=2.88u L=250n
M20 net11 net10 vdd! vdd! PMOS W=960n L=720n
M21 net13 net10 vdd! vdd! PMOS W=960n L=250n
.end

* complex_compound_074
* source_path=corpus/db/complex/2334.sp
M0 net9 net9 VSS VSS NMOS W=5.76u L=250n
M1 net14 net9 VSS VSS NMOS W=7.68u L=250n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=720n
M3 net11 net38 net16 VSS NMOS W=720n L=250n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=130n
M5 net9 net11 VDD VDD PMOS W=3.84u L=180n
M6 net14 net20 VDD VDD PMOS W=720n L=720n
M7 net20 net20 VDD VDD PMOS W=2.88u L=360n
M8 net11 net11 VDD VDD PMOS W=720n L=720n
M9 net1005 net1005 VSS VSS NMOS W=2.88u L=360n
M10 VB1 net1007 VSS VSS NMOS W=1.92u L=250n
M11 net1005 VB1 VDD VDD PMOS W=960n L=130n
M12 VB1 VB1 VDD VDD PMOS W=3.84u L=500n
R0 VDD net1007 82k
M13 net9 net1007 VSS VSS NMOS W=1.44u L=130n
M14 net1007 net1007 VSS VSS NMOS W=5.76u L=130n
M15 net9 net9 VDD VDD PMOS W=7.68u L=1u
M16 net1007 net9 VDD VDD PMOS W=1.92u L=130n
R1 VOUT1 VSS 180
R2 net44 VSS 82k
R3 net38 VSS 8.2k
R4 VOUT1 net38 100k
C0 VOUT1 net44 500f
M17 net30 net16 VSS VSS NMOS W=1.44u L=1u
M18 net24 net14 IB1 IB1 NMOS W=1.92u L=720n
M19 VDD net17 net30 VSS NMOS W=5.76u L=180n
M20 net16 net16 VSS VSS NMOS W=480n L=250n
M21 VIN1 net30 VOUT1 VOUT1 NMOS W=5.76u L=720n
M22 VSS IB1 net30 VSS PMOS W=3.84u L=250n
M23 net30 net24 VDD VDD PMOS W=480n L=1u
M24 net24 net24 VDD VDD PMOS W=1.92u L=720n
M25 net16 net14 net17 VDD PMOS W=1.44u L=720n
M26 net17 VB2 VDD VDD PMOS W=720n L=500n
.end

* complex_compound_075
* source_path=corpus/db/complex/1231.sp
M0 net28 net35 net12 net22 PMOS W=5.76u L=720n
M1 net29 VREF1 net12 net22 PMOS W=5.76u L=130n
M2 net12 VB1 VDD VDD PMOS W=3.84u L=720n
M3 net16 VB2 net25 VDD PMOS W=5.76u L=720n
M4 net38 VB2 net24 VDD PMOS W=5.76u L=180n
M5 net25 net16 VDD VDD PMOS W=360n L=130n
M6 net24 net16 VDD VDD PMOS W=480n L=250n
M7 net29 net1001 VSS VSS NMOS W=3.84u L=180n
M8 net28 net1001 VSS VSS NMOS W=1.92u L=180n
M9 net16 net1003 net29 VSS NMOS W=720n L=180n
M10 net38 net1003 net28 VSS NMOS W=480n L=250n
M11 net1003 net1003 net1001 VSS NMOS W=360n L=180n
M12 net1001 net1001 VSS VSS NMOS W=5.76u L=360n
M13 net1003 net1006 VDD VDD PMOS W=360n L=500n
R0 VB3 VSS 10k
M14 net1006 net12 VB3 VSS NMOS W=960n L=130n
M15 net12 VB3 VSS VSS NMOS W=7.68u L=360n
M16 net1006 net1006 VDD VDD PMOS W=960n L=1u
M17 net12 net1006 VDD VDD PMOS W=960n L=500n
M18 net33 net18 net014 net014 PMOS W=2.88u L=250n
M19 net18 net18 net014 net014 PMOS W=1.44u L=720n
M20 net27 net38 net014 net014 PMOS W=480n L=500n
M21 net20 VCONT5 VOUT1 VOUT1 PMOS W=5.76u L=130n
M22 net15 VCONT3 VIN1 VIN1 PMOS W=1.92u L=500n
M23 net33 VCONT2 VIN1 VIN1 PMOS W=2.88u L=720n
M24 net014 VCONT1 VIN1 VIN1 PMOS W=7.68u L=180n
C0 VOUT1 VSS 50f
C1 VOUT1 net36 10p
C2 net33 net15 2p
L0 net33 net20 100n
M25 net27 VB4 VSS VSS NMOS W=5.76u L=720n
M26 net18 net27 VSS VSS NMOS W=480n L=1u
M27 net27 net27 VSS VSS NMOS W=3.84u L=130n
M28 net20 VCONT4 VSS VSS NMOS W=960n L=360n
R1 net35 VSS 1.2k
R2 VOUT1 net35 150
D0 net36 net15 DIODE
.end

* complex_compound_076
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=5.76u L=720n
M1 net3 net4 net5 gnd! NMOS W=960n L=360n
M2 net2 net6 net7 gnd! NMOS W=2.88u L=180n
M3 net5 net8 net7 gnd! NMOS W=3.84u L=130n
M4 net7 net9 gnd! gnd! NMOS W=720n L=1u
M5 net0 net10 net11 vdd PMOS W=7.68u L=180n
M6 net3 net12 net13 vdd PMOS W=1.44u L=180n
M7 net11 net14 vdd! vdd! PMOS W=7.68u L=250n
M8 net13 net14 vdd! vdd! PMOS W=1.44u L=720n
M9 net10 net15 vdd! vdd! PMOS W=720n L=360n
M10 net12 net15 vdd! vdd! PMOS W=960n L=130n
M11 net16 net17 gnd! gnd! NMOS W=5.76u L=500n
M12 net10 net11 net16 gnd! NMOS W=480n L=180n
M13 net12 net13 net16 gnd! NMOS W=7.68u L=1u
M14 net4 net18 vdd! vdd! PMOS W=3.84u L=360n
M15 net1 net18 vdd! vdd! PMOS W=7.68u L=180n
M16 net19 net20 gnd! gnd! NMOS W=480n L=1u
M17 net4 net5 net19 gnd! NMOS W=5.76u L=1u
M18 net1 net2 net19 gnd! NMOS W=1.92u L=720n
M19 net14 net9 gnd! gnd! NMOS W=360n L=130n
M20 net9 net9 gnd! gnd! NMOS W=7.68u L=500n
M21 net14 net14 vdd! vdd! PMOS W=360n L=360n
M22 net9 net21 vdd! vdd! PMOS W=480n L=720n
M23 net21 net22 gnd! gnd! NMOS W=1.92u L=1u
M24 net23 net22 gnd! gnd! NMOS W=1.44u L=500n
M25 net21 net21 vdd! vdd! PMOS W=1.92u L=500n
M26 net22 net21 vdd! vdd! PMOS W=1.44u L=250n
.end

* complex_compound_077
* source_path=corpus/db/complex/2328.sp
M0 net9 net9 VSS VSS NMOS W=2.88u L=180n
M1 net14 net9 VSS VSS NMOS W=360n L=130n
M2 net20 VREF1 net16 VSS NMOS W=960n L=360n
M3 net11 net38 net16 VSS NMOS W=960n L=180n
M4 net16 net1005 VSS VSS NMOS W=960n L=720n
M5 net9 net11 VDD VDD PMOS W=1.44u L=250n
M6 net14 net20 VDD VDD PMOS W=7.68u L=180n
M7 net20 net20 VDD VDD PMOS W=3.84u L=500n
M8 net11 net11 VDD VDD PMOS W=1.92u L=500n
M9 net1005 net1005 VSS VSS NMOS W=360n L=250n
M10 net1005 net1006 VDD VDD PMOS W=7.68u L=720n
R0 VDD net6 1.5k
R1 net1006 VSS 6.8k
M11 net1006 net1006 net6 VDD PMOS W=480n L=250n
R2 VOUT1 VSS 68k
R3 net44 VSS 2.2k
R4 net38 VSS 4.7k
R5 VOUT1 net38 2.7k
C0 VOUT1 net44 100f
M12 net30 net16 VSS VSS NMOS W=2.88u L=250n
M13 net24 net14 IB1 IB1 NMOS W=960n L=1u
M14 VDD net17 net30 VSS NMOS W=360n L=500n
M15 net16 net16 VSS VSS NMOS W=1.92u L=500n
M16 VIN1 net30 VOUT1 VOUT1 NMOS W=5.76u L=180n
M17 VSS IB1 net30 VSS PMOS W=480n L=720n
M18 net30 net24 VDD VDD PMOS W=360n L=500n
M19 net24 net24 VDD VDD PMOS W=480n L=1u
M20 net16 net14 net17 VDD PMOS W=3.84u L=1u
M21 net17 VB1 VDD VDD PMOS W=3.84u L=1u
.end

* complex_compound_078
* source_path=corpus/db/complex/1304.sp
M0 net38 net17 VDD VDD PMOS W=1.44u L=720n
M1 net17 net17 VDD VDD PMOS W=720n L=720n
M2 net9 net35 net13 net22 PMOS W=480n L=130n
M3 net15 VREF1 net13 net22 PMOS W=1.44u L=1u
M4 net13 net1004 VDD VDD PMOS W=2.88u L=250n
M5 net38 net9 VSS VSS NMOS W=1.44u L=720n
M6 net17 net15 VSS VSS NMOS W=960n L=500n
M7 net9 net9 VSS VSS NMOS W=1.92u L=500n
M8 net15 net15 VSS VSS NMOS W=3.84u L=720n
M9 VB1 VB1 VSS VSS NMOS W=2.88u L=500n
M10 net1004 net1007 VSS VSS NMOS W=7.68u L=720n
M11 VB1 net1004 VDD VDD PMOS W=360n L=180n
M12 net1004 net1004 VDD VDD PMOS W=1.92u L=500n
R0 net05 VSS 8.2k
R1 VDD net1007 2.2k
M13 net1007 net1007 net05 VSS NMOS W=720n L=250n
M14 net33 net18 net014 net014 PMOS W=1.92u L=130n
M15 net18 net18 net014 net014 PMOS W=480n L=720n
M16 net27 net38 net014 net014 PMOS W=7.68u L=180n
M17 net20 VCONT5 VOUT1 VOUT1 PMOS W=5.76u L=180n
M18 net15 VCONT3 VIN1 VIN1 PMOS W=1.92u L=180n
M19 net33 VCONT2 VIN1 VIN1 PMOS W=7.68u L=250n
M20 net014 VCONT1 VIN1 VIN1 PMOS W=2.88u L=360n
C0 VOUT1 VSS 100f
C1 VOUT1 net36 50f
C2 net33 net15 50f
L0 net33 net20 100n
M21 net27 VB2 VSS VSS NMOS W=1.44u L=1u
M22 net18 net27 VSS VSS NMOS W=480n L=720n
M23 net27 net27 VSS VSS NMOS W=3.84u L=720n
M24 net20 VCONT4 VSS VSS NMOS W=1.44u L=360n
R2 net35 VSS 100
R3 VOUT1 net35 1.8k
D0 net36 net15 DIODE
.end

* complex_compound_079
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=5.76u L=250n
M1 net2 net1 gnd! gnd! NMOS W=5.76u L=720n
M2 net1 net3 net0 gnd! NMOS W=960n L=1u
M3 net4 net3 net2 gnd! NMOS W=7.68u L=720n
M4 net5 net6 net7 gnd! NMOS W=5.76u L=180n
M5 net8 net9 net7 gnd! NMOS W=2.88u L=360n
M6 net7 net10 gnd! gnd! NMOS W=1.44u L=360n
M7 net1 net11 net8 vdd! PMOS W=2.88u L=720n
M8 net4 net11 net5 vdd! PMOS W=7.68u L=180n
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=500n
M10 net8 net12 vdd! vdd! PMOS W=2.88u L=250n
M11 net10 net10 net13 gnd! NMOS W=5.76u L=250n
M12 net13 net13 gnd! gnd! NMOS W=960n L=500n
M13 net10 net3 vdd! vdd! PMOS W=2.88u L=180n
M14 net13 net14 net15 gnd! NMOS W=2.88u L=130n
M15 net14 net15 gnd! gnd! NMOS W=1.44u L=720n
M16 net15 net16 gnd! gnd! NMOS W=5.76u L=180n
M17 net16 net16 gnd! gnd! NMOS W=360n L=130n
M18 net13 net13 vdd! vdd! PMOS W=360n L=500n
M19 net14 net13 vdd! vdd! PMOS W=720n L=720n
M20 net16 net13 vdd! vdd! PMOS W=720n L=180n
.end

* complex_compound_080
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr4_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=480n L=360n
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=250n
M2 net2 net3 net4 gnd! NMOS W=5.76u L=130n
M3 net5 net6 net4 gnd! NMOS W=720n L=720n
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=250n
M5 net0 net5 vdd! vdd! PMOS W=2.88u L=1u
M6 net1 net2 vdd! vdd! PMOS W=480n L=250n
M7 net2 net2 vdd! vdd! PMOS W=480n L=720n
M8 net5 net5 vdd! vdd! PMOS W=960n L=720n
M9 net7 net7 gnd! gnd! NMOS W=2.88u L=180n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=180n
M11 net9 net9 gnd! gnd! NMOS W=960n L=1u
M12 net7 net8 vdd! vdd! PMOS W=960n L=130n
M13 net8 net8 vdd! vdd! PMOS W=1.44u L=1u
M14 net9 net10 vdd! vdd! PMOS W=1.44u L=130n
M15 net11 net12 net13 gnd! NMOS W=3.84u L=250n
M16 net14 net15 net11 gnd! NMOS W=2.88u L=1u
M17 net12 net12 net11 gnd! NMOS W=5.76u L=250n
M18 net15 net15 net14 gnd! NMOS W=1.92u L=130n
M19 net13 net13 gnd! gnd! NMOS W=360n L=180n
M20 net10 net14 gnd! gnd! NMOS W=480n L=360n
M21 net12 net10 vdd! vdd! PMOS W=7.68u L=1u
M22 net15 net10 vdd! vdd! PMOS W=3.84u L=180n
M23 net13 net10 vdd! vdd! PMOS W=960n L=250n
M24 net10 net10 vdd! vdd! PMOS W=3.84u L=1u
.end

* complex_compound_081
* source_path=corpus/db/complex/2481.sp
M0 net27 net12 VSS VSS NMOS W=480n L=250n
M1 net21 net12 VSS VSS NMOS W=5.76u L=1u
M2 net12 net1003 net27 VSS NMOS W=1.92u L=130n
M3 net8 net1003 net21 VSS NMOS W=7.68u L=250n
M4 net32 net38 net10 VSS NMOS W=480n L=1u
M5 net26 VREF1 net10 VSS NMOS W=480n L=500n
M6 net10 VB2 VSS VSS NMOS W=7.68u L=130n
M7 net12 VB3 net26 VIN1 PMOS W=1.92u L=250n
M8 net8 VB3 net32 VIN1 PMOS W=3.84u L=720n
M9 net32 VB1 VIN1 VIN1 PMOS W=5.76u L=250n
M10 net26 VB1 VIN1 VIN1 PMOS W=720n L=130n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=720n
M12 net1003 net1003 net9 VSS NMOS W=360n L=250n
M13 net1003 net1006 VIN1 VIN1 PMOS W=7.68u L=360n
R0 VIN1 net6 220
R1 net1006 VSS 18k
M14 net1006 net1006 net6 VIN1 PMOS W=720n L=720n
M15 VOUT1 net36 VIN1 VIN1 PMOS W=5.76u L=250n
M16 net36 net34 VIN1 VIN1 PMOS W=960n L=500n
M17 net34 net34 VIN1 VIN1 PMOS W=5.76u L=360n
M18 net26 net26 VIN1 VIN1 PMOS W=1.92u L=720n
M19 net20 net20 VIN1 VIN1 PMOS W=2.88u L=180n
M20 net17 net20 VIN1 VIN1 PMOS W=1.92u L=720n
M21 net11 VB4 VIN1 VIN1 PMOS W=1.92u L=180n
M22 net36 net11 VSS VSS NMOS W=7.68u L=130n
M23 net34 net8 VSS VSS NMOS W=960n L=250n
M24 net25 VB5 VSS VSS NMOS W=360n L=130n
M25 net20 VB6 net25 VSS NMOS W=7.68u L=250n
M26 net26 net17 net25 VSS NMOS W=5.76u L=720n
M27 net17 net8 VSS VSS NMOS W=360n L=720n
M28 net11 net11 VSS VSS NMOS W=720n L=130n
M29 net11 net8 VSS VSS NMOS W=720n L=250n
C0 VOUT1 net38 5p
C1 VOUT1 net8 1p
C2 net8 net17 50f
R2 net38 VSS 270
R3 VOUT1 net38 5.6k
.end

* complex_compound_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=180n
M1 net2 net3 vdd! vdd! PMOS W=720n L=1u
M2 net1 net3 vdd! vdd! PMOS W=720n L=180n
M3 net4 net2 vdd! vdd! PMOS W=480n L=130n
M4 net0 net5 gnd! gnd! NMOS W=5.76u L=250n
M5 net2 net6 net7 gnd! NMOS W=2.88u L=720n
M6 net1 net8 net7 gnd! NMOS W=960n L=500n
M7 net7 net5 gnd! gnd! NMOS W=360n L=250n
M8 net4 net5 gnd! gnd! NMOS W=960n L=180n
M9 net5 net5 gnd! gnd! NMOS W=2.88u L=250n
M10 net3 net9 gnd! gnd! NMOS W=960n L=180n
M11 net9 net9 gnd! gnd! NMOS W=5.76u L=500n
M12 net5 net3 vdd! vdd! PMOS W=5.76u L=250n
M13 net3 net3 vdd! vdd! PMOS W=480n L=180n
M14 net9 net10 vdd! vdd! PMOS W=3.84u L=500n
M15 net10 net10 net11 vdd! PMOS W=7.68u L=1u
.end

* complex_compound_083
* source_path=corpus/db/complex/3458.sp
M0 VOUT1 net17 VDD VDD PMOS W=2.88u L=500n
M1 net17 net17 VDD VDD PMOS W=5.76u L=180n
M2 net9 VOUT1 net13 net22 PMOS W=1.44u L=1u
M3 net15 net93 net13 net22 PMOS W=960n L=1u
M4 net13 net1004 VDD VDD PMOS W=1.92u L=500n
M5 VOUT1 net9 VSS VSS NMOS W=720n L=180n
M6 net17 net15 VSS VSS NMOS W=960n L=1u
M7 net9 net9 VSS VSS NMOS W=360n L=360n
M8 net15 net15 VSS VSS NMOS W=2.88u L=130n
M9 net1004 VB1 VSS VSS NMOS W=3.84u L=250n
M10 VB1 VB1 VSS VSS NMOS W=3.84u L=130n
M11 neta net1007 VSS VSS NMOS W=3.84u L=1u
M12 net1004 net1004 VDD VDD PMOS W=3.84u L=500n
M13 VB1 neta VDD VDD PMOS W=360n L=1u
M14 neta neta VDD VDD PMOS W=360n L=500n
M15 net023 net024 net1007 VSS NMOS W=3.84u L=130n
M16 net025 net010 net023 VSS NMOS W=360n L=180n
M17 net024 net024 net023 VSS NMOS W=2.88u L=130n
M18 net010 net010 net025 VSS NMOS W=1.44u L=360n
M19 net1007 net1007 VSS VSS NMOS W=5.76u L=720n
M20 VB2 net025 VSS VSS NMOS W=7.68u L=500n
M21 net024 VB2 VDD VDD PMOS W=3.84u L=1u
M22 net010 VB2 VDD VDD PMOS W=5.76u L=720n
M23 net1007 VB2 VDD VDD PMOS W=480n L=500n
M24 VB2 VB2 VDD VDD PMOS W=2.88u L=500n
M25 net97 VCLK3 VSS VSS NMOS W=480n L=130n
M26 net94 VCLK2 VSS VSS NMOS W=480n L=720n
M27 net97 VCLK4 VOUT1 VSS NMOS W=360n L=360n
M28 net94 VCLK1 VOUT1 VOUT1 NMOS W=2.88u L=720n
M29 VIN1 VCLK2 net95 VSS NMOS W=960n L=180n
M30 net95 VCLK1 VSS VSS NMOS W=720n L=500n
M31 VIN2 VCLK2 net96 VSS NMOS W=1.92u L=130n
M32 net92 VCLK2 VSS VSS NMOS W=960n L=130n
M33 net92 VCLK1 VSS VSS NMOS W=360n L=130n
M34 net93 VCLK4 net91 VSS NMOS W=5.76u L=360n
M35 net96 VCLK1 VSS VSS NMOS W=960n L=720n
M36 net91 VCLK3 VSS VSS NMOS W=5.76u L=360n
C0 net97 VOUT1 2p
C1 VOUT1 net94 50f
C2 VOUT1 net95 5p
C3 net92 net93 2p
C4 net93 net96 500f
C5 VSS net91 200f
.end

* complex_compound_084
* source_path=corpus/db/complex/2293.sp
M0 net27 net12 VSS VSS NMOS W=7.68u L=250n
M1 net21 net12 VSS VSS NMOS W=360n L=720n
M2 net12 net1003 net27 VSS NMOS W=1.44u L=250n
M3 net14 net1003 net21 VSS NMOS W=2.88u L=130n
M4 net32 VREF1 net10 VSS NMOS W=360n L=500n
M5 net26 net38 net10 VSS NMOS W=3.84u L=360n
M6 net10 net1001 VSS VSS NMOS W=480n L=180n
M7 net12 VB2 net26 VDD PMOS W=960n L=720n
M8 net14 VB2 net32 VDD PMOS W=720n L=720n
M9 net32 VB1 VDD VDD PMOS W=3.84u L=250n
M10 net26 VB1 VDD VDD PMOS W=7.68u L=360n
M11 net1003 net1003 net1001 VSS NMOS W=960n L=360n
M12 net1001 net1001 VSS VSS NMOS W=5.76u L=130n
M13 net1003 net1006 VDD VDD PMOS W=360n L=500n
R0 VB3 VSS 180
M14 net1006 net12 VB3 VSS NMOS W=1.44u L=130n
M15 net12 VB3 VSS VSS NMOS W=5.76u L=180n
M16 net1006 net1006 VDD VDD PMOS W=720n L=360n
M17 net12 net1006 VDD VDD PMOS W=480n L=180n
R1 VOUT1 VSS 56k
R2 net44 VSS 390
R3 net38 VSS 150
R4 VOUT1 net38 2.2k
C0 VOUT1 net44 5p
M18 net30 net16 VSS VSS NMOS W=2.88u L=360n
M19 net24 net14 IB1 IB1 NMOS W=5.76u L=500n
M20 VDD net17 net30 VSS NMOS W=360n L=360n
M21 net16 net16 VSS VSS NMOS W=2.88u L=500n
M22 VIN1 net30 VOUT1 VOUT1 NMOS W=5.76u L=360n
M23 VSS IB1 net30 VSS PMOS W=480n L=360n
M24 net30 net24 VDD VDD PMOS W=5.76u L=180n
M25 net24 net24 VDD VDD PMOS W=3.84u L=130n
M26 net16 net14 net17 VDD PMOS W=1.44u L=360n
M27 net17 VB4 VDD VDD PMOS W=720n L=500n
.end

* complex_compound_085
* source_path=corpus/db/complex/2557.sp
M0 net025 net012 VDD VDD PMOS W=5.76u L=130n
M1 net024 net012 VDD VDD PMOS W=1.92u L=180n
M2 net8 VB1 net025 VDD PMOS W=960n L=1u
M3 net012 VB1 net024 VDD PMOS W=2.88u L=720n
M4 net11 net20 net14 net27 PMOS W=1.92u L=720n
M5 net16 VREF1 net14 net27 PMOS W=5.76u L=500n
M6 net14 VB2 VDD VDD PMOS W=1.92u L=1u
M7 net29 net11 VSS VSS NMOS W=1.44u L=360n
M8 net32 net16 VSS VSS NMOS W=2.88u L=1u
M9 net33 net11 VSS VSS NMOS W=5.76u L=180n
M10 net26 net16 VSS VSS NMOS W=960n L=1u
M11 net8 net1003 net29 VSS NMOS W=1.92u L=180n
M12 net012 net1003 net32 VSS NMOS W=960n L=500n
M13 net11 net1003 net33 VSS NMOS W=960n L=130n
M14 net16 net1003 net26 VSS NMOS W=960n L=500n
M15 net9 net1003 VSS VSS NMOS W=1.92u L=130n
M16 net1003 net1003 net9 VSS NMOS W=7.68u L=180n
M17 net1003 net1006 VDD VDD PMOS W=1.44u L=360n
M18 net014 net014 VSS VSS NMOS W=2.88u L=500n
M19 net15 net014 VSS VSS NMOS W=480n L=250n
M20 net1006 VB3 net15 VSS NMOS W=720n L=360n
M21 VB3 VB3 VSS VSS NMOS W=720n L=500n
M22 net014 net1006 VDD VDD PMOS W=720n L=180n
M23 net1006 net1006 VDD VDD PMOS W=1.92u L=1u
M24 VB3 net1006 VDD VDD PMOS W=2.88u L=360n
M25 net21 net8 VOUT1 VDD PMOS W=7.68u L=250n
M26 VOUT1 net12 VDD VDD PMOS W=480n L=1u
M27 net12 VB4 VDD VDD PMOS W=720n L=1u
M28 net21 VB6 VSS VSS NMOS W=720n L=250n
M29 net12 VB5 net21 VSS NMOS W=3.84u L=180n
R0 net20 VSS 12k
R1 VOUT1 net20 4.7k
C0 net8 VSS 1p
C1 net12 VOUT1 10p
.end

* complex_compound_086
* source_path=corpus/db/complex/1284.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=130n
M1 net38 net9 VSS VSS NMOS W=360n L=720n
M2 net20 VREF1 net16 VSS NMOS W=720n L=180n
M3 net11 net35 net16 VSS NMOS W=3.84u L=720n
M4 net16 net1005 VSS VSS NMOS W=5.76u L=180n
M5 net9 net11 VDD VDD PMOS W=3.84u L=720n
M6 net38 net20 VDD VDD PMOS W=5.76u L=1u
M7 net20 net20 VDD VDD PMOS W=5.76u L=130n
M8 net11 net11 VDD VDD PMOS W=1.44u L=360n
M9 VB1 net1005 VSS VSS NMOS W=5.76u L=250n
M10 net1005 net1005 VSS VSS NMOS W=2.88u L=130n
M11 VB1 VB1 VDD VDD PMOS W=360n L=180n
M12 net1005 net1006 VDD VDD PMOS W=960n L=500n
M13 net1006 VB3 VB2 VSS NMOS W=5.76u L=130n
M14 VB3 VB2 VSS VSS NMOS W=3.84u L=500n
M15 VB2 net15 VSS VSS NMOS W=960n L=180n
M16 net15 net15 VSS VSS NMOS W=5.76u L=720n
M17 net1006 net1006 VDD VDD PMOS W=2.88u L=500n
M18 VB3 net1006 VDD VDD PMOS W=3.84u L=130n
M19 net15 net1006 VDD VDD PMOS W=7.68u L=1u
M20 net33 net18 net014 net014 PMOS W=960n L=250n
M21 net18 net18 net014 net014 PMOS W=960n L=500n
M22 net27 net38 net014 net014 PMOS W=5.76u L=360n
M23 net20 VCONT5 VOUT1 VOUT1 PMOS W=3.84u L=250n
M24 net15 VCONT3 VIN1 VIN1 PMOS W=1.44u L=130n
M25 net33 VCONT2 VIN1 VIN1 PMOS W=1.92u L=180n
M26 net014 VCONT1 VIN1 VIN1 PMOS W=360n L=720n
C0 VOUT1 VSS 500f
C1 VOUT1 net36 2p
C2 net33 net15 200f
L0 net33 net20 1n
M27 net27 VB4 VSS VSS NMOS W=2.88u L=180n
M28 net18 net27 VSS VSS NMOS W=960n L=360n
M29 net27 net27 VSS VSS NMOS W=360n L=360n
M30 net20 VCONT4 VSS VSS NMOS W=960n L=130n
R0 net35 VSS 39k
R1 VOUT1 net35 56k
D0 net36 net15 DIODE
.end

* complex_compound_087
* source_path=corpus/db/complex/2529.sp
M0 net9 net9 VSS VSS NMOS W=720n L=250n
M1 net8 net9 VSS VSS NMOS W=480n L=1u
M2 net20 net38 net16 VSS NMOS W=5.76u L=130n
M3 net11 VREF1 net16 VSS NMOS W=7.68u L=1u
M4 net16 net1005 VSS VSS NMOS W=2.88u L=720n
M5 net9 net11 VIN1 VIN1 PMOS W=1.44u L=720n
M6 net8 net20 VIN1 VIN1 PMOS W=960n L=500n
M7 net20 net20 VIN1 VIN1 PMOS W=360n L=360n
M8 net11 net11 VIN1 VIN1 PMOS W=3.84u L=1u
M9 VB1 net1005 VSS VSS NMOS W=720n L=360n
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=250n
M11 neta net1007 VSS VSS NMOS W=480n L=720n
M12 VB1 VB1 VIN1 VIN1 PMOS W=480n L=130n
M13 net1005 neta VIN1 VIN1 PMOS W=3.84u L=360n
M14 neta neta VIN1 VIN1 PMOS W=2.88u L=720n
R0 VIN1 net1007 1k
M15 net1007 net1007 VSS VSS NMOS W=480n L=500n
M16 VOUT1 net36 VIN1 VIN1 PMOS W=480n L=1u
M17 net36 net34 VIN1 VIN1 PMOS W=1.44u L=1u
M18 net34 net34 VIN1 VIN1 PMOS W=480n L=720n
M19 net26 net26 VIN1 VIN1 PMOS W=2.88u L=720n
M20 net20 net20 VIN1 VIN1 PMOS W=7.68u L=720n
M21 net17 net20 VIN1 VIN1 PMOS W=7.68u L=1u
M22 net11 VB4 VIN1 VIN1 PMOS W=5.76u L=500n
M23 net36 net11 VSS VSS NMOS W=7.68u L=250n
M24 net34 net8 VSS VSS NMOS W=960n L=250n
M25 net25 VB2 VSS VSS NMOS W=480n L=1u
M26 net20 VB3 net25 VSS NMOS W=360n L=1u
M27 net26 net17 net25 VSS NMOS W=720n L=500n
M28 net17 net8 VSS VSS NMOS W=7.68u L=500n
M29 net11 net11 VSS VSS NMOS W=720n L=360n
M30 net11 net8 VSS VSS NMOS W=3.84u L=130n
C0 VOUT1 net38 200f
C1 VOUT1 net8 1p
C2 net8 net17 100f
R1 net38 VSS 4.7k
R2 VOUT1 net38 180
.end

* complex_compound_088
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=130n
M1 net2 net1 vdd! vdd! PMOS W=1.44u L=1u
M2 net3 net2 vdd! vdd! PMOS W=960n L=1u
M3 net4 net0 vdd! vdd! PMOS W=1.44u L=180n
M4 net3 net3 gnd! gnd! NMOS W=5.76u L=180n
M5 net0 net5 net6 gnd! NMOS W=480n L=250n
M6 net2 net7 net6 gnd! NMOS W=2.88u L=360n
M7 net6 net8 gnd! gnd! NMOS W=960n L=1u
M8 net4 net3 gnd! gnd! NMOS W=720n L=250n
M9 net8 net8 gnd! gnd! NMOS W=1.44u L=180n
M10 net9 net10 gnd! gnd! NMOS W=360n L=1u
M11 net10 net10 gnd! gnd! NMOS W=7.68u L=500n
M12 net8 net9 vdd! vdd! PMOS W=5.76u L=250n
M13 net9 net9 vdd! vdd! PMOS W=5.76u L=180n
M14 net10 net11 vdd! vdd! PMOS W=960n L=360n
M15 net11 net12 net13 gnd! NMOS W=720n L=360n
M16 net12 net13 gnd! gnd! NMOS W=720n L=1u
M17 net11 net11 vdd! vdd! PMOS W=1.44u L=360n
M18 net12 net11 vdd! vdd! PMOS W=5.76u L=500n
.end

* complex_compound_089
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n L=500n
M1 net1 net2 gnd! gnd! NMOS W=720n L=720n
M2 net2 net2 gnd! gnd! NMOS W=7.68u L=1u
M3 net0 net3 vdd! vdd! PMOS W=720n L=360n
M4 net4 net3 vdd! vdd! PMOS W=360n L=250n
M5 net1 net5 net4 net6 PMOS W=7.68u L=720n
M6 net2 net7 net4 net6 PMOS W=360n L=130n
M7 net3 net8 gnd! gnd! NMOS W=5.76u L=130n
M8 net8 net8 gnd! gnd! NMOS W=5.76u L=360n
M9 net3 net3 vdd! vdd! PMOS W=720n L=1u
M10 net8 net9 vdd! vdd! PMOS W=1.92u L=250n
M11 net10 net11 net12 gnd! NMOS W=3.84u L=360n
M12 net13 net14 net10 gnd! NMOS W=480n L=500n
M13 net11 net11 net10 gnd! NMOS W=360n L=360n
M14 net14 net14 net13 gnd! NMOS W=480n L=360n
M15 net12 net12 gnd! gnd! NMOS W=480n L=180n
M16 net9 net13 gnd! gnd! NMOS W=7.68u L=1u
M17 net11 net9 vdd! vdd! PMOS W=480n L=500n
M18 net14 net9 vdd! vdd! PMOS W=7.68u L=180n
M19 net12 net9 vdd! vdd! PMOS W=7.68u L=130n
M20 net9 net9 vdd! vdd! PMOS W=480n L=360n
.end

* complex_compound_090
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M1 net2 net3 vdd! vdd! PMOS W=480n L=720n
M2 net1 net3 vdd! vdd! PMOS W=3.84u L=180n
M3 net4 net2 vdd! vdd! PMOS W=480n L=130n
M4 net0 net5 gnd! gnd! NMOS W=720n L=720n
M5 net2 net6 net7 gnd! NMOS W=1.44u L=250n
M6 net1 net8 net7 gnd! NMOS W=3.84u L=180n
M7 net7 net5 gnd! gnd! NMOS W=720n L=500n
M8 net4 net5 gnd! gnd! NMOS W=360n L=360n
M9 net3 net5 gnd! gnd! NMOS W=5.76u L=360n
M10 net5 net5 gnd! gnd! NMOS W=720n L=500n
M11 net3 net3 vdd! vdd! PMOS W=720n L=250n
M12 net5 net9 vdd! vdd! PMOS W=7.68u L=1u
M13 net9 net10 net11 gnd! NMOS W=5.76u L=1u
M14 net10 net11 gnd! gnd! NMOS W=480n L=720n
M15 net9 net9 vdd! vdd! PMOS W=720n L=1u
M16 net10 net9 vdd! vdd! PMOS W=2.88u L=500n
.end

* complex_compound_091
* source_path=corpus/db/complex/2498.sp
M0 net28 VREF1 net12 net22 PMOS W=360n L=360n
M1 net29 net38 net12 net22 PMOS W=720n L=1u
M2 net12 VB1 VIN1 VIN1 PMOS W=480n L=1u
M3 net16 VB3 net25 VIN1 PMOS W=480n L=180n
M4 net8 VB3 net24 VIN1 PMOS W=720n L=130n
M5 net25 net16 VIN1 VIN1 PMOS W=960n L=250n
M6 net24 net16 VIN1 VIN1 PMOS W=960n L=1u
M7 net29 VB2 VSS VSS NMOS W=960n L=1u
M8 net28 VB2 VSS VSS NMOS W=1.44u L=500n
M9 net16 net1003 net29 VSS NMOS W=3.84u L=180n
M10 net8 net1003 net28 VSS NMOS W=720n L=250n
M11 net9 net1003 VSS VSS NMOS W=720n L=720n
M12 net1003 net1003 net9 VSS NMOS W=480n L=360n
M13 net1003 net1006 VIN1 VIN1 PMOS W=1.44u L=720n
R0 net1006 VSS 33k
M14 net1006 net1006 VIN1 VIN1 PMOS W=2.88u L=250n
M15 VOUT1 net36 VIN1 VIN1 PMOS W=2.88u L=500n
M16 net36 net34 VIN1 VIN1 PMOS W=3.84u L=130n
M17 net34 net34 VIN1 VIN1 PMOS W=7.68u L=250n
M18 net26 net26 VIN1 VIN1 PMOS W=960n L=1u
M19 net20 net20 VIN1 VIN1 PMOS W=360n L=180n
M20 net17 net20 VIN1 VIN1 PMOS W=960n L=180n
M21 net11 VB4 VIN1 VIN1 PMOS W=2.88u L=500n
M22 net36 net11 VSS VSS NMOS W=720n L=250n
M23 net34 net8 VSS VSS NMOS W=2.88u L=130n
M24 net25 VB5 VSS VSS NMOS W=720n L=1u
M25 net20 VB6 net25 VSS NMOS W=360n L=250n
M26 net26 net17 net25 VSS NMOS W=1.44u L=250n
M27 net17 net8 VSS VSS NMOS W=960n L=360n
M28 net11 net11 VSS VSS NMOS W=2.88u L=180n
M29 net11 net8 VSS VSS NMOS W=7.68u L=1u
C0 VOUT1 net38 2p
C1 VOUT1 net8 5p
C2 net8 net17 500f
R1 net38 VSS 27k
R2 VOUT1 net38 39k
.end

* complex_compound_092
* source_path=corpus/db/complex/2552.sp
M0 net025 net012 VDD VDD PMOS W=1.92u L=1u
M1 net024 net012 VDD VDD PMOS W=5.76u L=360n
M2 net8 VB1 net025 VDD PMOS W=2.88u L=1u
M3 net012 VB1 net024 VDD PMOS W=1.44u L=360n
M4 net11 net20 net14 net27 PMOS W=7.68u L=180n
M5 net16 VREF1 net14 net27 PMOS W=360n L=360n
M6 net14 VB2 VDD VDD PMOS W=2.88u L=180n
M7 net29 net11 VSS VSS NMOS W=480n L=1u
M8 net32 net16 VSS VSS NMOS W=720n L=180n
M9 net33 net11 VSS VSS NMOS W=7.68u L=130n
M10 net26 net16 VSS VSS NMOS W=960n L=130n
M11 net8 net1003 net29 VSS NMOS W=5.76u L=360n
M12 net012 net1003 net32 VSS NMOS W=480n L=360n
M13 net11 net1003 net33 VSS NMOS W=1.44u L=250n
M14 net16 net1003 net26 VSS NMOS W=5.76u L=500n
M15 net9 net1003 VSS VSS NMOS W=480n L=360n
M16 net1003 net1003 net9 VSS NMOS W=7.68u L=180n
M17 net1003 net1006 VDD VDD PMOS W=360n L=130n
R0 net1006 VSS 33k
M18 net1006 net1006 VDD VDD PMOS W=720n L=250n
M19 net21 net8 VOUT1 VDD PMOS W=2.88u L=130n
M20 VOUT1 net12 VDD VDD PMOS W=720n L=360n
M21 net12 VB4 VDD VDD PMOS W=720n L=360n
M22 net21 VB3 VSS VSS NMOS W=5.76u L=500n
M23 net12 VB5 net21 VSS NMOS W=960n L=360n
R1 net20 VSS 15k
R2 VOUT1 net20 470
C0 net8 VSS 5p
C1 net12 VOUT1 10p
.end

* complex_compound_093
* source_path=corpus/db/complex/2750.sp
M0 VOUT1 net17 VDD VDD PMOS W=720n L=250n
M1 net17 net17 VDD VDD PMOS W=3.84u L=180n
M2 net9 net12 net13 net22 PMOS W=5.76u L=1u
M3 net15 VSS net13 net22 PMOS W=720n L=500n
M4 net13 net1004 VDD VDD PMOS W=720n L=1u
M5 VOUT1 net9 VSS VSS NMOS W=5.76u L=720n
M6 net17 net15 VSS VSS NMOS W=960n L=500n
M7 net9 net9 VSS VSS NMOS W=7.68u L=250n
M8 net15 net15 VSS VSS NMOS W=3.84u L=720n
M9 net1004 VB1 VSS VSS NMOS W=1.92u L=130n
M10 VB1 VB1 VSS VSS NMOS W=3.84u L=1u
M11 neta net1007 VSS VSS NMOS W=480n L=250n
M12 net1004 net1004 VDD VDD PMOS W=720n L=130n
M13 VB1 neta VDD VDD PMOS W=960n L=130n
M14 neta neta VDD VDD PMOS W=2.88u L=180n
M15 net023 net024 net1007 VSS NMOS W=7.68u L=130n
M16 net025 net010 net023 VSS NMOS W=1.44u L=360n
M17 net024 net024 net023 VSS NMOS W=7.68u L=1u
M18 net010 net010 net025 VSS NMOS W=960n L=250n
M19 net1007 net1007 VSS VSS NMOS W=1.92u L=180n
M20 VB2 net025 VSS VSS NMOS W=7.68u L=720n
M21 net024 VB2 VDD VDD PMOS W=960n L=360n
M22 net010 VB2 VDD VDD PMOS W=7.68u L=500n
M23 net1007 VB2 VDD VDD PMOS W=3.84u L=130n
M24 VB2 VB2 VDD VDD PMOS W=720n L=130n
M25 VIN1 VCLK1 net11 VSS NMOS W=720n L=250n
M26 net11 VCLK2 net12 VSS NMOS W=720n L=180n
C0 net12 VOUT1 10p
C1 net11 VSS 5p
.end

* complex_compound_094
* source_path=corpus/db/complex/2308.sp
M0 net28 net38 net12 net22 PMOS W=7.68u L=500n
M1 net29 VREF1 net12 net22 PMOS W=7.68u L=180n
M2 net12 VB1 VDD VDD PMOS W=2.88u L=500n
M3 net16 VB2 net25 VDD PMOS W=720n L=250n
M4 net14 VB2 net24 VDD PMOS W=1.92u L=130n
M5 net25 net16 VDD VDD PMOS W=960n L=130n
M6 net24 net16 VDD VDD PMOS W=3.84u L=720n
M7 net29 net1001 VSS VSS NMOS W=2.88u L=130n
M8 net28 net1001 VSS VSS NMOS W=5.76u L=500n
M9 net16 net1003 net29 VSS NMOS W=360n L=1u
M10 net14 net1003 net28 VSS NMOS W=5.76u L=1u
M11 net1003 net1003 net1001 VSS NMOS W=3.84u L=250n
M12 net1001 net1001 VSS VSS NMOS W=720n L=500n
M13 net1003 net1006 VDD VDD PMOS W=5.76u L=180n
M14 net1006 VB3 VSS VSS NMOS W=7.68u L=250n
M15 net010 VB3 VSS VSS NMOS W=2.88u L=720n
M16 net1006 net1006 VDD VDD PMOS W=720n L=180n
M17 VB3 net1006 VDD VDD PMOS W=1.92u L=720n
R0 VB3 net010 100k
R1 VOUT1 VSS 4.7k
R2 net44 VSS 12k
R3 net38 VSS 12k
R4 VOUT1 net38 56k
C0 VOUT1 net44 500f
M18 net30 net16 VSS VSS NMOS W=1.92u L=130n
M19 net24 net14 IB1 IB1 NMOS W=7.68u L=360n
M20 VDD net17 net30 VSS NMOS W=1.44u L=250n
M21 net16 net16 VSS VSS NMOS W=960n L=720n
M22 VIN1 net30 VOUT1 VOUT1 NMOS W=1.44u L=500n
M23 VSS IB1 net30 VSS PMOS W=2.88u L=360n
M24 net30 net24 VDD VDD PMOS W=5.76u L=1u
M25 net24 net24 VDD VDD PMOS W=960n L=180n
M26 net16 net14 net17 VDD PMOS W=480n L=130n
M27 net17 VB4 VDD VDD PMOS W=360n L=1u
.end

* complex_compound_095
* source_path=corpus/db/complex/2363.sp
M0 net12 VB1 net37 VDD PMOS W=960n L=360n
M1 net23 VB1 net36 VDD PMOS W=3.84u L=360n
M2 net10 VB1 net35 VDD PMOS W=960n L=500n
M3 net9 VB1 net34 VDD PMOS W=7.68u L=180n
M4 net37 net12 VDD VDD PMOS W=1.92u L=360n
M5 net36 net23 VDD VDD PMOS W=5.76u L=720n
M6 net35 net12 VDD VDD PMOS W=480n L=1u
M7 net34 net23 VDD VDD PMOS W=360n L=180n
M8 net10 net1003 net33 VSS NMOS W=3.84u L=500n
M9 net9 net1003 net31 VSS NMOS W=360n L=720n
M10 net23 VREF1 net17 VSS NMOS W=1.92u L=130n
M11 net12 net9 net17 VSS NMOS W=3.84u L=500n
M12 net17 VB2 VSS VSS NMOS W=2.88u L=720n
M13 net33 net10 VSS VSS NMOS W=360n L=500n
M14 net31 net10 VSS VSS NMOS W=360n L=360n
M15 net9 net1003 VSS VSS NMOS W=1.44u L=250n
M16 net1003 net1003 net9 VSS NMOS W=480n L=1u
M17 net1003 net1006 VDD VDD PMOS W=2.88u L=360n
R0 net1006 VSS 4.7k
M18 net1006 net1006 VDD VDD PMOS W=7.68u L=130n
M19 VOUT2 net12 VOUT1 VDD PMOS W=7.68u L=720n
M20 VOUT1 VOUT2 VIN1 VDD PMOS W=1.92u L=360n
M21 net25 net9 net28 VDD PMOS W=7.68u L=130n
M22 net28 VB4 VIN1 VDD PMOS W=360n L=180n
M23 net12 net12 net29 VDD PMOS W=2.88u L=360n
M24 net29 net9 VIN1 VDD PMOS W=3.84u L=130n
M25 VOUT2 net25 VSS VSS NMOS W=960n L=1u
M26 VOUT2 VB3 VSS VSS NMOS W=1.92u L=180n
M27 net25 net25 VSS VSS NMOS W=1.92u L=360n
M28 net12 VB3 VSS VSS NMOS W=1.44u L=250n
.end

* complex_compound_096
* source_path=corpus/db/complex/1424.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=250n
M1 net20 net9 VSS VSS NMOS W=1.92u L=130n
M2 net20 net20 net16 VSS NMOS W=7.68u L=720n
M3 net11 net13 net16 VSS NMOS W=720n L=500n
M4 net16 net1005 VSS VSS NMOS W=3.84u L=250n
M5 net9 net11 VDD VDD PMOS W=960n L=360n
M6 net20 net20 VDD VDD PMOS W=5.76u L=180n
M7 net20 net20 VDD VDD PMOS W=2.88u L=1u
M8 net11 net11 VDD VDD PMOS W=1.92u L=720n
M9 net1005 net1005 VSS VSS NMOS W=1.44u L=180n
M10 VB1 net1007 VSS VSS NMOS W=7.68u L=1u
M11 net1005 VB1 VDD VDD PMOS W=3.84u L=360n
M12 VB1 VB1 VDD VDD PMOS W=360n L=250n
M13 net023 net024 net1007 VSS NMOS W=7.68u L=130n
M14 net025 net010 net023 VSS NMOS W=3.84u L=130n
M15 net024 net024 net023 VSS NMOS W=1.92u L=360n
M16 net010 net010 net025 VSS NMOS W=1.92u L=250n
M17 net1007 net1007 VSS VSS NMOS W=3.84u L=1u
M18 VB2 net025 VSS VSS NMOS W=1.44u L=130n
M19 net024 VB2 VDD VDD PMOS W=960n L=500n
M20 net010 VB2 VDD VDD PMOS W=2.88u L=500n
M21 net1007 VB2 VDD VDD PMOS W=480n L=250n
M22 VB2 VB2 VDD VDD PMOS W=2.88u L=500n
C0 VOUT1 VSS 100f
C1 VIN1 VSS 50f
M23 net13 net20 VOUT1 VOUT1 PMOS W=960n L=250n
M24 net10 VCONT1 VIN1 VIN1 PMOS W=1.44u L=250n
M25 net13 VCONT3 VSS VSS NMOS W=5.76u L=130n
M26 net10 VCONT2 VSS VSS NMOS W=480n L=500n
L0 net10 net13 68n
.end

* complex_compound_097
* source_path=corpus/db/complex/2323.sp
M0 net28 net38 net12 net22 PMOS W=7.68u L=720n
M1 net29 VREF1 net12 net22 PMOS W=480n L=130n
M2 net12 VB1 VDD VDD PMOS W=2.88u L=1u
M3 net16 VB3 net25 VDD PMOS W=1.92u L=1u
M4 net14 VB3 net24 VDD PMOS W=720n L=250n
M5 net25 net16 VDD VDD PMOS W=3.84u L=360n
M6 net24 net16 VDD VDD PMOS W=960n L=720n
M7 net29 VB2 VSS VSS NMOS W=7.68u L=720n
M8 net28 VB2 VSS VSS NMOS W=7.68u L=180n
M9 net16 net1003 net29 VSS NMOS W=1.92u L=720n
M10 net14 net1003 net28 VSS NMOS W=720n L=500n
M11 net9 net1003 VSS VSS NMOS W=7.68u L=180n
M12 net1003 net1003 net9 VSS NMOS W=720n L=360n
M13 net1003 net1006 VDD VDD PMOS W=720n L=180n
M14 net014 net014 VSS VSS NMOS W=720n L=500n
M15 net15 net014 VSS VSS NMOS W=1.92u L=720n
M16 net1006 VB4 net15 VSS NMOS W=360n L=720n
M17 VB4 VB4 VSS VSS NMOS W=7.68u L=250n
M18 net014 net1006 VDD VDD PMOS W=5.76u L=180n
M19 net1006 net1006 VDD VDD PMOS W=2.88u L=180n
M20 VB4 net1006 VDD VDD PMOS W=7.68u L=130n
R0 VOUT1 VSS 390
R1 net44 VSS 560
R2 net38 VSS 1.5k
R3 VOUT1 net38 2.7k
C0 VOUT1 net44 10f
M21 net30 net16 VSS VSS NMOS W=1.92u L=500n
M22 net24 net14 IB1 IB1 NMOS W=1.44u L=360n
M23 VDD net17 net30 VSS NMOS W=480n L=130n
M24 net16 net16 VSS VSS NMOS W=1.92u L=360n
M25 VIN1 net30 VOUT1 VOUT1 NMOS W=3.84u L=360n
M26 VSS IB1 net30 VSS PMOS W=1.44u L=180n
M27 net30 net24 VDD VDD PMOS W=7.68u L=360n
M28 net24 net24 VDD VDD PMOS W=3.84u L=360n
M29 net16 net14 net17 VDD PMOS W=5.76u L=500n
M30 net17 VB5 VDD VDD PMOS W=480n L=360n
.end

* complex_compound_098
* source_path=corpus/db/complex/1228.sp
M0 net28 net35 net12 net22 PMOS W=7.68u L=1u
M1 net29 VREF1 net12 net22 PMOS W=960n L=360n
M2 net12 VB1 VDD VDD PMOS W=360n L=250n
M3 net16 VB2 net25 VDD PMOS W=5.76u L=360n
M4 net38 VB2 net24 VDD PMOS W=360n L=250n
M5 net25 net16 VDD VDD PMOS W=5.76u L=180n
M6 net24 net16 VDD VDD PMOS W=480n L=130n
M7 net29 net1001 VSS VSS NMOS W=480n L=500n
M8 net28 net1001 VSS VSS NMOS W=1.44u L=130n
M9 net16 net1003 net29 VSS NMOS W=720n L=1u
M10 net38 net1003 net28 VSS NMOS W=3.84u L=250n
M11 net1003 net1003 net1001 VSS NMOS W=1.92u L=180n
M12 net1001 net1001 VSS VSS NMOS W=720n L=500n
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=1u
M14 net1006 VB3 VSS VSS NMOS W=360n L=720n
M15 net010 VB3 VSS VSS NMOS W=5.76u L=1u
M16 net1006 net1006 VDD VDD PMOS W=360n L=720n
M17 VB3 net1006 VDD VDD PMOS W=960n L=360n
R0 VB3 net010 12k
M18 net33 net18 net014 net014 PMOS W=1.92u L=500n
M19 net18 net18 net014 net014 PMOS W=2.88u L=180n
M20 net27 net38 net014 net014 PMOS W=1.92u L=180n
M21 net20 VCONT5 VOUT1 VOUT1 PMOS W=720n L=1u
M22 net15 VCONT3 VIN1 VIN1 PMOS W=7.68u L=720n
M23 net33 VCONT2 VIN1 VIN1 PMOS W=3.84u L=250n
M24 net014 VCONT1 VIN1 VIN1 PMOS W=5.76u L=720n
C0 VOUT1 VSS 10p
C1 VOUT1 net36 10p
C2 net33 net15 1p
L0 net33 net20 22n
M25 net27 VB4 VSS VSS NMOS W=1.44u L=180n
M26 net18 net27 VSS VSS NMOS W=3.84u L=130n
M27 net27 net27 VSS VSS NMOS W=360n L=250n
M28 net20 VCONT4 VSS VSS NMOS W=5.76u L=720n
R1 net35 VSS 100k
R2 VOUT1 net35 33k
D0 net36 net15 DIODE
.end

* complex_compound_099
* source_path=corpus/db/complex/1225.sp
M0 net27 net12 VSS VSS NMOS W=480n L=500n
M1 net21 net12 VSS VSS NMOS W=1.44u L=1u
M2 net12 net1003 net27 VSS NMOS W=960n L=360n
M3 net38 net1003 net21 VSS NMOS W=1.44u L=500n
M4 net32 VREF1 net10 VSS NMOS W=720n L=500n
M5 net26 net35 net10 VSS NMOS W=7.68u L=1u
M6 net10 VB2 VSS VSS NMOS W=720n L=180n
M7 net12 VB3 net26 VDD PMOS W=7.68u L=250n
M8 net38 VB3 net32 VDD PMOS W=360n L=250n
M9 net32 VB1 VDD VDD PMOS W=5.76u L=500n
M10 net26 VB1 VDD VDD PMOS W=360n L=720n
M11 net9 net1003 VSS VSS NMOS W=480n L=1u
M12 net1003 net1003 net9 VSS NMOS W=960n L=1u
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=720n
M14 net014 net014 VSS VSS NMOS W=2.88u L=180n
M15 net15 net014 VSS VSS NMOS W=480n L=500n
M16 net1006 VB4 net15 VSS NMOS W=1.44u L=250n
M17 VB4 VB4 VSS VSS NMOS W=480n L=180n
M18 net014 net1006 VDD VDD PMOS W=1.92u L=130n
M19 net1006 net1006 VDD VDD PMOS W=720n L=500n
M20 VB4 net1006 VDD VDD PMOS W=2.88u L=360n
M21 net33 net18 net014 net014 PMOS W=1.44u L=250n
M22 net18 net18 net014 net014 PMOS W=1.92u L=720n
M23 net27 net38 net014 net014 PMOS W=2.88u L=1u
M24 net20 VCONT5 VOUT1 VOUT1 PMOS W=960n L=720n
M25 net15 VCONT3 VIN1 VIN1 PMOS W=5.76u L=1u
M26 net33 VCONT2 VIN1 VIN1 PMOS W=1.92u L=720n
M27 net014 VCONT1 VIN1 VIN1 PMOS W=7.68u L=360n
C0 VOUT1 VSS 1p
C1 VOUT1 net36 2p
C2 net33 net15 1p
L0 net33 net20 100n
M28 net27 VB5 VSS VSS NMOS W=360n L=1u
M29 net18 net27 VSS VSS NMOS W=1.44u L=720n
M30 net27 net27 VSS VSS NMOS W=1.44u L=500n
M31 net20 VCONT4 VSS VSS NMOS W=360n L=180n
R0 net35 VSS 100k
R1 VOUT1 net35 220
D0 net36 net15 DIODE
.end

* complex_compound_100
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=130n
M1 net1 net1 vdd! vdd! PMOS W=480n L=1u
M2 net2 net3 net4 net5 PMOS W=3.84u L=360n
M3 net6 net7 net4 net5 PMOS W=5.76u L=720n
M4 net4 net8 vdd! vdd! PMOS W=1.92u L=720n
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 net6 gnd! gnd! NMOS W=3.84u L=360n
M7 net2 net2 gnd! gnd! NMOS W=480n L=720n
M8 net6 net6 gnd! gnd! NMOS W=360n L=1u
M9 net8 net9 gnd! gnd! NMOS W=480n L=1u
M10 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
M11 net8 net8 vdd! vdd! PMOS W=360n L=180n
M12 net9 net10 vdd! vdd! PMOS W=720n L=130n
M13 net11 net12 net13 gnd! NMOS W=7.68u L=180n
M14 net14 net15 net11 gnd! NMOS W=360n L=360n
M15 net12 net12 net11 gnd! NMOS W=3.84u L=130n
M16 net15 net15 net14 gnd! NMOS W=1.44u L=500n
M17 net13 net13 gnd! gnd! NMOS W=360n L=360n
M18 net10 net14 gnd! gnd! NMOS W=360n L=250n
M19 net12 net10 vdd! vdd! PMOS W=1.44u L=180n
M20 net15 net10 vdd! vdd! PMOS W=3.84u L=180n
M21 net13 net10 vdd! vdd! PMOS W=3.84u L=720n
M22 net10 net10 vdd! vdd! PMOS W=480n L=500n
.end
