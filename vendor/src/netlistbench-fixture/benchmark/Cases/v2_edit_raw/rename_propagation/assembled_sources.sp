* simple_rename_propagation_001
* source_path=corpus/db/simple/727.sp
M1 net8 net10 VDD VDD PMOS W=360n L=180n
M0 IB1 IB1 net10 VDD PMOS W=7.68u L=720n
M3 IIN1 net8 VSS VSS NMOS W=480n L=500n
M2 net8 net8 VSS VSS NMOS W=1.92u L=130n
C1 net8 VSS 5p
C0 VDD IB1 5p
.end

* simple_rename_propagation_002
* source_path=corpus/db/simple/332.sp
M1 net03 VIN1 VSS VSS NMOS W=1.92u L=180n
M0 IB1 net03 VSS VSS NMOS W=5.76u L=1u
M2 VOUT1 IB1 net03 VSS NMOS W=720n L=180n
R0 VOUT1 VDD 47k
.end

* simple_rename_propagation_003
* source_path=corpus/db/simple/749.sp
C1 net4 net3 100f
C0 VOUT1 VSS 10p
M3 net3 VCONT2 VIN1 VSS NMOS W=360n L=180n
M2 VOUT1 VCONT3 net4 VSS NMOS W=720n L=180n
M1 VOUT1 net4 VSS VSS NMOS W=2.88u L=1u
M0 net3 VCONT1 VSS VSS NMOS W=5.76u L=1u
M5 VOUT1 net4 VDD VDD PMOS W=360n L=250n
.end

* simple_rename_propagation_004
* source_path=corpus/db/simple/352.sp
M4 net012 VIN2 IB1 VSS NMOS W=960n L=180n
M1 VDD VIN1 IB1 VSS NMOS W=1.92u L=720n
M3 VDD net012 VOUT1 VSS NMOS W=960n L=360n
R2 VOUT1 VSS 220
C1 net012 VSS 500f
C2 VOUT1 VSS 500f
M9 net012 VB1 VDD VDD PMOS W=960n L=180n
.end

* simple_rename_propagation_005
* source_path=corpus/db/simple/974.sp
M3 net19 VIN1 VDD VDD PMOS W=1.92u L=720n
M2 VSS VB2 net8 VDD PMOS W=2.88u L=500n
M1 VIN1 VB1 net8 VDD PMOS W=1.92u L=720n
M0 net8 VB3 VDD VDD PMOS W=5.76u L=180n
M4 net19 VIN1 VSS VSS NMOS W=480n L=250n
.end

* simple_rename_propagation_006
* source_path=corpus/db/simple/677.sp
R0 net7 net13 2.7k
M1 net7 net7 VDD VDD PMOS W=480n L=720n
M0 VOUT1 net7 VDD VDD PMOS W=720n L=500n
M2 net13 net13 VSS VSS NMOS W=1.44u L=1u
.end

* simple_rename_propagation_007
* source_path=corpus/db/simple/575.sp
C1 VOUT2 VSS 2p
C0 VSS VOUT1 2p
L1 VDD VOUT2 6.8n
L0 VDD VOUT1 10n
M2 net8 VIN1 VSS VSS NMOS W=480n L=720n
M1 VOUT2 VOUT1 net8 VSS NMOS W=1.92u L=130n
M0 VOUT1 VOUT2 net8 VSS NMOS W=2.88u L=360n
.end

* simple_rename_propagation_008
* source_path=corpus/db/simple/187.sp
M3 IB2 net1 VDD VDD PMOS W=5.76u L=180n
M2 VOUT1 net1 VDD VDD PMOS W=960n L=500n
M4 IB1 IB1 VSS VSS NMOS W=2.88u L=1u
M1 VIN1 IB1 VSS VSS NMOS W=1.44u L=1u
M0 VOUT1 VB1 VIN1 VSS NMOS W=960n L=500n
C1 IB1 VSS 50f
C0 net1 VSS 5p
.end

* simple_rename_propagation_009
* source_path=corpus/db/simple/905.sp
M2 VOUT1 net8 VDD VDD PMOS W=960n L=720n
M1 net13 net8 VDD VDD PMOS W=1.44u L=250n
M0 net8 net8 VDD VDD PMOS W=5.76u L=130n
M5 net13 VIN1 VSS VSS NMOS W=720n L=1u
M4 VOUT1 net13 VSS VSS NMOS W=3.84u L=720n
M3 VOUT1 VCONT1 net13 VSS NMOS W=1.92u L=1u
R0 net8 VSS 180
.end

* simple_rename_propagation_010
* source_path=corpus/db/simple/100.sp
M0 IOUT1 net4 VSS VSS NMOS W=7.68u L=720n
R0 VDD net4 39k
R1 net4 VSS 680
.end

* simple_rename_propagation_011
* source_path=corpus/db/simple/717.sp
M5 net06 net06 VSS VSS NMOS W=360n L=500n
M4 VOUT1 VOUT1 VSS VSS NMOS W=480n L=250n
M1 VOUT1 VREF1 IB2 VDD PMOS W=960n L=360n
M0 net06 VIN2 IB2 VDD PMOS W=480n L=360n
M3 net06 VIN1 IB1 VDD PMOS W=5.76u L=500n
M2 VOUT1 VREF1 IB1 VDD PMOS W=360n L=130n
.end

* simple_rename_propagation_012
* source_path=corpus/db/simple/398.sp
M0 IB3 VIN1 IB1 VSS NMOS W=480n L=1u
M10 IB4 VIN2 IB2 VSS NMOS W=480n L=1u
R3 IB1 IB2 3.9k
M2 IB1 IB3 VDD VDD PMOS W=1.44u L=180n
M1 IB2 IB4 VDD VDD PMOS W=960n L=180n
.end

* simple_rename_propagation_013
* source_path=corpus/db/simple/452.sp
M0 VDD VDD VOUT1 VSS NMOS W=7.68u L=720n
M1 VOUT1 VB1 VIN1 VSS NMOS W=720n L=130n
R2 VIN1 VSS 120
.end

* simple_rename_propagation_014
* source_path=corpus/db/simple/425.sp
R0 net2 net1 2.2k
C1 net3 net1 2p
C0 net2 net3 1p
M0 net2 net1 net3 VSS NMOS W=480n L=130n
L0 net2 net1 15n
.end

* simple_rename_propagation_015
* source_path=corpus/db/simple/150.sp
R2 IB1 net41 8.2k
R1 VDD net41 3.9k
M0 IB1 IB1 VSS VSS NMOS W=480n L=360n
M1 net41 IB1 VSS VSS NMOS W=1.44u L=360n
.end

* simple_rename_propagation_016
* source_path=corpus/db/simple/456.sp
R1 VIN1 VSS 33k
R0 VDD VOUT1 15k
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=1u
M2 VIN1 VOUT1 VDD VDD PMOS W=960n L=180n
.end

* simple_rename_propagation_017
* source_path=corpus/db/simple/259.sp
M0 VOUT1 IIN1 VSS VSS NMOS W=2.88u L=720n
R0 VDD VOUT1 39k
R1 IIN1 VOUT1 68k
R2 IIN1 VSS 27k
.end

* simple_rename_propagation_018
* source_path=corpus/db/simple/144.sp
R2 net21 net22 5.6k
R0 VDD net21 15k
R1 VDD net22 82k
M1 net22 net21 VSS VSS NMOS W=3.84u L=130n
M0 net21 net21 VSS VSS NMOS W=3.84u L=720n
.end

* simple_rename_propagation_019
* source_path=corpus/db/simple/195.sp
M0 VOUT1 VIN1 VSS VSS NMOS W=7.68u L=360n
M1 VOUT1 VIN1 VDD VDD PMOS W=720n L=180n
.end

* simple_rename_propagation_020
* source_path=corpus/db/simple/227.sp
M2 VOUT1 net04 VIN1 VSS NMOS W=360n L=130n
C0 net04 VOUT1 20f
C1 VSS net04 10p
R3 VSS VIN1 3.9k
R1 VOUT1 VDD 1k
.end

* simple_rename_propagation_021
* source_path=corpus/db/simple/41.sp
M1 IB1 VIN1 VDD VDD PMOS W=3.84u L=1u
M4 VOUT1 VB2 net07 VDD PMOS W=3.84u L=130n
M5 net07 VB3 VDD VDD PMOS W=720n L=360n
M2 VOUT1 VB1 IB1 VSS NMOS W=360n L=130n
.end

* simple_rename_propagation_022
* source_path=corpus/db/simple/167.sp
M0 net8 VB1 VDD VDD PMOS W=5.76u L=720n
M1 VOUT1 VB1 VDD VDD PMOS W=360n L=180n
M2 net8 VIN1 VSS VSS NMOS W=7.68u L=250n
M3 VOUT1 net8 VSS VSS NMOS W=480n L=720n
C0 VOUT1 VSS 50f
C1 net8 VSS 20f
.end

* simple_rename_propagation_023
* source_path=corpus/db/simple/455.sp
M1 VOUT1 VIN1 VSS VSS NMOS W=1.44u L=500n
M0 VIN1 VB1 VOUT1 VDD PMOS W=720n L=250n
R0 VDD VOUT1 1k
.end

* simple_rename_propagation_024
* source_path=corpus/db/simple/1086.sp
M3 VOUT1 VDD net16 VSS NMOS W=480n L=500n
M2 net16 VIN1 VSS VSS NMOS W=720n L=360n
M1 net12 VB1 VSS VSS NMOS W=480n L=1u
M0 VDD VOUT1 net12 VSS NMOS W=7.68u L=360n
L0 VDD VOUT1 2n
R0 net12 VIN1 3.9k
.end

* simple_rename_propagation_025
* source_path=corpus/db/simple/848.sp
M0 net39 VIN1 net38 VSS NMOS W=360n L=1u
M3 IB1 IB1 VSS VSS NMOS W=1.44u L=250n
M2 net38 IB1 VSS VSS NMOS W=1.44u L=1u
M1 VOUT1 VIN2 net38 VSS NMOS W=5.76u L=1u
M5 VOUT1 net39 VDD VDD PMOS W=360n L=360n
M4 net39 net39 VDD VDD PMOS W=480n L=250n
.end

* simple_rename_propagation_026
* source_path=corpus/db/simple/486.sp
C0 net3 VIN1 10f
R1 net3 VSS 100k
R0 VDD VOUT1 3.9k
M0 VOUT1 net3 VSS VSS NMOS W=480n L=1u
.end

* simple_rename_propagation_027
* source_path=corpus/db/simple/303.sp
M0 IB2 VB1 IB1 VSS NMOS W=1.44u L=130n
M1 net012 VIN1 VSS VSS NMOS W=720n L=360n
M4 VOUT1 IB2 net012 VSS NMOS W=480n L=180n
R0 VDD VOUT1 8.2k
M3 IB1 net012 VDD VDD PMOS W=720n L=250n
.end

* simple_rename_propagation_028
* source_path=corpus/db/simple/943.sp
M3 net38 net39 net37 VSS NMOS W=1.92u L=180n
M6 net39 net39 net36 VSS NMOS W=1.92u L=130n
R0 net37 net35 39k
M2 IOUT1 net38 VDD VDD PMOS W=2.88u L=500n
M1 net38 net38 VDD VDD PMOS W=720n L=250n
M0 net39 net38 VDD VDD PMOS W=480n L=180n
D1 net35 VSS DIODE
D0 net36 VSS DIODE
.end

* simple_rename_propagation_029
* source_path=corpus/db/simple/155.sp
M1 VOUT1 net10 VDD VDD PMOS W=5.76u L=130n
M0 net10 net10 VDD VDD PMOS W=720n L=180n
M3 VOUT1 VIN2 IB1 VSS NMOS W=360n L=720n
M2 net10 VIN1 IB1 VSS NMOS W=960n L=500n
R0 net10 IB1 390
.end

* simple_rename_propagation_030
* source_path=corpus/db/simple/82.sp
R1 VDD VOUT2 2.7k
R0 VDD VOUT1 82k
M0 net34 VIN2 IB1 VSS NMOS W=360n L=180n
M4 VOUT1 VCONT2 net34 VSS NMOS W=360n L=360n
M3 VOUT2 VCONT1 net34 VSS NMOS W=1.44u L=1u
M2 VOUT2 VCONT2 net28 VSS NMOS W=1.92u L=130n
M1 VOUT1 VCONT1 net28 VSS NMOS W=1.92u L=180n
M5 net28 VIN1 IB1 VSS NMOS W=2.88u L=250n
.end

* medium_rename_propagation_031
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=360n L=500n
M1 net1 net1 gnd! gnd! NMOS W=3.84u L=360n
M2 net0 net2 net3 net4 PMOS W=960n L=500n
M3 net1 net5 net3 net4 PMOS W=2.88u L=1u
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=1u
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=1u
M6 net6 net8 gnd! gnd! NMOS W=7.68u L=1u
M7 net7 net6 vdd! vdd! PMOS W=1.92u L=130n
M8 net6 net6 vdd! vdd! PMOS W=360n L=500n
M9 net9 net10 net8 gnd! NMOS W=7.68u L=500n
M10 net10 net8 gnd! gnd! NMOS W=2.88u L=250n
M11 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M12 net10 net9 vdd! vdd! PMOS W=5.76u L=500n
.end

* medium_rename_propagation_032
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pmos_l1_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=7.68u L=180n
M1 net2 net1 vdd! vdd! PMOS W=7.68u L=180n
M2 net3 net2 vdd! vdd! PMOS W=360n L=180n
M3 net4 net0 vdd! vdd! PMOS W=960n L=720n
M4 net3 net3 gnd! gnd! NMOS W=720n L=720n
M5 net0 net5 net6 gnd! NMOS W=2.88u L=1u
M6 net2 net7 net6 gnd! NMOS W=2.88u L=500n
M7 net6 net8 gnd! gnd! NMOS W=360n L=720n
M8 net4 net3 gnd! gnd! NMOS W=720n L=130n
M9 net9 net8 gnd! gnd! NMOS W=720n L=130n
M10 net8 net8 gnd! gnd! NMOS W=720n L=720n
M11 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M12 net8 net10 vdd! vdd! PMOS W=960n L=1u
M13 net10 net10 net11 vdd! PMOS W=3.84u L=1u
.end

* medium_rename_propagation_033
* source_path=corpus/db/medium/927.sp
M6 net70 net70 VDD VDD PMOS W=2.88u L=720n
M0 VOUT2 VB1 VDD VDD PMOS W=5.76u L=130n
M4 net57 VIN2 net55 VDD PMOS W=1.44u L=130n
M3 net52 VIN1 net55 VDD PMOS W=2.88u L=130n
M2 VOUT1 VB1 VDD VDD PMOS W=960n L=500n
M1 net55 net70 VDD VDD PMOS W=2.88u L=1u
M15 net67 VB3 VSS VSS NMOS W=2.88u L=500n
M14 net70 VOUT2 net67 VSS NMOS W=5.76u L=1u
M13 VDD VCM1 net67 VSS NMOS W=7.68u L=720n
M12 net64 VB3 VSS VSS NMOS W=720n L=360n
M11 VDD VCM1 net64 VSS NMOS W=1.44u L=1u
M10 net70 VOUT1 net64 VSS NMOS W=480n L=250n
M9 VOUT1 net57 VSS VSS NMOS W=3.84u L=720n
M8 net57 VB2 VSS VSS NMOS W=3.84u L=500n
M7 net52 VB2 VSS VSS NMOS W=3.84u L=180n
M5 VOUT2 net52 VSS VSS NMOS W=2.88u L=1u
C1 net57 VOUT1 100f
C0 net52 VOUT2 10f
.end

