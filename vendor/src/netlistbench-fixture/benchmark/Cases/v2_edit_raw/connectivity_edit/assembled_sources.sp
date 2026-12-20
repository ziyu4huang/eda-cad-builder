* simple_connectivity_edit_001
* source_path=corpus/db/simple/17.sp
R1 VOUT1 VSS 1.5k
R0 VDD net2 270
M1 net2 VIN1 VSS VSS NMOS W=3.84u L=130n
M0 VDD net2 VOUT1 VSS NMOS W=720n L=1u
.end

* simple_connectivity_edit_002
* source_path=corpus/db/simple/682.sp
M5 IB1 IB1 net02 VSS NMOS W=1.44u L=1u
M4 net02 net02 VSS VSS NMOS W=360n L=720n
M2 net014 VIN1 VSS VSS NMOS W=480n L=720n
M0 VOUT1 IB1 net014 VSS NMOS W=1.44u L=180n
M1 VOUT1 IB2 VDD VDD PMOS W=2.88u L=1u
M3 IB2 IB2 VDD VDD PMOS W=1.92u L=130n
.end

* simple_connectivity_edit_003
* source_path=corpus/db/simple/1083.sp
R0 VDD net30 560
R2 VIN1 VSS 6.8k
R1 VDD VOUT1 33k
M2 VOUT1 net30 VSS VSS NMOS W=7.68u L=130n
M1 VOUT1 VIN1 VSS VSS NMOS W=2.88u L=720n
M0 net30 VB1 VIN1 VSS NMOS W=7.68u L=500n
.end

* simple_connectivity_edit_004
* source_path=corpus/db/simple/108.sp
M4 net03 net03 VSS VSS NMOS W=1.92u L=360n
M3 net20 net03 VSS VSS NMOS W=960n L=180n
M5 IOUT1 VB1 net20 VSS NMOS W=1.44u L=1u
R0 VDD net03 33k
.end

* simple_connectivity_edit_005
* source_path=corpus/db/simple/249.sp
M0 VOUT1 net13 VSS VSS NMOS W=3.84u L=720n
R2 VIN1 net13 47k
R0 VDD VOUT1 270
R1 net13 VOUT1 10k
.end

* simple_connectivity_edit_006
* source_path=corpus/db/simple/635.sp
M6 VOUT1 net5 VSS VSS NMOS W=480n L=720n
M5 net5 IIN2 VSS VSS NMOS W=480n L=720n
M4 IIN2 IIN1 VSS VSS NMOS W=720n L=360n
M3 IIN1 IIN1 VSS VSS NMOS W=7.68u L=360n
M2 VOUT1 net5 VDD VDD PMOS W=480n L=360n
M1 net5 IB1 VDD VDD PMOS W=7.68u L=1u
M0 IB1 IB1 VDD VDD PMOS W=960n L=1u
.end

* simple_connectivity_edit_007
* source_path=corpus/db/simple/155.sp
M1 VOUT1 net10 VDD VDD PMOS W=5.76u L=130n
M0 net10 net10 VDD VDD PMOS W=720n L=180n
M3 VOUT1 VIN2 IB1 VSS NMOS W=360n L=720n
M2 net10 VIN1 IB1 VSS NMOS W=960n L=500n
R0 net10 IB1 390
.end

* simple_connectivity_edit_008
* source_path=corpus/db/simple/57.sp
M0 VOUT1 VIN1 VSS VSS NMOS W=2.88u L=360n
M1 VDD VIN1 VOUT1 VSS NMOS W=960n L=500n
.end

* simple_connectivity_edit_009
* source_path=corpus/db/simple/556.sp
M5 VOUT1 LOGICB1 IB1 VSS NMOS W=480n L=720n
M6 VOUT2 VB1 IB1 VSS NMOS W=3.84u L=500n
M0 VOUT1 LOGICA1 IB1 VSS NMOS W=480n L=360n
R0 VDD VOUT1 8.2k
R1 VDD VOUT2 8.2k
.end

* simple_connectivity_edit_010
* source_path=corpus/db/simple/187.sp
M3 IB2 net1 VDD VDD PMOS W=5.76u L=180n
M2 VOUT1 net1 VDD VDD PMOS W=960n L=500n
M4 IB1 IB1 VSS VSS NMOS W=2.88u L=1u
M1 VIN1 IB1 VSS VSS NMOS W=1.44u L=1u
M0 VOUT1 VB1 VIN1 VSS NMOS W=960n L=500n
C1 IB1 VSS 50f
C0 net1 VSS 5p
.end

* simple_connectivity_edit_011
* source_path=corpus/db/simple/41.sp
M1 IB1 VIN1 VDD VDD PMOS W=3.84u L=1u
M4 VOUT1 VB2 net07 VDD PMOS W=3.84u L=130n
M5 net07 VB3 VDD VDD PMOS W=720n L=360n
M2 VOUT1 VB1 IB1 VSS NMOS W=360n L=130n
.end

* simple_connectivity_edit_012
* source_path=corpus/db/simple/9.sp
M0 VOUT1 VB1 VDD VDD PMOS W=960n L=1u
M1 VOUT1 VIN1 VSS VSS NMOS W=5.76u L=500n
.end

* simple_connectivity_edit_013
* source_path=corpus/db/simple/240.sp
M2 IOUT1 net05 VSS VSS NMOS W=360n L=720n
M0 net05 VB1 IIN1 VSS NMOS W=3.84u L=720n
R1 net05 VDD 10k
.end

* simple_connectivity_edit_014
* source_path=corpus/db/simple/231.sp
R0 VOUT1 VDD 1k
C2 net08 VSS 10p
C1 VSS net08 100f
M0 VIN1 net08 VSS VSS NMOS W=1.44u L=720n
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=500n
.end

* simple_connectivity_edit_015
* source_path=corpus/db/simple/524.sp
C1 VDD net016 2p
C0 VDD net014 5p
M0 net016 net014 VSS VSS NMOS W=1.44u L=180n
M3 net014 net016 VSS VSS NMOS W=2.88u L=130n
R0 VDD net016 12k
R2 VDD net014 180
L0 VDD net016 33n
L2 VDD net014 10n
.end

* simple_connectivity_edit_016
* source_path=corpus/db/simple/408.sp
M1 net9 VIN2 IB1 VSS NMOS W=480n L=360n
M0 net10 VIN1 IB1 VSS NMOS W=720n L=360n
M4 net9 VB1 VDD VSS PMOS W=360n L=130n
M2 net10 VB1 VDD VSS PMOS W=7.68u L=360n
.end

* simple_connectivity_edit_017
* source_path=corpus/db/simple/22.sp
M1 VSS VIN1 VOUT1 VOUT1 PMOS W=3.84u L=130n
M0 VOUT1 VB1 VDD VDD PMOS W=7.68u L=360n
.end

* simple_connectivity_edit_018
* source_path=corpus/db/simple/148.sp
R0 VDD net30 220
M1 net26 net30 VSS VSS NMOS W=720n L=1u
M0 net30 net30 VSS VSS NMOS W=1.92u L=250n
M3 net30 net26 VDD VDD PMOS W=960n L=180n
M2 net26 net26 VDD VDD PMOS W=3.84u L=360n
.end

* simple_connectivity_edit_019
* source_path=corpus/db/simple/518.sp
R2 VDD VOUT1 150
R3 VDD VOUT2 33k
M3 VOUT1 VLO1 IB1 VSS NMOS W=3.84u L=130n
M5 VOUT2 VLO2 IB1 VSS NMOS W=7.68u L=1u
L2 VDD VOUT1 15n
L3 VDD VOUT2 10n
.end

* simple_connectivity_edit_020
* source_path=corpus/db/simple/50.sp
M1 VOUT1 VB2 VDD VDD PMOS W=2.88u L=500n
M0 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=500n
R0 VIN1 net3 82k
.end

* simple_connectivity_edit_021
* source_path=corpus/db/simple/463.sp
L0 VDD VOUT1 3.3n
C1 VIN1 VOUT1 200f
C0 VOUT1 VSS 200f
M0 VOUT1 VIN1 VSS VSS NMOS W=1.44u L=250n
.end

* simple_connectivity_edit_022
* source_path=corpus/db/simple/489.sp
M1 VOUT1 VIN1 VSS VSS NMOS W=720n L=720n
R1 VDD VOUT1 22k
R0 VIN1 VSS 6.8k
M2 VIN1 VB1 VOUT1 VDD PMOS W=2.88u L=500n
.end

* simple_connectivity_edit_023
* source_path=corpus/db/simple/1084.sp
M0 net20 VB1 VIN1 VSS NMOS W=1.44u L=130n
M1 VOUT1 VIN1 VSS VSS NMOS W=960n L=130n
R2 VIN1 VSS 2.7k
M3 VOUT1 net20 VDD VDD PMOS W=1.44u L=500n
M2 net20 net20 VDD VDD PMOS W=3.84u L=130n
.end

* simple_connectivity_edit_024
* source_path=corpus/db/simple/271.sp
C1 net5 VOUT1 10p
C0 VIN1 net5 50f
M0 VOUT1 net5 VSS VSS NMOS W=2.88u L=360n
R0 VDD VOUT1 120
.end

* simple_connectivity_edit_025
* source_path=corpus/db/simple/1081.sp
M1 net16 net6 net15 VSS NMOS W=1.44u L=250n
M0 VOUT1 VB1 net16 VSS NMOS W=5.76u L=500n
L4 VIN1 net6 1n
L3 net12 VSS 33n
L2 net15 net12 1n
L1 VDD VB1 22n
L0 VB1 VOUT1 6.8n
C0 net6 net12 10f
.end

* simple_connectivity_edit_026
* source_path=corpus/db/simple/668.sp
M2 VOUT1 VIN1 VSS VSS NMOS W=2.88u L=720n
M1 IB1 IB1 VDD VDD PMOS W=5.76u L=360n
M0 VOUT1 IB1 VDD VDD PMOS W=960n L=360n
.end

* simple_connectivity_edit_027
* source_path=corpus/db/simple/593.sp
C1 net7 net1 500f
C0 VSS IIN1 500f
M1 VOUT1 net1 IIN1 VDD PMOS W=7.68u L=360n
M0 VOUT1 net1 VSS VSS NMOS W=1.44u L=360n
R1 net1 VOUT1 220
R0 VIN1 net7 470
.end

* simple_connectivity_edit_028
* source_path=corpus/db/simple/680.sp
R0 VDD net7 560
M1 net5 net5 VSS VSS NMOS W=720n L=250n
M0 net7 VB1 net5 VSS NMOS W=5.76u L=360n
.end

* simple_connectivity_edit_029
* source_path=corpus/db/simple/163.sp
M1 VOUT2 VIN2 IB1 VSS NMOS W=2.88u L=360n
M0 VOUT1 VIN1 IB1 VSS NMOS W=480n L=500n
M2 VOUT1 IB2 VDD VDD PMOS W=3.84u L=360n
M3 VOUT2 IB2 VDD VDD PMOS W=960n L=1u
M4 IB2 IB2 VDD VDD PMOS W=5.76u L=180n
C1 VOUT1 VSS 20f
C0 VOUT2 VSS 100f
.end

* simple_connectivity_edit_030
* source_path=corpus/db/simple/236.sp
M1 VOUT1 VB1 IIN1 VSS NMOS W=1.44u L=360n
R0 VOUT1 VDD 2.7k
.end

* medium_connectivity_edit_031
* source_path=corpus/db/medium/2768.sp
M0 VOUT1 net17 VDD VDD PMOS W=2.88u L=180n
M1 net17 net17 VDD VDD PMOS W=360n L=500n
M2 net9 net12 net13 net22 PMOS W=5.76u L=360n
M3 net15 VSS net13 net22 PMOS W=2.88u L=720n
M4 net13 net1004 VDD VDD PMOS W=960n L=1u
M5 VOUT1 net9 VSS VSS NMOS W=7.68u L=500n
M6 net17 net15 VSS VSS NMOS W=480n L=250n
M7 net9 net9 VSS VSS NMOS W=1.92u L=1u
M8 net15 net15 VSS VSS NMOS W=1.92u L=250n
M9 net1004 VB1 VSS VSS NMOS W=1.44u L=360n
M10 VB1 VB1 VSS VSS NMOS W=1.44u L=250n
M11 net1004 net1004 VDD VDD PMOS W=3.84u L=360n
M12 VB1 net1006 VDD VDD PMOS W=7.68u L=360n
R0 VDD net6 100
R1 net1006 VSS 2.7k
M13 net1006 net1006 net6 VDD PMOS W=2.88u L=720n
M14 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=180n
M15 net11 VCLK2 net12 VSS NMOS W=480n L=720n
C0 net12 VOUT1 200f
C1 net11 VSS 100f
.end

* medium_connectivity_edit_032
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr14_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=2.88u L=180n
M1 net4 net5 net2 net3 PMOS W=960n L=500n
M2 net2 net6 vdd! vdd! PMOS W=360n L=500n
M3 net0 net7 gnd! gnd! NMOS W=720n L=250n
M4 net4 net7 gnd! gnd! NMOS W=960n L=250n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=250n
M6 net7 net8 vdd! vdd! PMOS W=1.44u L=1u
M7 net8 net9 gnd! gnd! NMOS W=3.84u L=720n
M8 net10 net9 gnd! gnd! NMOS W=1.44u L=130n
M9 net8 net8 vdd! vdd! PMOS W=720n L=360n
M10 net9 net8 vdd! vdd! PMOS W=2.88u L=180n
.end

