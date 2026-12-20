* simple_equivalence_pos_001
* source_path=corpus/db/simple/322.sp
M3 VOUT1 net017 IB1 VSS NMOS W=360n L=130n
M1 net015 VIN1 IB1 VSS NMOS W=3.84u L=130n
M10 net015 net015 VDD VDD PMOS W=360n L=180n
M11 VOUT1 net015 VDD VDD PMOS W=1.92u L=180n
C2 VOUT1 net017 50f
C1 net017 VSS 5p
.end

* simple_equivalence_pos_002
* source_path=corpus/db/simple/334.sp
M1 VOUT2 VB2 VSS VSS NMOS W=2.88u L=360n
M8 VOUT1 VB2 VSS VSS NMOS W=1.44u L=180n
M7 VOUT2 VB1 VDD VIN2 PMOS W=5.76u L=130n
M6 VOUT1 VB1 VDD VIN1 PMOS W=2.88u L=360n
.end

* simple_equivalence_pos_003
* source_path=corpus/db/simple/223.sp
R0 net2 VOUT1 12k
R1 net2 VDD 33k
C0 VOUT1 VSS 500f
M2 net2 VIN1 VSS VSS NMOS W=3.84u L=500n
.end

* simple_equivalence_pos_004
* source_path=corpus/db/simple/127.sp
M1 VOUT1 net5 VSS VSS NMOS W=1.44u L=500n
M0 net5 VIN1 VSS VSS NMOS W=7.68u L=180n
R1 VDD VOUT1 82k
R0 VDD net5 47k
.end

* simple_equivalence_pos_005
* source_path=corpus/db/simple/735.sp
M2 net013 net015 IB1 VSS NMOS W=960n L=360n
M3 net2 VREF1 IB1 VSS NMOS W=3.84u L=250n
M5 IB2 net2 VDD VDD PMOS W=7.68u L=250n
M4 net015 net2 VDD VDD PMOS W=1.92u L=500n
M1 net013 net013 VDD VDD PMOS W=360n L=360n
M0 net2 net013 VDD VDD PMOS W=7.68u L=500n
R0 net015 VSS 10k
.end

* simple_equivalence_pos_006
* source_path=corpus/db/simple/63.sp
M1 VOUT1 VIN1 net28 VSS NMOS W=7.68u L=250n
M0 net28 VB2 VSS VSS NMOS W=7.68u L=1u
M2 VOUT1 VB1 VDD VDD PMOS W=480n L=130n
.end

* simple_equivalence_pos_007
* source_path=corpus/db/simple/461.sp
L0 net8 net5 3.3n
R2 VIN1 net8 560
R1 net5 VSS 6.8k
R0 VDD VOUT1 1k
M1 VOUT1 net5 VSS VSS NMOS W=2.88u L=250n
.end

* simple_equivalence_pos_008
* source_path=corpus/db/simple/600.sp
M4 net10 VCLK1 VSS VSS NMOS W=1.44u L=1u
M1 LOGICQ1 LOGICD2 net10 VSS NMOS W=2.88u L=500n
M0 LOGICQ2 LOGICD1 net10 VSS NMOS W=7.68u L=360n
M3 LOGICQ1 LOGICQ2 VDD VDD PMOS W=480n L=250n
M2 LOGICQ2 LOGICQ1 VDD VDD PMOS W=2.88u L=250n
.end

* simple_equivalence_pos_009
* source_path=corpus/db/simple/975.sp
M5 IB2 IB2 VSS VDD PMOS W=3.84u L=720n
M4 net9 IB2 IIN1 VDD PMOS W=2.88u L=180n
M1 IOUT1 net15 VDD VDD PMOS W=480n L=250n
M0 net15 net15 VDD VDD PMOS W=1.44u L=130n
M7 IOUT1 net9 VSS VSS NMOS W=1.44u L=250n
M6 net9 net9 VSS VSS NMOS W=360n L=720n
M3 IB1 IB1 VSS VSS NMOS W=1.44u L=1u
M2 net15 IB1 IIN1 VSS NMOS W=3.84u L=1u
.end

* simple_equivalence_pos_010
* source_path=corpus/db/simple/22.sp
M1 VSS VIN1 VOUT1 VOUT1 PMOS W=3.84u L=130n
M0 VOUT1 VB1 VDD VDD PMOS W=7.68u L=360n
.end

* medium_equivalence_pos_011
* source_path=corpus/db/medium/2121.sp
M0 VOUT1 net12 VSS VSS NMOS W=5.76u L=360n
M1 net12 net12 VSS VSS NMOS W=1.44u L=720n
M2 VOUT1 VIN2 net10 net14 PMOS W=2.88u L=720n
M3 net12 VIN1 net10 net14 PMOS W=720n L=180n
M4 net10 net1004 VDD VDD PMOS W=2.88u L=1u
M5 VB1 VB1 VSS VSS NMOS W=1.92u L=720n
M6 net1004 net1007 VSS VSS NMOS W=2.88u L=720n
M7 VB1 net1004 VDD VDD PMOS W=960n L=250n
M8 net1004 net1004 VDD VDD PMOS W=1.44u L=180n
R0 net1007 VSS 330
M9 VB2 net12 net1007 VSS NMOS W=5.76u L=360n
M10 net12 net1007 VSS VSS NMOS W=720n L=180n
M11 VB2 VB2 VDD VDD PMOS W=3.84u L=1u
M12 net12 VB2 VDD VDD PMOS W=480n L=250n
.end

* medium_equivalence_pos_012
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=3.84u L=130n
M1 net2 net3 vdd! vdd! PMOS W=7.68u L=360n
M2 net1 net3 vdd! vdd! PMOS W=2.88u L=130n
M3 net4 net2 vdd! vdd! PMOS W=1.92u L=250n
M4 net0 net5 gnd! gnd! NMOS W=360n L=130n
M5 net2 net6 net7 gnd! NMOS W=7.68u L=500n
M6 net1 net8 net7 gnd! NMOS W=720n L=180n
M7 net7 net5 gnd! gnd! NMOS W=1.44u L=720n
M8 net4 net5 gnd! gnd! NMOS W=720n L=720n
M9 net5 net5 gnd! gnd! NMOS W=480n L=500n
M10 net5 net9 vdd! vdd! PMOS W=3.84u L=1u
M11 net9 net9 vdd! vdd! PMOS W=960n L=360n
.end

* medium_equivalence_pos_013
* source_path=corpus/db/medium/3411.sp
M0 VOUT1 net23 net11 net18 PMOS W=960n L=720n
M1 net13 VSS net11 net18 PMOS W=960n L=250n
M2 net11 net1004 VDD VDD PMOS W=720n L=720n
M3 VOUT1 net17 net20 VSS NMOS W=1.44u L=720n
M4 net13 net17 net19 VSS NMOS W=360n L=130n
M5 net20 net13 VSS VSS NMOS W=5.76u L=500n
M6 net19 net13 VSS VSS NMOS W=2.88u L=1u
M7 VB1 VB1 VSS VSS NMOS W=480n L=130n
M8 net1004 net1007 VSS VSS NMOS W=960n L=250n
M9 VB1 net1004 VDD VDD PMOS W=480n L=1u
M10 net1004 net1004 VDD VDD PMOS W=1.44u L=1u
R0 net1007 VSS 680
M11 VB2 net12 net1007 VSS NMOS W=5.76u L=720n
M12 net12 net1007 VSS VSS NMOS W=5.76u L=500n
M13 VB2 VB2 VDD VDD PMOS W=1.44u L=250n
M14 net12 VB2 VDD VDD PMOS W=480n L=360n
M15 VIN1 VCLK1 net21 VSS NMOS W=960n L=500n
M16 net22 VCLK2 net23 VSS NMOS W=1.44u L=130n
M17 net22 VCLK1 VSS VSS NMOS W=1.44u L=130n
M18 net21 VCLK2 VSS VSS NMOS W=960n L=1u
C0 net23 VOUT1 10p
C1 net22 net21 10p
.end

* medium_equivalence_pos_014
* source_path=corpus/db/medium/1078.sp
M14 VOUT2 VOUT1 net33 VDD PMOS W=7.68u L=720n
M13 VOUT1 VOUT2 net33 VDD PMOS W=480n L=360n
M12 net33 VCLK2 VDD VDD PMOS W=360n L=130n
M3 net21 net40 VDD VDD PMOS W=720n L=500n
M2 net22 net40 VDD VDD PMOS W=1.44u L=1u
M1 net14 net40 VDD VDD PMOS W=7.68u L=180n
M0 net11 net40 VDD VDD PMOS W=3.84u L=180n
M18 VOUT1 net14 VSS VSS NMOS W=3.84u L=180n
M17 VOUT2 net22 VSS VSS NMOS W=960n L=360n
M16 VOUT2 VOUT1 VSS VSS NMOS W=3.84u L=720n
M15 VOUT1 VOUT2 VSS VSS NMOS W=1.44u L=1u
M11 net18 VCLK1 VSS VSS NMOS W=360n L=250n
M10 net21 VIN4 net18 VSS NMOS W=5.76u L=360n
M9 net11 VIN3 net18 VSS NMOS W=7.68u L=1u
M8 net20 VCLK1 VSS VSS NMOS W=720n L=250n
M7 net21 VIN2 net20 VSS NMOS W=960n L=500n
M6 net11 VIN1 net20 VSS NMOS W=480n L=720n
M5 net22 net49 net21 VSS NMOS W=5.76u L=500n
M4 net14 net49 net11 VSS NMOS W=720n L=180n
.end