* medium_rename_propagation_034
* source_path=corpus/db/medium/1115.sp
M3 VOUT1 net14 VDD VDD PMOS W=7.68u L=1u
M2 net14 net8 VDD VDD PMOS W=2.88u L=720n
M1 net8 net14 VDD VDD PMOS W=960n L=130n
M0 VOUT2 net8 VDD VDD PMOS W=3.84u L=720n
M7 VOUT1 net14 VSS VSS NMOS W=7.68u L=500n
M6 net14 net8 VSS VSS NMOS W=480n L=130n
M5 net8 net14 VSS VSS NMOS W=3.84u L=180n
M4 VOUT2 net8 VSS VSS NMOS W=1.44u L=1u
L0 net14 net8 3.3n
C3 net8 net16 50f
C2 net16 VB1 500f
C1 net15 VB1 50f
C0 net14 net15 5p
R1 net16 VSS 560
R0 net15 VSS 120
.end

* medium_rename_propagation_035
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

* medium_rename_propagation_036
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_cr11_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=360n L=500n
M1 net2 net1 vdd! vdd! PMOS W=2.88u L=360n
M2 net3 net4 gnd! gnd! NMOS W=7.68u L=130n
M3 net0 net5 net3 gnd! NMOS W=2.88u L=500n
M4 net2 net6 net3 gnd! NMOS W=1.44u L=130n
M5 net1 net7 gnd! gnd! NMOS W=480n L=360n
M6 net1 net1 vdd! vdd! PMOS W=1.92u L=1u
M7 net8 net7 gnd! gnd! NMOS W=5.76u L=500n
M8 net7 net7 gnd! gnd! NMOS W=480n L=180n
M9 net8 net8 vdd! vdd! PMOS W=960n L=180n
M10 net7 net8 vdd! vdd! PMOS W=2.88u L=720n
.end

* medium_rename_propagation_037
* source_path=corpus/db/medium/2032.sp
M0 VOUT1 net1005 VSS VSS NMOS W=1.44u L=180n
M1 net011 VIN1 net16 VSS NMOS W=5.76u L=180n
M2 net07 VIN2 net16 VSS NMOS W=360n L=720n
M3 net16 net1005 VSS VSS NMOS W=7.68u L=250n
M4 net011 net07 VDD VDD PMOS W=360n L=180n
M5 net07 net07 VDD VDD PMOS W=960n L=500n
M6 VOUT1 net011 VDD VDD PMOS W=360n L=360n
C0 VOUT1 net011 10p
M7 net1005 net1005 VSS VSS NMOS W=480n L=250n
M8 net1005 net1006 VDD VDD PMOS W=5.76u L=250n
R0 net1006 VSS 270
M9 net1006 net1006 VDD VDD PMOS W=7.68u L=500n
.end

* medium_rename_propagation_038
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pnmos_cr15_1_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=2.88u L=130n
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=1u
M2 net2 net3 net4 gnd! NMOS W=3.84u L=360n
M3 net5 net6 net4 gnd! NMOS W=480n L=130n
M4 net4 net7 gnd! gnd! NMOS W=7.68u L=180n
M5 net0 net5 vdd! vdd! PMOS W=7.68u L=360n
M6 net1 net2 vdd! vdd! PMOS W=3.84u L=360n
M7 net2 net2 vdd! vdd! PMOS W=1.44u L=180n
M8 net5 net5 vdd! vdd! PMOS W=480n L=360n
M9 net7 net7 gnd! gnd! NMOS W=720n L=1u
M10 net8 net9 gnd! gnd! NMOS W=480n L=720n
M11 net9 net9 gnd! gnd! NMOS W=5.76u L=360n
M12 net7 net8 vdd! vdd! PMOS W=480n L=720n
M13 net8 net8 vdd! vdd! PMOS W=480n L=180n
M14 net9 net10 vdd! vdd! PMOS W=960n L=1u
M15 net10 net10 vdd! vdd! PMOS W=2.88u L=180n
.end

* medium_rename_propagation_039
* source_path=corpus/db/medium/2698.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=360n
M1 VOUT1 net9 VSS VSS NMOS W=360n L=720n
M2 net20 VSS net16 VSS NMOS W=2.88u L=180n
M3 net11 net12 net16 VSS NMOS W=2.88u L=130n
M4 net16 net1005 VSS VSS NMOS W=360n L=250n
M5 net9 net11 VDD VDD PMOS W=2.88u L=720n
M6 VOUT1 net20 VDD VDD PMOS W=5.76u L=720n
M7 net20 net20 VDD VDD PMOS W=2.88u L=360n
M8 net11 net11 VDD VDD PMOS W=360n L=500n
M9 net1005 net1005 VSS VSS NMOS W=480n L=180n
M10 VB1 net1007 VSS VSS NMOS W=7.68u L=250n
M11 net1005 VB1 VDD VDD PMOS W=1.92u L=360n
M12 VB1 VB1 VDD VDD PMOS W=2.88u L=720n
M13 VB2 VB2 VDD VDD PMOS W=7.68u L=180n
M14 net1007 VB2 VDD VDD PMOS W=1.92u L=180n
R0 net15 VSS 12k
M15 net1007 net1007 VSS VSS NMOS W=5.76u L=500n
M16 VB2 net1007 net15 VSS NMOS W=960n L=720n
M17 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=250n
M18 net11 VCLK2 net12 VSS NMOS W=1.44u L=1u
C0 net12 VOUT1 1p
C1 net11 VSS 5p
.end

* medium_rename_propagation_040
* source_path=corpus/db/medium/3431.sp
M0 VOUT1 net23 net11 net18 PMOS W=7.68u L=250n
M1 net13 VSS net11 net18 PMOS W=960n L=500n
M2 net11 net1004 VDD VDD PMOS W=1.92u L=250n
M3 VOUT1 net17 net20 VSS NMOS W=960n L=720n
M4 net13 net17 net19 VSS NMOS W=7.68u L=720n
M5 net20 net13 VSS VSS NMOS W=960n L=500n
M6 net19 net13 VSS VSS NMOS W=960n L=720n
M7 net1004 net1007 VSS VSS NMOS W=3.84u L=360n
M8 net1004 net1004 VDD VDD PMOS W=360n L=130n
M9 VB1 net1007 VSS VSS NMOS W=5.76u L=720n
M10 net010 net1007 VSS VSS NMOS W=960n L=720n
M11 VB1 VB1 VDD VDD PMOS W=720n L=720n
M12 net1007 VB1 VDD VDD PMOS W=5.76u L=360n
R0 net1007 net010 330
M13 VIN1 VCLK1 net21 VSS NMOS W=360n L=500n
M14 net22 VCLK2 net23 VSS NMOS W=3.84u L=1u
M15 net22 VCLK1 VSS VSS NMOS W=5.76u L=720n
M16 net21 VCLK2 VSS VSS NMOS W=480n L=130n
C0 net23 VOUT1 5p
C1 net22 net21 20f
.end

* medium_rename_propagation_041
* source_path=corpus/db/medium/1165.sp
L3 net16 VSS 100n
L2 net9 VSS 68n
L1 VDD VOUT2 1n
L0 VDD VOUT1 1n
M3 VOUT2 VDD VIN2 VSS NMOS W=1.44u L=1u
M2 VOUT1 VDD VIN1 VSS NMOS W=960n L=130n
M1 VOUT2 VOUT1 net16 VSS NMOS W=7.68u L=500n
M0 VOUT1 VOUT2 net9 VSS NMOS W=2.88u L=180n
C3 net16 VCONT1 10p
C2 net9 VCONT1 100f
C1 VOUT2 net16 20f
C0 VOUT1 net9 10p
.end

* medium_rename_propagation_042
* source_path=corpus/db/medium/3275.sp
M0 VOUT1 net17 VDD VDD PMOS W=7.68u L=500n
M1 net17 net17 VDD VDD PMOS W=960n L=360n
M2 net9 net23 net13 net22 PMOS W=960n L=130n
M3 net15 VSS net13 net22 PMOS W=960n L=720n
M4 net13 net1004 VDD VDD PMOS W=480n L=250n
M5 VOUT1 net9 VSS VSS NMOS W=5.76u L=250n
M6 net17 net15 VSS VSS NMOS W=3.84u L=250n
M7 net9 net9 VSS VSS NMOS W=720n L=250n
M8 net15 net15 VSS VSS NMOS W=720n L=720n
M9 net1004 VB1 VSS VSS NMOS W=1.44u L=1u
M10 VB1 VB1 VSS VSS NMOS W=3.84u L=720n
M11 neta net1007 VSS VSS NMOS W=960n L=130n
M12 net1004 net1004 VDD VDD PMOS W=1.92u L=180n
M13 VB1 neta VDD VDD PMOS W=1.44u L=130n
M14 neta neta VDD VDD PMOS W=360n L=720n
R0 net1007 VSS 82k
M15 VB2 net12 net1007 VSS NMOS W=480n L=360n
M16 net12 net1007 VSS VSS NMOS W=720n L=500n
M17 VB2 VB2 VDD VDD PMOS W=1.44u L=250n
M18 net12 VB2 VDD VDD PMOS W=2.88u L=360n
M19 VIN1 VCLK1 net21 VSS NMOS W=480n L=360n
M20 net22 VCLK2 net23 VSS NMOS W=7.68u L=130n
M21 net22 VCLK1 VSS VSS NMOS W=360n L=720n
M22 net21 VCLK2 VSS VSS NMOS W=1.92u L=500n
C0 net23 VOUT1 500f
C1 net22 net21 10p
.end

* medium_rename_propagation_043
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

* medium_rename_propagation_044
* source_path=corpus/db/medium/1073.sp
M6 VOUT2 net43 VDD VDD PMOS W=1.44u L=250n
M4 net43 VCLK1 VDD VDD PMOS W=360n L=130n
M3 net43 net15 VDD VDD PMOS W=960n L=720n
M2 net15 net43 VDD VDD PMOS W=2.88u L=720n
M1 net15 VCLK1 VDD VDD PMOS W=1.44u L=500n
M0 VOUT1 net15 VDD VDD PMOS W=360n L=500n
M17 net35 VCLK1 VSS VSS NMOS W=360n L=500n
M16 net41 VIN4 net35 VSS NMOS W=960n L=500n
M15 net20 VIN3 net35 VSS NMOS W=960n L=500n
M14 net14 VCLK1 VSS VSS NMOS W=7.68u L=130n
M13 net41 VIN2 net14 VSS NMOS W=1.44u L=500n
M12 net20 VIN1 net14 VSS NMOS W=480n L=180n
M11 VDD VCLK1 net41 VSS NMOS W=5.76u L=1u
M10 VDD VCLK1 net20 VSS NMOS W=2.88u L=130n
M9 VOUT2 net43 VSS VSS NMOS W=3.84u L=250n
M8 net43 net15 net41 VSS NMOS W=1.92u L=180n
M7 net15 net43 net20 VSS NMOS W=1.92u L=250n
M5 VOUT1 net15 VSS VSS NMOS W=480n L=130n
.end

* medium_rename_propagation_045
* source_path=corpus/db/medium/2668.sp
M0 net28 net12 net12 net22 PMOS W=5.76u L=180n
M1 net29 VSS net12 net22 PMOS W=5.76u L=360n
M2 net12 VB1 VDD VDD PMOS W=1.44u L=720n
M3 net16 VB2 net25 VDD PMOS W=1.44u L=1u
M4 VOUT1 VB2 net24 VDD PMOS W=3.84u L=500n
M5 net25 net16 VDD VDD PMOS W=7.68u L=250n
M6 net24 net16 VDD VDD PMOS W=5.76u L=500n
M7 net29 net1001 VSS VSS NMOS W=360n L=360n
M8 net28 net1001 VSS VSS NMOS W=3.84u L=250n
M9 net16 net1003 net29 VSS NMOS W=720n L=180n
M10 VOUT1 net1003 net28 VSS NMOS W=2.88u L=1u
M11 net1003 net1003 net1001 VSS NMOS W=960n L=250n
M12 net1001 net1001 VSS VSS NMOS W=1.92u L=360n
M13 net1003 net1006 VDD VDD PMOS W=1.44u L=1u
R0 VDD net6 220
R1 net1006 VSS 5.6k
M14 net1006 net1006 net6 VDD PMOS W=720n L=180n
M15 VIN1 VCLK1 net11 VSS NMOS W=5.76u L=720n
M16 net11 VCLK2 net12 VSS NMOS W=3.84u L=360n
C0 net12 VOUT1 50f
C1 net11 VSS 1p
.end

* medium_rename_propagation_046
* source_path=corpus/db/medium/3190.sp
M0 net27 net12 VSS VSS NMOS W=480n L=130n
M1 net21 net12 VSS VSS NMOS W=480n L=720n
M2 net12 net1003 net27 VSS NMOS W=5.76u L=720n
M3 VOUT1 net1003 net21 VSS NMOS W=2.88u L=720n
M4 net32 VSS net10 VSS NMOS W=720n L=1u
M5 net26 net23 net10 VSS NMOS W=720n L=250n
M6 net10 VB2 VSS VSS NMOS W=7.68u L=180n
M7 net12 VB3 net26 VDD PMOS W=360n L=720n
M8 VOUT1 VB3 net32 VDD PMOS W=1.44u L=130n
M9 net32 VB1 VDD VDD PMOS W=960n L=360n
M10 net26 VB1 VDD VDD PMOS W=360n L=250n
M11 net9 net1003 VSS VSS NMOS W=720n L=180n
M12 net1003 net1003 net9 VSS NMOS W=5.76u L=180n
M13 net1003 net1006 VDD VDD PMOS W=480n L=500n
M14 net1006 net1006 VDD VDD PMOS W=1.92u L=180n
M15 VB4 net1006 VDD VDD PMOS W=7.68u L=1u
R0 net15 VSS 47k
M16 VB4 VB4 VSS VSS NMOS W=3.84u L=720n
M17 net1006 VB4 net15 VSS NMOS W=5.76u L=1u
M18 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=500n
M19 net22 VCLK2 net23 VSS NMOS W=5.76u L=250n
M20 net22 VCLK1 VSS VSS NMOS W=360n L=1u
M21 net21 VCLK2 VSS VSS NMOS W=1.44u L=1u
C0 net23 VOUT1 1p
C1 net22 net21 200f
.end