* medium_connectivity_edit_033
* source_path=corpus/db/medium/634.sp
M19 net8 net8 VSS VSS NMOS W=360n L=1u
M18 net55 net8 VSS VSS NMOS W=7.68u L=360n
M17 net38 net16 VSS VSS NMOS W=5.76u L=500n
M16 net16 net16 VSS VSS NMOS W=2.88u L=720n
M13 net37 net32 VSS VSS NMOS W=1.92u L=360n
M12 VOUT1 net59 VSS VSS NMOS W=1.44u L=250n
M11 net59 net32 VSS VSS NMOS W=1.92u L=360n
M10 net55 VIN2 net37 VSS NMOS W=3.84u L=180n
M9 net38 VIN1 net37 VSS NMOS W=480n L=130n
M8 net32 net32 VSS VSS NMOS W=480n L=250n
M15 net8 VIN2 net52 net52 PMOS W=1.92u L=360n
M14 net16 VIN1 net52 net52 PMOS W=2.88u L=130n
M7 net59 net55 VDD VDD PMOS W=1.92u L=720n
M6 VOUT1 net59 VDD VDD PMOS W=1.44u L=1u
M5 net55 net55 VDD VDD PMOS W=2.88u L=720n
M4 net38 net55 VDD VDD PMOS W=7.68u L=360n
M3 net4 net4 VDD VDD PMOS W=1.92u L=180n
M2 net55 net38 VDD VDD PMOS W=7.68u L=180n
M1 net38 net38 VDD VDD PMOS W=7.68u L=360n
M0 net52 net4 VDD VDD PMOS W=7.68u L=360n
R0 net4 net32 10k
.end

* medium_connectivity_edit_034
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

* medium_connectivity_edit_035
* source_path=corpus/db/medium/953.sp
M3 VOUT1 net13 VDD VDD PMOS W=720n L=1u
M2 VOUT2 net13 VDD VDD PMOS W=1.44u L=1u
M1 net30 net30 VDD VDD PMOS W=960n L=360n
M0 net13 net13 VDD VDD PMOS W=1.44u L=130n
M10 IB1 net29 VSS VSS NMOS W=5.76u L=1u
M9 net15 net29 VSS VSS NMOS W=1.92u L=250n
M8 net26 net29 VSS VSS NMOS W=1.44u L=720n
M7 VOUT1 VIN2 net26 VSS NMOS W=480n L=720n
M6 VOUT2 VIN1 net26 VSS NMOS W=960n L=180n
M5 net30 net20 net15 VSS NMOS W=2.88u L=1u
M4 net13 VCM1 net15 VSS NMOS W=960n L=1u
R1 VOUT1 net20 390
R0 VOUT2 net20 1.8k
.end

* medium_connectivity_edit_036
* source_path=corpus/db/medium/1837.sp
M0 net9 net9 VSS VSS NMOS W=960n L=130n
M1 VOUT1 net9 VSS VSS NMOS W=5.76u L=130n
M2 net20 VIN1 net16 VSS NMOS W=1.92u L=720n
M3 net11 VIN2 net16 VSS NMOS W=7.68u L=130n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=250n
M5 net9 net11 VDD VDD PMOS W=1.92u L=720n
M6 VOUT1 net20 VDD VDD PMOS W=2.88u L=130n
M7 net20 net20 VDD VDD PMOS W=3.84u L=500n
M8 net11 net11 VDD VDD PMOS W=5.76u L=250n
M9 VB1 net1005 VSS VSS NMOS W=720n L=500n
M10 net1005 net1005 VSS VSS NMOS W=7.68u L=130n
M11 VB1 VB1 VDD VDD PMOS W=3.84u L=500n
M12 net1005 net1006 VDD VDD PMOS W=1.92u L=250n
R0 VDD net6 1.2k
R1 net1006 VSS 39k
M13 net1006 net1006 net6 VDD PMOS W=480n L=720n
.end

* medium_connectivity_edit_037
* source_path=corpus/db/medium/2732.sp
M0 VOUT1 net17 VDD VDD PMOS W=7.68u L=720n
M1 net17 net17 VDD VDD PMOS W=3.84u L=1u
M2 net9 net12 net13 net22 PMOS W=360n L=360n
M3 net15 VSS net13 net22 PMOS W=7.68u L=180n
M4 net13 net1004 VDD VDD PMOS W=360n L=360n
M5 VOUT1 net9 VSS VSS NMOS W=7.68u L=1u
M6 net17 net15 VSS VSS NMOS W=720n L=1u
M7 net9 net9 VSS VSS NMOS W=5.76u L=130n
M8 net15 net15 VSS VSS NMOS W=360n L=360n
M9 VB1 VB1 VSS VSS NMOS W=1.92u L=250n
M10 net1004 net1007 VSS VSS NMOS W=480n L=360n
M11 VB1 net1004 VDD VDD PMOS W=2.88u L=1u
M12 net1004 net1004 VDD VDD PMOS W=480n L=720n
R0 VDD net1007 18k
M13 net9 net1007 VSS VSS NMOS W=960n L=130n
M14 net1007 net1007 VSS VSS NMOS W=360n L=250n
M15 net9 net9 VDD VDD PMOS W=960n L=180n
M16 net1007 net9 VDD VDD PMOS W=480n L=130n
M17 VIN1 VCLK1 net11 VSS NMOS W=480n L=130n
M18 net11 VCLK2 net12 VSS NMOS W=7.68u L=500n
C0 net12 VOUT1 20f
C1 net11 VSS 20f
.end

* medium_connectivity_edit_038
* source_path=corpus/db/medium/2808.sp
M0 VOUT1 VSS net16 VSS NMOS W=360n L=500n
M1 net1004 net12 net16 VSS NMOS W=1.92u L=720n
M2 net16 net1005 VSS VSS NMOS W=480n L=130n
M3 VOUT1 net1004 VDD VDD PMOS W=1.44u L=1u
M4 net1004 net1004 VDD VDD PMOS W=960n L=360n
M5 net1004 net1005 VSS VSS NMOS W=7.68u L=1u
M6 net1005 net1005 VSS VSS NMOS W=1.44u L=130n
M7 neta net1007 VSS VSS NMOS W=480n L=1u
M8 net1004 net1004 VDD VDD PMOS W=7.68u L=130n
M9 net1005 neta VDD VDD PMOS W=5.76u L=1u
M10 neta neta VDD VDD PMOS W=480n L=180n
R0 net1007 VSS 15k
M11 VB1 net12 net1007 VSS NMOS W=720n L=360n
M12 net12 net1007 VSS VSS NMOS W=720n L=1u
M13 VB1 VB1 VDD VDD PMOS W=480n L=180n
M14 net12 VB1 VDD VDD PMOS W=7.68u L=1u
M15 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=720n
M16 net11 VCLK2 net12 VSS NMOS W=960n L=130n
C0 net12 VOUT1 50f
C1 net11 VSS 500f
.end

* medium_connectivity_edit_039
* source_path=corpus/db/medium/2143.sp
M0 VOUT1 net12 VSS VSS NMOS W=1.44u L=1u
M1 net12 net12 VSS VSS NMOS W=480n L=1u
M2 VOUT1 VIN2 net10 net14 PMOS W=480n L=360n
M3 net12 VIN1 net10 net14 PMOS W=720n L=180n
M4 net10 net1004 VDD VDD PMOS W=3.84u L=1u
M5 net1004 net1007 VSS VSS NMOS W=7.68u L=500n
M6 net1004 net1004 VDD VDD PMOS W=360n L=500n
M7 VB1 VB1 VDD VDD PMOS W=1.44u L=180n
M8 net1007 VB1 VDD VDD PMOS W=360n L=500n
R0 net15 VSS 120
M9 net1007 net1007 VSS VSS NMOS W=5.76u L=130n
M10 VB1 net1007 net15 VSS NMOS W=5.76u L=250n
.end

* medium_connectivity_edit_040
* source_path=corpus/db/medium/361.sp
M3 net028 net02 VDD VDD PMOS W=960n L=500n
M2 net018 net08 VDD VDD PMOS W=1.92u L=130n
M1 net02 net02 net028 VDD PMOS W=720n L=250n
M0 net08 net02 net018 VDD PMOS W=3.84u L=180n
M9 net029 net08 VDD VDD PMOS W=5.76u L=500n
M6 IOUT1 net02 net030 VDD PMOS W=2.88u L=720n
M7 IOUT2 net02 net029 VDD PMOS W=1.92u L=360n
M8 net030 net08 VDD VDD PMOS W=720n L=720n
R1 net08 VSS 390
R0 net02 VSS 2.2k
.end

* medium_connectivity_edit_041
* source_path=corpus/db/medium/2964.sp
M0 VOUT1 net1005 VSS VSS NMOS W=5.76u L=130n
M1 net011 VSS net16 VSS NMOS W=7.68u L=250n
M2 net07 net12 net16 VSS NMOS W=5.76u L=250n
M3 net16 net1005 VSS VSS NMOS W=960n L=1u
M4 net011 net07 VDD VDD PMOS W=7.68u L=500n
M5 net07 net07 VDD VDD PMOS W=1.92u L=360n
M6 VOUT1 net011 VDD VDD PMOS W=480n L=250n
C0 VOUT1 net011 200f
M7 VB1 net1005 VSS VSS NMOS W=7.68u L=500n
M8 net1005 net1005 VSS VSS NMOS W=1.92u L=130n
M9 VB1 VB1 VDD VDD PMOS W=3.84u L=360n
M10 net1005 net1006 VDD VDD PMOS W=1.44u L=720n
M11 net1006 VB2 VSS VSS NMOS W=7.68u L=1u
M12 net010 VB2 VSS VSS NMOS W=1.92u L=1u
M13 net1006 net1006 VDD VDD PMOS W=720n L=1u
M14 VB2 net1006 VDD VDD PMOS W=1.92u L=180n
R0 VB2 net010 180
M15 VIN1 VCLK1 net11 VSS NMOS W=360n L=360n
M16 net11 VCLK2 net12 VSS NMOS W=1.92u L=500n
C1 net12 VOUT1 2p
C2 net11 VSS 20f
.end

* medium_connectivity_edit_042
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=1.44u L=180n
M1 net1 net0 gnd! gnd! NMOS W=360n L=500n
M2 net2 net3 net4 gnd! NMOS W=2.88u L=1u
M3 net5 net6 net4 gnd! NMOS W=720n L=180n
M4 net4 net7 gnd! gnd! NMOS W=1.44u L=130n
M5 net0 net5 vdd! vdd! PMOS W=360n L=360n
M6 net1 net2 vdd! vdd! PMOS W=360n L=130n
M7 net2 net2 vdd! vdd! PMOS W=2.88u L=180n
M8 net5 net5 vdd! vdd! PMOS W=1.92u L=250n
M9 net8 net7 gnd! gnd! NMOS W=5.76u L=500n
M10 net7 net7 gnd! gnd! NMOS W=720n L=130n
M11 net8 net8 vdd! vdd! PMOS W=720n L=500n
M12 net7 net9 vdd! vdd! PMOS W=5.76u L=1u
M13 net9 net10 gnd! gnd! NMOS W=1.44u L=180n
M14 net11 net10 gnd! gnd! NMOS W=1.92u L=360n
M15 net9 net9 vdd! vdd! PMOS W=2.88u L=180n
M16 net10 net9 vdd! vdd! PMOS W=960n L=500n
.end

* medium_connectivity_edit_043
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr7_1_flat.sp
M0 net0 net1 net2 net3 PMOS W=7.68u L=720n
M1 net4 net5 net2 net3 PMOS W=360n L=250n
M2 net2 net6 vdd! vdd! PMOS W=7.68u L=130n
M3 net0 net7 gnd! gnd! NMOS W=960n L=720n
M4 net4 net7 gnd! gnd! NMOS W=1.92u L=500n
M5 net6 net8 gnd! gnd! NMOS W=5.76u L=500n
M6 net6 net6 vdd! vdd! PMOS W=480n L=130n
M7 net9 net8 gnd! gnd! NMOS W=1.44u L=360n
M8 net8 net8 gnd! gnd! NMOS W=360n L=1u
.end

* medium_connectivity_edit_044
* source_path=corpus/db/medium/2738.sp
M0 VOUT1 net17 VDD VDD PMOS W=7.68u L=720n
M1 net17 net17 VDD VDD PMOS W=1.44u L=250n
M2 net9 net12 net13 net22 PMOS W=7.68u L=180n
M3 net15 VSS net13 net22 PMOS W=3.84u L=360n
M4 net13 net1004 VDD VDD PMOS W=7.68u L=1u
M5 VOUT1 net9 VSS VSS NMOS W=3.84u L=720n
M6 net17 net15 VSS VSS NMOS W=3.84u L=500n
M7 net9 net9 VSS VSS NMOS W=3.84u L=1u
M8 net15 net15 VSS VSS NMOS W=2.88u L=180n
M9 VB1 VB1 VSS VSS NMOS W=7.68u L=180n
M10 net1004 net1007 VSS VSS NMOS W=1.92u L=1u
M11 VB1 net1004 VDD VDD PMOS W=2.88u L=130n
M12 net1004 net1004 VDD VDD PMOS W=720n L=1u
M13 VB2 VB2 VDD VDD PMOS W=960n L=360n
M14 net1007 VB2 VDD VDD PMOS W=480n L=180n
R0 net15 VSS 390
M15 net1007 net1007 VSS VSS NMOS W=2.88u L=360n
M16 VB2 net1007 net15 VSS NMOS W=480n L=250n
M17 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=250n
M18 net11 VCLK2 net12 VSS NMOS W=1.44u L=130n
C0 net12 VOUT1 200f
C1 net11 VSS 5p
.end