* medium_equivalence_pos_015
* source_path=corpus/db/medium/473.sp
L0 VDD VOUT1 3.3n
L1 net9 VSS 6.8n
C3 VOUT1 VSS 200f
C2 net9 VSS 50f
C1 IB1 VSS 20f
R2 VDD VOUT1 100
R0 VIN1 net9 27k
M1 IB1 IB1 VSS VSS NMOS W=1.44u L=500n
M2 VOUT1 VDD net016 VSS NMOS W=360n L=1u
M0 net016 IB1 net9 VSS NMOS W=360n L=1u
.end

* medium_equivalence_pos_016
* source_path=corpus/db/medium/2061.sp
M0 VOUT1 net1005 VSS VSS NMOS W=480n L=500n
M1 net011 VIN1 net16 VSS NMOS W=1.92u L=130n
M2 net07 VIN2 net16 VSS NMOS W=2.88u L=130n
M3 net16 net1005 VSS VSS NMOS W=7.68u L=250n
M4 net011 net07 VDD VDD PMOS W=2.88u L=500n
M5 net07 net07 VDD VDD PMOS W=480n L=720n
M6 VOUT1 net011 VDD VDD PMOS W=3.84u L=360n
C0 VOUT1 net011 100f
M7 VB1 net1005 VSS VSS NMOS W=720n L=130n
M8 net1005 net1005 VSS VSS NMOS W=360n L=130n
M9 VB1 VB1 VDD VDD PMOS W=3.84u L=360n
M10 net1005 net1006 VDD VDD PMOS W=2.88u L=500n
R0 VDD net6 3.9k
R1 net1006 VSS 47k
M11 net1006 net1006 net6 VDD PMOS W=5.76u L=180n
.end

* medium_equivalence_pos_017
* source_path=corpus/db/medium/2200.sp
M0 net27 net12 VSS VSS NMOS W=5.76u L=500n
M1 net21 net12 VSS VSS NMOS W=1.44u L=360n
M2 net12 net1003 net27 VSS NMOS W=1.44u L=180n
M3 net10 net1003 net21 VSS NMOS W=1.44u L=1u
M4 net32 VREF1 net10 VSS NMOS W=2.88u L=250n
M5 net26 net7 net10 VSS NMOS W=480n L=500n
M6 net10 net1001 VSS VSS NMOS W=360n L=130n
M7 net12 VB2 net26 VDD PMOS W=360n L=500n
M8 net10 VB2 net32 VDD PMOS W=720n L=130n
M9 net32 VB1 VDD VDD PMOS W=2.88u L=360n
M10 net26 VB1 VDD VDD PMOS W=2.88u L=360n
M11 net1003 net1003 net1001 VSS NMOS W=7.68u L=500n
M12 net1001 net1001 VSS VSS NMOS W=3.84u L=500n
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=180n
M14 net1006 VB3 VSS VSS NMOS W=720n L=250n
M15 net010 VB3 VSS VSS NMOS W=7.68u L=130n
M16 net1006 net1006 VDD VDD PMOS W=5.76u L=720n
M17 VB3 net1006 VDD VDD PMOS W=2.88u L=250n
R0 VB3 net010 2.2k
M18 VIN1 net10 VOUT1 VOUT1 NMOS W=960n L=720n
R1 net11 VSS 2.7k
R2 net7 VSS 82k
R3 VOUT1 net7 100k
C0 VOUT1 net11 2p
.end

* medium_equivalence_pos_018
* source_path=corpus/db/medium/2930.sp
M0 VOUT1 net12 net11 net18 PMOS W=480n L=720n
M1 net13 VSS net11 net18 PMOS W=5.76u L=500n
M2 net11 net1004 VDD VDD PMOS W=480n L=360n
M3 VOUT1 net17 net20 VSS NMOS W=7.68u L=250n
M4 net13 net17 net19 VSS NMOS W=5.76u L=130n
M5 net20 net13 VSS VSS NMOS W=960n L=1u
M6 net19 net13 VSS VSS NMOS W=1.44u L=360n
M7 VB1 VB1 VSS VSS NMOS W=7.68u L=180n
M8 net1004 net6 VSS VSS NMOS W=720n L=180n
M9 net6 net6 VSS VSS NMOS W=360n L=250n
M10 VB1 net1004 VDD VDD PMOS W=480n L=500n
M11 net1004 net1004 VDD VDD PMOS W=1.92u L=130n
M12 net6 net1006 VDD VDD PMOS W=720n L=1u
M13 net023 net024 VB2 VSS NMOS W=1.92u L=500n
M14 net025 net010 net023 VSS NMOS W=7.68u L=130n
M15 net024 net024 net023 VSS NMOS W=2.88u L=180n
M16 net010 net010 net025 VSS NMOS W=2.88u L=360n
M17 VB2 VB2 VSS VSS NMOS W=1.44u L=500n
M18 net1006 net025 VSS VSS NMOS W=480n L=180n
M19 net024 net1006 VDD VDD PMOS W=1.92u L=1u
M20 net010 net1006 VDD VDD PMOS W=720n L=500n
M21 VB2 net1006 VDD VDD PMOS W=2.88u L=500n
M22 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M23 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=1u
M24 net11 VCLK2 net12 VSS NMOS W=960n L=720n
C0 net12 VOUT1 5p
C1 net11 VSS 500f
.end

* medium_equivalence_pos_019
* source_path=corpus/db/medium/align_single_ended_LG_pmos_l1_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=360n L=250n
M1 net3 net4 net2 gnd! NMOS W=1.44u L=130n
M2 net2 net5 gnd! gnd! NMOS W=480n L=720n
M3 net0 net3 vdd! vdd! PMOS W=3.84u L=250n
M4 net3 net3 vdd! vdd! PMOS W=1.92u L=1u
M5 net6 net5 gnd! gnd! NMOS W=1.92u L=250n
M6 net5 net5 gnd! gnd! NMOS W=5.76u L=360n
M7 net6 net6 vdd! vdd! PMOS W=5.76u L=720n
M8 net5 net7 vdd! vdd! PMOS W=480n L=720n
M9 net7 net8 net9 gnd! NMOS W=1.44u L=360n
M10 net8 net9 gnd! gnd! NMOS W=1.44u L=130n
M11 net7 net7 vdd! vdd! PMOS W=3.84u L=130n
M12 net8 net7 vdd! vdd! PMOS W=960n L=720n
.end

* medium_equivalence_pos_020
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pnmos_4_cr15_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=5.76u L=250n
M1 net1 net1 gnd! gnd! NMOS W=480n L=1u
M2 net0 net2 net3 net4 PMOS W=3.84u L=130n
M3 net1 net5 net3 net4 PMOS W=7.68u L=130n
M4 net3 net6 vdd! vdd! PMOS W=5.76u L=500n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=720n
M6 net6 net8 gnd! gnd! NMOS W=5.76u L=360n
M7 net8 net8 gnd! gnd! NMOS W=720n L=360n
M8 net7 net6 vdd! vdd! PMOS W=1.92u L=1u
M9 net6 net6 vdd! vdd! PMOS W=480n L=500n
M10 net8 net9 vdd! vdd! PMOS W=2.88u L=1u
M11 net9 net9 vdd! vdd! PMOS W=720n L=1u
.end

* medium_equivalence_pos_021
* source_path=corpus/db/medium/2876.sp
M0 VOUT1 VSS net13 VSS NMOS W=360n L=130n
M1 net11 net12 net13 VSS NMOS W=1.44u L=180n
M2 net13 net1005 VSS VSS NMOS W=720n L=500n
M3 net11 net18 net19 VDD PMOS W=360n L=360n
M4 VOUT1 net18 net20 VDD PMOS W=3.84u L=720n
M5 net20 net11 VDD VDD PMOS W=720n L=250n
M6 net19 net11 VDD VDD PMOS W=7.68u L=720n
M7 net1005 net1005 VSS VSS NMOS W=5.76u L=720n
M8 VB1 net6 VSS VSS NMOS W=960n L=250n
M9 net6 net6 VSS VSS NMOS W=960n L=130n
M10 net1005 VB1 VDD VDD PMOS W=3.84u L=500n
M11 VB1 VB1 VDD VDD PMOS W=720n L=720n
M12 net6 net1006 VDD VDD PMOS W=7.68u L=500n
R0 VDD net6 12k
R1 net1006 VSS 330
M13 net1006 net1006 net6 VDD PMOS W=5.76u L=1u
M14 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=1u
M15 net11 VCLK2 net12 VSS NMOS W=1.44u L=500n
C0 net12 VOUT1 2p
C1 net11 VSS 100f
.end