* medium_rename_propagation_047
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr14_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=3.84u L=130n
M1 net4 net5 net2 net3 PMOS W=7.68u L=180n
M2 net2 net6 vdd! vdd! PMOS W=7.68u L=130n
M3 net0 net7 net8 gnd! NMOS W=7.68u L=360n
M4 net4 net7 net9 gnd! NMOS W=720n L=250n
M5 net8 net4 gnd! gnd! NMOS W=3.84u L=180n
M6 net9 net4 gnd! gnd! NMOS W=3.84u L=250n
M7 net6 net10 gnd! gnd! NMOS W=720n L=130n
M8 net10 net10 gnd! gnd! NMOS W=5.76u L=500n
M9 net11 net12 gnd! gnd! NMOS W=1.92u L=250n
M10 net6 net6 vdd! vdd! PMOS W=7.68u L=180n
M11 net10 net11 vdd! vdd! PMOS W=7.68u L=180n
M12 net11 net11 vdd! vdd! PMOS W=3.84u L=1u
M13 net13 net12 gnd! gnd! NMOS W=960n L=720n
M14 net14 net12 gnd! gnd! NMOS W=480n L=500n
M15 net13 net13 vdd! vdd! PMOS W=2.88u L=720n
M16 net12 net13 vdd! vdd! PMOS W=360n L=250n
.end

* medium_rename_propagation_048
* source_path=corpus/db/medium/3298.sp
M0 VOUT1 net17 VDD VDD PMOS W=3.84u L=250n
M1 net17 net17 VDD VDD PMOS W=960n L=360n
M2 net9 net23 net13 net22 PMOS W=5.76u L=720n
M3 net15 VSS net13 net22 PMOS W=720n L=1u
M4 net13 net1004 VDD VDD PMOS W=720n L=720n
M5 VOUT1 net9 VSS VSS NMOS W=720n L=360n
M6 net17 net15 VSS VSS NMOS W=360n L=500n
M7 net9 net9 VSS VSS NMOS W=3.84u L=250n
M8 net15 net15 VSS VSS NMOS W=2.88u L=1u
M9 net1004 VB1 VSS VSS NMOS W=1.44u L=500n
M10 VB1 VB1 VSS VSS NMOS W=5.76u L=720n
M11 net1004 net1004 VDD VDD PMOS W=1.92u L=130n
M12 VB1 net1006 VDD VDD PMOS W=480n L=250n
M13 net014 net014 VSS VSS NMOS W=1.92u L=720n
M14 net15 net014 VSS VSS NMOS W=7.68u L=720n
M15 net1006 VB2 net15 VSS NMOS W=480n L=130n
M16 VB2 VB2 VSS VSS NMOS W=1.44u L=250n
M17 net014 net1006 VDD VDD PMOS W=1.44u L=1u
M18 net1006 net1006 VDD VDD PMOS W=720n L=130n
M19 VB2 net1006 VDD VDD PMOS W=960n L=1u
M20 VIN1 VCLK1 net21 VSS NMOS W=360n L=130n
M21 net22 VCLK2 net23 VSS NMOS W=720n L=720n
M22 net22 VCLK1 VSS VSS NMOS W=1.92u L=130n
M23 net21 VCLK2 VSS VSS NMOS W=3.84u L=360n
C0 net23 VOUT1 10p
C1 net22 net21 100f
.end

* medium_rename_propagation_049
* source_path=corpus/db/medium/2222.sp
M0 net28 net7 net12 net22 PMOS W=7.68u L=130n
M1 net29 VREF1 net12 net22 PMOS W=360n L=130n
M2 net12 VB1 VDD VDD PMOS W=1.92u L=180n
M3 net16 VB2 net25 VDD PMOS W=2.88u L=130n
M4 net10 VB2 net24 VDD PMOS W=7.68u L=250n
M5 net25 net16 VDD VDD PMOS W=960n L=720n
M6 net24 net16 VDD VDD PMOS W=360n L=130n
M7 net29 net1001 VSS VSS NMOS W=360n L=500n
M8 net28 net1001 VSS VSS NMOS W=7.68u L=250n
M9 net16 net1003 net29 VSS NMOS W=1.92u L=180n
M10 net10 net1003 net28 VSS NMOS W=960n L=130n
M11 net1003 net1003 net1001 VSS NMOS W=5.76u L=1u
M12 net1001 net1001 VSS VSS NMOS W=3.84u L=250n
M13 net1003 net1006 VDD VDD PMOS W=1.44u L=360n
M14 net1006 net1006 VDD VDD PMOS W=3.84u L=250n
M15 VB3 net1006 VDD VDD PMOS W=3.84u L=250n
R0 net15 VSS 27k
M16 VB3 VB3 VSS VSS NMOS W=960n L=720n
M17 net1006 VB3 net15 VSS NMOS W=720n L=1u
M18 VIN1 net10 VOUT1 VOUT1 NMOS W=1.92u L=360n
R1 net11 VSS 39k
R2 net7 VSS 100
R3 VOUT1 net7 1k
C0 VOUT1 net11 5p
.end

* medium_rename_propagation_050
* source_path=corpus/db/medium/2106.sp
M0 VOUT1 net38 VSS VSS NMOS W=2.88u L=720n
M1 net38 net35 VSS VSS NMOS W=480n L=500n
M2 net35 net35 VSS VSS NMOS W=1.44u L=1u
M3 VOUT1 net1004 VDD VDD PMOS W=7.68u L=130n
M4 net33 net1004 VDD VDD PMOS W=720n L=500n
M5 net38 VIN2 net33 net39 PMOS W=5.76u L=250n
M6 net35 VIN1 net33 net39 PMOS W=1.44u L=500n
C0 VOUT1 net38 10p
M7 net1004 VB1 VSS VSS NMOS W=5.76u L=180n
M8 VB1 VB1 VSS VSS NMOS W=5.76u L=500n
M9 net1004 net1004 VDD VDD PMOS W=720n L=720n
M10 VB1 net1006 VDD VDD PMOS W=5.76u L=360n
R0 VB2 VSS 330
M11 net1006 net12 VB2 VSS NMOS W=360n L=360n
M12 net12 VB2 VSS VSS NMOS W=2.88u L=1u
M13 net1006 net1006 VDD VDD PMOS W=480n L=180n
M14 net12 net1006 VDD VDD PMOS W=5.76u L=500n
.end

* medium_rename_propagation_051
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr6_3_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=1u
M1 net3 net1 net4 gnd! NMOS W=1.44u L=180n
M2 net4 net0 gnd! gnd! NMOS W=3.84u L=130n
M3 net2 net0 gnd! gnd! NMOS W=2.88u L=500n
M4 net5 net6 vdd! vdd! PMOS W=360n L=500n
M5 net3 net7 net5 net8 PMOS W=7.68u L=500n
M6 net0 net9 net5 net8 PMOS W=2.88u L=180n
M7 net10 net11 gnd! gnd! NMOS W=720n L=360n
M8 net11 net11 net10 gnd! NMOS W=1.92u L=1u
M9 net11 net1 vdd! vdd! PMOS W=720n L=360n
M10 net11 net12 net13 gnd! NMOS W=3.84u L=500n
M11 net12 net13 gnd! gnd! NMOS W=480n L=1u
M12 net13 net14 gnd! gnd! NMOS W=3.84u L=360n
M13 net14 net14 gnd! gnd! NMOS W=7.68u L=500n
M14 net11 net11 vdd! vdd! PMOS W=480n L=500n
M15 net12 net11 vdd! vdd! PMOS W=360n L=130n
M16 net14 net11 vdd! vdd! PMOS W=960n L=360n
.end

* medium_rename_propagation_052
* source_path=corpus/db/medium/922.sp
M0 VOUT1 VB1 VDD VDD PMOS W=5.76u L=360n
M7 net60 net56 net59 VDD PMOS W=5.76u L=500n
M6 net57 IB3 net59 VDD PMOS W=480n L=180n
M5 net59 VB2 VDD VDD PMOS W=960n L=500n
M1 VOUT2 VB1 VDD VDD PMOS W=3.84u L=130n
M12 net56 VCM1 IB3 VSS NMOS W=480n L=500n
M11 VDD VOUT2 IB2 VSS NMOS W=360n L=500n
M10 VDD VOUT1 IB1 VSS NMOS W=480n L=500n
M9 net60 net60 VSS VSS NMOS W=720n L=500n
M8 net57 net57 VSS VSS NMOS W=2.88u L=360n
M4 net49 net57 VSS VSS NMOS W=480n L=250n
M3 VOUT2 VIN2 net49 VSS NMOS W=3.84u L=250n
M2 VOUT1 VIN1 net49 VSS NMOS W=5.76u L=360n
R1 net56 VDD 82k
R0 VDD net56 39k
.end

* medium_rename_propagation_053
* source_path=corpus/db/medium/1912.sp
M0 VOUT1 VIN1 net16 VSS NMOS W=3.84u L=250n
M1 net1004 VIN2 net16 VSS NMOS W=7.68u L=360n
M2 net16 net1005 VSS VSS NMOS W=3.84u L=500n
M3 VOUT1 net1004 VDD VDD PMOS W=960n L=1u
M4 net1004 net1004 VDD VDD PMOS W=2.88u L=180n
M5 net1004 net1005 VSS VSS NMOS W=480n L=180n
M6 net1005 net1005 VSS VSS NMOS W=7.68u L=720n
M7 neta net1007 VSS VSS NMOS W=960n L=360n
M8 net1004 net1004 VDD VDD PMOS W=5.76u L=250n
M9 net1005 neta VDD VDD PMOS W=3.84u L=180n
M10 neta neta VDD VDD PMOS W=3.84u L=250n
M11 net1007 net1007 VSS VSS NMOS W=7.68u L=1u
M12 net10 net1007 VSS VSS NMOS W=480n L=250n
M13 net1007 net10 VDD VDD PMOS W=360n L=500n
R0 VDD net1007 6.8k
R1 VDD net10 47k
.end

* medium_rename_propagation_054
* source_path=corpus/db/medium/2726.sp
M0 net9 net9 VSS VSS NMOS W=360n L=1u
M1 VOUT1 net9 VSS VSS NMOS W=1.44u L=180n
M2 net20 VSS net16 VSS NMOS W=360n L=500n
M3 net11 net12 net16 VSS NMOS W=1.92u L=180n
M4 net16 net1005 VSS VSS NMOS W=7.68u L=360n
M5 net9 net11 VDD VDD PMOS W=480n L=360n
M6 VOUT1 net20 VDD VDD PMOS W=5.76u L=720n
M7 net20 net20 VDD VDD PMOS W=1.92u L=250n
M8 net11 net11 VDD VDD PMOS W=480n L=720n
M9 net1005 net1005 VSS VSS NMOS W=2.88u L=360n
M10 VB1 net6 VSS VSS NMOS W=2.88u L=180n
M11 net6 net6 VSS VSS NMOS W=2.88u L=1u
M12 net1005 VB1 VDD VDD PMOS W=2.88u L=720n
M13 VB1 VB1 VDD VDD PMOS W=3.84u L=1u
M14 net6 net1006 VDD VDD PMOS W=7.68u L=500n
R0 VDD net6 330
R1 net1006 VSS 68k
M15 net1006 net1006 net6 VDD PMOS W=960n L=720n
M16 VIN1 VCLK1 net11 VSS NMOS W=720n L=720n
M17 net11 VCLK2 net12 VSS NMOS W=1.44u L=720n
C0 net12 VOUT1 100f
C1 net11 VSS 2p
.end

* medium_rename_propagation_055
* source_path=corpus/db/medium/2973.sp
M0 VOUT1 net1005 VSS VSS NMOS W=7.68u L=250n
M1 net011 VSS net16 VSS NMOS W=360n L=130n
M2 net07 net12 net16 VSS NMOS W=3.84u L=720n
M3 net16 net1005 VSS VSS NMOS W=2.88u L=360n
M4 net011 net07 VDD VDD PMOS W=5.76u L=360n
M5 net07 net07 VDD VDD PMOS W=3.84u L=500n
M6 VOUT1 net011 VDD VDD PMOS W=1.92u L=500n
C0 VOUT1 net011 200f
M7 net1005 net1005 VSS VSS NMOS W=1.44u L=360n
M8 VB1 net6 VSS VSS NMOS W=2.88u L=130n
M9 net6 net6 VSS VSS NMOS W=2.88u L=500n
M10 net1005 VB1 VDD VDD PMOS W=480n L=180n
M11 VB1 VB1 VDD VDD PMOS W=720n L=360n
M12 net6 net1006 VDD VDD PMOS W=7.68u L=1u
M13 net1006 VB2 VSS VSS NMOS W=360n L=360n
M14 net010 VB2 VSS VSS NMOS W=2.88u L=180n
M15 net1006 net1006 VDD VDD PMOS W=2.88u L=180n
M16 VB2 net1006 VDD VDD PMOS W=5.76u L=250n
R0 VB2 net010 39k
M17 VIN1 VCLK1 net11 VSS NMOS W=1.92u L=250n
M18 net11 VCLK2 net12 VSS NMOS W=720n L=720n
C1 net12 VOUT1 100f
C2 net11 VSS 5p
.end

* medium_rename_propagation_056
* source_path=corpus/db/medium/826.sp
R0 VDD VOUT1 12k
M11 net47 VIN1 VSS VSS NMOS W=720n L=250n
M10 VOUT1 net43 net47 VSS NMOS W=5.76u L=500n
M9 net53 net47 IB1 VSS NMOS W=360n L=130n
M8 net50 VB4 IB1 VSS NMOS W=960n L=360n
M5 net43 VB2 net55 VSS NMOS W=960n L=130n
M4 net51 VB2 net54 VSS NMOS W=720n L=130n
M7 net55 net51 VSS VSS NMOS W=3.84u L=130n
M6 net54 net51 VSS VSS NMOS W=7.68u L=360n
M0 net50 VB3 VDD VDD PMOS W=5.76u L=250n
M1 net53 VB3 VDD VDD PMOS W=1.92u L=500n
M3 net43 VB1 net53 VDD PMOS W=3.84u L=720n
M2 net51 VB1 net50 VDD PMOS W=360n L=130n
.end

* medium_rename_propagation_057
* source_path=corpus/db/medium/3363.sp
M0 VOUT1 VSS net13 VSS NMOS W=720n L=180n
M1 net11 net23 net13 VSS NMOS W=960n L=360n
M2 net13 net1005 VSS VSS NMOS W=1.44u L=250n
M3 net11 net18 net19 VDD PMOS W=1.44u L=250n
M4 VOUT1 net18 net20 VDD PMOS W=7.68u L=500n
M5 net20 net11 VDD VDD PMOS W=3.84u L=500n
M6 net19 net11 VDD VDD PMOS W=480n L=250n
M7 net1005 net1005 VSS VSS NMOS W=1.44u L=360n
M8 net1005 net1006 VDD VDD PMOS W=720n L=250n
M9 net023 net024 VB1 VSS NMOS W=720n L=1u
M10 net025 net010 net023 VSS NMOS W=5.76u L=500n
M11 net024 net024 net023 VSS NMOS W=480n L=500n
M12 net010 net010 net025 VSS NMOS W=5.76u L=1u
M13 VB1 VB1 VSS VSS NMOS W=480n L=180n
M14 net1006 net025 VSS VSS NMOS W=960n L=130n
M15 net024 net1006 VDD VDD PMOS W=1.92u L=130n
M16 net010 net1006 VDD VDD PMOS W=5.76u L=250n
M17 VB1 net1006 VDD VDD PMOS W=480n L=360n
M18 net1006 net1006 VDD VDD PMOS W=5.76u L=250n
M19 VIN1 VCLK1 net21 VSS NMOS W=3.84u L=720n
M20 net22 VCLK2 net23 VSS NMOS W=1.44u L=720n
M21 net22 VCLK1 VSS VSS NMOS W=7.68u L=130n
M22 net21 VCLK2 VSS VSS NMOS W=7.68u L=1u
C0 net23 VOUT1 500f
C1 net22 net21 200f
.end