* medium_connectivity_edit_045
* source_path=corpus/db/medium/1848.sp
M0 VOUT1 net17 VDD VDD PMOS W=2.88u L=500n
M1 net17 net17 VDD VDD PMOS W=720n L=250n
M2 net9 VIN2 net13 net22 PMOS W=960n L=720n
M3 net15 VIN1 net13 net22 PMOS W=1.44u L=130n
M4 net13 net1004 VDD VDD PMOS W=3.84u L=360n
M5 VOUT1 net9 VSS VSS NMOS W=720n L=360n
M6 net17 net15 VSS VSS NMOS W=960n L=1u
M7 net9 net9 VSS VSS NMOS W=480n L=180n
M8 net15 net15 VSS VSS NMOS W=360n L=1u
M9 VB1 VB1 VSS VSS NMOS W=5.76u L=500n
M10 net1004 net1007 VSS VSS NMOS W=2.88u L=250n
M11 VB1 net1004 VDD VDD PMOS W=720n L=180n
M12 net1004 net1004 VDD VDD PMOS W=960n L=360n
R0 VDD net1007 82k
M13 net9 net1007 VSS VSS NMOS W=5.76u L=1u
M14 net1007 net1007 VSS VSS NMOS W=7.68u L=360n
M15 net9 net9 VDD VDD PMOS W=480n L=360n
M16 net1007 net9 VDD VDD PMOS W=480n L=130n
.end

* medium_connectivity_edit_046
* source_path=corpus/db/medium/1381.sp
M0 net27 net12 VSS VSS NMOS W=3.84u L=360n
M1 net21 net12 VSS VSS NMOS W=360n L=500n
M2 net12 net1003 net27 VSS NMOS W=720n L=720n
M3 net20 net1003 net21 VSS NMOS W=1.92u L=360n
M4 net32 net20 net10 VSS NMOS W=960n L=250n
M5 net26 net13 net10 VSS NMOS W=2.88u L=1u
M6 net10 VB2 VSS VSS NMOS W=720n L=130n
M7 net12 VB3 net26 VDD PMOS W=3.84u L=130n
M8 net20 VB3 net32 VDD PMOS W=1.92u L=360n
M9 net32 VB1 VDD VDD PMOS W=7.68u L=360n
M10 net26 VB1 VDD VDD PMOS W=360n L=250n
M11 net9 net1003 VSS VSS NMOS W=1.92u L=250n
M12 net1003 net1003 net9 VSS NMOS W=3.84u L=130n
M13 net1003 net1006 VDD VDD PMOS W=720n L=500n
M14 net1006 VB4 VSS VSS NMOS W=720n L=1u
M15 VB4 VB4 VSS VSS NMOS W=1.92u L=1u
M16 net1006 net1006 VDD VDD PMOS W=1.44u L=130n
M17 VB4 net1006 VDD VDD PMOS W=960n L=360n
C0 VOUT1 VSS 20f
C1 VIN1 VSS 500f
M18 net13 net20 VOUT1 VOUT1 PMOS W=1.92u L=130n
M19 net10 VCONT1 VIN1 VIN1 PMOS W=720n L=1u
M20 net13 VCONT3 VSS VSS NMOS W=720n L=250n
M21 net10 VCONT2 VSS VSS NMOS W=480n L=720n
L0 net10 net13 33n
.end

* medium_connectivity_edit_047
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=130n
M1 net1 net2 gnd! gnd! NMOS W=3.84u L=720n
M2 net2 net2 gnd! gnd! NMOS W=360n L=720n
M3 net0 net3 vdd! vdd! PMOS W=360n L=500n
M4 net4 net3 vdd! vdd! PMOS W=360n L=1u
M5 net1 net5 net4 net6 PMOS W=960n L=500n
M6 net2 net7 net4 net6 PMOS W=2.88u L=720n
M7 net8 net8 gnd! gnd! NMOS W=2.88u L=1u
M8 net3 net9 gnd! gnd! NMOS W=5.76u L=180n
M9 net9 net9 gnd! gnd! NMOS W=480n L=500n
M10 net8 net3 vdd! vdd! PMOS W=3.84u L=500n
M11 net3 net3 vdd! vdd! PMOS W=1.44u L=180n
M12 net9 net10 vdd! vdd! PMOS W=720n L=1u
M13 net10 net11 net12 gnd! NMOS W=480n L=500n
M14 net11 net12 gnd! gnd! NMOS W=1.92u L=250n
M15 net10 net10 vdd! vdd! PMOS W=360n L=130n
M16 net11 net10 vdd! vdd! PMOS W=480n L=180n
.end

* medium_connectivity_edit_048
* source_path=corpus/db/medium/3419.sp
M0 VOUT1 net23 net11 net18 PMOS W=720n L=360n
M1 net13 VSS net11 net18 PMOS W=5.76u L=1u
M2 net11 net1004 VDD VDD PMOS W=480n L=180n
M3 VOUT1 net17 net20 VSS NMOS W=1.92u L=500n
M4 net13 net17 net19 VSS NMOS W=3.84u L=360n
M5 net20 net13 VSS VSS NMOS W=360n L=250n
M6 net19 net13 VSS VSS NMOS W=480n L=130n
M7 net1004 VB1 VSS VSS NMOS W=7.68u L=500n
M8 VB1 VB1 VSS VSS NMOS W=720n L=360n
M9 neta net1007 VSS VSS NMOS W=7.68u L=360n
M10 net1004 net1004 VDD VDD PMOS W=480n L=360n
M11 VB1 neta VDD VDD PMOS W=1.44u L=180n
M12 neta neta VDD VDD PMOS W=1.92u L=180n
M13 VB2 net1007 VSS VSS NMOS W=720n L=720n
M14 net1007 net1007 VSS VSS NMOS W=5.76u L=180n
M15 VB2 VB2 VDD VDD PMOS W=360n L=130n
M16 net1007 VB2 VDD VDD PMOS W=1.92u L=360n
M17 VIN1 VCLK1 net21 VSS NMOS W=480n L=180n
M18 net22 VCLK2 net23 VSS NMOS W=7.68u L=720n
M19 net22 VCLK1 VSS VSS NMOS W=360n L=250n
M20 net21 VCLK2 VSS VSS NMOS W=1.92u L=250n
C0 net23 VOUT1 10f
C1 net22 net21 2p
.end

* medium_connectivity_edit_049
* source_path=corpus/db/medium/2880.sp
M0 VOUT1 VSS net13 VSS NMOS W=360n L=500n
M1 net11 net12 net13 VSS NMOS W=480n L=1u
M2 net13 net1005 VSS VSS NMOS W=1.92u L=500n
M3 net11 net18 net19 VDD PMOS W=2.88u L=180n
M4 VOUT1 net18 net20 VDD PMOS W=720n L=1u
M5 net20 net11 VDD VDD PMOS W=720n L=500n
M6 net19 net11 VDD VDD PMOS W=7.68u L=130n
M7 net1005 net1005 VSS VSS NMOS W=960n L=1u
M8 VB1 net6 VSS VSS NMOS W=3.84u L=180n
M9 net6 net6 VSS VSS NMOS W=360n L=180n
M10 net1005 VB1 VDD VDD PMOS W=5.76u L=720n
M11 VB1 VB1 VDD VDD PMOS W=7.68u L=500n
M12 net6 net1006 VDD VDD PMOS W=720n L=500n
M13 net1006 VB3 VB2 VSS NMOS W=1.44u L=360n
M14 VB3 VB2 VSS VSS NMOS W=360n L=130n
M15 VB2 net15 VSS VSS NMOS W=2.88u L=180n
M16 net15 net15 VSS VSS NMOS W=1.44u L=180n
M17 net1006 net1006 VDD VDD PMOS W=1.44u L=500n
M18 VB3 net1006 VDD VDD PMOS W=5.76u L=180n
M19 net15 net1006 VDD VDD PMOS W=360n L=500n
M20 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=180n
M21 net11 VCLK2 net12 VSS NMOS W=480n L=130n
C0 net12 VOUT1 50f
C1 net11 VSS 5p
.end

* medium_connectivity_edit_050
* source_path=corpus/db/medium/2210.sp
M0 net27 net12 VSS VSS NMOS W=720n L=250n
M1 net21 net12 VSS VSS NMOS W=960n L=250n
M2 net12 net1003 net27 VSS NMOS W=1.44u L=130n
M3 net10 net1003 net21 VSS NMOS W=1.92u L=720n
M4 net32 VREF1 net10 VSS NMOS W=480n L=250n
M5 net26 net7 net10 VSS NMOS W=960n L=130n
M6 net10 VB2 VSS VSS NMOS W=1.92u L=720n
M7 net12 VB3 net26 VDD PMOS W=480n L=250n
M8 net10 VB3 net32 VDD PMOS W=5.76u L=720n
M9 net32 VB1 VDD VDD PMOS W=2.88u L=250n
M10 net26 VB1 VDD VDD PMOS W=720n L=1u
M11 net9 net1003 VSS VSS NMOS W=960n L=180n
M12 net1003 net1003 net9 VSS NMOS W=720n L=500n
M13 net1003 net1006 VDD VDD PMOS W=720n L=500n
R0 net1006 VSS 120
M14 net1006 net1006 VDD VDD PMOS W=7.68u L=360n
M15 VIN1 net10 VOUT1 VOUT1 NMOS W=1.92u L=500n
R1 net11 VSS 820
R2 net7 VSS 180
R3 VOUT1 net7 3.3k
C0 VOUT1 net11 100f
.end

* medium_connectivity_edit_051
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

* medium_connectivity_edit_052
* source_path=corpus/db/medium/2256.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=720n
M1 net10 net9 VSS VSS NMOS W=1.44u L=360n
M2 net20 VREF1 net16 VSS NMOS W=960n L=360n
M3 net11 net7 net16 VSS NMOS W=960n L=720n
M4 net16 net1005 VSS VSS NMOS W=720n L=250n
M5 net9 net11 VDD VDD PMOS W=1.92u L=1u
M6 net10 net20 VDD VDD PMOS W=480n L=720n
M7 net20 net20 VDD VDD PMOS W=5.76u L=500n
M8 net11 net11 VDD VDD PMOS W=2.88u L=360n
M9 VB1 net1005 VSS VSS NMOS W=5.76u L=250n
M10 net1005 net1005 VSS VSS NMOS W=960n L=720n
M11 neta net1007 VSS VSS NMOS W=3.84u L=720n
M12 VB1 VB1 VDD VDD PMOS W=2.88u L=1u
M13 net1005 neta VDD VDD PMOS W=2.88u L=720n
M14 neta neta VDD VDD PMOS W=360n L=180n
M15 net1007 net1007 VSS VSS NMOS W=480n L=250n
M16 net10 net1007 VSS VSS NMOS W=1.92u L=130n
M17 net1007 net10 VDD VDD PMOS W=1.92u L=250n
R0 VDD net1007 470
R1 VDD net10 1k
M18 VIN1 net10 VOUT1 VOUT1 NMOS W=5.76u L=1u
R2 net11 VSS 10k
R3 net7 VSS 390
R4 VOUT1 net7 2.7k
C0 VOUT1 net11 50f
.end

* medium_connectivity_edit_053
* source_path=corpus/db/medium/2026.sp
M0 VOUT1 VIN2 net11 net18 PMOS W=480n L=1u
M1 net13 VIN1 net11 net18 PMOS W=3.84u L=360n
M2 net11 net1004 VDD VDD PMOS W=480n L=500n
M3 VOUT1 net17 net20 VSS NMOS W=3.84u L=1u
M4 net13 net17 net19 VSS NMOS W=2.88u L=130n
M5 net20 net13 VSS VSS NMOS W=480n L=720n
M6 net19 net13 VSS VSS NMOS W=7.68u L=180n
M7 VB1 VB1 VSS VSS NMOS W=7.68u L=180n
M8 net1004 net6 VSS VSS NMOS W=960n L=1u
M9 net6 net6 VSS VSS NMOS W=480n L=360n
M10 VB1 net1004 VDD VDD PMOS W=5.76u L=360n
M11 net1004 net1004 VDD VDD PMOS W=480n L=1u
M12 net6 net1006 VDD VDD PMOS W=360n L=1u
R0 net1006 VSS 8.2k
M13 net1006 net1006 VDD VDD PMOS W=960n L=250n
.end