* medium_equivalence_pos_022
* source_path=corpus/db/medium/1841.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=360n
M1 VOUT1 net9 VSS VSS NMOS W=960n L=500n
M2 net20 VIN1 net16 VSS NMOS W=1.92u L=500n
M3 net11 VIN2 net16 VSS NMOS W=5.76u L=720n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=1u
M5 net9 net11 VDD VDD PMOS W=480n L=1u
M6 VOUT1 net20 VDD VDD PMOS W=480n L=180n
M7 net20 net20 VDD VDD PMOS W=1.92u L=250n
M8 net11 net11 VDD VDD PMOS W=1.44u L=500n
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=130n
M10 net1005 net1005 VSS VSS NMOS W=360n L=1u
M11 VB1 VB1 VDD VDD PMOS W=1.44u L=250n
M12 net1005 net1006 VDD VDD PMOS W=5.76u L=130n
M13 net1006 VB3 VB2 VSS NMOS W=960n L=250n
M14 VB3 VB2 VSS VSS NMOS W=2.88u L=1u
M15 VB2 net15 VSS VSS NMOS W=360n L=720n
M16 net15 net15 VSS VSS NMOS W=360n L=1u
M17 net1006 net1006 VDD VDD PMOS W=960n L=500n
M18 VB3 net1006 VDD VDD PMOS W=960n L=1u
M19 net15 net1006 VDD VDD PMOS W=7.68u L=250n
.end

* medium_equivalence_pos_023
* source_path=corpus/db/medium/2208.sp
M0 net27 net12 VSS VSS NMOS W=3.84u L=360n
M1 net21 net12 VSS VSS NMOS W=2.88u L=250n
M2 net12 net1003 net27 VSS NMOS W=1.44u L=360n
M3 net10 net1003 net21 VSS NMOS W=720n L=500n
M4 net32 VREF1 net10 VSS NMOS W=720n L=250n
M5 net26 net7 net10 VSS NMOS W=3.84u L=180n
M6 net10 VB2 VSS VSS NMOS W=7.68u L=130n
M7 net12 VB3 net26 VDD PMOS W=480n L=500n
M8 net10 VB3 net32 VDD PMOS W=360n L=720n
M9 net32 VB1 VDD VDD PMOS W=360n L=360n
M10 net26 VB1 VDD VDD PMOS W=720n L=500n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=720n
M12 net1003 net1003 net9 VSS NMOS W=960n L=180n
M13 net1003 net1006 VDD VDD PMOS W=480n L=1u
M14 net1006 VB4 VSS VSS NMOS W=1.44u L=180n
M15 VB4 VB4 VSS VSS NMOS W=1.44u L=180n
M16 net1006 net1006 VDD VDD PMOS W=1.92u L=1u
M17 VB4 net1006 VDD VDD PMOS W=2.88u L=250n
M18 VIN1 net10 VOUT1 VOUT1 NMOS W=7.68u L=360n
R0 net11 VSS 18k
R1 net7 VSS 4.7k
R2 VOUT1 net7 3.9k
C0 VOUT1 net11 5p
.end

* medium_equivalence_pos_024
* source_path=corpus/db/medium/2941.sp
M0 VOUT1 net1005 VSS VSS NMOS W=1.92u L=500n
M1 net011 VSS net16 VSS NMOS W=1.92u L=500n
M2 net07 net12 net16 VSS NMOS W=1.44u L=360n
M3 net16 net1005 VSS VSS NMOS W=3.84u L=720n
M4 net011 net07 VDD VDD PMOS W=1.44u L=250n
M5 net07 net07 VDD VDD PMOS W=480n L=180n
M6 VOUT1 net011 VDD VDD PMOS W=2.88u L=1u
C0 VOUT1 net011 50f
M7 net1005 net1005 VSS VSS NMOS W=480n L=360n
M8 VB1 net1007 VSS VSS NMOS W=1.92u L=250n
M9 net1005 VB1 VDD VDD PMOS W=1.44u L=360n
M10 VB1 VB1 VDD VDD PMOS W=3.84u L=180n
R0 VDD net1007 12k
M11 net9 net1007 VSS VSS NMOS W=1.92u L=180n
M12 net1007 net1007 VSS VSS NMOS W=360n L=130n
M13 net9 net9 VDD VDD PMOS W=3.84u L=180n
M14 net1007 net9 VDD VDD PMOS W=960n L=360n
M15 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=500n
M16 net11 VCLK2 net12 VSS NMOS W=3.84u L=720n
C1 net12 VOUT1 100f
C2 net11 VSS 50f
.end

* medium_equivalence_pos_025
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pnmos_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=360n L=720n
M1 net2 net3 vdd! vdd! PMOS W=2.88u L=180n
M2 net1 net3 vdd! vdd! PMOS W=960n L=500n
M3 net4 net2 vdd! vdd! PMOS W=480n L=180n
M4 net0 net5 gnd! gnd! NMOS W=480n L=720n
M5 net2 net6 net7 gnd! NMOS W=360n L=360n
M6 net1 net8 net7 gnd! NMOS W=2.88u L=500n
M7 net7 net5 gnd! gnd! NMOS W=1.44u L=360n
M8 net4 net5 gnd! gnd! NMOS W=480n L=720n
M9 net5 net5 gnd! gnd! NMOS W=2.88u L=500n
M10 net3 net9 gnd! gnd! NMOS W=7.68u L=130n
M11 net9 net9 gnd! gnd! NMOS W=1.92u L=720n
M12 net5 net3 vdd! vdd! PMOS W=2.88u L=250n
M13 net3 net3 vdd! vdd! PMOS W=3.84u L=250n
M14 net9 net10 vdd! vdd! PMOS W=3.84u L=130n
M15 net10 net10 vdd! vdd! PMOS W=5.76u L=130n
.end

* medium_equivalence_pos_026
* source_path=corpus/db/medium/2988.sp
M0 VOUT1 net38 VSS VSS NMOS W=960n L=250n
M1 net38 net35 VSS VSS NMOS W=7.68u L=130n
M2 net35 net35 VSS VSS NMOS W=360n L=250n
M3 VOUT1 net1004 VDD VDD PMOS W=3.84u L=1u
M4 net33 net1004 VDD VDD PMOS W=1.92u L=1u
M5 net38 net12 net33 net39 PMOS W=3.84u L=250n
M6 net35 VSS net33 net39 PMOS W=1.44u L=250n
C0 VOUT1 net38 200f
M7 VB1 VB1 VSS VSS NMOS W=1.92u L=500n
M8 net1004 net1007 VSS VSS NMOS W=480n L=180n
M9 VB1 net1004 VDD VDD PMOS W=360n L=360n
M10 net1004 net1004 VDD VDD PMOS W=2.88u L=500n
M11 net023 net024 net1007 VSS NMOS W=1.92u L=250n
M12 net025 net010 net023 VSS NMOS W=2.88u L=130n
M13 net024 net024 net023 VSS NMOS W=960n L=360n
M14 net010 net010 net025 VSS NMOS W=1.44u L=180n
M15 net1007 net1007 VSS VSS NMOS W=1.92u L=720n
M16 VB2 net025 VSS VSS NMOS W=1.92u L=130n
M17 net024 VB2 VDD VDD PMOS W=2.88u L=720n
M18 net010 VB2 VDD VDD PMOS W=960n L=720n
M19 net1007 VB2 VDD VDD PMOS W=1.92u L=360n
M20 VB2 VB2 VDD VDD PMOS W=2.88u L=180n
M21 VIN1 VCLK1 net11 VSS NMOS W=1.92u L=250n
M22 net11 VCLK2 net12 VSS NMOS W=3.84u L=360n
C1 net12 VOUT1 10p
C2 net11 VSS 50f
.end

* medium_equivalence_pos_027
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr9_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=360n L=500n
M1 net1 net1 gnd! gnd! NMOS W=7.68u L=1u
M2 net0 net2 net3 net4 PMOS W=7.68u L=500n
M3 net1 net5 net3 net4 PMOS W=1.92u L=360n
M4 net3 net6 vdd! vdd! PMOS W=960n L=720n
M5 net6 net7 gnd! gnd! NMOS W=7.68u L=250n
M6 net7 net7 gnd! gnd! NMOS W=1.44u L=180n
M7 net8 net9 gnd! gnd! NMOS W=1.92u L=720n
M8 net6 net6 vdd! vdd! PMOS W=960n L=250n
M9 net7 net8 vdd! vdd! PMOS W=1.44u L=180n
M10 net8 net8 vdd! vdd! PMOS W=720n L=180n
M11 net9 net9 net10 gnd! NMOS W=1.92u L=250n
.end