* medium_rename_propagation_058
* source_path=corpus/db/medium/3265.sp
M0 VOUT1 net17 VDD VDD PMOS W=2.88u L=250n
M1 net17 net17 VDD VDD PMOS W=3.84u L=360n
M2 net9 net23 net13 net22 PMOS W=720n L=1u
M3 net15 VSS net13 net22 PMOS W=5.76u L=180n
M4 net13 net1004 VDD VDD PMOS W=360n L=250n
M5 VOUT1 net9 VSS VSS NMOS W=480n L=500n
M6 net17 net15 VSS VSS NMOS W=5.76u L=1u
M7 net9 net9 VSS VSS NMOS W=3.84u L=720n
M8 net15 net15 VSS VSS NMOS W=5.76u L=130n
M9 VB1 VB1 VSS VSS NMOS W=2.88u L=720n
M10 net1004 net1007 VSS VSS NMOS W=2.88u L=360n
M11 VB1 net1004 VDD VDD PMOS W=360n L=180n
M12 net1004 net1004 VDD VDD PMOS W=720n L=130n
M13 VB2 VB2 VDD VDD PMOS W=1.44u L=500n
M14 net1007 VB2 VDD VDD PMOS W=1.92u L=720n
R0 net15 VSS 10k
M15 net1007 net1007 VSS VSS NMOS W=360n L=180n
M16 VB2 net1007 net15 VSS NMOS W=1.92u L=360n
M17 VIN1 VCLK1 net21 VSS NMOS W=960n L=500n
M18 net22 VCLK2 net23 VSS NMOS W=480n L=1u
M19 net22 VCLK1 VSS VSS NMOS W=360n L=130n
M20 net21 VCLK2 VSS VSS NMOS W=2.88u L=500n
C0 net23 VOUT1 1p
C1 net22 net21 20f
.end

* medium_rename_propagation_059
* source_path=corpus/db/medium/3052.sp
M0 VOUT1 net12 VSS VSS NMOS W=7.68u L=1u
M1 net12 net12 VSS VSS NMOS W=2.88u L=360n
M2 VOUT1 net12 net10 net14 PMOS W=2.88u L=500n
M3 net12 VSS net10 net14 PMOS W=5.76u L=130n
M4 net10 net1004 VDD VDD PMOS W=3.84u L=500n
M5 net1004 VB1 VSS VSS NMOS W=1.44u L=1u
M6 VB1 VB1 VSS VSS NMOS W=2.88u L=1u
M7 neta net1007 VSS VSS NMOS W=1.44u L=500n
M8 net1004 net1004 VDD VDD PMOS W=1.44u L=1u
M9 VB1 neta VDD VDD PMOS W=480n L=720n
M10 neta neta VDD VDD PMOS W=480n L=130n
R0 net1007 net7 22k
R1 VDD net7 120
R2 VDD net1007 560
M11 net7 net1007 VSS VSS NMOS W=720n L=250n
M12 net1007 net1007 VSS VSS NMOS W=5.76u L=360n
M13 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=720n
M14 net11 VCLK2 net12 VSS NMOS W=2.88u L=1u
C0 net12 VOUT1 1p
C1 net11 VSS 10p
.end

* medium_rename_propagation_060
* source_path=corpus/db/medium/1908.sp
M0 VOUT1 VIN1 net16 VSS NMOS W=960n L=500n
M1 net1004 VIN2 net16 VSS NMOS W=960n L=130n
M2 net16 net1005 VSS VSS NMOS W=1.44u L=360n
M3 VOUT1 net1004 VDD VDD PMOS W=7.68u L=500n
M4 net1004 net1004 VDD VDD PMOS W=1.92u L=250n
M5 net1005 net1005 VSS VSS NMOS W=480n L=360n
M6 net1004 net1007 VSS VSS NMOS W=360n L=250n
M7 net1005 net1004 VDD VDD PMOS W=720n L=130n
M8 net1004 net1004 VDD VDD PMOS W=720n L=720n
M9 net014 net014 VSS VSS NMOS W=3.84u L=250n
M10 net15 net014 VSS VSS NMOS W=720n L=500n
M11 VB1 net1007 net15 VSS NMOS W=960n L=1u
M12 net1007 net1007 VSS VSS NMOS W=360n L=250n
M13 net014 VB1 VDD VDD PMOS W=7.68u L=360n
M14 VB1 VB1 VDD VDD PMOS W=1.44u L=1u
M15 net1007 VB1 VDD VDD PMOS W=960n L=500n
.end

* medium_rename_propagation_061
* source_path=corpus/db/medium/2658.sp
M0 net27 net12 VSS VSS NMOS W=960n L=720n
M1 net21 net12 VSS VSS NMOS W=3.84u L=180n
M2 net12 net1003 net27 VSS NMOS W=360n L=250n
M3 VOUT1 net1003 net21 VSS NMOS W=360n L=180n
M4 net32 VSS net10 VSS NMOS W=480n L=1u
M5 net26 net12 net10 VSS NMOS W=2.88u L=180n
M6 net10 VB2 VSS VSS NMOS W=2.88u L=250n
M7 net12 VB3 net26 VDD PMOS W=5.76u L=720n
M8 VOUT1 VB3 net32 VDD PMOS W=480n L=130n
M9 net32 VB1 VDD VDD PMOS W=960n L=1u
M10 net26 VB1 VDD VDD PMOS W=5.76u L=500n
M11 net9 net1003 VSS VSS NMOS W=2.88u L=180n
M12 net1003 net1003 net9 VSS NMOS W=720n L=180n
M13 net1003 net1006 VDD VDD PMOS W=2.88u L=500n
R0 net1006 VSS 1.8k
M14 net1006 net1006 VDD VDD PMOS W=1.44u L=500n
M15 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=250n
M16 net11 VCLK2 net12 VSS NMOS W=1.92u L=720n
C0 net12 VOUT1 10p
C1 net11 VSS 100f
.end

* medium_rename_propagation_062
* source_path=corpus/db/medium/2559.sp
M0 net27 net12 VSS VSS NMOS W=360n L=720n
M1 net21 net12 VSS VSS NMOS W=1.92u L=720n
M2 net12 net1003 net27 VSS NMOS W=7.68u L=360n
M3 net8 net1003 net21 VSS NMOS W=720n L=500n
M4 net32 VREF1 net10 VSS NMOS W=2.88u L=180n
M5 net26 net20 net10 VSS NMOS W=1.92u L=130n
M6 net10 net1001 VSS VSS NMOS W=5.76u L=180n
M7 net12 VB2 net26 VDD PMOS W=720n L=720n
M8 net8 VB2 net32 VDD PMOS W=1.44u L=720n
M9 net32 VB1 VDD VDD PMOS W=7.68u L=720n
M10 net26 VB1 VDD VDD PMOS W=7.68u L=130n
M11 net1003 net1003 net1001 VSS NMOS W=480n L=250n
M12 net1001 net1001 VSS VSS NMOS W=960n L=180n
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=180n
M14 net1006 VB3 VSS VSS NMOS W=360n L=180n
M15 VB3 VB3 VSS VSS NMOS W=960n L=720n
M16 net1006 net1006 VDD VDD PMOS W=3.84u L=130n
M17 VB3 net1006 VDD VDD PMOS W=720n L=180n
M18 net21 net8 VOUT1 VDD PMOS W=5.76u L=130n
M19 VOUT1 net12 VDD VDD PMOS W=360n L=360n
M20 net12 VB4 VDD VDD PMOS W=480n L=130n
M21 net21 VB6 VSS VSS NMOS W=960n L=180n
M22 net12 VB5 net21 VSS NMOS W=5.76u L=250n
R0 net20 VSS 12k
R1 VOUT1 net20 3.9k
C0 net8 VSS 500f
C1 net12 VOUT1 50f
.end

* medium_rename_propagation_063
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr6_3_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=1u
M1 net2 net1 vdd! vdd! PMOS W=7.68u L=720n
M2 net3 net4 gnd! gnd! NMOS W=5.76u L=130n
M3 net0 net5 net3 gnd! NMOS W=720n L=180n
M4 net2 net6 net3 gnd! NMOS W=960n L=130n
M5 net4 net4 gnd! gnd! NMOS W=2.88u L=500n
M6 net1 net7 gnd! gnd! NMOS W=7.68u L=360n
M7 net7 net7 gnd! gnd! NMOS W=5.76u L=360n
M8 net4 net1 vdd! vdd! PMOS W=7.68u L=180n
M9 net1 net1 vdd! vdd! PMOS W=5.76u L=500n
M10 net7 net8 vdd! vdd! PMOS W=7.68u L=720n
M11 net8 net9 net10 gnd! NMOS W=5.76u L=250n
M12 net9 net10 gnd! gnd! NMOS W=360n L=720n
M13 net10 net11 gnd! gnd! NMOS W=960n L=180n
M14 net11 net11 gnd! gnd! NMOS W=960n L=720n
M15 net8 net8 vdd! vdd! PMOS W=960n L=360n
M16 net9 net8 vdd! vdd! PMOS W=5.76u L=360n
M17 net11 net8 vdd! vdd! PMOS W=1.44u L=250n
.end

* medium_rename_propagation_064
* source_path=corpus/db/medium/2918.sp
M0 VOUT1 net12 net11 net18 PMOS W=480n L=360n
M1 net13 VSS net11 net18 PMOS W=2.88u L=1u
M2 net11 net1004 VDD VDD PMOS W=480n L=360n
M3 VOUT1 net17 net20 VSS NMOS W=720n L=1u
M4 net13 net17 net19 VSS NMOS W=7.68u L=360n
M5 net20 net13 VSS VSS NMOS W=480n L=360n
M6 net19 net13 VSS VSS NMOS W=360n L=360n
M7 net1004 VB1 VSS VSS NMOS W=960n L=250n
M8 VB1 VB1 VSS VSS NMOS W=360n L=250n
M9 net1004 net1004 VDD VDD PMOS W=3.84u L=360n
M10 VB1 net1006 VDD VDD PMOS W=720n L=360n
R0 VB2 VSS 15k
M11 net1006 net12 VB2 VSS NMOS W=1.44u L=720n
M12 net12 VB2 VSS VSS NMOS W=960n L=250n
M13 net1006 net1006 VDD VDD PMOS W=1.44u L=500n
M14 net12 net1006 VDD VDD PMOS W=360n L=1u
M15 VIN1 VCLK1 net11 VSS NMOS W=7.68u L=1u
M16 net11 VCLK2 net12 VSS NMOS W=3.84u L=180n
C0 net12 VOUT1 2p
C1 net11 VSS 2p
.end

* medium_rename_propagation_065
* source_path=corpus/db/medium/909.sp
M9 net24 VIN2 net21 VDD PMOS W=720n L=250n
M8 net19 VIN1 net21 VDD PMOS W=1.44u L=250n
M1 IB1 IB1 VDD VDD PMOS W=480n L=360n
M7 VOUT1 IB1 VDD VDD PMOS W=960n L=130n
M0 net21 IB1 VDD VDD PMOS W=2.88u L=250n
M6 VOUT1 net24 VSS VSS NMOS W=480n L=180n
M5 net24 net19 VSS VSS NMOS W=1.92u L=1u
M4 net19 net19 VSS VSS NMOS W=480n L=130n
R0 net31 net24 150
C1 VOUT1 VSS 200f
C0 VOUT1 net31 2p
.end

* medium_rename_propagation_066
* source_path=corpus/db/medium/1124.sp
M5 VOUT4 VOUT3 net13 net51 NMOS W=360n L=500n
M4 VOUT3 VOUT4 net13 net53 NMOS W=1.44u L=130n
M1 VOUT2 VOUT1 net13 net52 NMOS W=3.84u L=250n
M0 VOUT1 VOUT2 net13 net54 NMOS W=960n L=250n
C8 net51 VOUT1 20f
C5 net53 VOUT2 2p
C4 net52 VOUT4 200f
C3 net54 VOUT3 1p
C2 net50 net13 50f
C6 VCONT2 VOUT3 10f
C0 VCONT1 VOUT1 10p
C7 VCONT2 VOUT4 100f
C1 VCONT1 VOUT2 2p
M11 VOUT4 VOUT3 net50 VDD PMOS W=960n L=500n
M10 VOUT3 VOUT4 net50 VDD PMOS W=720n L=250n
M9 VOUT2 VOUT1 net50 VDD PMOS W=960n L=500n
M8 VOUT1 VOUT2 net50 VDD PMOS W=960n L=720n
R5 net51 VSS 100k
R4 net53 VSS 1.2k
R3 net54 VSS 68k
R2 net52 VSS 1k
R1 net13 VSS 270
R0 VDD net50 330
L1 VOUT3 VOUT4 33n
L0 VOUT1 VOUT2 1n
.end

* medium_rename_propagation_067
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_npmos_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=360n L=180n
M1 net2 net1 vdd! vdd! PMOS W=360n L=500n
M2 net3 net2 vdd! vdd! PMOS W=1.92u L=500n
M3 net4 net0 vdd! vdd! PMOS W=720n L=500n
M4 net3 net3 gnd! gnd! NMOS W=5.76u L=720n
M5 net0 net5 net6 gnd! NMOS W=480n L=500n
M6 net2 net7 net6 gnd! NMOS W=720n L=180n
M7 net6 net8 gnd! gnd! NMOS W=480n L=720n
M8 net4 net3 gnd! gnd! NMOS W=480n L=1u
M9 net9 net8 gnd! gnd! NMOS W=7.68u L=130n
M10 net8 net8 gnd! gnd! NMOS W=960n L=180n
M11 net10 net11 gnd! gnd! NMOS W=2.88u L=500n
M12 net9 net9 vdd! vdd! PMOS W=360n L=250n
M13 net8 net10 vdd! vdd! PMOS W=7.68u L=360n
M14 net10 net10 vdd! vdd! PMOS W=3.84u L=250n
M15 net11 net11 gnd! gnd! NMOS W=960n L=250n
.end