* medium_connectivity_edit_054
* source_path=corpus/db/medium/3152.sp
M0 net16 net20 VDD VDD PMOS W=480n L=720n
M1 net12 net20 VDD VDD PMOS W=7.68u L=250n
M2 net9 net12 VDD VDD PMOS W=480n L=360n
M3 VOUT1 net16 VDD VDD PMOS W=3.84u L=130n
M4 net9 net9 VSS VSS NMOS W=3.84u L=1u
M5 net16 VSS net15 VSS NMOS W=2.88u L=360n
M6 net12 net12 net15 VSS NMOS W=720n L=250n
M7 net15 net1005 VSS VSS NMOS W=1.92u L=180n
M8 VOUT1 net9 VSS VSS NMOS W=960n L=130n
M9 VB1 net1005 VSS VSS NMOS W=960n L=1u
M10 net1005 net1005 VSS VSS NMOS W=5.76u L=130n
M11 VB1 VB1 VDD VDD PMOS W=360n L=360n
M12 net1005 net1006 VDD VDD PMOS W=1.44u L=130n
M13 net014 net014 VSS VSS NMOS W=360n L=130n
M14 net15 net014 VSS VSS NMOS W=3.84u L=720n
M15 net1006 VB2 net15 VSS NMOS W=2.88u L=360n
M16 VB2 VB2 VSS VSS NMOS W=960n L=1u
M17 net014 net1006 VDD VDD PMOS W=1.44u L=250n
M18 net1006 net1006 VDD VDD PMOS W=1.92u L=720n
M19 VB2 net1006 VDD VDD PMOS W=7.68u L=360n
M20 VIN1 VCLK1 net11 VSS NMOS W=480n L=500n
M21 net11 VCLK2 net12 VSS NMOS W=720n L=130n
C0 net12 VOUT1 20f
C1 net11 VSS 1p
.end

* medium_connectivity_edit_055
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pmos_l1_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=360n L=720n
M1 net2 net1 vdd! vdd! PMOS W=2.88u L=250n
M2 net3 net2 vdd! vdd! PMOS W=2.88u L=180n
M3 net4 net0 vdd! vdd! PMOS W=1.92u L=250n
M4 net3 net3 gnd! gnd! NMOS W=5.76u L=720n
M5 net0 net5 net6 gnd! NMOS W=5.76u L=500n
M6 net2 net7 net6 gnd! NMOS W=7.68u L=1u
M7 net6 net8 gnd! gnd! NMOS W=960n L=1u
M8 net4 net3 gnd! gnd! NMOS W=480n L=360n
M9 net9 net8 gnd! gnd! NMOS W=5.76u L=180n
M10 net8 net8 gnd! gnd! NMOS W=1.44u L=250n
M11 net9 net9 vdd! vdd! PMOS W=2.88u L=130n
M12 net8 net10 vdd! vdd! PMOS W=2.88u L=180n
M13 net10 net10 vdd! vdd! PMOS W=480n L=1u
.end

* medium_connectivity_edit_056
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_npmos_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=960n L=500n
M1 net2 net3 net4 gnd! NMOS W=7.68u L=360n
M2 net5 net6 net4 gnd! NMOS W=7.68u L=180n
M3 net4 net1 gnd! gnd! NMOS W=2.88u L=1u
M4 net2 net5 vdd! vdd! PMOS W=3.84u L=250n
M5 net5 net5 vdd! vdd! PMOS W=1.44u L=1u
M6 net0 net2 vdd! vdd! PMOS W=960n L=500n
M7 net7 net1 gnd! gnd! NMOS W=960n L=250n
M8 net1 net1 gnd! gnd! NMOS W=720n L=720n
M9 net8 net9 gnd! gnd! NMOS W=1.92u L=720n
M10 net7 net7 vdd! vdd! PMOS W=960n L=1u
M11 net1 net8 vdd! vdd! PMOS W=1.44u L=130n
M12 net8 net8 vdd! vdd! PMOS W=2.88u L=720n
M13 net10 net9 gnd! gnd! NMOS W=1.44u L=250n
M14 net9 net9 gnd! gnd! NMOS W=7.68u L=130n
M15 net10 net10 vdd! vdd! PMOS W=1.92u L=360n
M16 net9 net10 vdd! vdd! PMOS W=1.92u L=130n
.end

* medium_connectivity_edit_057
* source_path=corpus/db/medium/1448.sp
M0 net9 net9 VSS VSS NMOS W=5.76u L=360n
M1 net20 net9 VSS VSS NMOS W=480n L=1u
M2 net20 net20 net16 VSS NMOS W=480n L=500n
M3 net11 net13 net16 VSS NMOS W=1.92u L=130n
M4 net16 net1005 VSS VSS NMOS W=480n L=180n
M5 net9 net11 VDD VDD PMOS W=720n L=720n
M6 net20 net20 VDD VDD PMOS W=360n L=360n
M7 net20 net20 VDD VDD PMOS W=960n L=250n
M8 net11 net11 VDD VDD PMOS W=1.92u L=500n
M9 net1005 net1005 VSS VSS NMOS W=360n L=720n
M10 VB1 net6 VSS VSS NMOS W=1.44u L=130n
M11 net6 net6 VSS VSS NMOS W=7.68u L=180n
M12 net1005 VB1 VDD VDD PMOS W=7.68u L=1u
M13 VB1 VB1 VDD VDD PMOS W=5.76u L=250n
M14 net6 net1006 VDD VDD PMOS W=480n L=720n
M15 net1006 VB2 VSS VSS NMOS W=1.44u L=500n
M16 VB2 VB2 VSS VSS NMOS W=480n L=250n
M17 net1006 net1006 VDD VDD PMOS W=1.44u L=180n
M18 VB2 net1006 VDD VDD PMOS W=1.92u L=250n
C0 VOUT1 VSS 500f
C1 VIN1 VSS 500f
M19 net13 net20 VOUT1 VOUT1 PMOS W=480n L=180n
M20 net10 VCONT1 VIN1 VIN1 PMOS W=3.84u L=500n
M21 net13 VCONT3 VSS VSS NMOS W=2.88u L=500n
M22 net10 VCONT2 VSS VSS NMOS W=2.88u L=500n
L0 net10 net13 2n
.end

* medium_connectivity_edit_058
* source_path=corpus/db/medium/3348.sp
M0 VOUT1 VSS net16 VSS NMOS W=1.44u L=360n
M1 net1004 net23 net16 VSS NMOS W=360n L=500n
M2 net16 net1005 VSS VSS NMOS W=960n L=180n
M3 VOUT1 net1004 VDD VDD PMOS W=5.76u L=130n
M4 net1004 net1004 VDD VDD PMOS W=3.84u L=1u
M5 net1005 net1005 VSS VSS NMOS W=7.68u L=250n
M6 net1004 net6 VSS VSS NMOS W=480n L=720n
M7 net6 net6 VSS VSS NMOS W=720n L=1u
M8 net1005 net1004 VDD VDD PMOS W=1.92u L=250n
M9 net1004 net1004 VDD VDD PMOS W=3.84u L=720n
M10 net6 net1006 VDD VDD PMOS W=360n L=180n
M11 net1006 VB1 VSS VSS NMOS W=3.84u L=1u
M12 VB1 VB1 VSS VSS NMOS W=5.76u L=500n
M13 net1006 net1006 VDD VDD PMOS W=1.44u L=180n
M14 VB1 net1006 VDD VDD PMOS W=2.88u L=720n
M15 VIN1 VCLK1 net21 VSS NMOS W=360n L=360n
M16 net22 VCLK2 net23 VSS NMOS W=480n L=130n
M17 net22 VCLK1 VSS VSS NMOS W=720n L=250n
M18 net21 VCLK2 VSS VSS NMOS W=960n L=130n
C0 net23 VOUT1 5p
C1 net22 net21 50f
.end

* medium_connectivity_edit_059
* source_path=corpus/db/medium/566.sp
M4 net5 VCLK1 net6 VDD PMOS W=720n L=720n
M6 LOGICQ1 net6 VDD VDD PMOS W=960n L=720n
M3 net6 net3 VDD VDD PMOS W=3.84u L=720n
M0 net3 LOGICD1 VDD VDD PMOS W=7.68u L=360n
M7 LOGICQ1 net5 VSS VSS NMOS W=5.76u L=250n
M5 net5 net2 VSS VSS NMOS W=720n L=250n
M2 net2 LOGICD1 VSS VSS NMOS W=360n L=720n
M1 net3 VCLK1 net2 VSS NMOS W=3.84u L=360n
C0 LOGICQ1 VSS 20f
.end

* medium_connectivity_edit_060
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

* medium_connectivity_edit_061
* source_path=corpus/db/medium/2148.sp
M0 VOUT1 net12 VSS VSS NMOS W=7.68u L=250n
M1 net12 net12 VSS VSS NMOS W=360n L=180n
M2 VOUT1 VIN2 net10 net14 PMOS W=7.68u L=500n
M3 net12 VIN1 net10 net14 PMOS W=5.76u L=130n
M4 net10 net1004 VDD VDD PMOS W=2.88u L=360n
M5 net1004 VB1 VSS VSS NMOS W=2.88u L=1u
M6 VB1 VB1 VSS VSS NMOS W=3.84u L=180n
M7 net1004 net1004 VDD VDD PMOS W=5.76u L=250n
M8 VB1 net1006 VDD VDD PMOS W=7.68u L=250n
M9 net1006 VB2 VSS VSS NMOS W=5.76u L=500n
M10 VB2 VB2 VSS VSS NMOS W=960n L=250n
M11 net1006 net1006 VDD VDD PMOS W=2.88u L=360n
M12 VB2 net1006 VDD VDD PMOS W=1.44u L=250n
.end

* medium_connectivity_edit_062
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=2.88u L=720n
M1 net2 net1 vdd! vdd! PMOS W=480n L=130n
M2 net3 net2 vdd! vdd! PMOS W=960n L=180n
M3 net4 net0 vdd! vdd! PMOS W=7.68u L=360n
M4 net3 net3 gnd! gnd! NMOS W=1.92u L=1u
M5 net0 net5 net6 gnd! NMOS W=2.88u L=1u
M6 net2 net7 net6 gnd! NMOS W=1.44u L=180n
M7 net6 net8 gnd! gnd! NMOS W=360n L=180n
M8 net4 net3 gnd! gnd! NMOS W=3.84u L=1u
M9 net8 net8 gnd! gnd! NMOS W=5.76u L=1u
M10 net9 net10 gnd! gnd! NMOS W=480n L=180n
M11 net10 net10 gnd! gnd! NMOS W=2.88u L=180n
M12 net8 net9 vdd! vdd! PMOS W=1.44u L=180n
M13 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M14 net10 net11 vdd! vdd! PMOS W=480n L=1u
M15 net11 net12 gnd! gnd! NMOS W=960n L=1u
M16 net12 net12 gnd! gnd! NMOS W=360n L=250n
M17 net11 net11 vdd! vdd! PMOS W=720n L=1u
M18 net12 net11 vdd! vdd! PMOS W=1.92u L=500n
.end

* medium_connectivity_edit_063
* source_path=corpus/db/medium/1807.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=130n
M1 VOUT1 net9 VSS VSS NMOS W=2.88u L=720n
M2 net20 VIN1 net16 VSS NMOS W=360n L=360n
M3 net11 VIN2 net16 VSS NMOS W=480n L=130n
M4 net16 net1005 VSS VSS NMOS W=5.76u L=720n
M5 net9 net11 VDD VDD PMOS W=360n L=180n
M6 VOUT1 net20 VDD VDD PMOS W=360n L=180n
M7 net20 net20 VDD VDD PMOS W=2.88u L=360n
M8 net11 net11 VDD VDD PMOS W=480n L=180n
M9 net1005 net1005 VSS VSS NMOS W=720n L=360n
M10 net1005 net1006 VDD VDD PMOS W=1.44u L=250n
M11 net1006 VB1 VSS VSS NMOS W=360n L=1u
M12 VB1 VB1 VSS VSS NMOS W=480n L=500n
M13 net1006 net1006 VDD VDD PMOS W=960n L=360n
M14 VB1 net1006 VDD VDD PMOS W=720n L=720n
.end

* medium_connectivity_edit_064
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=720n
M1 net2 net1 vdd! vdd! PMOS W=3.84u L=130n
M2 net3 net4 gnd! gnd! NMOS W=480n L=130n
M3 net0 net5 net3 gnd! NMOS W=360n L=1u
M4 net2 net6 net3 gnd! NMOS W=3.84u L=1u
M5 net4 net4 gnd! gnd! NMOS W=720n L=1u
M6 net4 net7 vdd! vdd! PMOS W=1.92u L=180n
M7 net7 net7 vdd! vdd! PMOS W=1.92u L=180n
.end

* medium_connectivity_edit_065
* source_path=corpus/db/medium/1949.sp
M0 VOUT1 VIN1 net13 VSS NMOS W=7.68u L=360n
M1 net11 VIN2 net13 VSS NMOS W=1.92u L=1u
M2 net13 net1005 VSS VSS NMOS W=960n L=500n
M3 net11 net18 net19 VDD PMOS W=3.84u L=1u
M4 VOUT1 net18 net20 VDD PMOS W=360n L=130n
M5 net20 net11 VDD VDD PMOS W=3.84u L=720n
M6 net19 net11 VDD VDD PMOS W=1.92u L=1u
M7 net1005 net1005 VSS VSS NMOS W=2.88u L=360n
M8 VB1 net1007 VSS VSS NMOS W=480n L=180n
M9 net1005 VB1 VDD VDD PMOS W=2.88u L=130n
M10 VB1 VB1 VDD VDD PMOS W=7.68u L=130n
M11 VB2 net1007 VSS VSS NMOS W=2.88u L=500n
M12 net1007 net1007 VSS VSS NMOS W=3.84u L=250n
M13 VB2 VB2 VDD VDD PMOS W=1.44u L=180n
M14 net1007 VB2 VDD VDD PMOS W=7.68u L=500n
.end