* medium_equivalence_pos_028
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr5_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=360n
M1 net2 net3 net4 gnd! NMOS W=360n L=1u
M2 net5 net6 net4 gnd! NMOS W=7.68u L=360n
M3 net4 net1 gnd! gnd! NMOS W=720n L=1u
M4 net2 net5 vdd! vdd! PMOS W=960n L=1u
M5 net5 net5 vdd! vdd! PMOS W=3.84u L=720n
M6 net0 net2 vdd! vdd! PMOS W=720n L=720n
M7 net7 net1 gnd! gnd! NMOS W=5.76u L=360n
M8 net1 net1 gnd! gnd! NMOS W=360n L=1u
M9 net7 net7 vdd! vdd! PMOS W=720n L=250n
M10 net1 net8 vdd! vdd! PMOS W=3.84u L=1u
M11 net9 net9 gnd! gnd! NMOS W=720n L=360n
M12 net10 net9 gnd! gnd! NMOS W=960n L=720n
M13 net8 net11 net10 gnd! NMOS W=1.92u L=180n
M14 net11 net11 gnd! gnd! NMOS W=3.84u L=180n
M15 net9 net8 vdd! vdd! PMOS W=1.44u L=250n
M16 net8 net8 vdd! vdd! PMOS W=7.68u L=360n
M17 net11 net8 vdd! vdd! PMOS W=960n L=130n
.end

* medium_equivalence_pos_029
* source_path=corpus/db/medium/2095.sp
M0 VOUT1 net38 VSS VSS NMOS W=7.68u L=250n
M1 net38 net35 VSS VSS NMOS W=1.92u L=500n
M2 net35 net35 VSS VSS NMOS W=1.44u L=1u
M3 VOUT1 net1004 VDD VDD PMOS W=360n L=180n
M4 net33 net1004 VDD VDD PMOS W=7.68u L=360n
M5 net38 VIN2 net33 net39 PMOS W=1.92u L=1u
M6 net35 VIN1 net33 net39 PMOS W=2.88u L=180n
C0 VOUT1 net38 20f
M7 net1004 net1007 VSS VSS NMOS W=960n L=720n
M8 net1004 net1004 VDD VDD PMOS W=720n L=180n
R0 VDD net1007 2.2k
M9 net1007 net1007 VSS VSS NMOS W=1.44u L=180n
.end

* medium_equivalence_pos_030
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_l1_cr13_1_flat.sp
M0 net0 net1 net2 net3 PMOS W=5.76u L=500n
M1 net4 net5 net2 net3 PMOS W=360n L=1u
M2 net2 net6 vdd! vdd! PMOS W=7.68u L=180n
M3 net0 net7 gnd! gnd! NMOS W=3.84u L=1u
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=180n
M5 net6 net7 gnd! gnd! NMOS W=5.76u L=130n
M6 net7 net7 gnd! gnd! NMOS W=5.76u L=130n
M7 net6 net6 vdd! vdd! PMOS W=5.76u L=130n
M8 net7 net8 vdd! vdd! PMOS W=720n L=250n
M9 net8 net9 gnd! gnd! NMOS W=5.76u L=360n
M10 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
M11 net8 net8 vdd! vdd! PMOS W=480n L=1u
M12 net9 net8 vdd! vdd! PMOS W=2.88u L=720n
.end

* medium_equivalence_pos_031
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=720n L=130n
M1 net3 net4 net2 gnd! NMOS W=720n L=130n
M2 net2 net5 gnd! gnd! NMOS W=720n L=500n
M3 net3 net6 net7 vdd! PMOS W=480n L=500n
M4 net0 net6 net8 vdd! PMOS W=720n L=250n
M5 net8 net3 vdd! vdd! PMOS W=1.92u L=500n
M6 net7 net3 vdd! vdd! PMOS W=2.88u L=1u
M7 net6 net9 gnd! gnd! NMOS W=2.88u L=180n
M8 net10 net6 vdd! vdd! PMOS W=5.76u L=180n
M9 net6 net6 net10 vdd! PMOS W=3.84u L=500n
M10 net11 net12 net9 gnd! NMOS W=1.44u L=180n
M11 net12 net9 gnd! gnd! NMOS W=2.88u L=360n
M12 net11 net11 vdd! vdd! PMOS W=480n L=500n
M13 net12 net11 vdd! vdd! PMOS W=3.84u L=500n
.end

* medium_equivalence_pos_032
* source_path=corpus/db/medium/2706.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=720n
M1 VOUT1 net9 VSS VSS NMOS W=360n L=250n
M2 net20 VSS net16 VSS NMOS W=720n L=1u
M3 net11 net12 net16 VSS NMOS W=480n L=720n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=720n
M5 net9 net11 VDD VDD PMOS W=480n L=250n
M6 VOUT1 net20 VDD VDD PMOS W=5.76u L=500n
M7 net20 net20 VDD VDD PMOS W=3.84u L=1u
M8 net11 net11 VDD VDD PMOS W=2.88u L=130n
M9 VB1 net1005 VSS VSS NMOS W=3.84u L=130n
M10 net1005 net1005 VSS VSS NMOS W=720n L=360n
M11 neta net1007 VSS VSS NMOS W=5.76u L=1u
M12 VB1 VB1 VDD VDD PMOS W=5.76u L=1u
M13 net1005 neta VDD VDD PMOS W=1.44u L=1u
M14 neta neta VDD VDD PMOS W=720n L=1u
M15 VB2 net1007 VSS VSS NMOS W=1.44u L=1u
M16 net010 net1007 VSS VSS NMOS W=720n L=250n
M17 VB2 VB2 VDD VDD PMOS W=7.68u L=130n
M18 net1007 VB2 VDD VDD PMOS W=1.92u L=720n
R0 net1007 net010 1k
M19 VIN1 VCLK1 net11 VSS NMOS W=480n L=250n
M20 net11 VCLK2 net12 VSS NMOS W=7.68u L=1u
C0 net12 VOUT1 100f
C1 net11 VSS 20f
.end

* medium_equivalence_pos_033
* source_path=corpus/db/medium/3068.sp
M0 VOUT1 net12 VSS VSS NMOS W=3.84u L=130n
M1 net12 net12 VSS VSS NMOS W=3.84u L=180n
M2 VOUT1 net12 net10 net14 PMOS W=1.44u L=180n
M3 net12 VSS net10 net14 PMOS W=3.84u L=720n
M4 net10 net1004 VDD VDD PMOS W=7.68u L=720n
M5 net1004 VB1 VSS VSS NMOS W=720n L=360n
M6 VB1 VB1 VSS VSS NMOS W=720n L=500n
M7 net1004 net1004 VDD VDD PMOS W=720n L=360n
M8 VB1 net1006 VDD VDD PMOS W=5.76u L=180n
R0 VDD net6 39k
R1 net1006 VSS 1k
M9 net1006 net1006 net6 VDD PMOS W=1.92u L=180n
M10 VIN1 VCLK1 net11 VSS NMOS W=480n L=720n
M11 net11 VCLK2 net12 VSS NMOS W=960n L=720n
C0 net12 VOUT1 20f
C1 net11 VSS 2p
.end

* medium_equivalence_pos_034
* source_path=corpus/db/medium/970.sp
M5 VOUT1 net13 net32 VDD PMOS W=1.92u L=180n
M4 net31 net13 net33 VDD PMOS W=720n L=360n
M3 net13 net13 net14 VDD PMOS W=960n L=500n
M2 net32 net14 VDD VDD PMOS W=360n L=250n
M1 net33 net14 VDD VDD PMOS W=1.44u L=720n
M0 net14 net14 VDD VDD PMOS W=2.88u L=500n
M11 net13 net13 VSS VSS NMOS W=7.68u L=180n
M10 net21 net13 VSS VSS NMOS W=720n L=360n
M9 net29 VIN1 net21 VSS NMOS W=2.88u L=130n
M8 net30 VIN2 net21 VSS NMOS W=2.88u L=360n
M7 VOUT1 VB1 net30 VSS NMOS W=480n L=360n
M6 net31 VB1 net29 VSS NMOS W=7.68u L=180n
.end

* medium_equivalence_pos_035
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_cr15_1_flat.sp
M0 net0 net1 net2 net3 PMOS W=1.92u L=360n
M1 net4 net5 net2 net3 PMOS W=960n L=500n
M2 net2 net6 vdd! vdd! PMOS W=480n L=250n
M3 net0 net7 gnd! gnd! NMOS W=480n L=130n
M4 net4 net7 gnd! gnd! NMOS W=360n L=500n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=130n
M6 net6 net8 gnd! gnd! NMOS W=720n L=130n
M7 net8 net8 gnd! gnd! NMOS W=2.88u L=250n
M8 net7 net6 vdd! vdd! PMOS W=360n L=180n
M9 net6 net6 vdd! vdd! PMOS W=1.92u L=360n
M10 net8 net9 vdd! vdd! PMOS W=960n L=180n
M11 net9 net9 vdd! vdd! PMOS W=7.68u L=720n
.end