* medium_rename_propagation_068
* source_path=corpus/db/medium/1047.sp
M13 net85 VCLK1 VDD VDD PMOS W=1.92u L=360n
M12 net71 VCLK1 VDD VDD PMOS W=5.76u L=500n
M0 net78 VCLK2 VDD VDD PMOS W=2.88u L=360n
M8 net85 VCLK1 VDD VDD PMOS W=1.92u L=180n
M7 net71 VCLK1 VDD VDD PMOS W=360n L=1u
M2 VOUT1 VOUT2 net78 VDD PMOS W=480n L=1u
M1 VOUT2 VOUT1 net78 VDD PMOS W=480n L=720n
M15 net88 VCLK3 net77 VSS NMOS W=360n L=130n
M14 net89 VCLK3 net77 VSS NMOS W=360n L=500n
M11 net77 VCLK1 VSS VSS NMOS W=360n L=720n
M10 net85 VIN1 net88 VSS NMOS W=5.76u L=180n
M9 net71 VIN2 net89 VSS NMOS W=5.76u L=130n
M6 VOUT1 net85 VSS VSS NMOS W=480n L=130n
M5 VOUT1 VOUT2 VSS VSS NMOS W=360n L=180n
M4 VOUT2 VOUT1 VSS VSS NMOS W=2.88u L=720n
M3 VOUT2 net71 VSS VSS NMOS W=480n L=720n
.end

* medium_rename_propagation_069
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

* medium_rename_propagation_070
* source_path=corpus/db/medium/1962.sp
M0 VOUT1 VIN1 net13 VSS NMOS W=5.76u L=130n
M1 net11 VIN2 net13 VSS NMOS W=7.68u L=180n
M2 net13 net1005 VSS VSS NMOS W=1.92u L=130n
M3 net11 net18 net19 VDD PMOS W=7.68u L=500n
M4 VOUT1 net18 net20 VDD PMOS W=7.68u L=180n
M5 net20 net11 VDD VDD PMOS W=3.84u L=180n
M6 net19 net11 VDD VDD PMOS W=720n L=500n
M7 VB1 net1005 VSS VSS NMOS W=360n L=360n
M8 net1005 net1005 VSS VSS NMOS W=5.76u L=720n
M9 neta net1007 VSS VSS NMOS W=1.92u L=1u
M10 VB1 VB1 VDD VDD PMOS W=2.88u L=180n
M11 net1005 neta VDD VDD PMOS W=7.68u L=250n
M12 neta neta VDD VDD PMOS W=360n L=250n
R0 net1007 VSS 27k
M13 VB2 net12 net1007 VSS NMOS W=7.68u L=130n
M14 net12 net1007 VSS VSS NMOS W=1.92u L=360n
M15 VB2 VB2 VDD VDD PMOS W=480n L=1u
M16 net12 VB2 VDD VDD PMOS W=480n L=180n
.end

* medium_rename_propagation_071
* source_path=corpus/db/medium/3167.sp
M0 net12 VB1 net37 VDD PMOS W=720n L=250n
M1 net23 VB1 net36 VDD PMOS W=720n L=360n
M2 net10 VB1 net35 VDD PMOS W=1.44u L=360n
M3 VOUT1 VB1 net34 VDD PMOS W=2.88u L=180n
M4 net37 net12 VDD VDD PMOS W=2.88u L=500n
M5 net36 net23 VDD VDD PMOS W=1.44u L=720n
M6 net35 net12 VDD VDD PMOS W=1.44u L=720n
M7 net34 net23 VDD VDD PMOS W=480n L=1u
M8 net10 net1003 net33 VSS NMOS W=7.68u L=180n
M9 VOUT1 net1003 net31 VSS NMOS W=720n L=130n
M10 net23 VSS net17 VSS NMOS W=360n L=360n
M11 net12 net23 net17 VSS NMOS W=360n L=720n
M12 net17 VB2 VSS VSS NMOS W=960n L=500n
M13 net33 net10 VSS VSS NMOS W=1.44u L=250n
M14 net31 net10 VSS VSS NMOS W=5.76u L=720n
M15 net9 net1003 VSS VSS NMOS W=1.92u L=720n
M16 net1003 net1003 net9 VSS NMOS W=3.84u L=1u
M17 net1003 net1006 VDD VDD PMOS W=1.44u L=360n
R0 VDD net6 1.2k
R1 net1006 VSS 5.6k
M18 net1006 net1006 net6 VDD PMOS W=3.84u L=720n
M19 VIN1 VCLK1 net21 VSS NMOS W=360n L=180n
M20 net22 VCLK2 net23 VSS NMOS W=7.68u L=130n
M21 net22 VCLK1 VSS VSS NMOS W=360n L=720n
M22 net21 VCLK2 VSS VSS NMOS W=2.88u L=180n
C0 net23 VOUT1 500f
C1 net22 net21 50f
.end

* medium_rename_propagation_072
* source_path=corpus/db/medium/3035.sp
M0 VOUT1 net12 VSS VSS NMOS W=1.92u L=1u
M1 net12 net12 VSS VSS NMOS W=2.88u L=250n
M2 VOUT1 net12 net10 net14 PMOS W=720n L=180n
M3 net12 VSS net10 net14 PMOS W=2.88u L=360n
M4 net10 net1004 VDD VDD PMOS W=360n L=130n
M5 VB1 VB1 VSS VSS NMOS W=360n L=500n
M6 net1004 net1007 VSS VSS NMOS W=720n L=1u
M7 VB1 net1004 VDD VDD PMOS W=960n L=1u
M8 net1004 net1004 VDD VDD PMOS W=360n L=1u
M9 VB2 net1007 VSS VSS NMOS W=3.84u L=720n
M10 net010 net1007 VSS VSS NMOS W=480n L=500n
M11 VB2 VB2 VDD VDD PMOS W=5.76u L=360n
M12 net1007 VB2 VDD VDD PMOS W=960n L=360n
R0 net1007 net010 560
M13 VIN1 VCLK1 net11 VSS NMOS W=720n L=1u
M14 net11 VCLK2 net12 VSS NMOS W=7.68u L=130n
C0 net12 VOUT1 20f
C1 net11 VSS 100f
.end

* medium_rename_propagation_073
* source_path=corpus/db/medium/2984.sp
M0 VOUT1 net38 VSS VSS NMOS W=5.76u L=720n
M1 net38 net35 VSS VSS NMOS W=720n L=720n
M2 net35 net35 VSS VSS NMOS W=2.88u L=1u
M3 VOUT1 net1004 VDD VDD PMOS W=960n L=1u
M4 net33 net1004 VDD VDD PMOS W=1.92u L=130n
M5 net38 net12 net33 net39 PMOS W=720n L=130n
M6 net35 VSS net33 net39 PMOS W=960n L=250n
C0 VOUT1 net38 10f
M7 VB1 VB1 VSS VSS NMOS W=2.88u L=1u
M8 net1004 net1007 VSS VSS NMOS W=1.92u L=360n
M9 VB1 net1004 VDD VDD PMOS W=480n L=720n
M10 net1004 net1004 VDD VDD PMOS W=720n L=360n
M11 VB2 net1007 VSS VSS NMOS W=480n L=1u
M12 net010 net1007 VSS VSS NMOS W=360n L=250n
M13 VB2 VB2 VDD VDD PMOS W=5.76u L=180n
M14 net1007 VB2 VDD VDD PMOS W=1.92u L=180n
R0 net1007 net010 18k
M15 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=500n
M16 net11 VCLK2 net12 VSS NMOS W=1.92u L=720n
C1 net12 VOUT1 2p
C2 net11 VSS 10p
.end

* medium_rename_propagation_074
* source_path=corpus/db/medium/align_fully_differential_LG_npmos_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=3.84u L=500n
M1 net2 net1 vdd! vdd! PMOS W=5.76u L=500n
M2 net3 net4 gnd! gnd! NMOS W=960n L=500n
M3 net0 net5 net3 gnd! NMOS W=1.44u L=720n
M4 net2 net6 net3 gnd! NMOS W=360n L=130n
M5 net1 net4 gnd! gnd! NMOS W=5.76u L=500n
M6 net4 net4 gnd! gnd! NMOS W=960n L=720n
M7 net7 net8 gnd! gnd! NMOS W=5.76u L=180n
M8 net1 net1 vdd! vdd! PMOS W=720n L=500n
M9 net4 net7 vdd! vdd! PMOS W=720n L=130n
M10 net7 net7 vdd! vdd! PMOS W=7.68u L=1u
M11 net9 net8 gnd! gnd! NMOS W=360n L=720n
M12 net10 net8 gnd! gnd! NMOS W=5.76u L=1u
M13 net9 net9 vdd! vdd! PMOS W=960n L=130n
M14 net8 net9 vdd! vdd! PMOS W=5.76u L=720n
.end

* medium_rename_propagation_075
* source_path=corpus/db/medium/2814.sp
M0 VOUT1 VSS net16 VSS NMOS W=7.68u L=500n
M1 net1004 net12 net16 VSS NMOS W=480n L=500n
M2 net16 net1005 VSS VSS NMOS W=480n L=130n
M3 VOUT1 net1004 VDD VDD PMOS W=2.88u L=180n
M4 net1004 net1004 VDD VDD PMOS W=480n L=180n
M5 net1004 net1005 VSS VSS NMOS W=3.84u L=500n
M6 net1005 net1005 VSS VSS NMOS W=360n L=1u
M7 net1004 net1004 VDD VDD PMOS W=360n L=1u
M8 net1005 net1006 VDD VDD PMOS W=3.84u L=130n
M9 net1006 VB1 VSS VSS NMOS W=960n L=360n
M10 VB1 VB1 VSS VSS NMOS W=960n L=1u
M11 net1006 net1006 VDD VDD PMOS W=2.88u L=360n
M12 VB1 net1006 VDD VDD PMOS W=960n L=360n
M13 VIN1 VCLK1 net11 VSS NMOS W=5.76u L=360n
M14 net11 VCLK2 net12 VSS NMOS W=360n L=180n
C0 net12 VOUT1 50f
C1 net11 VSS 200f
.end

* medium_rename_propagation_076
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_pmos_cr3_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=360n
M1 net2 net3 vdd! vdd! PMOS W=5.76u L=180n
M2 net1 net3 vdd! vdd! PMOS W=2.88u L=180n
M3 net4 net2 vdd! vdd! PMOS W=5.76u L=720n
M4 net0 net5 gnd! gnd! NMOS W=5.76u L=720n
M5 net2 net6 net7 gnd! NMOS W=1.92u L=500n
M6 net1 net8 net7 gnd! NMOS W=360n L=130n
M7 net7 net5 gnd! gnd! NMOS W=3.84u L=1u
M8 net4 net5 gnd! gnd! NMOS W=1.92u L=500n
M9 net3 net9 gnd! gnd! NMOS W=7.68u L=500n
M10 net3 net3 vdd! vdd! PMOS W=480n L=180n
M11 net10 net10 vdd! vdd! PMOS W=5.76u L=720n
M12 net9 net10 vdd! vdd! PMOS W=360n L=500n
M13 net9 net9 gnd! gnd! NMOS W=720n L=1u
M14 net10 net9 net11 gnd! NMOS W=3.84u L=250n
.end

* medium_rename_propagation_077
* source_path=corpus/db/medium/1831.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=1u
M1 VOUT1 net9 VSS VSS NMOS W=360n L=720n
M2 net20 VIN1 net16 VSS NMOS W=360n L=130n
M3 net11 VIN2 net16 VSS NMOS W=3.84u L=720n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=720n
M5 net9 net11 VDD VDD PMOS W=7.68u L=180n
M6 VOUT1 net20 VDD VDD PMOS W=1.92u L=1u
M7 net20 net20 VDD VDD PMOS W=3.84u L=500n
M8 net11 net11 VDD VDD PMOS W=5.76u L=360n
M9 VB1 net1005 VSS VSS NMOS W=3.84u L=250n
M10 net1005 net1005 VSS VSS NMOS W=1.44u L=720n
M11 neta net1007 VSS VSS NMOS W=1.92u L=1u
M12 VB1 VB1 VDD VDD PMOS W=1.44u L=180n
M13 net1005 neta VDD VDD PMOS W=3.84u L=180n
M14 neta neta VDD VDD PMOS W=7.68u L=360n
M15 VB2 VB2 VDD VDD PMOS W=5.76u L=130n
M16 net1007 VB2 VDD VDD PMOS W=960n L=360n
R0 net15 VSS 10k
M17 net1007 net1007 VSS VSS NMOS W=1.92u L=1u
M18 VB2 net1007 net15 VSS NMOS W=360n L=130n
.end

* medium_rename_propagation_078
* source_path=corpus/db/medium/2169.sp
M0 VOUT1 VIN1 net11 VSS NMOS W=5.76u L=130n
M1 net13 VIN2 net11 VSS NMOS W=1.92u L=1u
M2 net11 VB1 VSS VSS NMOS W=960n L=720n
M3 net13 net1002 net016 VDD PMOS W=3.84u L=250n
M4 VOUT1 net1002 net014 VDD PMOS W=1.92u L=180n
M5 net014 net13 VDD VDD PMOS W=3.84u L=180n
M6 net016 net13 VDD VDD PMOS W=3.84u L=180n
M7 net1002 net1007 VSS VSS NMOS W=3.84u L=130n
M8 net1002 net1002 VB2 VDD PMOS W=3.84u L=500n
M9 VB2 VB2 VDD VDD PMOS W=3.84u L=360n
R0 VDD net1007 27k
M10 net1007 net1007 VSS VSS NMOS W=7.68u L=130n
.end

* medium_rename_propagation_079
* source_path=corpus/db/medium/2731.sp
M0 net9 net9 VSS VSS NMOS W=720n L=500n
M1 VOUT1 net9 VSS VSS NMOS W=1.44u L=250n
M2 net20 VSS net16 VSS NMOS W=1.44u L=720n
M3 net11 net12 net16 VSS NMOS W=360n L=360n
M4 net16 net1005 VSS VSS NMOS W=960n L=500n
M5 net9 net11 VDD VDD PMOS W=480n L=130n
M6 VOUT1 net20 VDD VDD PMOS W=1.44u L=500n
M7 net20 net20 VDD VDD PMOS W=480n L=130n
M8 net11 net11 VDD VDD PMOS W=1.92u L=360n
M9 net1005 net1005 VSS VSS NMOS W=1.44u L=1u
M10 VB1 net6 VSS VSS NMOS W=720n L=250n
M11 net6 net6 VSS VSS NMOS W=360n L=180n
M12 net1005 VB1 VDD VDD PMOS W=960n L=250n
M13 VB1 VB1 VDD VDD PMOS W=1.44u L=360n
M14 net6 net1006 VDD VDD PMOS W=1.44u L=500n
M15 net1006 VB3 VB2 VSS NMOS W=1.92u L=720n
M16 VB3 VB2 VSS VSS NMOS W=960n L=720n
M17 VB2 net15 VSS VSS NMOS W=5.76u L=250n
M18 net15 net15 VSS VSS NMOS W=480n L=130n
M19 net1006 net1006 VDD VDD PMOS W=480n L=130n
M20 VB3 net1006 VDD VDD PMOS W=3.84u L=130n
M21 net15 net1006 VDD VDD PMOS W=480n L=180n
M22 VIN1 VCLK1 net11 VSS NMOS W=960n L=360n
M23 net11 VCLK2 net12 VSS NMOS W=2.88u L=130n
C0 net12 VOUT1 100f
C1 net11 VSS 50f
.end