* medium_connectivity_edit_066
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_nmos_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.44u L=1u
M1 net2 net3 net4 gnd! NMOS W=1.92u L=720n
M2 net5 net6 net4 gnd! NMOS W=3.84u L=1u
M3 net4 net1 gnd! gnd! NMOS W=720n L=360n
M4 net2 net5 vdd! vdd! PMOS W=960n L=360n
M5 net5 net5 vdd! vdd! PMOS W=1.92u L=1u
M6 net0 net2 vdd! vdd! PMOS W=360n L=130n
M7 net1 net1 gnd! gnd! NMOS W=2.88u L=180n
M8 net1 net7 vdd! vdd! PMOS W=1.92u L=1u
M9 net7 net8 gnd! gnd! NMOS W=7.68u L=1u
M10 net8 net8 gnd! gnd! NMOS W=7.68u L=360n
M11 net7 net7 vdd! vdd! PMOS W=2.88u L=360n
M12 net8 net7 vdd! vdd! PMOS W=7.68u L=500n
.end

* medium_connectivity_edit_067
* source_path=corpus/db/medium/align_single_ended_cascode_pmos_LG_load_biasn_cr2_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=7.68u L=180n
M1 net4 net5 net2 net3 PMOS W=360n L=250n
M2 net2 net6 vdd! vdd! PMOS W=360n L=360n
M3 net7 net8 net9 vdd! PMOS W=960n L=180n
M4 net10 net8 net11 vdd! PMOS W=360n L=720n
M5 net9 net7 vdd! vdd! PMOS W=720n L=720n
M6 net11 net7 vdd! vdd! PMOS W=2.88u L=180n
M7 net4 net12 gnd! gnd! NMOS W=960n L=130n
M8 net0 net12 gnd! gnd! NMOS W=960n L=1u
M9 net7 net13 net4 gnd! NMOS W=1.92u L=500n
M10 net10 net13 net0 gnd! NMOS W=720n L=720n
M11 net12 net12 net14 gnd! NMOS W=7.68u L=130n
M12 net14 net14 gnd! gnd! NMOS W=480n L=250n
M13 net12 net13 vdd! vdd! PMOS W=7.68u L=720n
M14 net14 net15 net16 gnd! NMOS W=7.68u L=720n
M15 net15 net16 gnd! gnd! NMOS W=720n L=500n
M16 net14 net14 vdd! vdd! PMOS W=2.88u L=500n
M17 net15 net14 vdd! vdd! PMOS W=3.84u L=500n
.end

* medium_connectivity_edit_068
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=720n
M1 net1 net1 vdd! vdd! PMOS W=360n L=130n
M2 net2 net3 net4 net5 PMOS W=480n L=500n
M3 net6 net7 net4 net5 PMOS W=480n L=250n
M4 net4 net8 vdd! vdd! PMOS W=1.44u L=360n
M5 net0 net2 gnd! gnd! NMOS W=5.76u L=500n
M6 net1 net6 gnd! gnd! NMOS W=5.76u L=360n
M7 net2 net2 gnd! gnd! NMOS W=2.88u L=1u
M8 net6 net6 gnd! gnd! NMOS W=7.68u L=250n
M9 net9 net9 gnd! gnd! NMOS W=480n L=180n
M10 net8 net10 gnd! gnd! NMOS W=960n L=250n
M11 net10 net10 gnd! gnd! NMOS W=5.76u L=130n
M12 net9 net8 vdd! vdd! PMOS W=2.88u L=180n
M13 net8 net8 vdd! vdd! PMOS W=720n L=180n
M14 net10 net11 vdd! vdd! PMOS W=3.84u L=250n
M15 net11 net11 vdd! vdd! PMOS W=360n L=500n
.end

* medium_connectivity_edit_069
* source_path=corpus/db/medium/3148.sp
M0 net16 net20 VDD VDD PMOS W=720n L=720n
M1 net12 net20 VDD VDD PMOS W=360n L=360n
M2 net9 net12 VDD VDD PMOS W=360n L=500n
M3 VOUT1 net16 VDD VDD PMOS W=480n L=250n
M4 net9 net9 VSS VSS NMOS W=1.92u L=1u
M5 net16 VSS net15 VSS NMOS W=720n L=130n
M6 net12 net12 net15 VSS NMOS W=5.76u L=1u
M7 net15 net1005 VSS VSS NMOS W=720n L=720n
M8 VOUT1 net9 VSS VSS NMOS W=360n L=1u
M9 VB1 net1005 VSS VSS NMOS W=1.44u L=180n
M10 net1005 net1005 VSS VSS NMOS W=7.68u L=500n
M11 VB1 VB1 VDD VDD PMOS W=720n L=250n
M12 net1005 net1006 VDD VDD PMOS W=3.84u L=1u
R0 VDD net6 3.3k
R1 net1006 VSS 15k
M13 net1006 net1006 net6 VDD PMOS W=5.76u L=130n
M14 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=360n
M15 net11 VCLK2 net12 VSS NMOS W=2.88u L=180n
C0 net12 VOUT1 20f
C1 net11 VSS 100f
.end

* medium_connectivity_edit_070
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr13_1_flat.sp
M0 net0 net1 net2 net3 PMOS W=480n L=250n
M1 net4 net5 net2 net3 PMOS W=7.68u L=1u
M2 net2 net6 vdd! vdd! PMOS W=3.84u L=360n
M3 net0 net7 net8 gnd! NMOS W=7.68u L=720n
M4 net4 net7 net9 gnd! NMOS W=360n L=500n
M5 net8 net4 gnd! gnd! NMOS W=5.76u L=130n
M6 net9 net4 gnd! gnd! NMOS W=960n L=500n
M7 net6 net10 gnd! gnd! NMOS W=7.68u L=360n
M8 net10 net10 gnd! gnd! NMOS W=360n L=180n
M9 net6 net6 vdd! vdd! PMOS W=5.76u L=250n
M10 net10 net11 vdd! vdd! PMOS W=3.84u L=720n
M11 net11 net12 gnd! gnd! NMOS W=720n L=360n
M12 net12 net12 gnd! gnd! NMOS W=7.68u L=250n
M13 net11 net11 vdd! vdd! PMOS W=2.88u L=130n
M14 net12 net11 vdd! vdd! PMOS W=360n L=250n
.end

* medium_connectivity_edit_071
* source_path=corpus/db/medium/2162.sp
M0 VOUT1 net12 VSS VSS NMOS W=360n L=130n
M1 net12 net12 VSS VSS NMOS W=1.44u L=1u
M2 VOUT1 VIN2 net10 net14 PMOS W=960n L=250n
M3 net12 VIN1 net10 net14 PMOS W=480n L=180n
M4 net10 net1004 VDD VDD PMOS W=2.88u L=250n
M5 VB1 VB1 VSS VSS NMOS W=3.84u L=130n
M6 net1004 net6 VSS VSS NMOS W=720n L=1u
M7 net6 net6 VSS VSS NMOS W=960n L=250n
M8 VB1 net1004 VDD VDD PMOS W=1.44u L=130n
M9 net1004 net1004 VDD VDD PMOS W=480n L=180n
M10 net6 net1006 VDD VDD PMOS W=720n L=250n
R0 VB2 VSS 1.8k
M11 net1006 net12 VB2 VSS NMOS W=1.44u L=720n
M12 net12 VB2 VSS VSS NMOS W=2.88u L=360n
M13 net1006 net1006 VDD VDD PMOS W=3.84u L=180n
M14 net12 net1006 VDD VDD PMOS W=360n L=130n
.end

* medium_connectivity_edit_072
* source_path=corpus/db/medium/2872.sp
M0 VOUT1 VSS net13 VSS NMOS W=7.68u L=500n
M1 net11 net12 net13 VSS NMOS W=5.76u L=130n
M2 net13 net1005 VSS VSS NMOS W=7.68u L=130n
M3 net11 net18 net19 VDD PMOS W=2.88u L=360n
M4 VOUT1 net18 net20 VDD PMOS W=3.84u L=130n
M5 net20 net11 VDD VDD PMOS W=1.92u L=500n
M6 net19 net11 VDD VDD PMOS W=1.44u L=360n
M7 net1005 net1005 VSS VSS NMOS W=720n L=360n
M8 VB1 net6 VSS VSS NMOS W=1.44u L=720n
M9 net6 net6 VSS VSS NMOS W=5.76u L=180n
M10 net1005 VB1 VDD VDD PMOS W=720n L=500n
M11 VB1 VB1 VDD VDD PMOS W=5.76u L=1u
M12 net6 net1006 VDD VDD PMOS W=480n L=130n
M13 net1006 VB2 VSS VSS NMOS W=960n L=180n
M14 VB2 VB2 VSS VSS NMOS W=720n L=500n
M15 net1006 net1006 VDD VDD PMOS W=1.44u L=130n
M16 VB2 net1006 VDD VDD PMOS W=3.84u L=250n
M17 VIN1 VCLK1 net11 VSS NMOS W=720n L=250n
M18 net11 VCLK2 net12 VSS NMOS W=1.92u L=250n
C0 net12 VOUT1 1p
C1 net11 VSS 200f
.end

* medium_connectivity_edit_073
* source_path=corpus/db/medium/2945.sp
M0 VOUT1 net1005 VSS VSS NMOS W=360n L=360n
M1 net011 VSS net16 VSS NMOS W=5.76u L=250n
M2 net07 net12 net16 VSS NMOS W=1.92u L=250n
M3 net16 net1005 VSS VSS NMOS W=360n L=720n
M4 net011 net07 VDD VDD PMOS W=1.92u L=180n
M5 net07 net07 VDD VDD PMOS W=480n L=250n
M6 VOUT1 net011 VDD VDD PMOS W=3.84u L=1u
C0 VOUT1 net011 500f
M7 net1005 net1005 VSS VSS NMOS W=3.84u L=500n
M8 VB1 net1007 VSS VSS NMOS W=480n L=720n
M9 net1005 VB1 VDD VDD PMOS W=1.92u L=180n
M10 VB1 VB1 VDD VDD PMOS W=1.44u L=130n
R0 VDD net1007 68k
M11 net1007 net1007 VSS VSS NMOS W=5.76u L=720n
M12 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=1u
M13 net11 VCLK2 net12 VSS NMOS W=5.76u L=1u
C1 net12 VOUT1 10p
C2 net11 VSS 1p
.end

* medium_connectivity_edit_074
* source_path=corpus/db/medium/597.sp
M14 VBB3 net045 IB4 IB4 PMOS W=7.68u L=360n
M13 VBB4 net039 IB4 IB4 PMOS W=720n L=250n
M3 VBB1 net044 IB3 IB3 PMOS W=360n L=500n
M2 VBB2 net038 IB3 IB3 PMOS W=1.92u L=180n
M10 VSS net60 IB2 IB2 PMOS W=960n L=720n
M8 net60 net74 IB1 IB1 PMOS W=2.88u L=180n
R12 VBB3 VSS 82k
R11 VBB4 VSS 1k
R8 net74 net86 220
R7 net74 net60 820
R6 VIN1 net87 1.5k
R1 VBB1 VSS 1.2k
R2 net06 VB1 15k
R0 VBB2 VSS 3.3k
C3 net86 IB2 5p
C2 VSS IB1 200f
C1 net87 net74 500f
C0 IB2 net06 10f
M12 net039 VLO3 net06 VSS NMOS W=720n L=360n
M11 net045 VLO4 net06 VSS NMOS W=480n L=250n
M9 net60 net74 VSS VSS NMOS W=5.76u L=1u
M0 net038 VLO1 net06 VSS NMOS W=3.84u L=180n
M1 net044 VLO2 net06 VSS NMOS W=480n L=250n
.end

* medium_connectivity_edit_075
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.44u L=1u
M1 net1 net1 gnd! gnd! NMOS W=480n L=1u
M2 net0 net2 net3 net4 PMOS W=5.76u L=720n
M3 net1 net5 net3 net4 PMOS W=1.92u L=720n
M4 net3 net6 vdd! vdd! PMOS W=360n L=500n
M5 net6 net7 gnd! gnd! NMOS W=960n L=360n
M6 net7 net7 gnd! gnd! NMOS W=2.88u L=720n
M7 net6 net6 vdd! vdd! PMOS W=2.88u L=250n
M8 net7 net8 vdd! vdd! PMOS W=5.76u L=130n
M9 net8 net9 net10 gnd! NMOS W=2.88u L=500n
M10 net9 net10 gnd! gnd! NMOS W=3.84u L=130n
M11 net10 net11 gnd! gnd! NMOS W=1.92u L=360n
M12 net11 net11 gnd! gnd! NMOS W=1.92u L=1u
M13 net8 net8 vdd! vdd! PMOS W=5.76u L=1u
M14 net9 net8 vdd! vdd! PMOS W=1.92u L=130n
M15 net11 net8 vdd! vdd! PMOS W=1.92u L=360n
.end