* complex_equivalence_pos_036
* source_path=corpus/db/complex/3474.sp
M0 net025 net012 VDD VDD PMOS W=3.84u L=720n
M1 net024 net012 VDD VDD PMOS W=1.44u L=720n
M2 net43 VB1 net025 VDD PMOS W=3.84u L=250n
M3 net012 VB1 net024 VDD PMOS W=960n L=720n
M4 net11 net35 net14 net27 PMOS W=3.84u L=180n
M5 net16 VSS net14 net27 PMOS W=720n L=360n
M6 net14 VB2 VDD VDD PMOS W=2.88u L=250n
M7 net29 net11 VSS VSS NMOS W=360n L=130n
M8 net32 net16 VSS VSS NMOS W=1.44u L=250n
M9 net33 net11 VSS VSS NMOS W=1.92u L=180n
M10 net26 net16 VSS VSS NMOS W=480n L=130n
M11 net43 net1003 net29 VSS NMOS W=2.88u L=130n
M12 net012 net1003 net32 VSS NMOS W=5.76u L=130n
M13 net11 net1003 net33 VSS NMOS W=720n L=1u
M14 net16 net1003 net26 VSS NMOS W=5.76u L=180n
M15 net9 net1003 VSS VSS NMOS W=7.68u L=180n
M16 net1003 net1003 net9 VSS NMOS W=360n L=720n
M17 net1003 net1006 VDD VDD PMOS W=5.76u L=500n
M18 net023 net024 VB3 VSS NMOS W=3.84u L=250n
M19 net025 net010 net023 VSS NMOS W=960n L=180n
M20 net024 net024 net023 VSS NMOS W=960n L=130n
M21 net010 net010 net025 VSS NMOS W=3.84u L=500n
M22 VB3 VB3 VSS VSS NMOS W=3.84u L=500n
M23 net1006 net025 VSS VSS NMOS W=360n L=130n
M24 net024 net1006 VDD VDD PMOS W=5.76u L=720n
M25 net010 net1006 VDD VDD PMOS W=7.68u L=720n
M26 VB3 net1006 VDD VDD PMOS W=960n L=130n
M27 net1006 net1006 VDD VDD PMOS W=7.68u L=180n
M28 net38 VCLK1 net43 VSS NMOS W=1.92u L=500n
M29 net38 VCLK2 VSS VSS NMOS W=3.84u L=130n
M30 net43 VCLK1 VOUT1 VSS NMOS W=1.92u L=250n
M31 VIN1 VCLK1 net31 VSS NMOS W=720n L=130n
M32 net31 VCLK2 VSS VSS NMOS W=5.76u L=360n
M33 net35 VCLK2 net37 VSS NMOS W=2.88u L=180n
M34 net40 VCLK2 net43 net32 NMOS W=1.44u L=720n
M35 VIN1 VCLK2 net34 net32 NMOS W=3.84u L=180n
M36 net40 VCLK1 net32 net32 NMOS W=7.68u L=1u
M37 net37 VCLK1 net32 net32 NMOS W=2.88u L=180n
M38 net34 VCLK1 net32 net32 NMOS W=720n L=500n
C0 net35 net38 100f
C1 net35 net31 10p
C2 net40 net37 50f
C3 net37 net34 10f
.end

* complex_equivalence_pos_037
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_nmos_l1_cr12_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.44u L=500n
M1 net3 net4 net5 gnd! NMOS W=7.68u L=500n
M2 net2 net6 net7 gnd! NMOS W=7.68u L=250n
M3 net5 net8 net7 gnd! NMOS W=1.92u L=500n
M4 net7 net9 gnd! gnd! NMOS W=1.44u L=500n
M5 net0 net10 net11 vdd PMOS W=2.88u L=250n
M6 net3 net12 net13 vdd PMOS W=720n L=500n
M7 net11 net14 vdd! vdd! PMOS W=5.76u L=360n
M8 net13 net14 vdd! vdd! PMOS W=2.88u L=180n
M9 net10 net15 vdd! vdd! PMOS W=960n L=360n
M10 net12 net15 vdd! vdd! PMOS W=720n L=500n
M11 net16 net17 gnd! gnd! NMOS W=1.92u L=500n
M12 net10 net11 net16 gnd! NMOS W=720n L=130n
M13 net12 net13 net16 gnd! NMOS W=5.76u L=250n
M14 net4 net18 vdd! vdd! PMOS W=1.92u L=360n
M15 net1 net18 vdd! vdd! PMOS W=360n L=130n
M16 net19 net20 gnd! gnd! NMOS W=480n L=180n
M17 net4 net5 net19 gnd! NMOS W=1.44u L=250n
M18 net1 net2 net19 gnd! NMOS W=3.84u L=250n
M19 net9 net9 gnd! gnd! NMOS W=960n L=500n
M20 net14 net21 gnd! gnd! NMOS W=480n L=1u
M21 net9 net14 vdd! vdd! PMOS W=1.92u L=500n
M22 net14 net14 vdd! vdd! PMOS W=1.92u L=180n
M23 net21 net21 gnd! gnd! NMOS W=5.76u L=500n
M24 net22 net21 gnd! gnd! NMOS W=1.92u L=720n
M25 net21 net22 vdd! vdd! PMOS W=5.76u L=180n
.end

* complex_equivalence_pos_038
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr3_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.44u L=250n
M1 net3 net4 net5 gnd! NMOS W=360n L=720n
M2 net2 net6 net7 gnd! NMOS W=1.92u L=180n
M3 net5 net8 net7 gnd! NMOS W=7.68u L=1u
M4 net7 net9 gnd! gnd! NMOS W=360n L=130n
M5 net0 net10 net11 vdd PMOS W=3.84u L=1u
M6 net3 net12 net13 vdd PMOS W=960n L=180n
M7 net11 net14 vdd! vdd! PMOS W=480n L=1u
M8 net13 net14 vdd! vdd! PMOS W=3.84u L=130n
M9 net10 net15 vdd! vdd! PMOS W=5.76u L=500n
M10 net12 net15 vdd! vdd! PMOS W=1.44u L=130n
M11 net16 net17 gnd! gnd! NMOS W=360n L=130n
M12 net10 net11 net16 gnd! NMOS W=7.68u L=130n
M13 net12 net13 net16 gnd! NMOS W=3.84u L=1u
M14 net4 net18 vdd! vdd! PMOS W=5.76u L=250n
M15 net1 net18 vdd! vdd! PMOS W=1.44u L=720n
M16 net19 net20 gnd! gnd! NMOS W=5.76u L=720n
M17 net4 net5 net19 gnd! NMOS W=1.92u L=500n
M18 net1 net2 net19 gnd! NMOS W=2.88u L=130n
M19 net14 net21 gnd! gnd! NMOS W=720n L=1u
M20 net14 net14 vdd! vdd! PMOS W=1.92u L=130n
M21 net22 net22 vdd! vdd! PMOS W=2.88u L=720n
M22 net21 net22 vdd! vdd! PMOS W=480n L=1u
M23 net21 net21 gnd! gnd! NMOS W=1.92u L=500n
M24 net22 net21 net23 gnd! NMOS W=7.68u L=720n
.end

* complex_equivalence_pos_039
* source_path=corpus/db/complex/2541.sp
M0 net12 VB1 net37 VDD PMOS W=1.92u L=360n
M1 net23 VB1 net36 VDD PMOS W=1.92u L=720n
M2 net10 VB1 net35 VDD PMOS W=3.84u L=500n
M3 net8 VB1 net34 VDD PMOS W=2.88u L=1u
M4 net37 net12 VDD VDD PMOS W=3.84u L=1u
M5 net36 net23 VDD VDD PMOS W=7.68u L=180n
M6 net35 net12 VDD VDD PMOS W=5.76u L=360n
M7 net34 net23 VDD VDD PMOS W=3.84u L=130n
M8 net10 net1003 net33 VSS NMOS W=3.84u L=130n
M9 net8 net1003 net31 VSS NMOS W=7.68u L=180n
M10 net23 VREF1 net17 VSS NMOS W=7.68u L=1u
M11 net12 net20 net17 VSS NMOS W=5.76u L=250n
M12 net17 VB2 VSS VSS NMOS W=480n L=720n
M13 net33 net10 VSS VSS NMOS W=2.88u L=720n
M14 net31 net10 VSS VSS NMOS W=1.92u L=250n
M15 net9 net1003 VSS VSS NMOS W=480n L=180n
M16 net1003 net1003 net9 VSS NMOS W=1.44u L=130n
M17 net1003 net1006 VDD VDD PMOS W=480n L=360n
M18 net1006 VB3 VSS VSS NMOS W=2.88u L=500n
M19 VB3 VB3 VSS VSS NMOS W=2.88u L=720n
M20 net1006 net1006 VDD VDD PMOS W=5.76u L=180n
M21 VB3 net1006 VDD VDD PMOS W=3.84u L=500n
M22 net21 net8 VOUT1 VDD PMOS W=1.92u L=250n
M23 VOUT1 net12 VDD VDD PMOS W=360n L=1u
M24 net12 VB4 VDD VDD PMOS W=960n L=1u
M25 net21 VB6 VSS VSS NMOS W=5.76u L=130n
M26 net12 VB5 net21 VSS NMOS W=5.76u L=180n
R0 net20 VSS 820
R1 VOUT1 net20 47k
C0 net8 VSS 100f
C1 net12 VOUT1 2p
.end