* medium_rename_propagation_080
* source_path=corpus/db/medium/1858.sp
M0 VOUT1 net17 VDD VDD PMOS W=360n L=250n
M1 net17 net17 VDD VDD PMOS W=720n L=720n
M2 net9 VIN2 net13 net22 PMOS W=960n L=180n
M3 net15 VIN1 net13 net22 PMOS W=480n L=360n
M4 net13 net1004 VDD VDD PMOS W=5.76u L=1u
M5 VOUT1 net9 VSS VSS NMOS W=3.84u L=720n
M6 net17 net15 VSS VSS NMOS W=7.68u L=130n
M7 net9 net9 VSS VSS NMOS W=1.92u L=500n
M8 net15 net15 VSS VSS NMOS W=1.44u L=360n
M9 net1004 VB1 VSS VSS NMOS W=3.84u L=130n
M10 VB1 VB1 VSS VSS NMOS W=5.76u L=720n
M11 neta net1007 VSS VSS NMOS W=1.92u L=360n
M12 net1004 net1004 VDD VDD PMOS W=3.84u L=250n
M13 VB1 neta VDD VDD PMOS W=3.84u L=250n
M14 neta neta VDD VDD PMOS W=480n L=500n
R0 VDD net1007 1.5k
M15 net9 net1007 VSS VSS NMOS W=2.88u L=130n
M16 net1007 net1007 VSS VSS NMOS W=7.68u L=500n
M17 net9 net9 VDD VDD PMOS W=7.68u L=720n
M18 net1007 net9 VDD VDD PMOS W=720n L=720n
.end

* complex_rename_propagation_081
* source_path=corpus/db/complex/1309.sp
M0 net38 net17 VDD VDD PMOS W=720n L=130n
M1 net17 net17 VDD VDD PMOS W=480n L=500n
M2 net9 net35 net13 net22 PMOS W=7.68u L=360n
M3 net15 VREF1 net13 net22 PMOS W=1.44u L=250n
M4 net13 net1004 VDD VDD PMOS W=960n L=1u
M5 net38 net9 VSS VSS NMOS W=5.76u L=130n
M6 net17 net15 VSS VSS NMOS W=3.84u L=250n
M7 net9 net9 VSS VSS NMOS W=2.88u L=1u
M8 net15 net15 VSS VSS NMOS W=7.68u L=180n
M9 net1004 VB1 VSS VSS NMOS W=1.44u L=720n
M10 VB1 VB1 VSS VSS NMOS W=480n L=720n
M11 neta net1007 VSS VSS NMOS W=7.68u L=1u
M12 net1004 net1004 VDD VDD PMOS W=960n L=360n
M13 VB1 neta VDD VDD PMOS W=720n L=130n
M14 neta neta VDD VDD PMOS W=720n L=130n
R0 VDD net1007 10k
M15 net1007 net1007 VSS VSS NMOS W=3.84u L=250n
M16 net33 net18 net014 net014 PMOS W=1.44u L=360n
M17 net18 net18 net014 net014 PMOS W=480n L=500n
M18 net27 net38 net014 net014 PMOS W=360n L=250n
M19 net20 VCONT5 VOUT1 VOUT1 PMOS W=5.76u L=1u
M20 net15 VCONT3 VIN1 VIN1 PMOS W=720n L=180n
M21 net33 VCONT2 VIN1 VIN1 PMOS W=1.44u L=720n
M22 net014 VCONT1 VIN1 VIN1 PMOS W=960n L=180n
C0 VOUT1 VSS 100f
C1 VOUT1 net36 500f
C2 net33 net15 5p
L0 net33 net20 15n
M23 net27 VB2 VSS VSS NMOS W=720n L=360n
M24 net18 net27 VSS VSS NMOS W=360n L=250n
M25 net27 net27 VSS VSS NMOS W=360n L=130n
M26 net20 VCONT4 VSS VSS NMOS W=720n L=720n
R1 net35 VSS 1.5k
R2 VOUT1 net35 390
D0 net36 net15 DIODE
.end

* complex_rename_propagation_082
* source_path=corpus/db/complex/3460.sp
M0 VOUT1 net17 VDD VDD PMOS W=1.44u L=250n
M1 net17 net17 VDD VDD PMOS W=1.44u L=130n
M2 net9 VOUT1 net13 net22 PMOS W=5.76u L=250n
M3 net15 net93 net13 net22 PMOS W=1.92u L=720n
M4 net13 net1004 VDD VDD PMOS W=960n L=500n
M5 VOUT1 net9 VSS VSS NMOS W=7.68u L=360n
M6 net17 net15 VSS VSS NMOS W=1.92u L=180n
M7 net9 net9 VSS VSS NMOS W=7.68u L=1u
M8 net15 net15 VSS VSS NMOS W=480n L=180n
M9 VB1 VB1 VSS VSS NMOS W=5.76u L=180n
M10 net1004 net6 VSS VSS NMOS W=5.76u L=1u
M11 net6 net6 VSS VSS NMOS W=480n L=180n
M12 VB1 net1004 VDD VDD PMOS W=960n L=130n
M13 net1004 net1004 VDD VDD PMOS W=960n L=1u
M14 net6 net1006 VDD VDD PMOS W=3.84u L=1u
M15 net023 net024 VB2 VSS NMOS W=720n L=250n
M16 net025 net010 net023 VSS NMOS W=360n L=1u
M17 net024 net024 net023 VSS NMOS W=360n L=500n
M18 net010 net010 net025 VSS NMOS W=360n L=720n
M19 VB2 VB2 VSS VSS NMOS W=480n L=500n
M20 net1006 net025 VSS VSS NMOS W=5.76u L=500n
M21 net024 net1006 VDD VDD PMOS W=5.76u L=360n
M22 net010 net1006 VDD VDD PMOS W=7.68u L=1u
M23 VB2 net1006 VDD VDD PMOS W=1.92u L=180n
M24 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M25 net97 VCLK3 VSS VSS NMOS W=3.84u L=360n
M26 net94 VCLK2 VSS VSS NMOS W=2.88u L=360n
M27 net97 VCLK4 VOUT1 VSS NMOS W=360n L=180n
M28 net94 VCLK1 VOUT1 VOUT1 NMOS W=360n L=720n
M29 VIN1 VCLK2 net95 VSS NMOS W=7.68u L=1u
M30 net95 VCLK1 VSS VSS NMOS W=1.92u L=180n
M31 VIN2 VCLK2 net96 VSS NMOS W=360n L=180n
M32 net92 VCLK2 VSS VSS NMOS W=1.92u L=1u
M33 net92 VCLK1 VSS VSS NMOS W=480n L=250n
M34 net93 VCLK4 net91 VSS NMOS W=1.92u L=250n
M35 net96 VCLK1 VSS VSS NMOS W=1.44u L=1u
M36 net91 VCLK3 VSS VSS NMOS W=1.92u L=720n
C0 net97 VOUT1 100f
C1 VOUT1 net94 500f
C2 VOUT1 net95 1p
C3 net92 net93 10f
C4 net93 net96 2p
C5 VSS net91 1p
.end

* complex_rename_propagation_083
* source_path=corpus/db/complex/3447.sp
M0 net025 net012 VDD VDD PMOS W=360n L=1u
M1 net024 net012 VDD VDD PMOS W=1.44u L=720n
M2 VOUT1 VB1 net025 VDD PMOS W=2.88u L=250n
M3 net012 VB1 net024 VDD PMOS W=720n L=130n
M4 net11 VOUT1 net14 net27 PMOS W=480n L=250n
M5 net16 net93 net14 net27 PMOS W=5.76u L=360n
M6 net14 VB2 VDD VDD PMOS W=1.44u L=1u
M7 net29 net11 VSS VSS NMOS W=360n L=130n
M8 net32 net16 VSS VSS NMOS W=3.84u L=130n
M9 net33 net11 VSS VSS NMOS W=1.92u L=250n
M10 net26 net16 VSS VSS NMOS W=720n L=720n
M11 VOUT1 net1003 net29 VSS NMOS W=1.44u L=180n
M12 net012 net1003 net32 VSS NMOS W=480n L=360n
M13 net11 net1003 net33 VSS NMOS W=480n L=720n
M14 net16 net1003 net26 VSS NMOS W=960n L=720n
M15 net9 net1003 VSS VSS NMOS W=1.44u L=720n
M16 net1003 net1003 net9 VSS NMOS W=2.88u L=180n
M17 net1003 net1006 VDD VDD PMOS W=1.44u L=180n
M18 net014 net014 VSS VSS NMOS W=5.76u L=500n
M19 net15 net014 VSS VSS NMOS W=2.88u L=250n
M20 net1006 VB3 net15 VSS NMOS W=3.84u L=720n
M21 VB3 VB3 VSS VSS NMOS W=2.88u L=1u
M22 net014 net1006 VDD VDD PMOS W=3.84u L=250n
M23 net1006 net1006 VDD VDD PMOS W=2.88u L=130n
M24 VB3 net1006 VDD VDD PMOS W=5.76u L=250n
M25 net97 VCLK3 VSS VSS NMOS W=1.44u L=720n
M26 net94 VCLK2 VSS VSS NMOS W=3.84u L=1u
M27 net97 VCLK4 VOUT1 VSS NMOS W=2.88u L=500n
M28 net94 VCLK1 VOUT1 VOUT1 NMOS W=960n L=180n
M29 VIN1 VCLK2 net95 VSS NMOS W=3.84u L=180n
M30 net95 VCLK1 VSS VSS NMOS W=480n L=500n
M31 VIN2 VCLK2 net96 VSS NMOS W=720n L=1u
M32 net92 VCLK2 VSS VSS NMOS W=3.84u L=180n
M33 net92 VCLK1 VSS VSS NMOS W=1.44u L=250n
M34 net93 VCLK4 net91 VSS NMOS W=3.84u L=500n
M35 net96 VCLK1 VSS VSS NMOS W=720n L=720n
M36 net91 VCLK3 VSS VSS NMOS W=1.44u L=130n
C0 net97 VOUT1 50f
C1 VOUT1 net94 5p
C2 VOUT1 net95 5p
C3 net92 net93 2p
C4 net93 net96 500f
C5 VSS net91 20f
.end

* complex_rename_propagation_084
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

* complex_rename_propagation_085
* source_path=corpus/db/complex/2618.sp
M0 net9 net9 VSS VSS NMOS W=480n L=130n
M1 net8 net9 VSS VSS NMOS W=3.84u L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=180n
M3 net11 net20 net16 VSS NMOS W=2.88u L=130n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=720n
M5 net9 net11 VDD VDD PMOS W=2.88u L=1u
M6 net8 net20 VDD VDD PMOS W=3.84u L=180n
M7 net20 net20 VDD VDD PMOS W=480n L=360n
M8 net11 net11 VDD VDD PMOS W=2.88u L=130n
M9 VB1 net1005 VSS VSS NMOS W=1.92u L=720n
M10 net1005 net1005 VSS VSS NMOS W=2.88u L=360n
M11 neta net1007 VSS VSS NMOS W=3.84u L=360n
M12 VB1 VB1 VDD VDD PMOS W=960n L=130n
M13 net1005 neta VDD VDD PMOS W=1.92u L=130n
M14 neta neta VDD VDD PMOS W=2.88u L=180n
M15 VB2 net1007 VSS VSS NMOS W=480n L=130n
M16 net010 net1007 VSS VSS NMOS W=720n L=250n
M17 VB2 VB2 VDD VDD PMOS W=360n L=250n
M18 net1007 VB2 VDD VDD PMOS W=3.84u L=180n
R0 net1007 net010 10k
M19 net21 net8 VOUT1 VDD PMOS W=1.92u L=720n
M20 VOUT1 net12 VDD VDD PMOS W=3.84u L=180n
M21 net12 VB4 VDD VDD PMOS W=1.92u L=130n
M22 net21 VB3 VSS VSS NMOS W=480n L=500n
M23 net12 VB5 net21 VSS NMOS W=360n L=250n
R1 net20 VSS 68k
R2 VOUT1 net20 180
C0 net8 VSS 2p
C1 net12 VOUT1 5p
.end

* complex_rename_propagation_086
* source_path=corpus/db/complex/2431.sp
M0 net9 net9 VSS VSS NMOS W=1.92u L=180n
M1 net9 net9 VSS VSS NMOS W=1.44u L=1u
M2 net20 VREF1 net16 VSS NMOS W=480n L=130n
M3 net11 net9 net16 VSS NMOS W=5.76u L=500n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=720n
M5 net9 net11 VDD VDD PMOS W=1.44u L=720n
M6 net9 net20 VDD VDD PMOS W=720n L=720n
M7 net20 net20 VDD VDD PMOS W=360n L=360n
M8 net11 net11 VDD VDD PMOS W=480n L=500n
M9 net1005 net1005 VSS VSS NMOS W=360n L=1u
M10 VB1 net1007 VSS VSS NMOS W=480n L=1u
M11 net1005 VB1 VDD VDD PMOS W=7.68u L=250n
M12 VB1 VB1 VDD VDD PMOS W=720n L=130n
M13 net023 net024 net1007 VSS NMOS W=1.92u L=1u
M14 net025 net010 net023 VSS NMOS W=1.92u L=130n
M15 net024 net024 net023 VSS NMOS W=2.88u L=250n
M16 net010 net010 net025 VSS NMOS W=1.44u L=250n
M17 net1007 net1007 VSS VSS NMOS W=960n L=720n
M18 VB2 net025 VSS VSS NMOS W=1.92u L=720n
M19 net024 VB2 VDD VDD PMOS W=720n L=250n
M20 net010 VB2 VDD VDD PMOS W=2.88u L=720n
M21 net1007 VB2 VDD VDD PMOS W=5.76u L=1u
M22 VB2 VB2 VDD VDD PMOS W=5.76u L=1u
M23 VOUT2 net12 VOUT1 VDD PMOS W=2.88u L=720n
M24 VOUT1 VOUT2 VIN1 VDD PMOS W=7.68u L=130n
M25 net25 net9 net28 VDD PMOS W=5.76u L=180n
M26 net28 VB4 VIN1 VDD PMOS W=1.92u L=250n
M27 net12 net12 net29 VDD PMOS W=3.84u L=360n
M28 net29 net9 VIN1 VDD PMOS W=720n L=1u
M29 VOUT2 net25 VSS VSS NMOS W=5.76u L=180n
M30 VOUT2 VB3 VSS VSS NMOS W=1.92u L=180n
M31 net25 net25 VSS VSS NMOS W=2.88u L=1u
M32 net12 VB3 VSS VSS NMOS W=480n L=1u
.end