* medium_connectivity_edit_076
* source_path=corpus/db/medium/2242.sp
M0 net9 net9 VSS VSS NMOS W=1.92u L=250n
M1 net10 net9 VSS VSS NMOS W=3.84u L=360n
M2 net20 VREF1 net16 VSS NMOS W=960n L=720n
M3 net11 net7 net16 VSS NMOS W=360n L=130n
M4 net16 net1005 VSS VSS NMOS W=480n L=130n
M5 net9 net11 VDD VDD PMOS W=360n L=1u
M6 net10 net20 VDD VDD PMOS W=960n L=1u
M7 net20 net20 VDD VDD PMOS W=7.68u L=180n
M8 net11 net11 VDD VDD PMOS W=1.44u L=720n
M9 net1005 net1005 VSS VSS NMOS W=5.76u L=720n
M10 net1005 net1006 VDD VDD PMOS W=7.68u L=360n
M11 net014 net014 VSS VSS NMOS W=5.76u L=180n
M12 net15 net014 VSS VSS NMOS W=2.88u L=500n
M13 net1006 VB1 net15 VSS NMOS W=480n L=720n
M14 VB1 VB1 VSS VSS NMOS W=960n L=360n
M15 net014 net1006 VDD VDD PMOS W=5.76u L=1u
M16 net1006 net1006 VDD VDD PMOS W=480n L=180n
M17 VB1 net1006 VDD VDD PMOS W=480n L=720n
M18 VIN1 net10 VOUT1 VOUT1 NMOS W=960n L=720n
R0 net11 VSS 330
R1 net7 VSS 330
R2 VOUT1 net7 270
C0 VOUT1 net11 20f
.end

* medium_connectivity_edit_077
* source_path=corpus/db/medium/2952.sp
M0 VOUT1 net1005 VSS VSS NMOS W=7.68u L=360n
M1 net011 VSS net16 VSS NMOS W=1.92u L=360n
M2 net07 net12 net16 VSS NMOS W=1.92u L=180n
M3 net16 net1005 VSS VSS NMOS W=3.84u L=500n
M4 net011 net07 VDD VDD PMOS W=1.44u L=360n
M5 net07 net07 VDD VDD PMOS W=3.84u L=130n
M6 VOUT1 net011 VDD VDD PMOS W=360n L=500n
C0 VOUT1 net011 20f
M7 VB1 net1005 VSS VSS NMOS W=1.44u L=250n
M8 net1005 net1005 VSS VSS NMOS W=3.84u L=180n
M9 neta net1007 VSS VSS NMOS W=960n L=180n
M10 VB1 VB1 VDD VDD PMOS W=360n L=1u
M11 net1005 neta VDD VDD PMOS W=2.88u L=500n
M12 neta neta VDD VDD PMOS W=720n L=1u
R0 VDD net1007 1.8k
M13 net9 net1007 VSS VSS NMOS W=720n L=180n
M14 net1007 net1007 VSS VSS NMOS W=7.68u L=1u
M15 net9 net9 VDD VDD PMOS W=3.84u L=250n
M16 net1007 net9 VDD VDD PMOS W=1.44u L=500n
M17 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=180n
M18 net11 VCLK2 net12 VSS NMOS W=2.88u L=180n
C1 net12 VOUT1 2p
C2 net11 VSS 20f
.end

* medium_connectivity_edit_078
* source_path=corpus/db/medium/3429.sp
M0 VOUT1 net23 net11 net18 PMOS W=1.92u L=130n
M1 net13 VSS net11 net18 PMOS W=480n L=360n
M2 net11 net1004 VDD VDD PMOS W=1.44u L=1u
M3 VOUT1 net17 net20 VSS NMOS W=360n L=720n
M4 net13 net17 net19 VSS NMOS W=3.84u L=500n
M5 net20 net13 VSS VSS NMOS W=720n L=1u
M6 net19 net13 VSS VSS NMOS W=2.88u L=720n
M7 net1004 net1007 VSS VSS NMOS W=7.68u L=1u
M8 net1004 net1004 VDD VDD PMOS W=3.84u L=720n
M9 net1007 net1007 VSS VSS NMOS W=3.84u L=500n
M10 net10 net1007 VSS VSS NMOS W=5.76u L=360n
M11 net1007 net10 VDD VDD PMOS W=5.76u L=720n
R0 VDD net1007 5.6k
R1 VDD net10 100
M12 VIN1 VCLK1 net21 VSS NMOS W=360n L=500n
M13 net22 VCLK2 net23 VSS NMOS W=720n L=720n
M14 net22 VCLK1 VSS VSS NMOS W=1.44u L=180n
M15 net21 VCLK2 VSS VSS NMOS W=360n L=360n
C0 net23 VOUT1 5p
C1 net22 net21 5p
.end

* medium_connectivity_edit_079
* source_path=corpus/db/medium/2767.sp
M0 VOUT1 net17 VDD VDD PMOS W=480n L=720n
M1 net17 net17 VDD VDD PMOS W=1.44u L=1u
M2 net9 net12 net13 net22 PMOS W=2.88u L=180n
M3 net15 VSS net13 net22 PMOS W=1.44u L=180n
M4 net13 net1004 VDD VDD PMOS W=480n L=1u
M5 VOUT1 net9 VSS VSS NMOS W=480n L=130n
M6 net17 net15 VSS VSS NMOS W=1.44u L=720n
M7 net9 net9 VSS VSS NMOS W=720n L=250n
M8 net15 net15 VSS VSS NMOS W=7.68u L=250n
M9 net1004 VB1 VSS VSS NMOS W=3.84u L=130n
M10 VB1 VB1 VSS VSS NMOS W=1.44u L=500n
M11 net1004 net1004 VDD VDD PMOS W=480n L=130n
M12 VB1 net1006 VDD VDD PMOS W=1.44u L=250n
R0 net1006 VSS 8.2k
M13 net1006 net1006 VDD VDD PMOS W=360n L=720n
M14 VIN1 VCLK1 net11 VSS NMOS W=1.92u L=250n
M15 net11 VCLK2 net12 VSS NMOS W=5.76u L=130n
C0 net12 VOUT1 200f
C1 net11 VSS 500f
.end

* medium_connectivity_edit_080
* source_path=corpus/db/medium/3195.sp
M0 net28 net23 net12 net22 PMOS W=960n L=250n
M1 net29 VSS net12 net22 PMOS W=960n L=720n
M2 net12 VB1 VDD VDD PMOS W=1.44u L=130n
M3 net16 VB2 net25 VDD PMOS W=1.44u L=1u
M4 VOUT1 VB2 net24 VDD PMOS W=720n L=130n
M5 net25 net16 VDD VDD PMOS W=5.76u L=180n
M6 net24 net16 VDD VDD PMOS W=1.44u L=130n
M7 net29 net1001 VSS VSS NMOS W=5.76u L=130n
M8 net28 net1001 VSS VSS NMOS W=720n L=720n
M9 net16 net1003 net29 VSS NMOS W=1.44u L=720n
M10 VOUT1 net1003 net28 VSS NMOS W=3.84u L=720n
M11 net1003 net1003 net1001 VSS NMOS W=480n L=1u
M12 net1001 net1001 VSS VSS NMOS W=7.68u L=720n
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=360n
M14 net1006 VB3 VSS VSS NMOS W=960n L=360n
M15 net010 VB3 VSS VSS NMOS W=1.44u L=130n
M16 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M17 VB3 net1006 VDD VDD PMOS W=720n L=130n
R0 VB3 net010 100k
M18 VIN1 VCLK1 net21 VSS NMOS W=360n L=250n
M19 net22 VCLK2 net23 VSS NMOS W=480n L=1u
M20 net22 VCLK1 VSS VSS NMOS W=960n L=250n
M21 net21 VCLK2 VSS VSS NMOS W=720n L=180n
C0 net23 VOUT1 500f
C1 net22 net21 2p
.end

* complex_connectivity_edit_081
* source_path=corpus/db/complex/align_single_ended_cascode_pmos_LG_load_biasn_LV_cr5_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=960n L=720n
M1 net4 net5 net2 net3 PMOS W=2.88u L=720n
M2 net2 net6 vdd! vdd! PMOS W=1.92u L=500n
M3 net7 net8 net9 vdd! PMOS W=5.76u L=1u
M4 net10 net8 net11 vdd! PMOS W=5.76u L=360n
M5 net9 net7 vdd! vdd! PMOS W=3.84u L=720n
M6 net11 net7 vdd! vdd! PMOS W=480n L=130n
M7 net4 net12 gnd! gnd! NMOS W=5.76u L=500n
M8 net0 net12 gnd! gnd! NMOS W=480n L=1u
M9 net7 net13 net4 gnd! NMOS W=960n L=130n
M10 net10 net13 net0 gnd! NMOS W=960n L=250n
M11 net14 net15 gnd! gnd! NMOS W=960n L=250n
M12 net15 net15 net14 gnd! NMOS W=720n L=180n
M13 net15 net13 vdd! vdd! PMOS W=3.84u L=250n
M14 net16 net16 gnd! gnd! NMOS W=720n L=360n
M15 net17 net16 gnd! gnd! NMOS W=5.76u L=130n
M16 net15 net18 net17 gnd! NMOS W=5.76u L=720n
M17 net18 net18 gnd! gnd! NMOS W=1.92u L=130n
M18 net16 net15 vdd! vdd! PMOS W=1.92u L=500n
M19 net15 net15 vdd! vdd! PMOS W=360n L=1u
M20 net18 net15 vdd! vdd! PMOS W=720n L=360n
.end

* complex_connectivity_edit_082
* source_path=corpus/db/complex/1233.sp
M0 net28 net35 net12 net22 PMOS W=7.68u L=720n
M1 net29 VREF1 net12 net22 PMOS W=1.44u L=1u
M2 net12 VB1 VDD VDD PMOS W=7.68u L=720n
M3 net16 VB2 net25 VDD PMOS W=1.92u L=500n
M4 net38 VB2 net24 VDD PMOS W=5.76u L=130n
M5 net25 net16 VDD VDD PMOS W=1.92u L=360n
M6 net24 net16 VDD VDD PMOS W=1.44u L=500n
M7 net29 net1001 VSS VSS NMOS W=360n L=250n
M8 net28 net1001 VSS VSS NMOS W=480n L=360n
M9 net16 net1003 net29 VSS NMOS W=360n L=1u
M10 net38 net1003 net28 VSS NMOS W=1.44u L=720n
M11 net1003 net1003 net1001 VSS NMOS W=720n L=180n
M12 net1001 net1001 VSS VSS NMOS W=3.84u L=250n
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=130n
M14 net023 net024 VB3 VSS NMOS W=360n L=130n
M15 net025 net010 net023 VSS NMOS W=1.92u L=180n
M16 net024 net024 net023 VSS NMOS W=5.76u L=180n
M17 net010 net010 net025 VSS NMOS W=3.84u L=130n
M18 VB3 VB3 VSS VSS NMOS W=720n L=250n
M19 net1006 net025 VSS VSS NMOS W=7.68u L=250n
M20 net024 net1006 VDD VDD PMOS W=7.68u L=130n
M21 net010 net1006 VDD VDD PMOS W=480n L=130n
M22 VB3 net1006 VDD VDD PMOS W=1.92u L=500n
M23 net1006 net1006 VDD VDD PMOS W=480n L=180n
M24 net33 net18 net014 net014 PMOS W=3.84u L=500n
M25 net18 net18 net014 net014 PMOS W=2.88u L=720n
M26 net27 net38 net014 net014 PMOS W=2.88u L=360n
M27 net20 VCONT5 VOUT1 VOUT1 PMOS W=960n L=720n
M28 net15 VCONT3 VIN1 VIN1 PMOS W=1.92u L=720n
M29 net33 VCONT2 VIN1 VIN1 PMOS W=480n L=500n
M30 net014 VCONT1 VIN1 VIN1 PMOS W=480n L=1u
C0 VOUT1 VSS 50f
C1 VOUT1 net36 100f
C2 net33 net15 10f
L0 net33 net20 1n
M31 net27 VB4 VSS VSS NMOS W=7.68u L=500n
M32 net18 net27 VSS VSS NMOS W=1.44u L=250n
M33 net27 net27 VSS VSS NMOS W=3.84u L=1u
M34 net20 VCONT4 VSS VSS NMOS W=7.68u L=360n
R0 net35 VSS 4.7k
R1 VOUT1 net35 8.2k
D0 net36 net15 DIODE
.end

* complex_connectivity_edit_083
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

* complex_connectivity_edit_084
* source_path=corpus/db/complex/1435.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=720n
M1 net20 net9 VSS VSS NMOS W=2.88u L=1u
M2 net20 net20 net16 VSS NMOS W=960n L=360n
M3 net11 net13 net16 VSS NMOS W=3.84u L=720n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=500n
M5 net9 net11 VDD VDD PMOS W=7.68u L=180n
M6 net20 net20 VDD VDD PMOS W=480n L=130n
M7 net20 net20 VDD VDD PMOS W=360n L=360n
M8 net11 net11 VDD VDD PMOS W=2.88u L=180n
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=250n
M10 net1005 net1005 VSS VSS NMOS W=1.44u L=180n
M11 neta net1007 VSS VSS NMOS W=720n L=500n
M12 VB1 VB1 VDD VDD PMOS W=1.44u L=130n
M13 net1005 neta VDD VDD PMOS W=5.76u L=130n
M14 neta neta VDD VDD PMOS W=960n L=250n
M15 net023 net024 net1007 VSS NMOS W=5.76u L=1u
M16 net025 net010 net023 VSS NMOS W=1.92u L=500n
M17 net024 net024 net023 VSS NMOS W=7.68u L=180n
M18 net010 net010 net025 VSS NMOS W=360n L=1u
M19 net1007 net1007 VSS VSS NMOS W=720n L=250n
M20 VB2 net025 VSS VSS NMOS W=720n L=250n
M21 net024 VB2 VDD VDD PMOS W=480n L=360n
M22 net010 VB2 VDD VDD PMOS W=1.92u L=500n
M23 net1007 VB2 VDD VDD PMOS W=7.68u L=500n
M24 VB2 VB2 VDD VDD PMOS W=960n L=360n
C0 VOUT1 VSS 200f
C1 VIN1 VSS 10p
M25 net13 net20 VOUT1 VOUT1 PMOS W=3.84u L=1u
M26 net10 VCONT1 VIN1 VIN1 PMOS W=1.92u L=1u
M27 net13 VCONT3 VSS VSS NMOS W=5.76u L=720n
M28 net10 VCONT2 VSS VSS NMOS W=720n L=720n
L0 net10 net13 2n
.end