* complex_equivalence_pos_040
* source_path=corpus/db/complex/1107.sp
R14 net51 net50 100k
R13 net35 VB4 1.5k
R12 net49 net35 8.2k
R11 net12 VB1 5.6k
R10 net25 VB1 39k
R9 net30 VB1 5.6k
R8 net20 VB1 2.7k
R7 net13 VB2 39k
R6 net26 VB2 180
R5 net31 VB2 270
R4 net21 VB2 680
R3 net27 VB3 560
R2 net32 VB3 15k
R1 net22 VB3 33k
R0 net14 VB3 3.9k
C14 net50 VSS 10f
C13 VOUT1 net36 500f
C12 net49 VSS 50f
C11 net30 VSS 50f
C10 net25 VSS 5p
C9 net20 VSS 10p
C8 net12 VSS 2p
C7 net31 VSS 50f
C6 net26 VSS 100f
C5 net21 VSS 2p
C4 net13 VSS 100f
C3 net32 VSS 1p
C2 net27 VSS 10f
C1 net22 VSS 2p
C0 net14 VSS 2p
M15 net52 net76 VSS VSS NMOS W=2.88u L=1u
M14 net54 net28 VSS VSS NMOS W=960n L=130n
M13 net56 net23 VSS VSS NMOS W=1.44u L=1u
M12 net58 net15 VSS VSS NMOS W=1.92u L=500n
M11 net60 net30 net53 VSS NMOS W=7.68u L=250n
M10 net62 net25 net55 VSS NMOS W=5.76u L=130n
M9 net64 net20 net57 VSS NMOS W=480n L=500n
M8 net66 net12 net59 VSS NMOS W=5.76u L=130n
M7 net68 net31 net61 VSS NMOS W=3.84u L=500n
M6 net70 net26 net63 VSS NMOS W=2.88u L=250n
M5 net72 net21 net65 VSS NMOS W=480n L=130n
M4 net74 net13 net67 VSS NMOS W=7.68u L=1u
M3 net34 net32 net69 VSS NMOS W=360n L=360n
M2 net29 net27 net71 VSS NMOS W=1.44u L=130n
M1 net24 net22 net73 VSS NMOS W=2.88u L=500n
M0 net16 net14 net75 VSS NMOS W=2.88u L=360n
L22 VDD net36 6.8n
L21 net34 net36 2n
L20 net29 net34 68n
L19 net24 net29 6.8n
L18 net16 net24 68n
L17 net51 net16 15n
L16 net76 net35 4.7n
L15 net28 net76 2n
L14 net23 net28 6.8n
L13 net15 net23 22n
L12 VIN1 net15 6.8n
L11 net53 net52 15n
L10 net55 net54 15n
L9 net57 net56 33n
L8 net59 net58 33n
L7 net61 net60 100n
L6 net63 net62 1n
L5 net65 net64 3.3n
L4 net67 net66 100n
L3 net69 net68 1n
L2 net71 net70 2n
L1 net73 net72 47n
L0 net75 net74 2n
.end

* complex_equivalence_pos_041
* source_path=corpus/db/complex/950.sp
M22 VREF1 net23 VDD VDD PMOS W=960n L=250n
M21 VREF1 net16 VDD VDD PMOS W=360n L=720n
M20 net44 net35 VDD VDD PMOS W=1.92u L=250n
M16 net37 net31 VDD VDD PMOS W=7.68u L=1u
M15 net39 net35 VDD VDD PMOS W=1.92u L=1u
M14 net35 net35 VDD VDD PMOS W=480n L=250n
M13 net31 net31 VDD VDD PMOS W=2.88u L=360n
M11 net55 net23 VDD VDD PMOS W=480n L=250n
M10 net55 net16 VDD VDD PMOS W=360n L=360n
M6 net19 net23 VDD VDD PMOS W=1.92u L=500n
M5 net17 net16 VDD VDD PMOS W=2.88u L=720n
M4 net23 net23 VDD VDD PMOS W=1.92u L=360n
M1 net16 net16 VDD VDD PMOS W=3.84u L=500n
M0 net5 net16 VDD VDD PMOS W=1.44u L=720n
M24 VREF1 net44 VSS VSS NMOS W=3.84u L=250n
M23 net44 net44 VSS VSS NMOS W=960n L=130n
M19 net39 net39 net40 net40 NMOS W=5.76u L=130n
M18 net37 net39 net36 net36 NMOS W=5.76u L=500n
M17 net35 net37 VSS VSS NMOS W=1.44u L=360n
M12 net31 net55 VSS VSS NMOS W=720n L=130n
M9 net19 net19 net57 VSS NMOS W=960n L=250n
M8 net17 net19 net58 VSS NMOS W=7.68u L=360n
M7 net23 net17 VSS VSS NMOS W=2.88u L=1u
M3 net16 net5 net60 VSS NMOS W=960n L=720n
M2 net5 net5 net59 VSS NMOS W=2.88u L=250n
R4 VREF1 VSS 180
R3 net40 VSS 330
R2 net55 VSS 39k
R1 net57 VSS 47k
R0 net60 net61 18k
D3 net36 VSS DIODE
D2 net58 VSS DIODE
D1 net59 VSS DIODE
D0 net61 VSS DIODE
.end

* complex_equivalence_pos_042
* source_path=corpus/db/complex/2312.sp
M0 net28 net38 net12 net22 PMOS W=2.88u L=180n
M1 net29 VREF1 net12 net22 PMOS W=5.76u L=250n
M2 net12 VB1 VDD VDD PMOS W=7.68u L=180n
M3 net16 VB2 net25 VDD PMOS W=1.92u L=500n
M4 net14 VB2 net24 VDD PMOS W=3.84u L=180n
M5 net25 net16 VDD VDD PMOS W=5.76u L=360n
M6 net24 net16 VDD VDD PMOS W=5.76u L=250n
M7 net29 net1001 VSS VSS NMOS W=1.44u L=720n
M8 net28 net1001 VSS VSS NMOS W=7.68u L=720n
M9 net16 net1003 net29 VSS NMOS W=360n L=500n
M10 net14 net1003 net28 VSS NMOS W=7.68u L=130n
M11 net1003 net1003 net1001 VSS NMOS W=1.44u L=180n
M12 net1001 net1001 VSS VSS NMOS W=7.68u L=500n
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=360n
M14 net1006 net1006 VDD VDD PMOS W=720n L=180n
M15 VB3 net1006 VDD VDD PMOS W=960n L=130n
R0 net15 VSS 2.7k
M16 VB3 VB3 VSS VSS NMOS W=2.88u L=250n
M17 net1006 VB3 net15 VSS NMOS W=480n L=130n
R1 VOUT1 VSS 1.5k
R2 net44 VSS 220
R3 net38 VSS 560
R4 VOUT1 net38 1.8k
C0 VOUT1 net44 2p
M18 net30 net16 VSS VSS NMOS W=2.88u L=360n
M19 net24 net14 IB1 IB1 NMOS W=360n L=250n
M20 VDD net17 net30 VSS NMOS W=360n L=500n
M21 net16 net16 VSS VSS NMOS W=480n L=360n
M22 VIN1 net30 VOUT1 VOUT1 NMOS W=7.68u L=250n
M23 VSS IB1 net30 VSS PMOS W=5.76u L=250n
M24 net30 net24 VDD VDD PMOS W=3.84u L=1u
M25 net24 net24 VDD VDD PMOS W=1.44u L=720n
M26 net16 net14 net17 VDD PMOS W=1.44u L=720n
M27 net17 VB4 VDD VDD PMOS W=7.68u L=130n
.end