* complex_rename_propagation_087
* source_path=corpus/db/complex/2624.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=500n
M1 net8 net9 VSS VSS NMOS W=7.68u L=360n
M2 net20 VREF1 net16 VSS NMOS W=960n L=250n
M3 net11 net20 net16 VSS NMOS W=960n L=250n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=250n
M5 net9 net11 VDD VDD PMOS W=1.92u L=250n
M6 net8 net20 VDD VDD PMOS W=480n L=130n
M7 net20 net20 VDD VDD PMOS W=1.44u L=250n
M8 net11 net11 VDD VDD PMOS W=720n L=360n
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=720n
M10 net1005 net1005 VSS VSS NMOS W=480n L=500n
M11 neta net1007 VSS VSS NMOS W=7.68u L=360n
M12 VB1 VB1 VDD VDD PMOS W=5.76u L=250n
M13 net1005 neta VDD VDD PMOS W=360n L=180n
M14 neta neta VDD VDD PMOS W=1.92u L=1u
R0 net1007 net7 390
R1 VDD net7 1.8k
R2 VDD net1007 6.8k
M15 net7 net1007 VSS VSS NMOS W=1.44u L=1u
M16 net1007 net1007 VSS VSS NMOS W=720n L=250n
M17 net21 net8 VOUT1 VDD PMOS W=1.44u L=720n
M18 VOUT1 net12 VDD VDD PMOS W=360n L=250n
M19 net12 VB4 VDD VDD PMOS W=1.92u L=500n
M20 net21 VB3 VSS VSS NMOS W=960n L=500n
M21 net12 VB2 net21 VSS NMOS W=360n L=180n
R3 net20 VSS 56k
R4 VOUT1 net20 15k
C0 net8 VSS 10p
C1 net12 VOUT1 20f
.end

* complex_rename_propagation_088
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=7.68u L=130n
M1 net2 net3 vdd! vdd! PMOS W=2.88u L=180n
M2 net1 net3 vdd! vdd! PMOS W=7.68u L=1u
M3 net4 net2 vdd! vdd! PMOS W=7.68u L=250n
M4 net0 net5 gnd! gnd! NMOS W=5.76u L=720n
M5 net2 net6 net7 gnd! NMOS W=480n L=360n
M6 net1 net8 net7 gnd! NMOS W=2.88u L=250n
M7 net7 net5 gnd! gnd! NMOS W=360n L=360n
M8 net4 net5 gnd! gnd! NMOS W=1.92u L=500n
M9 net5 net5 gnd! gnd! NMOS W=5.76u L=720n
M10 net3 net9 gnd! gnd! NMOS W=5.76u L=130n
M11 net9 net9 gnd! gnd! NMOS W=3.84u L=720n
M12 net5 net3 vdd! vdd! PMOS W=2.88u L=250n
M13 net3 net3 vdd! vdd! PMOS W=1.92u L=360n
M14 net9 net10 vdd! vdd! PMOS W=960n L=180n
M15 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M16 net11 net11 gnd! gnd! NMOS W=480n L=130n
M17 net10 net10 vdd! vdd! PMOS W=1.92u L=360n
M18 net11 net10 vdd! vdd! PMOS W=720n L=130n
.end

* complex_rename_propagation_089
* source_path=corpus/db/complex/2479.sp
M0 net27 net12 VSS VSS NMOS W=1.44u L=180n
M1 net21 net12 VSS VSS NMOS W=360n L=360n
M2 net12 net1003 net27 VSS NMOS W=480n L=130n
M3 net8 net1003 net21 VSS NMOS W=3.84u L=180n
M4 net32 net38 net10 VSS NMOS W=7.68u L=500n
M5 net26 VREF1 net10 VSS NMOS W=5.76u L=500n
M6 net10 VB2 VSS VSS NMOS W=1.92u L=500n
M7 net12 VB3 net26 VIN1 PMOS W=2.88u L=130n
M8 net8 VB3 net32 VIN1 PMOS W=3.84u L=360n
M9 net32 VB1 VIN1 VIN1 PMOS W=5.76u L=500n
M10 net26 VB1 VIN1 VIN1 PMOS W=480n L=180n
M11 net9 net1003 VSS VSS NMOS W=3.84u L=130n
M12 net1003 net1003 net9 VSS NMOS W=2.88u L=720n
M13 net1003 net1006 VIN1 VIN1 PMOS W=960n L=500n
M14 net1006 VB4 VSS VSS NMOS W=360n L=500n
M15 net010 VB4 VSS VSS NMOS W=720n L=360n
M16 net1006 net1006 VIN1 VIN1 PMOS W=1.92u L=1u
M17 VB4 net1006 VIN1 VIN1 PMOS W=1.44u L=720n
R0 VB4 net010 5.6k
M18 VOUT1 net36 VIN1 VIN1 PMOS W=1.92u L=500n
M19 net36 net34 VIN1 VIN1 PMOS W=5.76u L=360n
M20 net34 net34 VIN1 VIN1 PMOS W=7.68u L=180n
M21 net26 net26 VIN1 VIN1 PMOS W=1.44u L=180n
M22 net20 net20 VIN1 VIN1 PMOS W=1.92u L=720n
M23 net17 net20 VIN1 VIN1 PMOS W=960n L=130n
M24 net11 VB5 VIN1 VIN1 PMOS W=480n L=1u
M25 net36 net11 VSS VSS NMOS W=2.88u L=720n
M26 net34 net8 VSS VSS NMOS W=5.76u L=250n
M27 net25 VB6 VSS VSS NMOS W=720n L=180n
M28 net20 VB7 net25 VSS NMOS W=3.84u L=250n
M29 net26 net17 net25 VSS NMOS W=360n L=180n
M30 net17 net8 VSS VSS NMOS W=1.92u L=130n
M31 net11 net11 VSS VSS NMOS W=720n L=130n
M32 net11 net8 VSS VSS NMOS W=7.68u L=1u
C0 VOUT1 net38 200f
C1 VOUT1 net8 10f
C2 net8 net17 500f
R1 net38 VSS 470
R2 VOUT1 net38 22k
.end

* complex_rename_propagation_090
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=720n
M1 net3 net4 net5 gnd! NMOS W=1.92u L=180n
M2 net2 net6 net7 gnd! NMOS W=7.68u L=250n
M3 net5 net8 net7 gnd! NMOS W=2.88u L=130n
M4 net7 net9 gnd! gnd! NMOS W=7.68u L=180n
M5 net0 net10 net11 vdd PMOS W=720n L=130n
M6 net3 net12 net13 vdd PMOS W=7.68u L=720n
M7 net11 net14 vdd! vdd! PMOS W=720n L=250n
M8 net13 net14 vdd! vdd! PMOS W=720n L=130n
M9 net10 net15 vdd! vdd! PMOS W=1.44u L=720n
M10 net12 net15 vdd! vdd! PMOS W=3.84u L=250n
M11 net16 net17 gnd! gnd! NMOS W=3.84u L=1u
M12 net10 net11 net16 gnd! NMOS W=360n L=180n
M13 net12 net13 net16 gnd! NMOS W=1.44u L=130n
M14 net4 net18 vdd! vdd! PMOS W=2.88u L=180n
M15 net1 net18 vdd! vdd! PMOS W=360n L=130n
M16 net19 net20 gnd! gnd! NMOS W=7.68u L=130n
M17 net4 net5 net19 gnd! NMOS W=5.76u L=360n
M18 net1 net2 net19 gnd! NMOS W=5.76u L=250n
M19 net9 net9 gnd! gnd! NMOS W=1.92u L=500n
M20 net14 net21 gnd! gnd! NMOS W=7.68u L=720n
M21 net21 net21 gnd! gnd! NMOS W=960n L=130n
M22 net9 net14 vdd! vdd! PMOS W=360n L=180n
M23 net14 net14 vdd! vdd! PMOS W=2.88u L=250n
M24 net21 net22 vdd! vdd! PMOS W=960n L=1u
M25 net22 net23 gnd! gnd! NMOS W=960n L=360n
M26 net23 net23 gnd! gnd! NMOS W=3.84u L=720n
M27 net22 net22 vdd! vdd! PMOS W=480n L=130n
M28 net23 net22 vdd! vdd! PMOS W=3.84u L=720n
.end

* complex_rename_propagation_091
* source_path=corpus/db/complex/2285.sp
M0 net025 net012 VDD VDD PMOS W=960n L=130n
M1 net024 net012 VDD VDD PMOS W=1.92u L=180n
M2 net14 VB1 net025 VDD PMOS W=7.68u L=180n
M3 net012 VB1 net024 VDD PMOS W=480n L=500n
M4 net11 net38 net14 net27 PMOS W=960n L=250n
M5 net16 VREF1 net14 net27 PMOS W=480n L=180n
M6 net14 VB2 VDD VDD PMOS W=480n L=360n
M7 net29 net11 VSS VSS NMOS W=960n L=250n
M8 net32 net16 VSS VSS NMOS W=5.76u L=250n
M9 net33 net11 VSS VSS NMOS W=720n L=360n
M10 net26 net16 VSS VSS NMOS W=5.76u L=180n
M11 net14 net1003 net29 VSS NMOS W=2.88u L=130n
M12 net012 net1003 net32 VSS NMOS W=3.84u L=360n
M13 net11 net1003 net33 VSS NMOS W=2.88u L=180n
M14 net16 net1003 net26 VSS NMOS W=960n L=250n
M15 net9 net1003 VSS VSS NMOS W=1.92u L=500n
M16 net1003 net1003 net9 VSS NMOS W=3.84u L=720n
M17 net1003 net1006 VDD VDD PMOS W=360n L=180n
M18 net1006 net1006 VDD VDD PMOS W=7.68u L=130n
M19 VB3 net1006 VDD VDD PMOS W=360n L=180n
R0 net15 VSS 4.7k
M20 VB3 VB3 VSS VSS NMOS W=360n L=250n
M21 net1006 VB3 net15 VSS NMOS W=7.68u L=250n
R1 VOUT1 VSS 270
R2 net44 VSS 8.2k
R3 net38 VSS 1.8k
R4 VOUT1 net38 56k
C0 VOUT1 net44 100f
M22 net30 net16 VSS VSS NMOS W=1.92u L=720n
M23 net24 net14 IB1 IB1 NMOS W=2.88u L=720n
M24 VDD net17 net30 VSS NMOS W=720n L=130n
M25 net16 net16 VSS VSS NMOS W=360n L=500n
M26 VIN1 net30 VOUT1 VOUT1 NMOS W=7.68u L=720n
M27 VSS IB1 net30 VSS PMOS W=3.84u L=500n
M28 net30 net24 VDD VDD PMOS W=2.88u L=360n
M29 net24 net24 VDD VDD PMOS W=3.84u L=500n
M30 net16 net14 net17 VDD PMOS W=5.76u L=1u
M31 net17 VB4 VDD VDD PMOS W=7.68u L=130n
.end

* complex_rename_propagation_092
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_pnmos_4_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=360n L=720n
M1 net2 net3 net4 gnd! NMOS W=1.44u L=1u
M2 net5 net6 net4 gnd! NMOS W=1.92u L=130n
M3 net4 net1 gnd! gnd! NMOS W=480n L=180n
M4 net2 net5 vdd! vdd! PMOS W=3.84u L=130n
M5 net5 net5 vdd! vdd! PMOS W=3.84u L=720n
M6 net0 net2 vdd! vdd! PMOS W=960n L=250n
M7 net1 net1 gnd! gnd! NMOS W=1.44u L=720n
M8 net7 net8 gnd! gnd! NMOS W=720n L=500n
M9 net8 net8 gnd! gnd! NMOS W=480n L=720n
M10 net1 net7 vdd! vdd! PMOS W=5.76u L=500n
M11 net7 net7 vdd! vdd! PMOS W=960n L=360n
M12 net8 net9 vdd! vdd! PMOS W=1.92u L=720n
M13 net10 net11 net12 gnd! NMOS W=5.76u L=250n
M14 net13 net14 net10 gnd! NMOS W=480n L=180n
M15 net11 net11 net10 gnd! NMOS W=7.68u L=500n
M16 net14 net14 net13 gnd! NMOS W=960n L=180n
M17 net12 net12 gnd! gnd! NMOS W=1.44u L=130n
M18 net9 net13 gnd! gnd! NMOS W=720n L=500n
M19 net11 net9 vdd! vdd! PMOS W=7.68u L=130n
M20 net14 net9 vdd! vdd! PMOS W=2.88u L=130n
M21 net12 net9 vdd! vdd! PMOS W=7.68u L=720n
M22 net9 net9 vdd! vdd! PMOS W=1.92u L=500n
.end

* complex_rename_propagation_093
* source_path=corpus/db/complex/1405.sp
M0 net28 net13 net12 net22 PMOS W=480n L=1u
M1 net29 net20 net12 net22 PMOS W=2.88u L=720n
M2 net12 VB1 VDD VDD PMOS W=480n L=130n
M3 net16 VB3 net25 VDD PMOS W=5.76u L=500n
M4 net20 VB3 net24 VDD PMOS W=1.92u L=360n
M5 net25 net16 VDD VDD PMOS W=2.88u L=180n
M6 net24 net16 VDD VDD PMOS W=360n L=500n
M7 net29 VB2 VSS VSS NMOS W=720n L=500n
M8 net28 VB2 VSS VSS NMOS W=3.84u L=360n
M9 net16 net1003 net29 VSS NMOS W=960n L=130n
M10 net20 net1003 net28 VSS NMOS W=360n L=500n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=1u
M12 net1003 net1003 net9 VSS NMOS W=1.44u L=1u
M13 net1003 net1006 VDD VDD PMOS W=1.44u L=1u
M14 net023 net024 VB4 VSS NMOS W=1.92u L=250n
M15 net025 net010 net023 VSS NMOS W=3.84u L=130n
M16 net024 net024 net023 VSS NMOS W=960n L=720n
M17 net010 net010 net025 VSS NMOS W=360n L=500n
M18 VB4 VB4 VSS VSS NMOS W=3.84u L=360n
M19 net1006 net025 VSS VSS NMOS W=1.92u L=250n
M20 net024 net1006 VDD VDD PMOS W=1.92u L=500n
M21 net010 net1006 VDD VDD PMOS W=2.88u L=720n
M22 VB4 net1006 VDD VDD PMOS W=960n L=360n
M23 net1006 net1006 VDD VDD PMOS W=360n L=720n
C0 VOUT1 VSS 50f
C1 VIN1 VSS 10f
M24 net13 net20 VOUT1 VOUT1 PMOS W=1.92u L=500n
M25 net10 VCONT1 VIN1 VIN1 PMOS W=720n L=130n
M26 net13 VCONT3 VSS VSS NMOS W=7.68u L=720n
M27 net10 VCONT2 VSS VSS NMOS W=2.88u L=500n
L0 net10 net13 68n
.end