* complex_connectivity_edit_085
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

* complex_connectivity_edit_086
* source_path=corpus/db/complex/align_single_ended_miller_compensated_LG_npmos_cr5_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=3.84u L=1u
M1 net2 net3 net4 gnd! NMOS W=3.84u L=360n
M2 net5 net6 net4 gnd! NMOS W=480n L=720n
M3 net4 net1 gnd! gnd! NMOS W=3.84u L=500n
M4 net2 net5 vdd! vdd! PMOS W=3.84u L=360n
M5 net5 net5 vdd! vdd! PMOS W=3.84u L=500n
M6 net0 net2 vdd! vdd! PMOS W=480n L=360n
M7 net7 net1 gnd! gnd! NMOS W=2.88u L=250n
M8 net1 net1 gnd! gnd! NMOS W=360n L=180n
M9 net8 net9 gnd! gnd! NMOS W=2.88u L=250n
M10 net7 net7 vdd! vdd! PMOS W=1.92u L=130n
M11 net1 net8 vdd! vdd! PMOS W=7.68u L=130n
M12 net8 net8 vdd! vdd! PMOS W=7.68u L=250n
M13 net10 net10 gnd! gnd! NMOS W=3.84u L=180n
M14 net11 net10 gnd! gnd! NMOS W=3.84u L=250n
M15 net12 net9 net11 gnd! NMOS W=720n L=360n
M16 net9 net9 gnd! gnd! NMOS W=3.84u L=130n
M17 net10 net12 vdd! vdd! PMOS W=360n L=720n
M18 net12 net12 vdd! vdd! PMOS W=1.92u L=180n
M19 net9 net12 vdd! vdd! PMOS W=5.76u L=500n
.end

* complex_connectivity_edit_087
* source_path=corpus/db/complex/2513.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=130n
M1 net8 net9 VSS VSS NMOS W=3.84u L=130n
M2 net20 net38 net16 VSS NMOS W=1.44u L=1u
M3 net11 VREF1 net16 VSS NMOS W=1.44u L=720n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=500n
M5 net9 net11 VIN1 VIN1 PMOS W=720n L=1u
M6 net8 net20 VIN1 VIN1 PMOS W=360n L=180n
M7 net20 net20 VIN1 VIN1 PMOS W=3.84u L=1u
M8 net11 net11 VIN1 VIN1 PMOS W=3.84u L=500n
M9 net1005 net1005 VSS VSS NMOS W=720n L=180n
M10 net1005 net1006 VIN1 VIN1 PMOS W=2.88u L=180n
M11 net1006 VB2 VB1 VSS NMOS W=1.44u L=720n
M12 VB2 VB1 VSS VSS NMOS W=1.92u L=1u
M13 VB1 net15 VSS VSS NMOS W=720n L=180n
M14 net15 net15 VSS VSS NMOS W=360n L=720n
M15 net1006 net1006 VIN1 VIN1 PMOS W=5.76u L=250n
M16 VB2 net1006 VIN1 VIN1 PMOS W=720n L=130n
M17 net15 net1006 VIN1 VIN1 PMOS W=7.68u L=1u
M18 VOUT1 net36 VIN1 VIN1 PMOS W=480n L=360n
M19 net36 net34 VIN1 VIN1 PMOS W=2.88u L=720n
M20 net34 net34 VIN1 VIN1 PMOS W=360n L=720n
M21 net26 net26 VIN1 VIN1 PMOS W=720n L=180n
M22 net20 net20 VIN1 VIN1 PMOS W=480n L=360n
M23 net17 net20 VIN1 VIN1 PMOS W=7.68u L=180n
M24 net11 VB4 VIN1 VIN1 PMOS W=7.68u L=130n
M25 net36 net11 VSS VSS NMOS W=1.44u L=360n
M26 net34 net8 VSS VSS NMOS W=2.88u L=360n
M27 net25 VB5 VSS VSS NMOS W=480n L=720n
M28 net20 VB3 net25 VSS NMOS W=1.92u L=500n
M29 net26 net17 net25 VSS NMOS W=7.68u L=250n
M30 net17 net8 VSS VSS NMOS W=720n L=180n
M31 net11 net11 VSS VSS NMOS W=3.84u L=1u
M32 net11 net8 VSS VSS NMOS W=7.68u L=360n
C0 VOUT1 net38 2p
C1 VOUT1 net8 200f
C2 net8 net17 1p
R0 net38 VSS 390
R1 VOUT1 net38 1.8k
.end

* complex_connectivity_edit_088
* source_path=corpus/db/complex/2517.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=360n
M1 net8 net9 VSS VSS NMOS W=2.88u L=180n
M2 net20 net38 net16 VSS NMOS W=360n L=130n
M3 net11 VREF1 net16 VSS NMOS W=960n L=180n
M4 net16 net1005 VSS VSS NMOS W=7.68u L=720n
M5 net9 net11 VIN1 VIN1 PMOS W=1.44u L=130n
M6 net8 net20 VIN1 VIN1 PMOS W=5.76u L=500n
M7 net20 net20 VIN1 VIN1 PMOS W=360n L=250n
M8 net11 net11 VIN1 VIN1 PMOS W=1.44u L=500n
M9 net1005 net1005 VSS VSS NMOS W=360n L=720n
M10 VB1 net1007 VSS VSS NMOS W=480n L=500n
M11 net1005 VB1 VIN1 VIN1 PMOS W=480n L=130n
M12 VB1 VB1 VIN1 VIN1 PMOS W=1.44u L=360n
M13 VB2 net1007 VSS VSS NMOS W=360n L=500n
M14 net010 net1007 VSS VSS NMOS W=360n L=720n
M15 VB2 VB2 VIN1 VIN1 PMOS W=2.88u L=360n
M16 net1007 VB2 VIN1 VIN1 PMOS W=2.88u L=500n
R0 net1007 net010 1k
M17 VOUT1 net36 VIN1 VIN1 PMOS W=360n L=250n
M18 net36 net34 VIN1 VIN1 PMOS W=360n L=360n
M19 net34 net34 VIN1 VIN1 PMOS W=7.68u L=500n
M20 net26 net26 VIN1 VIN1 PMOS W=1.92u L=360n
M21 net20 net20 VIN1 VIN1 PMOS W=720n L=250n
M22 net17 net20 VIN1 VIN1 PMOS W=960n L=720n
M23 net11 VB4 VIN1 VIN1 PMOS W=5.76u L=250n
M24 net36 net11 VSS VSS NMOS W=5.76u L=180n
M25 net34 net8 VSS VSS NMOS W=5.76u L=130n
M26 net25 VB5 VSS VSS NMOS W=960n L=180n
M27 net20 VB3 net25 VSS NMOS W=1.92u L=360n
M28 net26 net17 net25 VSS NMOS W=1.44u L=720n
M29 net17 net8 VSS VSS NMOS W=5.76u L=250n
M30 net11 net11 VSS VSS NMOS W=2.88u L=500n
M31 net11 net8 VSS VSS NMOS W=1.92u L=250n
C0 VOUT1 net38 5p
C1 VOUT1 net8 100f
C2 net8 net17 2p
R1 net38 VSS 2.7k
R2 VOUT1 net38 680
.end

* complex_connectivity_edit_089
* source_path=corpus/db/complex/788.sp
M40 net121 VB3 VDD VDD PMOS W=480n L=720n
M39 net139 VB3 VDD VDD PMOS W=960n L=250n
M38 net123 VB4 net121 VDD PMOS W=1.44u L=360n
M37 net117 VB4 net139 VDD PMOS W=360n L=720n
M24 net73 net128 IB1 VDD PMOS W=960n L=1u
M23 net67 VSS IB1 VDD PMOS W=2.88u L=130n
M4 IB2 VB2 net132 VDD PMOS W=5.76u L=720n
M3 net147 VB2 net130 VDD PMOS W=1.44u L=360n
M2 net132 VB1 VDD VDD PMOS W=1.44u L=720n
M1 net128 VB1 VDD VDD PMOS W=480n L=360n
M0 net130 VB1 VDD VDD PMOS W=1.44u L=250n
M46 net116 VCLK2 IB4 VSS NMOS W=1.44u L=360n
M45 IB2 VCLK1 net114 VSS NMOS W=5.76u L=1u
M44 VCONT1 VCONT1 VSS VSS NMOS W=1.92u L=720n
M43 VDD net142 VCONT1 VSS NMOS W=3.84u L=180n
M42 net142 VCLK4 net124 VSS NMOS W=5.76u L=720n
M41 net124 VCLK3 net123 VSS NMOS W=3.84u L=720n
M36 net121 IB4 IB3 VSS NMOS W=7.68u L=500n
M35 net139 VSS IB3 VSS NMOS W=480n L=130n
M34 net123 VB5 net143 VSS NMOS W=720n L=360n
M33 net117 VB5 net144 VSS NMOS W=5.76u L=720n
M32 net143 net117 VSS VSS NMOS W=1.44u L=130n
M31 net144 net117 VSS VSS NMOS W=1.44u L=130n
M29 net116 VCLK1 VSS VSS NMOS W=720n L=720n
M28 net114 VCLK2 VSS VSS NMOS W=3.84u L=500n
M26 net73 net73 VSS VSS NMOS W=2.88u L=720n
M25 net67 net67 VSS VSS NMOS W=5.76u L=720n
M22 net145 net67 VSS VSS NMOS W=720n L=250n
M21 net146 net67 VSS VSS NMOS W=3.84u L=180n
M20 IB2 VB3 net145 VSS NMOS W=720n L=250n
M19 net147 VB3 net146 VSS NMOS W=480n L=720n
M18 net105 VCONT1 VSS VSS NMOS W=3.84u L=130n
M17 net102 VCONT1 VSS VSS NMOS W=5.76u L=1u
M16 net87 VCONT1 VSS VSS NMOS W=7.68u L=720n
M15 net79 VCONT1 VSS VSS NMOS W=360n L=1u
M14 net105 IB2 net102 VSS NMOS W=3.84u L=500n
M13 net102 net128 net105 VSS NMOS W=1.44u L=130n
M12 net87 VSS net79 VSS NMOS W=5.76u L=250n
M11 net79 net128 net87 VSS NMOS W=960n L=500n
M10 net132 IB2 net105 VSS NMOS W=360n L=250n
M9 net130 net128 net102 VSS NMOS W=7.68u L=250n
M8 net128 net128 net102 VSS NMOS W=7.68u L=360n
M7 net128 net128 net87 VSS NMOS W=1.44u L=500n
M6 net132 net128 net87 VSS NMOS W=480n L=250n
M5 net130 VSS net79 VSS NMOS W=360n L=720n
C2 net124 VSS 10p
C1 net123 IB4 200f
C0 net116 net114 100f
.end

* complex_connectivity_edit_090
* source_path=corpus/db/complex/2530.sp
M0 net9 net9 VSS VSS NMOS W=360n L=360n
M1 net8 net9 VSS VSS NMOS W=5.76u L=720n
M2 net20 net38 net16 VSS NMOS W=7.68u L=180n
M3 net11 VREF1 net16 VSS NMOS W=720n L=180n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=250n
M5 net9 net11 VIN1 VIN1 PMOS W=1.92u L=130n
M6 net8 net20 VIN1 VIN1 PMOS W=3.84u L=250n
M7 net20 net20 VIN1 VIN1 PMOS W=1.44u L=1u
M8 net11 net11 VIN1 VIN1 PMOS W=480n L=1u
M9 VB1 net1005 VSS VSS NMOS W=480n L=180n
M10 net1005 net1005 VSS VSS NMOS W=7.68u L=360n
M11 neta net1007 VSS VSS NMOS W=1.44u L=180n
M12 VB1 VB1 VIN1 VIN1 PMOS W=7.68u L=180n
M13 net1005 neta VIN1 VIN1 PMOS W=960n L=500n
M14 neta neta VIN1 VIN1 PMOS W=1.44u L=360n
R0 net1007 VSS 47k
M15 VB2 net12 net1007 VSS NMOS W=1.44u L=360n
M16 net12 net1007 VSS VSS NMOS W=3.84u L=130n
M17 VB2 VB2 VIN1 VIN1 PMOS W=7.68u L=180n
M18 net12 VB2 VIN1 VIN1 PMOS W=720n L=180n
M19 VOUT1 net36 VIN1 VIN1 PMOS W=960n L=720n
M20 net36 net34 VIN1 VIN1 PMOS W=1.44u L=250n
M21 net34 net34 VIN1 VIN1 PMOS W=960n L=250n
M22 net26 net26 VIN1 VIN1 PMOS W=720n L=360n
M23 net20 net20 VIN1 VIN1 PMOS W=1.44u L=1u
M24 net17 net20 VIN1 VIN1 PMOS W=1.44u L=130n
M25 net11 VB4 VIN1 VIN1 PMOS W=1.44u L=720n
M26 net36 net11 VSS VSS NMOS W=2.88u L=130n
M27 net34 net8 VSS VSS NMOS W=2.88u L=1u
M28 net25 VB5 VSS VSS NMOS W=2.88u L=1u
M29 net20 VB3 net25 VSS NMOS W=2.88u L=250n
M30 net26 net17 net25 VSS NMOS W=2.88u L=720n
M31 net17 net8 VSS VSS NMOS W=1.92u L=130n
M32 net11 net11 VSS VSS NMOS W=960n L=500n
M33 net11 net8 VSS VSS NMOS W=960n L=360n
C0 VOUT1 net38 50f
C1 VOUT1 net8 100f
C2 net8 net17 10p
R1 net38 VSS 1.8k
R2 VOUT1 net38 390
.end