* complex_equivalence_pos_043
* source_path=corpus/db/complex/2645.sp
M0 net025 net012 VDD VDD PMOS W=3.84u L=250n
M1 net024 net012 VDD VDD PMOS W=1.92u L=720n
M2 VOUT1 VB1 net025 VDD PMOS W=5.76u L=250n
M3 net012 VB1 net024 VDD PMOS W=3.84u L=130n
M4 net11 net12 net14 net27 PMOS W=720n L=250n
M5 net16 VSS net14 net27 PMOS W=7.68u L=1u
M6 net14 VB2 VDD VDD PMOS W=720n L=500n
M7 net29 net11 VSS VSS NMOS W=5.76u L=720n
M8 net32 net16 VSS VSS NMOS W=480n L=1u
M9 net33 net11 VSS VSS NMOS W=360n L=720n
M10 net26 net16 VSS VSS NMOS W=7.68u L=1u
M11 VOUT1 net1003 net29 VSS NMOS W=360n L=720n
M12 net012 net1003 net32 VSS NMOS W=1.44u L=130n
M13 net11 net1003 net33 VSS NMOS W=1.44u L=500n
M14 net16 net1003 net26 VSS NMOS W=7.68u L=130n
M15 net9 net1003 VSS VSS NMOS W=2.88u L=250n
M16 net1003 net1003 net9 VSS NMOS W=1.44u L=180n
M17 net1003 net1006 VDD VDD PMOS W=720n L=1u
M18 net014 net014 VSS VSS NMOS W=5.76u L=360n
M19 net15 net014 VSS VSS NMOS W=2.88u L=360n
M20 net1006 VB3 net15 VSS NMOS W=1.92u L=500n
M21 VB3 VB3 VSS VSS NMOS W=360n L=360n
M22 net014 net1006 VDD VDD PMOS W=1.44u L=180n
M23 net1006 net1006 VDD VDD PMOS W=3.84u L=720n
M24 VB3 net1006 VDD VDD PMOS W=5.76u L=360n
M25 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=130n
M26 net11 VCLK2 net12 VSS NMOS W=5.76u L=720n
C0 net12 VOUT1 5p
C1 net11 VSS 1p
.end

* complex_equivalence_pos_044
* source_path=corpus/db/complex/2543.sp
M0 net12 VB1 net37 VDD PMOS W=480n L=130n
M1 net23 VB1 net36 VDD PMOS W=720n L=250n
M2 net10 VB1 net35 VDD PMOS W=480n L=360n
M3 net8 VB1 net34 VDD PMOS W=2.88u L=1u
M4 net37 net12 VDD VDD PMOS W=3.84u L=1u
M5 net36 net23 VDD VDD PMOS W=7.68u L=180n
M6 net35 net12 VDD VDD PMOS W=5.76u L=360n
M7 net34 net23 VDD VDD PMOS W=7.68u L=130n
M8 net10 net1003 net33 VSS NMOS W=5.76u L=500n
M9 net8 net1003 net31 VSS NMOS W=5.76u L=130n
M10 net23 VREF1 net17 VSS NMOS W=1.92u L=250n
M11 net12 net20 net17 VSS NMOS W=7.68u L=180n
M12 net17 VB2 VSS VSS NMOS W=1.44u L=360n
M13 net33 net10 VSS VSS NMOS W=480n L=360n
M14 net31 net10 VSS VSS NMOS W=3.84u L=720n
M15 net9 net1003 VSS VSS NMOS W=960n L=500n
M16 net1003 net1003 net9 VSS NMOS W=7.68u L=180n
M17 net1003 net1006 VDD VDD PMOS W=360n L=500n
R0 net1006 VSS 1k
M18 net1006 net1006 VDD VDD PMOS W=3.84u L=180n
M19 net21 net8 VOUT1 VDD PMOS W=480n L=130n
M20 VOUT1 net12 VDD VDD PMOS W=1.44u L=250n
M21 net12 VB4 VDD VDD PMOS W=2.88u L=130n
M22 net21 VB3 VSS VSS NMOS W=480n L=500n
M23 net12 VB5 net21 VSS NMOS W=3.84u L=720n
R1 net20 VSS 6.8k
R2 VOUT1 net20 680
C0 net8 VSS 5p
C1 net12 VOUT1 10p
.end

* complex_equivalence_pos_045
* source_path=corpus/db/complex/align_fully_differential_LG_pnmos_4_cr4_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=360n L=130n
M1 net2 net1 vdd! vdd! PMOS W=960n L=250n
M2 net3 net4 gnd! gnd! NMOS W=7.68u L=720n
M3 net0 net5 net3 gnd! NMOS W=960n L=500n
M4 net2 net6 net3 gnd! NMOS W=720n L=180n
M5 net4 net4 gnd! gnd! NMOS W=2.88u L=500n
M6 net1 net7 gnd! gnd! NMOS W=1.44u L=720n
M7 net7 net7 gnd! gnd! NMOS W=7.68u L=500n
M8 net4 net1 vdd! vdd! PMOS W=360n L=250n
M9 net1 net1 vdd! vdd! PMOS W=960n L=1u
M10 net7 net8 vdd! vdd! PMOS W=720n L=180n
M11 net9 net10 net11 gnd! NMOS W=960n L=130n
M12 net12 net13 net9 gnd! NMOS W=720n L=1u
M13 net10 net10 net9 gnd! NMOS W=720n L=250n
M14 net13 net13 net12 gnd! NMOS W=720n L=720n
M15 net11 net11 gnd! gnd! NMOS W=1.44u L=360n
M16 net8 net12 gnd! gnd! NMOS W=720n L=180n
M17 net10 net8 vdd! vdd! PMOS W=480n L=180n
M18 net13 net8 vdd! vdd! PMOS W=1.92u L=500n
M19 net11 net8 vdd! vdd! PMOS W=480n L=360n
M20 net8 net8 vdd! vdd! PMOS W=7.68u L=720n
.end

* complex_equivalence_pos_046
* source_path=corpus/db/complex/2556.sp
M0 net025 net012 VDD VDD PMOS W=2.88u L=250n
M1 net024 net012 VDD VDD PMOS W=7.68u L=360n
M2 net8 VB1 net025 VDD PMOS W=1.44u L=180n
M3 net012 VB1 net024 VDD PMOS W=720n L=360n
M4 net11 net20 net14 net27 PMOS W=5.76u L=180n
M5 net16 VREF1 net14 net27 PMOS W=2.88u L=180n
M6 net14 VB2 VDD VDD PMOS W=1.92u L=180n
M7 net29 net11 VSS VSS NMOS W=2.88u L=720n
M8 net32 net16 VSS VSS NMOS W=3.84u L=500n
M9 net33 net11 VSS VSS NMOS W=360n L=720n
M10 net26 net16 VSS VSS NMOS W=5.76u L=180n
M11 net8 net1003 net29 VSS NMOS W=1.92u L=360n
M12 net012 net1003 net32 VSS NMOS W=2.88u L=180n
M13 net11 net1003 net33 VSS NMOS W=5.76u L=180n
M14 net16 net1003 net26 VSS NMOS W=5.76u L=500n
M15 net9 net1003 VSS VSS NMOS W=720n L=500n
M16 net1003 net1003 net9 VSS NMOS W=2.88u L=500n
M17 net1003 net1006 VDD VDD PMOS W=7.68u L=180n
M18 net023 net024 VB3 VSS NMOS W=360n L=720n
M19 net025 net010 net023 VSS NMOS W=360n L=180n
M20 net024 net024 net023 VSS NMOS W=1.44u L=720n
M21 net010 net010 net025 VSS NMOS W=2.88u L=720n
M22 VB3 VB3 VSS VSS NMOS W=7.68u L=360n
M23 net1006 net025 VSS VSS NMOS W=7.68u L=180n
M24 net024 net1006 VDD VDD PMOS W=720n L=180n
M25 net010 net1006 VDD VDD PMOS W=360n L=130n
M26 VB3 net1006 VDD VDD PMOS W=3.84u L=500n
M27 net1006 net1006 VDD VDD PMOS W=7.68u L=360n
M28 net21 net8 VOUT1 VDD PMOS W=1.92u L=360n
M29 VOUT1 net12 VDD VDD PMOS W=360n L=500n
M30 net12 VB4 VDD VDD PMOS W=1.44u L=720n
M31 net21 VB6 VSS VSS NMOS W=7.68u L=130n
M32 net12 VB5 net21 VSS NMOS W=960n L=720n
R0 net20 VSS 470
R1 VOUT1 net20 1.2k
C0 net8 VSS 5p
C1 net12 VOUT1 10f
.end

* complex_equivalence_pos_047
* source_path=corpus/db/complex/3175.sp
M0 net025 net012 VDD VDD PMOS W=5.76u L=180n
M1 net024 net012 VDD VDD PMOS W=480n L=180n
M2 VOUT1 VB1 net025 VDD PMOS W=1.92u L=130n
M3 net012 VB1 net024 VDD PMOS W=360n L=1u
M4 net11 net23 net14 net27 PMOS W=1.44u L=1u
M5 net16 VSS net14 net27 PMOS W=360n L=250n
M6 net14 VB2 VDD VDD PMOS W=3.84u L=250n
M7 net29 net11 VSS VSS NMOS W=5.76u L=130n
M8 net32 net16 VSS VSS NMOS W=7.68u L=500n
M9 net33 net11 VSS VSS NMOS W=720n L=720n
M10 net26 net16 VSS VSS NMOS W=720n L=250n
M11 VOUT1 net1003 net29 VSS NMOS W=1.44u L=500n
M12 net012 net1003 net32 VSS NMOS W=1.92u L=250n
M13 net11 net1003 net33 VSS NMOS W=2.88u L=720n
M14 net16 net1003 net26 VSS NMOS W=1.92u L=180n
M15 net9 net1003 VSS VSS NMOS W=480n L=180n
M16 net1003 net1003 net9 VSS NMOS W=7.68u L=250n
M17 net1003 net1006 VDD VDD PMOS W=360n L=250n
M18 net1006 net1006 VDD VDD PMOS W=1.92u L=720n
M19 VB3 net1006 VDD VDD PMOS W=1.44u L=720n
R0 net15 VSS 5.6k
M20 VB3 VB3 VSS VSS NMOS W=1.44u L=360n
M21 net1006 VB3 net15 VSS NMOS W=3.84u L=250n
M22 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=500n
M23 net22 VCLK2 net23 VSS NMOS W=1.92u L=720n
M24 net22 VCLK1 VSS VSS NMOS W=2.88u L=1u
M25 net21 VCLK2 VSS VSS NMOS W=1.92u L=360n
C0 net23 VOUT1 500f
C1 net22 net21 1p
.end