* complex_rename_propagation_094
* source_path=corpus/db/complex/2458.sp
M0 net12 VB1 net37 VIN1 PMOS W=360n L=180n
M1 net23 VB1 net36 VIN1 PMOS W=5.76u L=500n
M2 net10 VB1 net35 VIN1 PMOS W=3.84u L=250n
M3 net8 VB1 net34 VIN1 PMOS W=960n L=130n
M4 net37 net12 VIN1 VIN1 PMOS W=480n L=250n
M5 net36 net23 VIN1 VIN1 PMOS W=960n L=1u
M6 net35 net12 VIN1 VIN1 PMOS W=360n L=250n
M7 net34 net23 VIN1 VIN1 PMOS W=1.44u L=130n
M8 net10 net1003 net33 VSS NMOS W=360n L=250n
M9 net8 net1003 net31 VSS NMOS W=2.88u L=720n
M10 net23 net38 net17 VSS NMOS W=480n L=500n
M11 net12 VREF1 net17 VSS NMOS W=720n L=250n
M12 net17 VB2 VSS VSS NMOS W=960n L=250n
M13 net33 net10 VSS VSS NMOS W=1.44u L=360n
M14 net31 net10 VSS VSS NMOS W=7.68u L=1u
M15 net9 net1003 VSS VSS NMOS W=1.44u L=500n
M16 net1003 net1003 net9 VSS NMOS W=480n L=360n
M17 net1003 net1006 VIN1 VIN1 PMOS W=480n L=180n
M18 net014 net014 VSS VSS NMOS W=5.76u L=180n
M19 net15 net014 VSS VSS NMOS W=7.68u L=500n
M20 net1006 VB3 net15 VSS NMOS W=480n L=500n
M21 VB3 VB3 VSS VSS NMOS W=7.68u L=250n
M22 net014 net1006 VIN1 VIN1 PMOS W=1.92u L=500n
M23 net1006 net1006 VIN1 VIN1 PMOS W=360n L=1u
M24 VB3 net1006 VIN1 VIN1 PMOS W=7.68u L=360n
M25 VOUT1 net36 VIN1 VIN1 PMOS W=2.88u L=500n
M26 net36 net34 VIN1 VIN1 PMOS W=5.76u L=180n
M27 net34 net34 VIN1 VIN1 PMOS W=960n L=720n
M28 net26 net26 VIN1 VIN1 PMOS W=5.76u L=250n
M29 net20 net20 VIN1 VIN1 PMOS W=1.44u L=360n
M30 net17 net20 VIN1 VIN1 PMOS W=480n L=130n
M31 net11 VB4 VIN1 VIN1 PMOS W=360n L=250n
M32 net36 net11 VSS VSS NMOS W=360n L=720n
M33 net34 net8 VSS VSS NMOS W=1.44u L=250n
M34 net25 VB5 VSS VSS NMOS W=720n L=1u
M35 net20 VB6 net25 VSS NMOS W=360n L=720n
M36 net26 net17 net25 VSS NMOS W=480n L=500n
M37 net17 net8 VSS VSS NMOS W=960n L=1u
M38 net11 net11 VSS VSS NMOS W=360n L=720n
M39 net11 net8 VSS VSS NMOS W=360n L=720n
C0 VOUT1 net38 50f
C1 VOUT1 net8 200f
C2 net8 net17 100f
R0 net38 VSS 390
R1 VOUT1 net38 27k
.end

* complex_rename_propagation_095
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr7_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=250n
M1 net2 net3 vdd! vdd! PMOS W=960n L=130n
M2 net1 net3 vdd! vdd! PMOS W=480n L=500n
M3 net4 net2 vdd! vdd! PMOS W=3.84u L=130n
M4 net0 net5 gnd! gnd! NMOS W=960n L=250n
M5 net2 net6 net7 gnd! NMOS W=1.92u L=180n
M6 net1 net8 net7 gnd! NMOS W=3.84u L=180n
M7 net7 net5 gnd! gnd! NMOS W=7.68u L=250n
M8 net4 net5 gnd! gnd! NMOS W=7.68u L=130n
M9 net3 net5 gnd! gnd! NMOS W=1.44u L=130n
M10 net5 net5 gnd! gnd! NMOS W=3.84u L=500n
M11 net9 net10 gnd! gnd! NMOS W=7.68u L=360n
M12 net3 net3 vdd! vdd! PMOS W=2.88u L=250n
M13 net5 net9 vdd! vdd! PMOS W=720n L=250n
M14 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M15 net11 net10 gnd! gnd! NMOS W=480n L=250n
M16 net10 net10 gnd! gnd! NMOS W=1.92u L=720n
.end

* complex_rename_propagation_096
* source_path=corpus/db/complex/2550.sp
M0 net025 net012 VDD VDD PMOS W=5.76u L=250n
M1 net024 net012 VDD VDD PMOS W=960n L=130n
M2 net8 VB1 net025 VDD PMOS W=720n L=720n
M3 net012 VB1 net024 VDD PMOS W=360n L=720n
M4 net11 net20 net14 net27 PMOS W=7.68u L=360n
M5 net16 VREF1 net14 net27 PMOS W=960n L=130n
M6 net14 VB2 VDD VDD PMOS W=5.76u L=720n
M7 net29 net11 VSS VSS NMOS W=5.76u L=360n
M8 net32 net16 VSS VSS NMOS W=1.92u L=250n
M9 net33 net11 VSS VSS NMOS W=1.44u L=130n
M10 net26 net16 VSS VSS NMOS W=3.84u L=360n
M11 net8 net1003 net29 VSS NMOS W=7.68u L=500n
M12 net012 net1003 net32 VSS NMOS W=5.76u L=250n
M13 net11 net1003 net33 VSS NMOS W=3.84u L=720n
M14 net16 net1003 net26 VSS NMOS W=2.88u L=500n
M15 net9 net1003 VSS VSS NMOS W=360n L=500n
M16 net1003 net1003 net9 VSS NMOS W=1.44u L=180n
M17 net1003 net1006 VDD VDD PMOS W=360n L=1u
M18 net1006 VB3 VSS VSS NMOS W=960n L=250n
M19 VB3 VB3 VSS VSS NMOS W=960n L=360n
M20 net1006 net1006 VDD VDD PMOS W=7.68u L=720n
M21 VB3 net1006 VDD VDD PMOS W=5.76u L=250n
M22 net21 net8 VOUT1 VDD PMOS W=960n L=500n
M23 VOUT1 net12 VDD VDD PMOS W=1.44u L=360n
M24 net12 VB4 VDD VDD PMOS W=7.68u L=360n
M25 net21 VB6 VSS VSS NMOS W=360n L=250n
M26 net12 VB5 net21 VSS NMOS W=5.76u L=720n
R0 net20 VSS 6.8k
R1 VOUT1 net20 2.7k
C0 net8 VSS 1p
C1 net12 VOUT1 20f
.end

* complex_rename_propagation_097
* source_path=corpus/db/complex/2494.sp
M0 net28 VREF1 net12 net22 PMOS W=2.88u L=360n
M1 net29 net38 net12 net22 PMOS W=2.88u L=130n
M2 net12 VB1 VIN1 VIN1 PMOS W=480n L=500n
M3 net16 VB2 net25 VIN1 PMOS W=360n L=180n
M4 net8 VB2 net24 VIN1 PMOS W=1.92u L=1u
M5 net25 net16 VIN1 VIN1 PMOS W=480n L=130n
M6 net24 net16 VIN1 VIN1 PMOS W=2.88u L=720n
M7 net29 net1001 VSS VSS NMOS W=2.88u L=1u
M8 net28 net1001 VSS VSS NMOS W=5.76u L=250n
M9 net16 net1003 net29 VSS NMOS W=1.44u L=130n
M10 net8 net1003 net28 VSS NMOS W=7.68u L=500n
M11 net1003 net1003 net1001 VSS NMOS W=720n L=180n
M12 net1001 net1001 VSS VSS NMOS W=3.84u L=180n
M13 net1003 net1006 VIN1 VIN1 PMOS W=7.68u L=180n
M14 net014 net014 VSS VSS NMOS W=2.88u L=500n
M15 net15 net014 VSS VSS NMOS W=7.68u L=360n
M16 net1006 VB3 net15 VSS NMOS W=1.44u L=250n
M17 VB3 VB3 VSS VSS NMOS W=1.44u L=180n
M18 net014 net1006 VIN1 VIN1 PMOS W=3.84u L=130n
M19 net1006 net1006 VIN1 VIN1 PMOS W=960n L=360n
M20 VB3 net1006 VIN1 VIN1 PMOS W=7.68u L=1u
M21 VOUT1 net36 VIN1 VIN1 PMOS W=720n L=360n
M22 net36 net34 VIN1 VIN1 PMOS W=960n L=1u
M23 net34 net34 VIN1 VIN1 PMOS W=7.68u L=360n
M24 net26 net26 VIN1 VIN1 PMOS W=1.44u L=720n
M25 net20 net20 VIN1 VIN1 PMOS W=1.92u L=720n
M26 net17 net20 VIN1 VIN1 PMOS W=2.88u L=360n
M27 net11 VB4 VIN1 VIN1 PMOS W=960n L=720n
M28 net36 net11 VSS VSS NMOS W=7.68u L=720n
M29 net34 net8 VSS VSS NMOS W=480n L=1u
M30 net25 VB5 VSS VSS NMOS W=960n L=720n
M31 net20 VB6 net25 VSS NMOS W=1.92u L=180n
M32 net26 net17 net25 VSS NMOS W=960n L=1u
M33 net17 net8 VSS VSS NMOS W=720n L=180n
M34 net11 net11 VSS VSS NMOS W=1.44u L=130n
M35 net11 net8 VSS VSS NMOS W=5.76u L=180n
C0 VOUT1 net38 2p
C1 VOUT1 net8 1p
C2 net8 net17 10p
R0 net38 VSS 680
R1 VOUT1 net38 15k
.end

* complex_rename_propagation_098
* source_path=corpus/db/complex/2410.sp
M0 net28 net9 net12 net22 PMOS W=960n L=130n
M1 net29 VREF1 net12 net22 PMOS W=1.92u L=130n
M2 net12 VB1 VDD VDD PMOS W=960n L=500n
M3 net16 VB3 net25 VDD PMOS W=1.92u L=500n
M4 net9 VB3 net24 VDD PMOS W=2.88u L=250n
M5 net25 net16 VDD VDD PMOS W=1.44u L=360n
M6 net24 net16 VDD VDD PMOS W=1.44u L=180n
M7 net29 VB2 VSS VSS NMOS W=360n L=250n
M8 net28 VB2 VSS VSS NMOS W=2.88u L=1u
M9 net16 net1003 net29 VSS NMOS W=960n L=720n
M10 net9 net1003 net28 VSS NMOS W=7.68u L=1u
M11 net9 net1003 VSS VSS NMOS W=1.92u L=720n
M12 net1003 net1003 net9 VSS NMOS W=1.44u L=250n
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=180n
R0 VB4 VSS 1.8k
M14 net1006 net12 VB4 VSS NMOS W=360n L=180n
M15 net12 VB4 VSS VSS NMOS W=5.76u L=180n
M16 net1006 net1006 VDD VDD PMOS W=1.92u L=180n
M17 net12 net1006 VDD VDD PMOS W=2.88u L=130n
M18 VOUT2 net12 VOUT1 VDD PMOS W=360n L=130n
M19 VOUT1 VOUT2 VIN1 VDD PMOS W=7.68u L=720n
M20 net25 net9 net28 VDD PMOS W=720n L=130n
M21 net28 VB6 VIN1 VDD PMOS W=480n L=180n
M22 net12 net12 net29 VDD PMOS W=480n L=360n
M23 net29 net9 VIN1 VDD PMOS W=3.84u L=250n
M24 VOUT2 net25 VSS VSS NMOS W=360n L=130n
M25 VOUT2 VB5 VSS VSS NMOS W=5.76u L=360n
M26 net25 net25 VSS VSS NMOS W=2.88u L=1u
M27 net12 VB5 VSS VSS NMOS W=360n L=130n
.end

* complex_rename_propagation_099
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=3.84u L=360n
M1 net3 net4 net5 gnd! NMOS W=7.68u L=130n
M2 net2 net6 net7 gnd! NMOS W=480n L=130n
M3 net5 net8 net7 gnd! NMOS W=1.44u L=250n
M4 net7 net9 gnd! gnd! NMOS W=1.92u L=720n
M5 net0 net10 net11 vdd PMOS W=480n L=130n
M6 net3 net12 net13 vdd PMOS W=1.44u L=130n
M7 net11 net14 vdd! vdd! PMOS W=480n L=360n
M8 net13 net14 vdd! vdd! PMOS W=960n L=500n
M9 net10 net15 vdd! vdd! PMOS W=480n L=250n
M10 net12 net15 vdd! vdd! PMOS W=5.76u L=180n
M11 net16 net17 gnd! gnd! NMOS W=720n L=500n
M12 net10 net11 net16 gnd! NMOS W=360n L=250n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=250n
M14 net4 net18 vdd! vdd! PMOS W=960n L=720n
M15 net1 net18 vdd! vdd! PMOS W=1.44u L=180n
M16 net19 net20 gnd! gnd! NMOS W=7.68u L=250n
M17 net4 net5 net19 gnd! NMOS W=960n L=500n
M18 net1 net2 net19 gnd! NMOS W=2.88u L=720n
M19 net14 net9 gnd! gnd! NMOS W=2.88u L=500n
M20 net9 net9 gnd! gnd! NMOS W=3.84u L=250n
M21 net14 net14 vdd! vdd! PMOS W=1.92u L=360n
M22 net9 net21 vdd! vdd! PMOS W=2.88u L=1u
M23 net22 net23 net24 gnd! NMOS W=1.92u L=250n
M24 net25 net26 net22 gnd! NMOS W=1.92u L=130n
M25 net23 net23 net22 gnd! NMOS W=360n L=360n
M26 net26 net26 net25 gnd! NMOS W=960n L=250n
M27 net24 net24 gnd! gnd! NMOS W=1.44u L=720n
M28 net21 net25 gnd! gnd! NMOS W=1.44u L=360n
M29 net23 net21 vdd! vdd! PMOS W=360n L=180n
M30 net26 net21 vdd! vdd! PMOS W=960n L=130n
M31 net24 net21 vdd! vdd! PMOS W=2.88u L=250n
M32 net21 net21 vdd! vdd! PMOS W=960n L=720n
.end

* complex_rename_propagation_100
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr5_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=720n L=250n
M1 net1 net2 gnd! gnd! NMOS W=7.68u L=720n
M2 net2 net2 gnd! gnd! NMOS W=7.68u L=180n
M3 net0 net3 vdd! vdd! PMOS W=720n L=130n
M4 net4 net3 vdd! vdd! PMOS W=3.84u L=500n
M5 net1 net5 net4 net6 PMOS W=360n L=500n
M6 net2 net7 net4 net6 PMOS W=2.88u L=1u
M7 net8 net8 gnd! gnd! NMOS W=720n L=500n
M8 net3 net9 gnd! gnd! NMOS W=480n L=250n
M9 net9 net9 gnd! gnd! NMOS W=7.68u L=1u
M10 net8 net3 vdd! vdd! PMOS W=720n L=130n
M11 net3 net3 vdd! vdd! PMOS W=960n L=180n
M12 net9 net10 vdd! vdd! PMOS W=1.92u L=720n
M13 net11 net11 gnd! gnd! NMOS W=3.84u L=250n
M14 net12 net11 gnd! gnd! NMOS W=1.44u L=250n
M15 net10 net13 net12 gnd! NMOS W=1.92u L=720n
M16 net13 net13 gnd! gnd! NMOS W=360n L=500n
M17 net11 net10 vdd! vdd! PMOS W=2.88u L=180n
M18 net10 net10 vdd! vdd! PMOS W=2.88u L=180n
M19 net13 net10 vdd! vdd! PMOS W=7.68u L=250n
.end