* complex_connectivity_edit_091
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

* complex_connectivity_edit_092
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

* complex_connectivity_edit_093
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

* complex_connectivity_edit_094
* source_path=corpus/db/complex/2616.sp
M0 net9 net9 VSS VSS NMOS W=360n L=360n
M1 net8 net9 VSS VSS NMOS W=5.76u L=180n
M2 net20 VREF1 net16 VSS NMOS W=1.92u L=720n
M3 net11 net20 net16 VSS NMOS W=5.76u L=720n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=250n
M5 net9 net11 VDD VDD PMOS W=1.92u L=360n
M6 net8 net20 VDD VDD PMOS W=1.44u L=500n
M7 net20 net20 VDD VDD PMOS W=1.44u L=130n
M8 net11 net11 VDD VDD PMOS W=480n L=130n
M9 VB1 net1005 VSS VSS NMOS W=360n L=720n
M10 net1005 net1005 VSS VSS NMOS W=720n L=720n
M11 neta net1007 VSS VSS NMOS W=5.76u L=500n
M12 VB1 VB1 VDD VDD PMOS W=720n L=720n
M13 net1005 neta VDD VDD PMOS W=3.84u L=130n
M14 neta neta VDD VDD PMOS W=5.76u L=180n
M15 net1007 net1007 VSS VSS NMOS W=1.92u L=180n
M16 net10 net1007 VSS VSS NMOS W=1.92u L=180n
M17 net1007 net10 VDD VDD PMOS W=360n L=500n
R0 VDD net1007 220
R1 VDD net10 150
M18 net21 net8 VOUT1 VDD PMOS W=3.84u L=250n
M19 VOUT1 net12 VDD VDD PMOS W=1.92u L=1u
M20 net12 VB4 VDD VDD PMOS W=1.44u L=500n
M21 net21 VB3 VSS VSS NMOS W=3.84u L=360n
M22 net12 VB2 net21 VSS NMOS W=1.92u L=360n
R2 net20 VSS 10k
R3 VOUT1 net20 220
C0 net8 VSS 50f
C1 net12 VOUT1 1p
.end

* complex_connectivity_edit_095
* source_path=corpus/db/complex/1277.sp
M0 net9 net9 VSS VSS NMOS W=2.88u L=250n
M1 net38 net9 VSS VSS NMOS W=3.84u L=130n
M2 net20 VREF1 net16 VSS NMOS W=3.84u L=130n
M3 net11 net35 net16 VSS NMOS W=1.44u L=250n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=1u
M5 net9 net11 VDD VDD PMOS W=2.88u L=180n
M6 net38 net20 VDD VDD PMOS W=480n L=360n
M7 net20 net20 VDD VDD PMOS W=480n L=130n
M8 net11 net11 VDD VDD PMOS W=960n L=1u
M9 VB1 net1005 VSS VSS NMOS W=1.92u L=1u
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=180n
M11 VB1 VB1 VDD VDD PMOS W=7.68u L=1u
M12 net1005 net1006 VDD VDD PMOS W=960n L=720n
M13 net1006 VB2 VSS VSS NMOS W=7.68u L=500n
M14 net010 VB2 VSS VSS NMOS W=7.68u L=180n
M15 net1006 net1006 VDD VDD PMOS W=720n L=360n
M16 VB2 net1006 VDD VDD PMOS W=1.44u L=180n
R0 VB2 net010 820
M17 net33 net18 net014 net014 PMOS W=2.88u L=1u
M18 net18 net18 net014 net014 PMOS W=2.88u L=500n
M19 net27 net38 net014 net014 PMOS W=1.44u L=500n
M20 net20 VCONT5 VOUT1 VOUT1 PMOS W=7.68u L=500n
M21 net15 VCONT3 VIN1 VIN1 PMOS W=360n L=130n
M22 net33 VCONT2 VIN1 VIN1 PMOS W=360n L=180n
M23 net014 VCONT1 VIN1 VIN1 PMOS W=7.68u L=360n
C0 VOUT1 VSS 10p
C1 VOUT1 net36 100f
C2 net33 net15 500f
L0 net33 net20 6.8n
M24 net27 VB3 VSS VSS NMOS W=5.76u L=720n
M25 net18 net27 VSS VSS NMOS W=1.92u L=500n
M26 net27 net27 VSS VSS NMOS W=960n L=720n
M27 net20 VCONT4 VSS VSS NMOS W=7.68u L=130n
R1 net35 VSS 560
R2 VOUT1 net35 39k
D0 net36 net15 DIODE
.end

* complex_connectivity_edit_096
* source_path=corpus/db/complex/1274.sp
M0 net9 net9 VSS VSS NMOS W=960n L=180n
M1 net38 net9 VSS VSS NMOS W=480n L=130n
M2 net20 VREF1 net16 VSS NMOS W=360n L=360n
M3 net11 net35 net16 VSS NMOS W=360n L=1u
M4 net16 net1005 VSS VSS NMOS W=1.92u L=130n
M5 net9 net11 VDD VDD PMOS W=1.44u L=1u
M6 net38 net20 VDD VDD PMOS W=5.76u L=180n
M7 net20 net20 VDD VDD PMOS W=7.68u L=130n
M8 net11 net11 VDD VDD PMOS W=5.76u L=180n
M9 VB1 net1005 VSS VSS NMOS W=360n L=250n
M10 net1005 net1005 VSS VSS NMOS W=960n L=720n
M11 neta net1007 VSS VSS NMOS W=480n L=180n
M12 VB1 VB1 VDD VDD PMOS W=1.44u L=500n
M13 net1005 neta VDD VDD PMOS W=2.88u L=1u
M14 neta neta VDD VDD PMOS W=5.76u L=500n
R0 net1007 net7 33k
R1 VDD net7 56k
R2 VDD net1007 4.7k
M15 net7 net1007 VSS VSS NMOS W=2.88u L=720n
M16 net1007 net1007 VSS VSS NMOS W=1.44u L=180n
M17 net33 net18 net014 net014 PMOS W=7.68u L=360n
M18 net18 net18 net014 net014 PMOS W=7.68u L=250n
M19 net27 net38 net014 net014 PMOS W=2.88u L=250n
M20 net20 VCONT5 VOUT1 VOUT1 PMOS W=1.44u L=720n
M21 net15 VCONT3 VIN1 VIN1 PMOS W=360n L=1u
M22 net33 VCONT2 VIN1 VIN1 PMOS W=720n L=180n
M23 net014 VCONT1 VIN1 VIN1 PMOS W=960n L=130n
C0 VOUT1 VSS 10f
C1 VOUT1 net36 100f
C2 net33 net15 20f
L0 net33 net20 47n
M24 net27 VB2 VSS VSS NMOS W=1.44u L=500n
M25 net18 net27 VSS VSS NMOS W=3.84u L=720n
M26 net27 net27 VSS VSS NMOS W=7.68u L=1u
M27 net20 VCONT4 VSS VSS NMOS W=5.76u L=500n
R3 net35 VSS 27k
R4 VOUT1 net35 82k
D0 net36 net15 DIODE
.end

* complex_connectivity_edit_097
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

* complex_connectivity_edit_098
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr12_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=3.84u L=500n
M1 net2 net3 vdd! vdd! PMOS W=1.92u L=1u
M2 net1 net3 vdd! vdd! PMOS W=3.84u L=250n
M3 net4 net2 vdd! vdd! PMOS W=1.92u L=180n
M4 net0 net5 gnd! gnd! NMOS W=960n L=360n
M5 net2 net6 net7 gnd! NMOS W=3.84u L=130n
M6 net1 net8 net7 gnd! NMOS W=360n L=250n
M7 net7 net5 gnd! gnd! NMOS W=7.68u L=180n
M8 net4 net5 gnd! gnd! NMOS W=480n L=130n
M9 net5 net5 gnd! gnd! NMOS W=360n L=180n
M10 net3 net9 gnd! gnd! NMOS W=7.68u L=180n
M11 net5 net3 vdd! vdd! PMOS W=2.88u L=500n
M12 net3 net3 vdd! vdd! PMOS W=5.76u L=720n
M13 net9 net9 gnd! gnd! NMOS W=960n L=720n
M14 net10 net9 gnd! gnd! NMOS W=5.76u L=360n
M15 net9 net10 vdd! vdd! PMOS W=5.76u L=720n
.end

* complex_connectivity_edit_099
* source_path=corpus/db/complex/2538.sp
M0 net9 net9 VSS VSS NMOS W=480n L=180n
M1 net8 net9 VSS VSS NMOS W=1.92u L=130n
M2 net20 net38 net16 VSS NMOS W=360n L=500n
M3 net11 VREF1 net16 VSS NMOS W=5.76u L=250n
M4 net16 net1005 VSS VSS NMOS W=480n L=360n
M5 net9 net11 VIN1 VIN1 PMOS W=1.44u L=180n
M6 net8 net20 VIN1 VIN1 PMOS W=2.88u L=360n
M7 net20 net20 VIN1 VIN1 PMOS W=1.44u L=180n
M8 net11 net11 VIN1 VIN1 PMOS W=360n L=130n
M9 VB1 net1005 VSS VSS NMOS W=3.84u L=360n
M10 net1005 net1005 VSS VSS NMOS W=1.92u L=130n
M11 VB1 VB1 VIN1 VIN1 PMOS W=5.76u L=360n
M12 net1005 net1006 VIN1 VIN1 PMOS W=1.44u L=500n
R0 net1006 VSS 56k
M13 net1006 net1006 VIN1 VIN1 PMOS W=1.92u L=360n
M14 VOUT1 net36 VIN1 VIN1 PMOS W=5.76u L=180n
M15 net36 net34 VIN1 VIN1 PMOS W=360n L=250n
M16 net34 net34 VIN1 VIN1 PMOS W=7.68u L=180n
M17 net26 net26 VIN1 VIN1 PMOS W=480n L=720n
M18 net20 net20 VIN1 VIN1 PMOS W=360n L=360n
M19 net17 net20 VIN1 VIN1 PMOS W=5.76u L=720n
M20 net11 VB4 VIN1 VIN1 PMOS W=1.44u L=720n
M21 net36 net11 VSS VSS NMOS W=3.84u L=720n
M22 net34 net8 VSS VSS NMOS W=1.92u L=180n
M23 net25 VB2 VSS VSS NMOS W=1.92u L=500n
M24 net20 VB3 net25 VSS NMOS W=480n L=130n
M25 net26 net17 net25 VSS NMOS W=7.68u L=250n
M26 net17 net8 VSS VSS NMOS W=1.92u L=500n
M27 net11 net11 VSS VSS NMOS W=2.88u L=1u
M28 net11 net8 VSS VSS NMOS W=720n L=250n
C0 VOUT1 net38 50f
C1 VOUT1 net8 5p
C2 net8 net17 5p
R1 net38 VSS 3.9k
R2 VOUT1 net38 8.2k
.end

* complex_connectivity_edit_100
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_l1_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=960n L=180n
M1 net3 net4 net2 gnd! NMOS W=7.68u L=130n
M2 net2 net5 gnd! gnd! NMOS W=3.84u L=720n
M3 net3 net6 net7 vdd! PMOS W=720n L=360n
M4 net0 net6 net8 vdd! PMOS W=1.44u L=1u
M5 net8 net3 vdd! vdd! PMOS W=360n L=180n
M6 net7 net3 vdd! vdd! PMOS W=720n L=720n
M7 net5 net5 gnd! gnd! NMOS W=360n L=180n
M8 net9 net10 gnd! gnd! NMOS W=2.88u L=500n
M9 net5 net9 vdd! vdd! PMOS W=2.88u L=720n
M10 net9 net9 vdd! vdd! PMOS W=3.84u L=180n
M11 net11 net12 net10 gnd! NMOS W=360n L=130n
M12 net13 net14 net11 gnd! NMOS W=480n L=500n
M13 net12 net12 net11 gnd! NMOS W=5.76u L=1u
M14 net14 net14 net13 gnd! NMOS W=960n L=360n
M15 net10 net10 gnd! gnd! NMOS W=2.88u L=130n
M16 net15 net13 gnd! gnd! NMOS W=1.44u L=1u
M17 net12 net15 vdd! vdd! PMOS W=480n L=250n
M18 net14 net15 vdd! vdd! PMOS W=720n L=720n
M19 net10 net15 vdd! vdd! PMOS W=7.68u L=360n
M20 net15 net15 vdd! vdd! PMOS W=720n L=130n
.end