* complex_equivalence_pos_048
* source_path=corpus/db/complex/1269.sp
M0 net9 net9 VSS VSS NMOS W=720n L=250n
M1 net38 net9 VSS VSS NMOS W=1.92u L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=1u
M3 net11 net35 net16 VSS NMOS W=480n L=180n
M4 net16 net1005 VSS VSS NMOS W=360n L=250n
M5 net9 net11 VDD VDD PMOS W=720n L=720n
M6 net38 net20 VDD VDD PMOS W=2.88u L=360n
M7 net20 net20 VDD VDD PMOS W=480n L=360n
M8 net11 net11 VDD VDD PMOS W=360n L=1u
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=500n
M10 net1005 net1005 VSS VSS NMOS W=5.76u L=360n
M11 neta net1007 VSS VSS NMOS W=7.68u L=720n
M12 VB1 VB1 VDD VDD PMOS W=3.84u L=720n
M13 net1005 neta VDD VDD PMOS W=1.92u L=500n
M14 neta neta VDD VDD PMOS W=5.76u L=500n
R0 VDD net1007 5.6k
M15 net1007 net1007 VSS VSS NMOS W=3.84u L=360n
M16 net33 net18 net014 net014 PMOS W=1.92u L=250n
M17 net18 net18 net014 net014 PMOS W=7.68u L=250n
M18 net27 net38 net014 net014 PMOS W=7.68u L=360n
M19 net20 VCONT5 VOUT1 VOUT1 PMOS W=2.88u L=720n
M20 net15 VCONT3 VIN1 VIN1 PMOS W=1.92u L=360n
M21 net33 VCONT2 VIN1 VIN1 PMOS W=1.44u L=250n
M22 net014 VCONT1 VIN1 VIN1 PMOS W=480n L=360n
C0 VOUT1 VSS 1p
C1 VOUT1 net36 10p
C2 net33 net15 10p
L0 net33 net20 22n
M23 net27 VB2 VSS VSS NMOS W=720n L=360n
M24 net18 net27 VSS VSS NMOS W=360n L=130n
M25 net27 net27 VSS VSS NMOS W=2.88u L=180n
M26 net20 VCONT4 VSS VSS NMOS W=3.84u L=180n
R1 net35 VSS 1.5k
R2 VOUT1 net35 82k
D0 net36 net15 DIODE
.end

* complex_equivalence_pos_049
* source_path=corpus/db/complex/1276.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=360n
M1 net38 net9 VSS VSS NMOS W=5.76u L=720n
M2 net20 VREF1 net16 VSS NMOS W=1.92u L=500n
M3 net11 net35 net16 VSS NMOS W=7.68u L=1u
M4 net16 net1005 VSS VSS NMOS W=1.92u L=360n
M5 net9 net11 VDD VDD PMOS W=3.84u L=130n
M6 net38 net20 VDD VDD PMOS W=720n L=720n
M7 net20 net20 VDD VDD PMOS W=1.92u L=720n
M8 net11 net11 VDD VDD PMOS W=1.44u L=500n
M9 VB1 net1005 VSS VSS NMOS W=1.44u L=720n
M10 net1005 net1005 VSS VSS NMOS W=360n L=250n
M11 VB1 VB1 VDD VDD PMOS W=3.84u L=180n
M12 net1005 net1006 VDD VDD PMOS W=960n L=500n
M13 net1006 VB2 VSS VSS NMOS W=480n L=360n
M14 VB2 VB2 VSS VSS NMOS W=360n L=1u
M15 net1006 net1006 VDD VDD PMOS W=1.92u L=500n
M16 VB2 net1006 VDD VDD PMOS W=2.88u L=360n
M17 net33 net18 net014 net014 PMOS W=720n L=500n
M18 net18 net18 net014 net014 PMOS W=1.44u L=360n
M19 net27 net38 net014 net014 PMOS W=5.76u L=180n
M20 net20 VCONT5 VOUT1 VOUT1 PMOS W=360n L=180n
M21 net15 VCONT3 VIN1 VIN1 PMOS W=2.88u L=720n
M22 net33 VCONT2 VIN1 VIN1 PMOS W=1.92u L=180n
M23 net014 VCONT1 VIN1 VIN1 PMOS W=2.88u L=360n
C0 VOUT1 VSS 500f
C1 VOUT1 net36 100f
C2 net33 net15 50f
L0 net33 net20 6.8n
M24 net27 VB3 VSS VSS NMOS W=480n L=1u
M25 net18 net27 VSS VSS NMOS W=2.88u L=180n
M26 net27 net27 VSS VSS NMOS W=1.44u L=500n
M27 net20 VCONT4 VSS VSS NMOS W=960n L=500n
R0 net35 VSS 270
R1 VOUT1 net35 120
D0 net36 net15 DIODE
.end

* complex_equivalence_pos_050
* source_path=corpus/db/complex/2459.sp
M0 net12 VB1 net37 VIN1 PMOS W=720n L=250n
M1 net23 VB1 net36 VIN1 PMOS W=480n L=720n
M2 net10 VB1 net35 VIN1 PMOS W=360n L=720n
M3 net8 VB1 net34 VIN1 PMOS W=360n L=130n
M4 net37 net12 VIN1 VIN1 PMOS W=960n L=180n
M5 net36 net23 VIN1 VIN1 PMOS W=960n L=1u
M6 net35 net12 VIN1 VIN1 PMOS W=5.76u L=500n
M7 net34 net23 VIN1 VIN1 PMOS W=1.92u L=500n
M8 net10 net1003 net33 VSS NMOS W=3.84u L=500n
M9 net8 net1003 net31 VSS NMOS W=2.88u L=500n
M10 net23 net38 net17 VSS NMOS W=3.84u L=360n
M11 net12 VREF1 net17 VSS NMOS W=960n L=180n
M12 net17 VB2 VSS VSS NMOS W=1.92u L=720n
M13 net33 net10 VSS VSS NMOS W=2.88u L=360n
M14 net31 net10 VSS VSS NMOS W=480n L=250n
M15 net9 net1003 VSS VSS NMOS W=360n L=1u
M16 net1003 net1003 net9 VSS NMOS W=1.44u L=180n
M17 net1003 net1006 VIN1 VIN1 PMOS W=7.68u L=180n
M18 net1006 VB4 VB3 VSS NMOS W=3.84u L=720n
M19 VB4 VB3 VSS VSS NMOS W=3.84u L=180n
M20 VB3 net15 VSS VSS NMOS W=360n L=250n
M21 net15 net15 VSS VSS NMOS W=3.84u L=130n
M22 net1006 net1006 VIN1 VIN1 PMOS W=1.92u L=250n
M23 VB4 net1006 VIN1 VIN1 PMOS W=1.92u L=1u
M24 net15 net1006 VIN1 VIN1 PMOS W=1.92u L=130n
M25 VOUT1 net36 VIN1 VIN1 PMOS W=960n L=130n
M26 net36 net34 VIN1 VIN1 PMOS W=480n L=720n
M27 net34 net34 VIN1 VIN1 PMOS W=360n L=1u
M28 net26 net26 VIN1 VIN1 PMOS W=2.88u L=180n
M29 net20 net20 VIN1 VIN1 PMOS W=360n L=360n
M30 net17 net20 VIN1 VIN1 PMOS W=5.76u L=250n
M31 net11 VB5 VIN1 VIN1 PMOS W=720n L=360n
M32 net36 net11 VSS VSS NMOS W=1.44u L=1u
M33 net34 net8 VSS VSS NMOS W=360n L=250n
M34 net25 VB6 VSS VSS NMOS W=720n L=500n
M35 net20 VB7 net25 VSS NMOS W=1.92u L=180n
M36 net26 net17 net25 VSS NMOS W=2.88u L=360n
M37 net17 net8 VSS VSS NMOS W=720n L=360n
M38 net11 net11 VSS VSS NMOS W=5.76u L=1u
M39 net11 net8 VSS VSS NMOS W=3.84u L=1u
C0 VOUT1 net38 100f
C1 VOUT1 net8 5p
C2 net8 net17 5p
R0 net38 VSS 15k
R1 VOUT1 net38 12k
.end
