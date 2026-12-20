* simple_device_add_001
* source_path=corpus/db/simple/483.sp
L3 VDD VOUT1 33n
L2 VIN1 VSS 2n
L1 VIN2 VSS 22n
L0 VDD VOUT2 3.3n
M3 VOUT1 VDD net09 VSS NMOS W=720n L=500n
M1 net09 VB1 VIN1 VSS NMOS W=480n L=180n
M0 net010 VB1 VIN2 VSS NMOS W=7.68u L=250n
M2 VOUT2 VDD net010 VSS NMOS W=3.84u L=1u
.end

* simple_device_add_002
* source_path=corpus/db/simple/88.sp
M2 VOUT2 VIN2 net015 VSS NMOS W=5.76u L=360n
M0 VOUT1 VIN1 net015 VSS NMOS W=1.44u L=1u
M1 net015 VB1 VSS VSS NMOS W=3.84u L=720n
M5 VOUT1 VB1 VDD VDD PMOS W=3.84u L=130n
M4 VOUT2 VOUT2 VDD VDD PMOS W=1.92u L=180n
M3 VOUT1 VOUT1 VDD VDD PMOS W=7.68u L=250n
M6 VOUT2 VB1 VDD VDD PMOS W=960n L=250n
.end

* simple_device_add_003
* source_path=corpus/db/simple/207.sp
R0 VIN1 VOUT1 2.7k
R1 VOUT1 VDD 2.7k
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=1u
.end

* simple_device_add_004
* source_path=corpus/db/simple/1178.sp
L0 IB1 VOUT1 6.8n
L3 VOUT2 net28 68n
L2 VOUT1 net22 6.8n
L1 IB1 VOUT2 2n
M1 VOUT2 VOUT1 VSS VSS NMOS W=1.44u L=180n
M0 VOUT1 VOUT2 VSS VSS NMOS W=1.44u L=1u
M3 VCONT1 net28 VCONT1 VDD PMOS W=3.84u L=250n
M2 VCONT1 net22 VCONT1 VDD PMOS W=720n L=500n
.end

* simple_device_add_005
* source_path=corpus/db/simple/615.sp
M1 IOUT2 VIN2 IB1 VSS NMOS W=7.68u L=250n
M0 IOUT1 VIN1 IB1 VSS NMOS W=1.44u L=250n
.end

* simple_device_add_006
* source_path=corpus/db/simple/452.sp
M0 VDD VDD VOUT1 VSS NMOS W=7.68u L=720n
M1 VOUT1 VB1 VIN1 VSS NMOS W=720n L=130n
R2 VIN1 VSS 120
.end

* simple_device_add_007
* source_path=corpus/db/simple/31.sp
R1 net6 VIN1 2.7k
R0 VDD VOUT1 390
M0 VOUT1 VB1 net6 VSS NMOS W=5.76u L=360n
.end

* simple_device_add_008
* source_path=corpus/db/simple/134.sp
M1 IB1 IB1 net10 VSS NMOS W=360n L=130n
M0 VOUT1 IB1 net6 VSS NMOS W=960n L=1u
R3 net11 VIN1 390
R2 VDD VOUT1 10k
R1 net10 VSS 4.7k
R0 net6 VSS 100k
C0 net6 net11 2p
.end

* simple_device_add_009
* source_path=corpus/db/simple/507.sp
M0 net5 VRF1 VSS VSS NMOS W=960n L=360n
M3 VIF1 VLO1 net5 VSS NMOS W=720n L=720n
M2 VIF2 VLO2 net5 VSS NMOS W=5.76u L=360n
R0 VDD VIF1 820
R1 VDD VIF2 3.3k
M1 net5 VB1 VDD VDD PMOS W=2.88u L=130n
.end

* simple_device_add_010
* source_path=corpus/db/simple/167.sp
M0 net8 VB1 VDD VDD PMOS W=5.76u L=720n
M1 VOUT1 VB1 VDD VDD PMOS W=360n L=180n
M2 net8 VIN1 VSS VSS NMOS W=7.68u L=250n
M3 VOUT1 net8 VSS VSS NMOS W=480n L=720n
C0 VOUT1 VSS 50f
C1 net8 VSS 20f
.end

* simple_device_add_011
* source_path=corpus/db/simple/510.sp
R4 VDD VIF1 120
R3 VDD VIF2 220
M5 VIF1 VLO1 IB1 VSS NMOS W=5.76u L=1u
M4 VIF2 VLO2 IB1 VSS NMOS W=2.88u L=720n
C1 IB1 IIN1 10f
L1 IIN1 VDD 100n
.end

* simple_device_add_012
* source_path=corpus/db/simple/775.sp
M7 IB2 IB2 net10 VDD PMOS W=720n L=500n
M5 IOUT4 IB2 net14 VDD PMOS W=1.92u L=250n
M3 IOUT1 IB1 net15 VDD PMOS W=960n L=250n
M2 IB1 IB1 net9 VDD PMOS W=7.68u L=500n
M6 VDD VIN2 net9 VSS NMOS W=1.44u L=250n
M4 IOUT3 VIN2 net14 VSS NMOS W=3.84u L=180n
M1 VDD VIN1 net10 VSS NMOS W=360n L=180n
M0 IOUT2 VIN1 net15 VSS NMOS W=480n L=180n
.end

* simple_device_add_013
* source_path=corpus/db/simple/816.sp
M7 IOUT3 IOUT3 VSS VSS NMOS W=5.76u L=500n
M6 IOUT2 IOUT3 VSS VSS NMOS W=480n L=250n
M5 IOUT2 IOUT3 VSS VSS NMOS W=720n L=360n
M4 IOUT1 IOUT3 VSS VSS NMOS W=720n L=360n
M3 IOUT2 IIN1 VSS VSS NMOS W=3.84u L=180n
M2 IOUT1 IIN1 VSS VSS NMOS W=3.84u L=180n
M1 IOUT1 IIN1 VSS VSS NMOS W=2.88u L=180n
M0 IIN1 IIN1 VSS VSS NMOS W=720n L=500n
.end

* simple_device_add_014
* source_path=corpus/db/simple/50.sp
M1 VOUT1 VB2 VDD VDD PMOS W=2.88u L=500n
M0 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=500n
R0 VIN1 net3 82k
.end

* simple_device_add_015
* source_path=corpus/db/simple/271.sp
C1 net5 VOUT1 10p
C0 VIN1 net5 50f
M0 VOUT1 net5 VSS VSS NMOS W=2.88u L=360n
R0 VDD VOUT1 120
.end

* simple_device_add_016
* source_path=corpus/db/simple/231.sp
R0 VOUT1 VDD 1k
C2 net08 VSS 10p
C1 VSS net08 100f
M0 VIN1 net08 VSS VSS NMOS W=1.44u L=720n
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=500n
.end

* simple_device_add_017
* source_path=corpus/db/simple/279.sp
M1 VIN1 net2 VDD VDD PMOS W=1.44u L=360n
M2 net2 net2 VDD VDD PMOS W=720n L=250n
M0 net2 VIN1 VSS VSS NMOS W=5.76u L=360n
C0 net2 VSS 500f
R0 VIN1 VSS 1.8k
.end

* simple_device_add_018
* source_path=corpus/db/simple/519.sp
M4 VIF2 VLO2 net01 VSS NMOS W=7.68u L=500n
M5 VIF1 VLO1 net01 VSS NMOS W=960n L=180n
M0 net01 VRF1 VSS VSS NMOS W=5.76u L=250n
L0 VIF1 VDD 4.7n
L2 VIF2 VDD 4.7n
.end

* simple_device_add_019
* source_path=corpus/db/simple/71.sp
M1 VOUT2 VIN2 IB1 VSS NMOS W=360n L=720n
M0 VOUT1 VIN1 IB1 VSS NMOS W=1.44u L=130n
R1 VDD VOUT2 33k
R0 VDD VOUT1 82k
.end

* simple_device_add_020
* source_path=corpus/db/simple/421.sp
M1 VDD IB2 IB1 VSS NMOS W=960n L=1u
M0 IB2 VB1 IB1 VSS NMOS W=3.84u L=500n
.end

* simple_device_add_021
* source_path=corpus/db/simple/683.sp
M0 VOUT1 IB1 net047 VSS NMOS W=480n L=360n
M2 net047 VIN1 VSS VSS NMOS W=360n L=130n
M4 net046 net046 VSS VSS NMOS W=5.76u L=500n
M5 IB1 IB1 net046 VSS NMOS W=1.92u L=500n
M7 VDD VDD VDD VDD PMOS W=720n L=720n
M6 VDD VDD VDD VDD PMOS W=960n L=250n
M3 IB2 IB2 VDD VDD PMOS W=960n L=360n
M1 VOUT1 IB2 VDD VDD PMOS W=3.84u L=130n
.end

* simple_device_add_022
* source_path=corpus/db/simple/262.sp
R0 VDD net23 470
R1 IIN1 VOUT1 1.2k
R2 VSS VOUT1 18k
M1 VDD net23 VOUT1 VSS NMOS W=5.76u L=1u
M0 net23 IIN1 VSS VSS NMOS W=3.84u L=130n
.end

* simple_device_add_023
* source_path=corpus/db/simple/487.sp
R1 VDD VOUT1 560
R0 VIN1 VSS 1.8k
M2 VDD VOUT1 VIN1 VSS NMOS W=3.84u L=720n
M1 VOUT1 VIN1 VSS VSS NMOS W=960n L=360n
.end

* simple_device_add_024
* source_path=corpus/db/simple/333.sp
M8 net4 net4 VSS VSS NMOS W=960n L=250n
M2 net3 net4 VSS VSS NMOS W=960n L=720n
M0 VOUT1 net3 VSS VSS NMOS W=2.88u L=180n
M7 net3 VIN2 net1 VDD PMOS W=1.44u L=180n
M6 net4 VIN1 net1 VDD PMOS W=5.76u L=250n
M5 net1 VB1 VDD VDD PMOS W=720n L=500n
M4 VOUT1 VB1 VDD VDD PMOS W=2.88u L=360n
.end

* simple_device_add_025
* source_path=corpus/db/simple/1161.sp
M0 net7 net8 VDD VDD PMOS W=960n L=250n
M1 net8 net7 VSS VSS NMOS W=720n L=720n
L0 net7 net8 6.8n
C0 net7 net8 500f
.end

* simple_device_add_026
* source_path=corpus/db/simple/54.sp
M1 net33 VB1 VOUT1 VSS NMOS W=1.92u L=250n
M0 VOUT1 VB2 VSS VSS NMOS W=2.88u L=180n
M2 net33 VIN1 VDD VDD PMOS W=480n L=1u
.end

* simple_device_add_027
* source_path=corpus/db/simple/960.sp
M0 VOUT1 net11 VDD VDD PMOS W=5.76u L=500n
M1 VOUT1 net11 VSS VSS NMOS W=2.88u L=180n
R2 VOUT1 VSS 560
R1 net11 VIN1 470
R0 VOUT1 net11 2.7k
C0 VOUT1 VSS 2p
.end

* simple_device_add_028
* source_path=corpus/db/simple/37.sp
R0 VDD VOUT1 560
M0 net02 VIN1 VSS VSS NMOS W=3.84u L=250n
M1 VOUT1 VB1 net02 VSS NMOS W=7.68u L=180n
.end

* simple_device_add_029
* source_path=corpus/db/simple/194.sp
R2 net1 VB2 8.2k
R1 VDD VB2 39k
R0 VDD net1 6.8k
M1 VB2 net1 VSS VSS NMOS W=480n L=360n
M0 net1 VB1 VSS VSS NMOS W=720n L=1u
.end

* simple_device_add_030
* source_path=corpus/db/simple/573.sp
M5 VOUT1 VOUT2 net38 VSS NMOS W=960n L=360n
M4 VOUT2 VOUT1 net38 VSS NMOS W=480n L=720n
M3 VOUT2 VOUT2 net41 VSS NMOS W=720n L=180n
M2 VOUT1 VOUT1 net41 VSS NMOS W=1.44u L=1u
M1 net41 VIN2 VSS VSS NMOS W=1.92u L=360n
M0 net38 VIN1 VSS VSS NMOS W=360n L=130n
L1 VDD VOUT2 33n
L0 VDD VOUT1 10n
.end

* medium_device_add_031
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr7_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=720n L=250n
M1 net3 net4 net2 gnd! NMOS W=960n L=360n
M2 net2 net5 gnd! gnd! NMOS W=720n L=250n
M3 net3 net6 net7 vdd! PMOS W=3.84u L=1u
M4 net0 net6 net8 vdd! PMOS W=3.84u L=1u
M5 net8 net3 vdd! vdd! PMOS W=1.44u L=1u
M6 net7 net3 vdd! vdd! PMOS W=360n L=180n
M7 net6 net9 gnd! gnd! NMOS W=7.68u L=360n
M8 net10 net6 vdd! vdd! PMOS W=960n L=180n
M9 net6 net6 net10 vdd! PMOS W=2.88u L=500n
M10 net11 net9 gnd! gnd! NMOS W=360n L=1u
M11 net9 net9 gnd! gnd! NMOS W=960n L=500n
.end

* medium_device_add_032
* source_path=corpus/db/medium/3273.sp
M0 VOUT1 net17 VDD VDD PMOS W=960n L=360n
M1 net17 net17 VDD VDD PMOS W=1.92u L=720n
M2 net9 net23 net13 net22 PMOS W=720n L=1u
M3 net15 VSS net13 net22 PMOS W=3.84u L=500n
M4 net13 net1004 VDD VDD PMOS W=480n L=500n
M5 VOUT1 net9 VSS VSS NMOS W=5.76u L=1u
M6 net17 net15 VSS VSS NMOS W=3.84u L=360n
M7 net9 net9 VSS VSS NMOS W=480n L=360n
M8 net15 net15 VSS VSS NMOS W=720n L=360n
M9 net1004 VB1 VSS VSS NMOS W=2.88u L=1u
M10 VB1 VB1 VSS VSS NMOS W=2.88u L=720n
M11 neta net1007 VSS VSS NMOS W=480n L=180n
M12 net1004 net1004 VDD VDD PMOS W=2.88u L=500n
M13 VB1 neta VDD VDD PMOS W=480n L=1u
M14 neta neta VDD VDD PMOS W=360n L=250n
M15 VB2 net1007 VSS VSS NMOS W=1.44u L=130n
M16 net010 net1007 VSS VSS NMOS W=960n L=500n
M17 VB2 VB2 VDD VDD PMOS W=360n L=180n
M18 net1007 VB2 VDD VDD PMOS W=1.44u L=500n
R0 net1007 net010 1.2k
M19 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=1u
M20 net22 VCLK2 net23 VSS NMOS W=480n L=720n
M21 net22 VCLK1 VSS VSS NMOS W=7.68u L=250n
M22 net21 VCLK2 VSS VSS NMOS W=480n L=360n
C0 net23 VOUT1 5p
C1 net22 net21 200f
.end

* medium_device_add_033
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pnmos_cr16_1_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=7.68u L=720n
M1 net1 net0 gnd! gnd! NMOS W=720n L=500n
M2 net2 net3 net4 gnd! NMOS W=960n L=250n
M3 net5 net6 net4 gnd! NMOS W=720n L=130n
M4 net4 net7 gnd! gnd! NMOS W=5.76u L=500n
M5 net0 net5 vdd! vdd! PMOS W=1.92u L=500n
M6 net1 net2 vdd! vdd! PMOS W=2.88u L=1u
M7 net2 net2 vdd! vdd! PMOS W=1.44u L=500n
M8 net5 net5 vdd! vdd! PMOS W=360n L=500n
M9 net7 net7 gnd! gnd! NMOS W=5.76u L=720n
M10 net8 net9 gnd! gnd! NMOS W=360n L=360n
M11 net9 net9 gnd! gnd! NMOS W=1.44u L=130n
M12 net7 net8 vdd! vdd! PMOS W=480n L=720n
M13 net8 net8 vdd! vdd! PMOS W=480n L=500n
M14 net9 net10 vdd! vdd! PMOS W=5.76u L=360n
M15 net10 net10 net11 vdd! PMOS W=480n L=180n
.end

* medium_device_add_034
* source_path=corpus/db/medium/3039.sp
M0 VOUT1 net12 VSS VSS NMOS W=360n L=500n
M1 net12 net12 VSS VSS NMOS W=1.92u L=500n
M2 VOUT1 net12 net10 net14 PMOS W=2.88u L=360n
M3 net12 VSS net10 net14 PMOS W=1.44u L=180n
M4 net10 net1004 VDD VDD PMOS W=360n L=500n
M5 VB1 VB1 VSS VSS NMOS W=960n L=130n
M6 net1004 net1007 VSS VSS NMOS W=1.44u L=180n
M7 VB1 net1004 VDD VDD PMOS W=720n L=500n
M8 net1004 net1004 VDD VDD PMOS W=2.88u L=360n
M9 net023 net024 net1007 VSS NMOS W=1.92u L=180n
M10 net025 net010 net023 VSS NMOS W=1.92u L=1u
M11 net024 net024 net023 VSS NMOS W=2.88u L=1u
M12 net010 net010 net025 VSS NMOS W=5.76u L=130n
M13 net1007 net1007 VSS VSS NMOS W=480n L=720n
M14 VB2 net025 VSS VSS NMOS W=360n L=720n
M15 net024 VB2 VDD VDD PMOS W=720n L=720n
M16 net010 VB2 VDD VDD PMOS W=720n L=720n
M17 net1007 VB2 VDD VDD PMOS W=2.88u L=130n
M18 VB2 VB2 VDD VDD PMOS W=3.84u L=720n
M19 VIN1 VCLK1 net11 VSS NMOS W=1.92u L=130n
M20 net11 VCLK2 net12 VSS NMOS W=720n L=360n
C0 net12 VOUT1 1p
C1 net11 VSS 50f
.end

* medium_device_add_035
* source_path=corpus/db/medium/1815.sp
M0 net9 net9 VSS VSS NMOS W=960n L=720n
M1 VOUT1 net9 VSS VSS NMOS W=1.92u L=180n
M2 net20 VIN1 net16 VSS NMOS W=720n L=180n
M3 net11 VIN2 net16 VSS NMOS W=7.68u L=720n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=130n
M5 net9 net11 VDD VDD PMOS W=720n L=360n
M6 VOUT1 net20 VDD VDD PMOS W=1.92u L=500n
M7 net20 net20 VDD VDD PMOS W=7.68u L=250n
M8 net11 net11 VDD VDD PMOS W=1.92u L=500n
M9 net1005 net1005 VSS VSS NMOS W=720n L=1u
M10 VB1 net1007 VSS VSS NMOS W=3.84u L=130n
M11 net1005 VB1 VDD VDD PMOS W=1.44u L=500n
M12 VB1 VB1 VDD VDD PMOS W=960n L=180n
R0 VDD net1007 270
M13 net9 net1007 VSS VSS NMOS W=1.92u L=180n
M14 net1007 net1007 VSS VSS NMOS W=5.76u L=250n
M15 net9 net9 VDD VDD PMOS W=7.68u L=1u
M16 net1007 net9 VDD VDD PMOS W=960n L=720n
.end

* medium_device_add_036
* source_path=corpus/db/medium/1850.sp
M0 VOUT1 net17 VDD VDD PMOS W=1.44u L=720n
M1 net17 net17 VDD VDD PMOS W=480n L=360n
M2 net9 VIN2 net13 net22 PMOS W=3.84u L=250n
M3 net15 VIN1 net13 net22 PMOS W=3.84u L=500n
M4 net13 net1004 VDD VDD PMOS W=360n L=1u
M5 VOUT1 net9 VSS VSS NMOS W=1.44u L=180n
M6 net17 net15 VSS VSS NMOS W=5.76u L=500n
M7 net9 net9 VSS VSS NMOS W=960n L=1u
M8 net15 net15 VSS VSS NMOS W=2.88u L=500n
M9 VB1 VB1 VSS VSS NMOS W=7.68u L=720n
M10 net1004 net1007 VSS VSS NMOS W=480n L=500n
M11 VB1 net1004 VDD VDD PMOS W=2.88u L=360n
M12 net1004 net1004 VDD VDD PMOS W=960n L=360n
M13 VB2 net1007 VSS VSS NMOS W=480n L=130n
M14 net1007 net1007 VSS VSS NMOS W=480n L=500n
M15 VB2 VB2 VDD VDD PMOS W=5.76u L=1u
M16 net1007 VB2 VDD VDD PMOS W=360n L=720n
.end

* medium_device_add_037
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=7.68u L=1u
M1 net1 net0 gnd! gnd! NMOS W=960n L=1u
M2 net2 net3 net4 gnd! NMOS W=360n L=1u
M3 net5 net6 net4 gnd! NMOS W=360n L=360n
M4 net4 net7 gnd! gnd! NMOS W=720n L=720n
M5 net0 net5 vdd! vdd! PMOS W=3.84u L=500n
M6 net1 net2 vdd! vdd! PMOS W=960n L=360n
M7 net2 net2 vdd! vdd! PMOS W=960n L=360n
M8 net5 net5 vdd! vdd! PMOS W=3.84u L=250n
M9 net7 net7 gnd! gnd! NMOS W=960n L=250n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=130n
M11 net7 net8 vdd! vdd! PMOS W=1.92u L=130n
M12 net8 net8 vdd! vdd! PMOS W=720n L=130n
M13 net10 net9 gnd! gnd! NMOS W=1.92u L=180n
M14 net11 net9 gnd! gnd! NMOS W=1.44u L=180n
M15 net10 net10 vdd! vdd! PMOS W=3.84u L=500n
M16 net9 net10 vdd! vdd! PMOS W=7.68u L=250n
.end

* medium_device_add_038
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr14_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=180n
M1 net1 net2 gnd! gnd! NMOS W=360n L=360n
M2 net2 net2 gnd! gnd! NMOS W=3.84u L=1u
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=130n
M4 net4 net3 vdd! vdd! PMOS W=360n L=1u
M5 net1 net5 net4 net6 PMOS W=1.44u L=360n
M6 net2 net7 net4 net6 PMOS W=360n L=1u
M7 net8 net8 gnd! gnd! NMOS W=360n L=180n
M8 net3 net9 gnd! gnd! NMOS W=360n L=1u
M9 net9 net9 gnd! gnd! NMOS W=360n L=720n
M10 net8 net3 vdd! vdd! PMOS W=7.68u L=720n
M11 net3 net3 vdd! vdd! PMOS W=2.88u L=720n
M12 net9 net10 vdd! vdd! PMOS W=360n L=250n
M13 net10 net11 gnd! gnd! NMOS W=1.92u L=130n
M14 net12 net11 gnd! gnd! NMOS W=480n L=130n
M15 net10 net10 vdd! vdd! PMOS W=5.76u L=360n
M16 net11 net10 vdd! vdd! PMOS W=960n L=720n
.end

* medium_device_add_039
* source_path=corpus/db/medium/2968.sp
M0 VOUT1 net1005 VSS VSS NMOS W=5.76u L=250n
M1 net011 VSS net16 VSS NMOS W=1.92u L=500n
M2 net07 net12 net16 VSS NMOS W=7.68u L=130n
M3 net16 net1005 VSS VSS NMOS W=720n L=360n
M4 net011 net07 VDD VDD PMOS W=2.88u L=360n
M5 net07 net07 VDD VDD PMOS W=2.88u L=720n
M6 VOUT1 net011 VDD VDD PMOS W=2.88u L=180n
C0 VOUT1 net011 100f
M7 VB1 net1005 VSS VSS NMOS W=960n L=130n
M8 net1005 net1005 VSS VSS NMOS W=3.84u L=360n
M9 VB1 VB1 VDD VDD PMOS W=1.44u L=360n
M10 net1005 net1006 VDD VDD PMOS W=7.68u L=500n
M11 net1006 net1006 VDD VDD PMOS W=720n L=180n
M12 VB2 net1006 VDD VDD PMOS W=2.88u L=1u
R0 net15 VSS 120
M13 VB2 VB2 VSS VSS NMOS W=360n L=500n
M14 net1006 VB2 net15 VSS NMOS W=360n L=180n
M15 VIN1 VCLK1 net11 VSS NMOS W=720n L=500n
M16 net11 VCLK2 net12 VSS NMOS W=2.88u L=180n
C1 net12 VOUT1 5p
C2 net11 VSS 1p
.end

* medium_device_add_040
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

* medium_device_add_041
* source_path=corpus/db/medium/3133.sp
M0 net16 net20 VDD VDD PMOS W=360n L=720n
M1 net12 net20 VDD VDD PMOS W=960n L=1u
M2 net9 net12 VDD VDD PMOS W=360n L=130n
M3 VOUT1 net16 VDD VDD PMOS W=7.68u L=1u
M4 net9 net9 VSS VSS NMOS W=3.84u L=130n
M5 net16 VSS net15 VSS NMOS W=1.92u L=130n
M6 net12 net12 net15 VSS NMOS W=7.68u L=250n
M7 net15 net1005 VSS VSS NMOS W=480n L=360n
M8 VOUT1 net9 VSS VSS NMOS W=360n L=720n
M9 net1005 net1005 VSS VSS NMOS W=1.44u L=180n
M10 VB1 net1007 VSS VSS NMOS W=7.68u L=1u
M11 net1005 VB1 VDD VDD PMOS W=1.92u L=1u
M12 VB1 VB1 VDD VDD PMOS W=1.44u L=250n
R0 net05 VSS 270
R1 VDD net1007 390
M13 net1007 net1007 net05 VSS NMOS W=720n L=130n
M14 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=250n
M15 net11 VCLK2 net12 VSS NMOS W=3.84u L=1u
C0 net12 VOUT1 100f
C1 net11 VSS 2p
.end

* medium_device_add_042
* source_path=corpus/db/medium/align_single_ended_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=1u
M1 net3 net4 net2 gnd! NMOS W=1.44u L=500n
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=720n
M3 net0 net3 vdd! vdd! PMOS W=3.84u L=500n
M4 net3 net3 vdd! vdd! PMOS W=2.88u L=130n
M5 net5 net5 gnd! gnd! NMOS W=1.92u L=1u
M6 net6 net7 gnd! gnd! NMOS W=960n L=720n
M7 net7 net7 gnd! gnd! NMOS W=1.92u L=1u
M8 net5 net6 vdd! vdd! PMOS W=7.68u L=500n
M9 net6 net6 vdd! vdd! PMOS W=5.76u L=1u
M10 net7 net8 vdd! vdd! PMOS W=1.92u L=180n
M11 net8 net9 gnd! gnd! NMOS W=1.92u L=250n
M12 net9 net9 gnd! gnd! NMOS W=3.84u L=250n
M13 net8 net8 vdd! vdd! PMOS W=480n L=720n
M14 net9 net8 vdd! vdd! PMOS W=1.44u L=180n
.end

* medium_device_add_043
* source_path=corpus/db/medium/1971.sp
M0 VOUT1 VIN1 net13 VSS NMOS W=2.88u L=1u
M1 net11 VIN2 net13 VSS NMOS W=360n L=1u
M2 net13 net1005 VSS VSS NMOS W=2.88u L=1u
M3 net11 net18 net19 VDD PMOS W=1.92u L=1u
M4 VOUT1 net18 net20 VDD PMOS W=2.88u L=500n
M5 net20 net11 VDD VDD PMOS W=5.76u L=360n
M6 net19 net11 VDD VDD PMOS W=2.88u L=1u
M7 VB1 net1005 VSS VSS NMOS W=5.76u L=720n
M8 net1005 net1005 VSS VSS NMOS W=7.68u L=1u
M9 VB1 VB1 VDD VDD PMOS W=1.44u L=720n
M10 net1005 net1006 VDD VDD PMOS W=360n L=130n
R0 VB2 VSS 12k
M11 net1006 net12 VB2 VSS NMOS W=1.92u L=130n
M12 net12 VB2 VSS VSS NMOS W=960n L=720n
M13 net1006 net1006 VDD VDD PMOS W=3.84u L=500n
M14 net12 net1006 VDD VDD PMOS W=720n L=720n
.end

* medium_device_add_044
* source_path=corpus/db/medium/1793.sp
M0 net27 net12 VSS VSS NMOS W=480n L=720n
M1 net21 net12 VSS VSS NMOS W=1.44u L=180n
M2 net12 net1003 net27 VSS NMOS W=7.68u L=500n
M3 VOUT1 net1003 net21 VSS NMOS W=2.88u L=130n
M4 net32 VIN1 net10 VSS NMOS W=960n L=500n
M5 net26 VIN2 net10 VSS NMOS W=1.44u L=500n
M6 net10 VB2 VSS VSS NMOS W=2.88u L=500n
M7 net12 VB3 net26 VDD PMOS W=960n L=360n
M8 VOUT1 VB3 net32 VDD PMOS W=2.88u L=250n
M9 net32 VB1 VDD VDD PMOS W=3.84u L=1u
M10 net26 VB1 VDD VDD PMOS W=1.92u L=1u
M11 net9 net1003 VSS VSS NMOS W=7.68u L=720n
M12 net1003 net1003 net9 VSS NMOS W=960n L=500n
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=250n
R0 VB4 VSS 18k
M14 net1006 net12 VB4 VSS NMOS W=2.88u L=180n
M15 net12 VB4 VSS VSS NMOS W=2.88u L=1u
M16 net1006 net1006 VDD VDD PMOS W=1.44u L=130n
M17 net12 net1006 VDD VDD PMOS W=1.92u L=500n
.end

* medium_device_add_045
* source_path=corpus/db/medium/1840.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=1u
M1 VOUT1 net9 VSS VSS NMOS W=360n L=720n
M2 net20 VIN1 net16 VSS NMOS W=2.88u L=130n
M3 net11 VIN2 net16 VSS NMOS W=5.76u L=1u
M4 net16 net1005 VSS VSS NMOS W=360n L=180n
M5 net9 net11 VDD VDD PMOS W=720n L=500n
M6 VOUT1 net20 VDD VDD PMOS W=960n L=1u
M7 net20 net20 VDD VDD PMOS W=1.92u L=720n
M8 net11 net11 VDD VDD PMOS W=3.84u L=250n
M9 VB1 net1005 VSS VSS NMOS W=3.84u L=130n
M10 net1005 net1005 VSS VSS NMOS W=2.88u L=130n
M11 VB1 VB1 VDD VDD PMOS W=3.84u L=130n
M12 net1005 net1006 VDD VDD PMOS W=1.44u L=130n
M13 net014 net014 VSS VSS NMOS W=7.68u L=250n
M14 net15 net014 VSS VSS NMOS W=360n L=180n
M15 net1006 VB2 net15 VSS NMOS W=5.76u L=250n
M16 VB2 VB2 VSS VSS NMOS W=1.92u L=130n
M17 net014 net1006 VDD VDD PMOS W=1.44u L=720n
M18 net1006 net1006 VDD VDD PMOS W=5.76u L=360n
M19 VB2 net1006 VDD VDD PMOS W=480n L=720n
.end

* medium_device_add_046
* source_path=corpus/db/medium/305.sp
M1 net037 VB4 VSS VSS NMOS W=1.92u L=500n
M3 net039 VB4 VSS VSS NMOS W=3.84u L=720n
M4 VOUT1 VB1 net037 VSS NMOS W=1.44u L=360n
M5 VOUT2 VB1 net039 VSS NMOS W=960n L=720n
R5 VCM1 VOUT2 1.8k
R6 VOUT1 VCM1 5.6k
M6 VOUT1 VB2 net033 VDD PMOS W=1.44u L=180n
M7 VOUT2 VB2 net034 VDD PMOS W=2.88u L=130n
M8 net033 VB3 VDD VDD PMOS W=360n L=130n
M9 net034 VB3 VDD VDD PMOS W=2.88u L=1u
.end

* medium_device_add_047
* source_path=corpus/db/medium/1377.sp
M0 net27 net12 VSS VSS NMOS W=7.68u L=500n
M1 net21 net12 VSS VSS NMOS W=360n L=180n
M2 net12 net1003 net27 VSS NMOS W=720n L=180n
M3 net20 net1003 net21 VSS NMOS W=360n L=500n
M4 net32 net20 net10 VSS NMOS W=3.84u L=720n
M5 net26 net13 net10 VSS NMOS W=360n L=130n
M6 net10 net1001 VSS VSS NMOS W=1.92u L=250n
M7 net12 VB2 net26 VDD PMOS W=720n L=180n
M8 net20 VB2 net32 VDD PMOS W=1.44u L=1u
M9 net32 VB1 VDD VDD PMOS W=5.76u L=720n
M10 net26 VB1 VDD VDD PMOS W=1.92u L=130n
M11 net1003 net1003 net1001 VSS NMOS W=720n L=720n
M12 net1001 net1001 VSS VSS NMOS W=2.88u L=250n
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=130n
M14 net1006 net1006 VDD VDD PMOS W=3.84u L=180n
M15 VB3 net1006 VDD VDD PMOS W=7.68u L=250n
R0 net15 VSS 560
M16 VB3 VB3 VSS VSS NMOS W=1.44u L=180n
M17 net1006 VB3 net15 VSS NMOS W=720n L=1u
C0 VOUT1 VSS 20f
C1 VIN1 VSS 10f
M18 net13 net20 VOUT1 VOUT1 PMOS W=480n L=130n
M19 net10 VCONT1 VIN1 VIN1 PMOS W=7.68u L=180n
M20 net13 VCONT3 VSS VSS NMOS W=1.92u L=360n
M21 net10 VCONT2 VSS VSS NMOS W=3.84u L=360n
L0 net10 net13 1n
.end

* medium_device_add_048
* source_path=corpus/db/medium/2709.sp
M0 net9 net9 VSS VSS NMOS W=480n L=130n
M1 VOUT1 net9 VSS VSS NMOS W=5.76u L=180n
M2 net20 VSS net16 VSS NMOS W=2.88u L=1u
M3 net11 net12 net16 VSS NMOS W=5.76u L=130n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=130n
M5 net9 net11 VDD VDD PMOS W=7.68u L=500n
M6 VOUT1 net20 VDD VDD PMOS W=1.44u L=250n
M7 net20 net20 VDD VDD PMOS W=2.88u L=720n
M8 net11 net11 VDD VDD PMOS W=2.88u L=1u
M9 VB1 net1005 VSS VSS NMOS W=3.84u L=180n
M10 net1005 net1005 VSS VSS NMOS W=360n L=500n
M11 neta net1007 VSS VSS NMOS W=7.68u L=180n
M12 VB1 VB1 VDD VDD PMOS W=1.92u L=1u
M13 net1005 neta VDD VDD PMOS W=1.44u L=130n
M14 neta neta VDD VDD PMOS W=720n L=360n
M15 VB2 VB2 VDD VDD PMOS W=1.44u L=180n
M16 net1007 VB2 VDD VDD PMOS W=1.92u L=250n
R0 net15 VSS 2.2k
M17 net1007 net1007 VSS VSS NMOS W=720n L=720n
M18 VB2 net1007 net15 VSS NMOS W=720n L=130n
M19 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=130n
M20 net11 VCLK2 net12 VSS NMOS W=360n L=130n
C0 net12 VOUT1 200f
C1 net11 VSS 200f
.end

* medium_device_add_049
* source_path=corpus/db/medium/2013.sp
M0 VOUT1 VIN2 net11 net18 PMOS W=720n L=250n
M1 net13 VIN1 net11 net18 PMOS W=720n L=360n
M2 net11 net1004 VDD VDD PMOS W=480n L=130n
M3 VOUT1 net17 net20 VSS NMOS W=7.68u L=1u
M4 net13 net17 net19 VSS NMOS W=720n L=1u
M5 net20 net13 VSS VSS NMOS W=720n L=1u
M6 net19 net13 VSS VSS NMOS W=1.92u L=1u
M7 net1004 net1007 VSS VSS NMOS W=7.68u L=360n
M8 net1004 net1004 VDD VDD PMOS W=960n L=720n
R0 net05 VSS 220
R1 VDD net1007 150
M9 net1007 net1007 net05 VSS NMOS W=3.84u L=500n
.end

* medium_device_add_050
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

* medium_device_add_051
* source_path=corpus/db/medium/2084.sp
M0 VOUT1 net38 VSS VSS NMOS W=960n L=130n
M1 net38 net35 VSS VSS NMOS W=5.76u L=720n
M2 net35 net35 VSS VSS NMOS W=1.44u L=360n
M3 VOUT1 net1004 VDD VDD PMOS W=5.76u L=500n
M4 net33 net1004 VDD VDD PMOS W=480n L=250n
M5 net38 VIN2 net33 net39 PMOS W=3.84u L=180n
M6 net35 VIN1 net33 net39 PMOS W=7.68u L=1u
C0 VOUT1 net38 5p
M7 net1004 VB1 VSS VSS NMOS W=7.68u L=130n
M8 VB1 VB1 VSS VSS NMOS W=2.88u L=720n
M9 neta net1007 VSS VSS NMOS W=5.76u L=180n
M10 net1004 net1004 VDD VDD PMOS W=7.68u L=1u
M11 VB1 neta VDD VDD PMOS W=960n L=500n
M12 neta neta VDD VDD PMOS W=960n L=360n
M13 VB2 net1007 VSS VSS NMOS W=3.84u L=180n
M14 net1007 net1007 VSS VSS NMOS W=720n L=180n
M15 VB2 VB2 VDD VDD PMOS W=1.92u L=500n
M16 net1007 VB2 VDD VDD PMOS W=3.84u L=1u
.end

* medium_device_add_052
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr13_1_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=2.88u L=720n
M1 net1 net0 gnd! gnd! NMOS W=1.92u L=360n
M2 net2 net3 net4 gnd! NMOS W=480n L=500n
M3 net5 net6 net4 gnd! NMOS W=1.44u L=500n
M4 net4 net7 gnd! gnd! NMOS W=1.44u L=1u
M5 net0 net5 vdd! vdd! PMOS W=3.84u L=130n
M6 net1 net2 vdd! vdd! PMOS W=480n L=720n
M7 net2 net2 vdd! vdd! PMOS W=2.88u L=720n
M8 net5 net5 vdd! vdd! PMOS W=1.92u L=130n
M9 net7 net7 gnd! gnd! NMOS W=7.68u L=360n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=180n
M11 net7 net8 vdd! vdd! PMOS W=480n L=250n
M12 net8 net8 vdd! vdd! PMOS W=5.76u L=180n
M13 net10 net9 gnd! gnd! NMOS W=7.68u L=500n
M14 net9 net9 gnd! gnd! NMOS W=720n L=180n
M15 net10 net10 vdd! vdd! PMOS W=960n L=360n
M16 net9 net10 vdd! vdd! PMOS W=1.92u L=1u
.end

* medium_device_add_053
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

* medium_device_add_054
* source_path=corpus/db/medium/2164.sp
M0 VOUT1 net12 VSS VSS NMOS W=3.84u L=720n
M1 net12 net12 VSS VSS NMOS W=2.88u L=1u
M2 VOUT1 VIN2 net10 net14 PMOS W=720n L=360n
M3 net12 VIN1 net10 net14 PMOS W=960n L=500n
M4 net10 net1004 VDD VDD PMOS W=5.76u L=720n
M5 VB1 VB1 VSS VSS NMOS W=3.84u L=1u
M6 net1004 net6 VSS VSS NMOS W=960n L=500n
M7 net6 net6 VSS VSS NMOS W=1.44u L=180n
M8 VB1 net1004 VDD VDD PMOS W=3.84u L=1u
M9 net1004 net1004 VDD VDD PMOS W=960n L=720n
M10 net6 net1006 VDD VDD PMOS W=960n L=500n
M11 net1006 VB3 VB2 VSS NMOS W=1.92u L=250n
M12 VB3 VB2 VSS VSS NMOS W=720n L=250n
M13 VB2 net15 VSS VSS NMOS W=1.44u L=1u
M14 net15 net15 VSS VSS NMOS W=360n L=360n
M15 net1006 net1006 VDD VDD PMOS W=360n L=250n
M16 VB3 net1006 VDD VDD PMOS W=960n L=130n
M17 net15 net1006 VDD VDD PMOS W=2.88u L=360n
.end

* medium_device_add_055
* source_path=corpus/db/medium/3291.sp
M0 VOUT1 net17 VDD VDD PMOS W=720n L=500n
M1 net17 net17 VDD VDD PMOS W=5.76u L=1u
M2 net9 net23 net13 net22 PMOS W=720n L=180n
M3 net15 VSS net13 net22 PMOS W=5.76u L=720n
M4 net13 net1004 VDD VDD PMOS W=5.76u L=1u
M5 VOUT1 net9 VSS VSS NMOS W=3.84u L=1u
M6 net17 net15 VSS VSS NMOS W=5.76u L=130n
M7 net9 net9 VSS VSS NMOS W=1.92u L=130n
M8 net15 net15 VSS VSS NMOS W=7.68u L=130n
M9 net1004 VB1 VSS VSS NMOS W=1.44u L=250n
M10 VB1 VB1 VSS VSS NMOS W=720n L=500n
M11 net1004 net1004 VDD VDD PMOS W=480n L=500n
M12 VB1 net1006 VDD VDD PMOS W=1.92u L=500n
M13 net1006 VB2 VSS VSS NMOS W=360n L=180n
M14 VB2 VB2 VSS VSS NMOS W=360n L=250n
M15 net1006 net1006 VDD VDD PMOS W=720n L=720n
M16 VB2 net1006 VDD VDD PMOS W=7.68u L=720n
M17 VIN1 VCLK1 net21 VSS NMOS W=5.76u L=720n
M18 net22 VCLK2 net23 VSS NMOS W=1.92u L=180n
M19 net22 VCLK1 VSS VSS NMOS W=7.68u L=130n
M20 net21 VCLK2 VSS VSS NMOS W=480n L=1u
C0 net23 VOUT1 2p
C1 net22 net21 10p
.end

* medium_device_add_056
* source_path=corpus/db/medium/1168.sp
M1 net23 net20 VDD VDD PMOS W=480n L=500n
M0 net27 net24 VDD VDD PMOS W=3.84u L=500n
M3 net9 net30 VSS VSS NMOS W=360n L=130n
M2 net13 net21 VSS VSS NMOS W=2.88u L=1u
C12 net30 VSS 20f
C11 net13 net30 20f
C10 VSS net13 50f
C9 VSS net27 500f
C8 net27 net20 10p
C7 net20 VSS 500f
C6 net21 VSS 10p
C5 net9 net21 10p
C4 VSS net9 200f
C2 VSS net23 500f
C1 net23 net24 20f
C0 net24 VSS 200f
L6 net13 net27 4.7n
L4 net13 net30 68n
L3 net20 net27 4.7n
L2 net23 net9 68n
L1 net9 net21 3.3n
L0 net24 net23 33n
.end

* medium_device_add_057
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=360n
M1 net1 net1 vdd! vdd! PMOS W=720n L=250n
M2 net2 net3 net4 net5 PMOS W=5.76u L=500n
M3 net6 net7 net4 net5 PMOS W=1.44u L=130n
M4 net4 net8 vdd! vdd! PMOS W=7.68u L=180n
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 net6 gnd! gnd! NMOS W=1.92u L=360n
M7 net2 net2 gnd! gnd! NMOS W=3.84u L=500n
M8 net6 net6 gnd! gnd! NMOS W=2.88u L=720n
M9 net9 net9 gnd! gnd! NMOS W=7.68u L=500n
M10 net8 net10 gnd! gnd! NMOS W=1.44u L=500n
M11 net10 net10 gnd! gnd! NMOS W=2.88u L=360n
M12 net9 net8 vdd! vdd! PMOS W=720n L=500n
M13 net8 net8 vdd! vdd! PMOS W=960n L=500n
M14 net10 net11 vdd! vdd! PMOS W=480n L=360n
M15 net11 net12 gnd! gnd! NMOS W=720n L=360n
M16 net12 net12 gnd! gnd! NMOS W=2.88u L=180n
M17 net11 net11 vdd! vdd! PMOS W=480n L=500n
M18 net12 net11 vdd! vdd! PMOS W=2.88u L=1u
.end

* medium_device_add_058
* source_path=corpus/db/medium/2912.sp
M0 VOUT1 net12 net11 net18 PMOS W=7.68u L=130n
M1 net13 VSS net11 net18 PMOS W=5.76u L=1u
M2 net11 net1004 VDD VDD PMOS W=1.92u L=180n
M3 VOUT1 net17 net20 VSS NMOS W=1.44u L=500n
M4 net13 net17 net19 VSS NMOS W=720n L=360n
M5 net20 net13 VSS VSS NMOS W=480n L=720n
M6 net19 net13 VSS VSS NMOS W=1.92u L=130n
M7 net1004 net1007 VSS VSS NMOS W=720n L=720n
M8 net1004 net1004 VDD VDD PMOS W=1.92u L=250n
R0 net1007 net7 390
R1 VDD net7 680
R2 VDD net1007 1.2k
M9 net7 net1007 VSS VSS NMOS W=720n L=130n
M10 net1007 net1007 VSS VSS NMOS W=1.44u L=130n
M11 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=250n
M12 net11 VCLK2 net12 VSS NMOS W=480n L=720n
C0 net12 VOUT1 5p
C1 net11 VSS 200f
.end

* medium_device_add_059
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pmos_l1_cr15_1_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=360n L=250n
M1 net1 net0 gnd! gnd! NMOS W=2.88u L=720n
M2 net2 net3 net4 gnd! NMOS W=3.84u L=360n
M3 net5 net6 net4 gnd! NMOS W=720n L=500n
M4 net4 net7 gnd! gnd! NMOS W=480n L=720n
M5 net0 net5 vdd! vdd! PMOS W=7.68u L=180n
M6 net1 net2 vdd! vdd! PMOS W=1.92u L=180n
M7 net2 net2 vdd! vdd! PMOS W=1.44u L=180n
M8 net5 net5 vdd! vdd! PMOS W=7.68u L=250n
M9 net8 net7 gnd! gnd! NMOS W=1.92u L=180n
M10 net7 net7 gnd! gnd! NMOS W=3.84u L=360n
M11 net8 net8 vdd! vdd! PMOS W=3.84u L=500n
M12 net7 net9 vdd! vdd! PMOS W=3.84u L=250n
M13 net9 net9 vdd! vdd! PMOS W=720n L=720n
.end

* medium_device_add_060
* source_path=corpus/db/medium/2663.sp
M0 net27 net12 VSS VSS NMOS W=720n L=360n
M1 net21 net12 VSS VSS NMOS W=960n L=250n
M2 net12 net1003 net27 VSS NMOS W=2.88u L=1u
M3 VOUT1 net1003 net21 VSS NMOS W=720n L=130n
M4 net32 VSS net10 VSS NMOS W=7.68u L=500n
M5 net26 net12 net10 VSS NMOS W=720n L=1u
M6 net10 VB2 VSS VSS NMOS W=720n L=130n
M7 net12 VB3 net26 VDD PMOS W=5.76u L=1u
M8 VOUT1 VB3 net32 VDD PMOS W=960n L=360n
M9 net32 VB1 VDD VDD PMOS W=2.88u L=250n
M10 net26 VB1 VDD VDD PMOS W=480n L=130n
M11 net9 net1003 VSS VSS NMOS W=360n L=720n
M12 net1003 net1003 net9 VSS NMOS W=5.76u L=1u
M13 net1003 net1006 VDD VDD PMOS W=480n L=130n
M14 net014 net014 VSS VSS NMOS W=480n L=360n
M15 net15 net014 VSS VSS NMOS W=360n L=130n
M16 net1006 VB4 net15 VSS NMOS W=360n L=1u
M17 VB4 VB4 VSS VSS NMOS W=360n L=130n
M18 net014 net1006 VDD VDD PMOS W=360n L=360n
M19 net1006 net1006 VDD VDD PMOS W=1.92u L=1u
M20 VB4 net1006 VDD VDD PMOS W=2.88u L=360n
M21 VIN1 VCLK1 net11 VSS NMOS W=7.68u L=180n
M22 net11 VCLK2 net12 VSS NMOS W=480n L=720n
C0 net12 VOUT1 20f
C1 net11 VSS 10f
.end

* medium_device_add_061
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_cr7_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=360n
M1 net1 net1 gnd! gnd! NMOS W=2.88u L=250n
M2 net0 net2 net3 net4 PMOS W=720n L=130n
M3 net1 net5 net3 net4 PMOS W=960n L=250n
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net6 net7 gnd! gnd! NMOS W=1.92u L=500n
M6 net6 net6 vdd! vdd! PMOS W=7.68u L=250n
M7 net8 net7 gnd! gnd! NMOS W=1.92u L=180n
M8 net7 net7 gnd! gnd! NMOS W=3.84u L=250n
.end

* medium_device_add_062
* source_path=corpus/db/medium/1108.sp
M5 VOUT2 net30 net22 VSS NMOS W=720n L=360n
M4 VOUT1 net11 net14 VSS NMOS W=5.76u L=130n
M3 net22 net31 net21 VSS NMOS W=960n L=130n
M2 net14 net10 net13 VSS NMOS W=960n L=130n
M1 net21 VIN2 VSS VSS NMOS W=360n L=360n
M0 net13 VIN1 VSS VSS NMOS W=3.84u L=500n
R7 VOUT2 net33 2.2k
R6 VOUT1 net34 1k
R5 VB3 net30 120
R4 VB2 net31 47k
R3 net11 VB3 3.3k
R2 net10 VB2 27k
R1 VB1 VIN2 8.2k
R0 VIN1 VB1 22k
C11 net11 VOUT2 1p
C10 net30 VOUT1 1p
C9 net33 VIN2 1p
C8 net34 VIN1 10p
C7 net10 net22 500f
C6 net31 net14 50f
C5 VIN1 net21 2p
C4 VIN2 net13 5p
C3 net31 VSS 5p
C2 net30 VSS 50f
C1 net11 VSS 200f
C0 net10 VSS 10p
.end

* medium_device_add_063
* source_path=corpus/db/medium/2447.sp
M0 net9 net9 VSS VSS NMOS W=720n L=720n
M1 net9 net9 VSS VSS NMOS W=480n L=180n
M2 net20 VREF1 net16 VSS NMOS W=5.76u L=250n
M3 net11 net9 net16 VSS NMOS W=1.92u L=250n
M4 net16 net1005 VSS VSS NMOS W=960n L=180n
M5 net9 net11 VDD VDD PMOS W=1.92u L=720n
M6 net9 net20 VDD VDD PMOS W=3.84u L=250n
M7 net20 net20 VDD VDD PMOS W=5.76u L=500n
M8 net11 net11 VDD VDD PMOS W=720n L=250n
M9 VB1 net1005 VSS VSS NMOS W=5.76u L=180n
M10 net1005 net1005 VSS VSS NMOS W=360n L=720n
M11 VB1 VB1 VDD VDD PMOS W=3.84u L=720n
M12 net1005 net1006 VDD VDD PMOS W=3.84u L=1u
M13 net1006 VB2 VSS VSS NMOS W=3.84u L=360n
M14 net010 VB2 VSS VSS NMOS W=3.84u L=360n
M15 net1006 net1006 VDD VDD PMOS W=960n L=500n
M16 VB2 net1006 VDD VDD PMOS W=1.44u L=720n
R0 VB2 net010 10k
M17 VOUT2 net12 VOUT1 VDD PMOS W=2.88u L=500n
M18 VOUT1 VOUT2 VIN1 VDD PMOS W=1.44u L=1u
M19 net25 net9 net28 VDD PMOS W=960n L=180n
M20 net28 VB4 VIN1 VDD PMOS W=360n L=1u
M21 net12 net12 net29 VDD PMOS W=480n L=720n
M22 net29 net9 VIN1 VDD PMOS W=960n L=1u
M23 VOUT2 net25 VSS VSS NMOS W=720n L=180n
M24 VOUT2 VB3 VSS VSS NMOS W=360n L=360n
M25 net25 net25 VSS VSS NMOS W=7.68u L=720n
M26 net12 VB3 VSS VSS NMOS W=360n L=180n
.end

* medium_device_add_064
* source_path=corpus/db/medium/2582.sp
M0 net28 net20 net12 net22 PMOS W=480n L=130n
M1 net29 VREF1 net12 net22 PMOS W=7.68u L=360n
M2 net12 VB1 VDD VDD PMOS W=480n L=130n
M3 net16 VB2 net25 VDD PMOS W=360n L=1u
M4 net8 VB2 net24 VDD PMOS W=3.84u L=180n
M5 net25 net16 VDD VDD PMOS W=3.84u L=130n
M6 net24 net16 VDD VDD PMOS W=960n L=130n
M7 net29 net1001 VSS VSS NMOS W=480n L=1u
M8 net28 net1001 VSS VSS NMOS W=1.92u L=130n
M9 net16 net1003 net29 VSS NMOS W=1.92u L=1u
M10 net8 net1003 net28 VSS NMOS W=5.76u L=180n
M11 net1003 net1003 net1001 VSS NMOS W=960n L=360n
M12 net1001 net1001 VSS VSS NMOS W=360n L=1u
M13 net1003 net1006 VDD VDD PMOS W=1.92u L=500n
M14 net1006 net1006 VDD VDD PMOS W=960n L=250n
M15 VB3 net1006 VDD VDD PMOS W=360n L=1u
R0 net15 VSS 10k
M16 VB3 VB3 VSS VSS NMOS W=480n L=130n
M17 net1006 VB3 net15 VSS NMOS W=1.92u L=180n
M18 net21 net8 VOUT1 VDD PMOS W=1.92u L=130n
M19 VOUT1 net12 VDD VDD PMOS W=360n L=500n
M20 net12 VB4 VDD VDD PMOS W=1.92u L=130n
M21 net21 VB6 VSS VSS NMOS W=1.92u L=360n
M22 net12 VB5 net21 VSS NMOS W=720n L=360n
R1 net20 VSS 330
R2 VOUT1 net20 8.2k
C0 net8 VSS 10f
C1 net12 VOUT1 500f
.end

* medium_device_add_065
* source_path=corpus/db/medium/2836.sp
M0 VOUT1 VSS net13 VSS NMOS W=720n L=250n
M1 net11 net12 net13 VSS NMOS W=3.84u L=180n
M2 net13 net1005 VSS VSS NMOS W=5.76u L=250n
M3 net11 net18 net19 VDD PMOS W=720n L=720n
M4 VOUT1 net18 net20 VDD PMOS W=360n L=180n
M5 net20 net11 VDD VDD PMOS W=5.76u L=360n
M6 net19 net11 VDD VDD PMOS W=5.76u L=130n
M7 net1005 net1005 VSS VSS NMOS W=1.44u L=130n
M8 net1005 net1006 VDD VDD PMOS W=1.44u L=360n
R0 VB1 VSS 1.2k
M9 net1006 net12 VB1 VSS NMOS W=480n L=720n
M10 net12 VB1 VSS VSS NMOS W=480n L=1u
M11 net1006 net1006 VDD VDD PMOS W=1.44u L=180n
M12 net12 net1006 VDD VDD PMOS W=5.76u L=500n
M13 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=1u
M14 net11 VCLK2 net12 VSS NMOS W=3.84u L=360n
C0 net12 VOUT1 100f
C1 net11 VSS 100f
.end

* medium_device_add_066
* source_path=corpus/db/medium/984.sp
M7 net26 VB2 VDD VDD PMOS W=360n L=360n
M6 net16 VB2 VDD VDD PMOS W=1.44u L=360n
M4 net12 net23 net36 VDD PMOS W=1.44u L=180n
M3 VOUT1 net23 net29 VDD PMOS W=7.68u L=1u
M2 net23 net29 VDD VDD PMOS W=2.88u L=360n
M1 net29 net12 VDD VDD PMOS W=5.76u L=250n
M0 net36 net12 VDD VDD PMOS W=5.76u L=720n
M16 net13 VB1 VSS VSS NMOS W=5.76u L=130n
M15 net13 VB1 VSS VSS NMOS W=480n L=360n
M14 net28 VIN2 net13 VSS NMOS W=1.92u L=250n
M13 net26 net28 net13 VSS NMOS W=7.68u L=180n
M12 VOUT1 net26 net28 VSS NMOS W=1.44u L=720n
M11 net8 VIN1 net13 VSS NMOS W=1.44u L=130n
M9 net16 net8 net13 VSS NMOS W=360n L=1u
M8 net12 net16 net8 VSS NMOS W=7.68u L=360n
M5 net23 VB1 VSS VSS NMOS W=1.92u L=500n
.end

* medium_device_add_067
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=720n
M1 net1 net1 vdd! vdd! PMOS W=3.84u L=130n
M2 net2 net3 net4 net5 PMOS W=360n L=720n
M3 net6 net7 net4 net5 PMOS W=720n L=500n
M4 net4 net8 vdd! vdd! PMOS W=1.44u L=250n
M5 net0 net2 gnd! gnd! NMOS W=480n L=500n
M6 net1 net6 gnd! gnd! NMOS W=360n L=130n
M7 net2 net2 gnd! gnd! NMOS W=3.84u L=180n
M8 net6 net6 gnd! gnd! NMOS W=3.84u L=1u
M9 net8 net9 gnd! gnd! NMOS W=7.68u L=360n
M10 net9 net9 gnd! gnd! NMOS W=7.68u L=500n
M11 net8 net8 vdd! vdd! PMOS W=7.68u L=180n
M12 net9 net10 vdd! vdd! PMOS W=7.68u L=360n
M13 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M14 net11 net11 gnd! gnd! NMOS W=1.92u L=500n
M15 net10 net10 vdd! vdd! PMOS W=1.44u L=130n
M16 net11 net10 vdd! vdd! PMOS W=720n L=720n
.end

* medium_device_add_068
* source_path=corpus/db/medium/2028.sp
M0 VOUT1 VIN2 net11 net18 PMOS W=2.88u L=130n
M1 net13 VIN1 net11 net18 PMOS W=480n L=130n
M2 net11 net1004 VDD VDD PMOS W=1.92u L=500n
M3 VOUT1 net17 net20 VSS NMOS W=480n L=500n
M4 net13 net17 net19 VSS NMOS W=480n L=180n
M5 net20 net13 VSS VSS NMOS W=480n L=130n
M6 net19 net13 VSS VSS NMOS W=480n L=180n
M7 VB1 VB1 VSS VSS NMOS W=480n L=500n
M8 net1004 net6 VSS VSS NMOS W=2.88u L=500n
M9 net6 net6 VSS VSS NMOS W=480n L=720n
M10 VB1 net1004 VDD VDD PMOS W=3.84u L=250n
M11 net1004 net1004 VDD VDD PMOS W=360n L=250n
M12 net6 net1006 VDD VDD PMOS W=7.68u L=250n
M13 net1006 net1006 VDD VDD PMOS W=360n L=250n
M14 VB2 net1006 VDD VDD PMOS W=3.84u L=180n
R0 net15 VSS 10k
M15 VB2 VB2 VSS VSS NMOS W=2.88u L=720n
M16 net1006 VB2 net15 VSS NMOS W=1.44u L=130n
.end

* medium_device_add_069
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=360n
M1 net3 net4 net2 gnd! NMOS W=1.44u L=720n
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=360n
M3 net3 net6 net7 vdd! PMOS W=360n L=720n
M4 net0 net6 net8 vdd! PMOS W=960n L=1u
M5 net8 net9 vdd! vdd! PMOS W=3.84u L=180n
M6 net7 net9 vdd! vdd! PMOS W=960n L=250n
M7 net6 net10 gnd! gnd! NMOS W=960n L=360n
M8 net11 net6 vdd! vdd! PMOS W=1.44u L=360n
M9 net6 net6 net11 vdd! PMOS W=480n L=1u
M10 net12 net10 gnd! gnd! NMOS W=1.44u L=180n
M11 net13 net10 gnd! gnd! NMOS W=3.84u L=360n
M12 net12 net12 vdd! vdd! PMOS W=2.88u L=1u
M13 net10 net12 vdd! vdd! PMOS W=2.88u L=1u
.end

* medium_device_add_070
* source_path=corpus/db/medium/3391.sp
M0 VOUT1 VSS net13 VSS NMOS W=1.44u L=180n
M1 net11 net23 net13 VSS NMOS W=1.92u L=130n
M2 net13 net1005 VSS VSS NMOS W=480n L=360n
M3 net11 net18 net19 VDD PMOS W=2.88u L=250n
M4 VOUT1 net18 net20 VDD PMOS W=5.76u L=360n
M5 net20 net11 VDD VDD PMOS W=1.44u L=720n
M6 net19 net11 VDD VDD PMOS W=3.84u L=500n
M7 VB1 net1005 VSS VSS NMOS W=960n L=360n
M8 net1005 net1005 VSS VSS NMOS W=2.88u L=180n
M9 VB1 VB1 VDD VDD PMOS W=7.68u L=360n
M10 net1005 net1006 VDD VDD PMOS W=360n L=180n
R0 VDD net6 220
R1 net1006 VSS 22k
M11 net1006 net1006 net6 VDD PMOS W=3.84u L=720n
M12 VIN1 VCLK1 net21 VSS NMOS W=3.84u L=180n
M13 net22 VCLK2 net23 VSS NMOS W=1.44u L=720n
M14 net22 VCLK1 VSS VSS NMOS W=720n L=1u
M15 net21 VCLK2 VSS VSS NMOS W=1.92u L=500n
C0 net23 VOUT1 2p
C1 net22 net21 200f
.end

* medium_device_add_071
* source_path=corpus/db/medium/2022.sp
M0 VOUT1 VIN2 net11 net18 PMOS W=1.44u L=720n
M1 net13 VIN1 net11 net18 PMOS W=480n L=360n
M2 net11 net1004 VDD VDD PMOS W=3.84u L=720n
M3 VOUT1 net17 net20 VSS NMOS W=7.68u L=250n
M4 net13 net17 net19 VSS NMOS W=3.84u L=360n
M5 net20 net13 VSS VSS NMOS W=360n L=1u
M6 net19 net13 VSS VSS NMOS W=960n L=250n
M7 VB1 VB1 VSS VSS NMOS W=1.44u L=500n
M8 net1004 net6 VSS VSS NMOS W=5.76u L=180n
M9 net6 net6 VSS VSS NMOS W=1.92u L=250n
M10 VB1 net1004 VDD VDD PMOS W=360n L=180n
M11 net1004 net1004 VDD VDD PMOS W=480n L=130n
M12 net6 net1006 VDD VDD PMOS W=1.92u L=500n
M13 net1006 VB2 VSS VSS NMOS W=360n L=1u
M14 net010 VB2 VSS VSS NMOS W=3.84u L=500n
M15 net1006 net1006 VDD VDD PMOS W=3.84u L=720n
M16 VB2 net1006 VDD VDD PMOS W=480n L=250n
R0 VB2 net010 100
.end

* medium_device_add_072
* source_path=corpus/db/medium/3413.sp
M0 VOUT1 net23 net11 net18 PMOS W=7.68u L=130n
M1 net13 VSS net11 net18 PMOS W=360n L=360n
M2 net11 net1004 VDD VDD PMOS W=5.76u L=360n
M3 VOUT1 net17 net20 VSS NMOS W=1.44u L=360n
M4 net13 net17 net19 VSS NMOS W=2.88u L=250n
M5 net20 net13 VSS VSS NMOS W=5.76u L=360n
M6 net19 net13 VSS VSS NMOS W=2.88u L=360n
M7 VB1 VB1 VSS VSS NMOS W=2.88u L=500n
M8 net1004 net1007 VSS VSS NMOS W=7.68u L=720n
M9 VB1 net1004 VDD VDD PMOS W=5.76u L=180n
M10 net1004 net1004 VDD VDD PMOS W=720n L=130n
M11 net023 net024 net1007 VSS NMOS W=360n L=130n
M12 net025 net010 net023 VSS NMOS W=720n L=720n
M13 net024 net024 net023 VSS NMOS W=5.76u L=1u
M14 net010 net010 net025 VSS NMOS W=1.44u L=130n
M15 net1007 net1007 VSS VSS NMOS W=720n L=130n
M16 VB2 net025 VSS VSS NMOS W=480n L=180n
M17 net024 VB2 VDD VDD PMOS W=3.84u L=500n
M18 net010 VB2 VDD VDD PMOS W=720n L=130n
M19 net1007 VB2 VDD VDD PMOS W=2.88u L=500n
M20 VB2 VB2 VDD VDD PMOS W=480n L=130n
M21 VIN1 VCLK1 net21 VSS NMOS W=960n L=1u
M22 net22 VCLK2 net23 VSS NMOS W=7.68u L=250n
M23 net22 VCLK1 VSS VSS NMOS W=3.84u L=360n
M24 net21 VCLK2 VSS VSS NMOS W=720n L=500n
C0 net23 VOUT1 10f
C1 net22 net21 10f
.end

* medium_device_add_073
* source_path=corpus/db/medium/997.sp
M3 VOUT1 net25 VDD VDD PMOS W=720n L=180n
M2 net25 net25 VDD VDD PMOS W=480n L=130n
M1 net14 net14 VDD VDD PMOS W=960n L=1u
M0 net11 net14 VDD VDD PMOS W=2.88u L=130n
M9 VOUT1 net11 VSS VSS NMOS W=720n L=1u
M8 net11 net11 VSS VSS NMOS W=720n L=130n
M7 IB1 IB1 VSS VSS NMOS W=720n L=130n
M6 net21 IB1 VSS VSS NMOS W=480n L=250n
M5 net25 VIN1 net21 VSS NMOS W=360n L=500n
M4 net14 VOUT1 net21 VSS NMOS W=5.76u L=250n
C0 VOUT1 VSS 5p
.end

* medium_device_add_074
* source_path=corpus/db/medium/994.sp
M3 VOUT1 net17 VDD VDD PMOS W=2.88u L=720n
M2 net17 IB1 VDD VDD PMOS W=480n L=720n
M1 net11 IB1 VDD VDD PMOS W=480n L=130n
M0 IB1 IB1 VDD VDD PMOS W=480n L=250n
M6 VOUT1 net11 VSS VSS NMOS W=3.84u L=180n
M5 net17 VIN1 VSS VSS NMOS W=360n L=250n
M4 net11 VIN1 VSS VSS NMOS W=1.92u L=500n
C1 net17 VIN1 20f
C0 net11 VIN1 10p
R0 VOUT1 VSS 47k
.end

* medium_device_add_075
* source_path=corpus/db/medium/3247.sp
M0 net9 net9 VSS VSS NMOS W=1.92u L=360n
M1 VOUT1 net9 VSS VSS NMOS W=5.76u L=180n
M2 net20 VSS net16 VSS NMOS W=480n L=720n
M3 net11 net23 net16 VSS NMOS W=480n L=130n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=130n
M5 net9 net11 VDD VDD PMOS W=1.44u L=720n
M6 VOUT1 net20 VDD VDD PMOS W=3.84u L=130n
M7 net20 net20 VDD VDD PMOS W=720n L=250n
M8 net11 net11 VDD VDD PMOS W=7.68u L=720n
M9 VB1 net1005 VSS VSS NMOS W=360n L=500n
M10 net1005 net1005 VSS VSS NMOS W=5.76u L=250n
M11 VB1 VB1 VDD VDD PMOS W=1.44u L=1u
M12 net1005 net1006 VDD VDD PMOS W=5.76u L=130n
M13 net1006 net1006 VDD VDD PMOS W=7.68u L=1u
M14 VB2 net1006 VDD VDD PMOS W=360n L=180n
R0 net15 VSS 3.9k
M15 VB2 VB2 VSS VSS NMOS W=720n L=250n
M16 net1006 VB2 net15 VSS NMOS W=720n L=250n
M17 VIN1 VCLK1 net21 VSS NMOS W=480n L=1u
M18 net22 VCLK2 net23 VSS NMOS W=7.68u L=180n
M19 net22 VCLK1 VSS VSS NMOS W=480n L=250n
M20 net21 VCLK2 VSS VSS NMOS W=960n L=1u
C0 net23 VOUT1 10f
C1 net22 net21 20f
.end

* medium_device_add_076
* source_path=corpus/db/medium/2636.sp
M0 net12 VB1 net37 VDD PMOS W=480n L=500n
M1 net23 VB1 net36 VDD PMOS W=960n L=130n
M2 net10 VB1 net35 VDD PMOS W=7.68u L=250n
M3 VOUT1 VB1 net34 VDD PMOS W=720n L=500n
M4 net37 net12 VDD VDD PMOS W=1.92u L=250n
M5 net36 net23 VDD VDD PMOS W=7.68u L=250n
M6 net35 net12 VDD VDD PMOS W=480n L=1u
M7 net34 net23 VDD VDD PMOS W=1.92u L=180n
M8 net10 net1003 net33 VSS NMOS W=360n L=360n
M9 VOUT1 net1003 net31 VSS NMOS W=480n L=360n
M10 net23 VSS net17 VSS NMOS W=1.44u L=720n
M11 net12 net12 net17 VSS NMOS W=480n L=250n
M12 net17 VB2 VSS VSS NMOS W=7.68u L=1u
M13 net33 net10 VSS VSS NMOS W=5.76u L=360n
M14 net31 net10 VSS VSS NMOS W=960n L=360n
M15 net9 net1003 VSS VSS NMOS W=960n L=130n
M16 net1003 net1003 net9 VSS NMOS W=1.92u L=130n
M17 net1003 net1006 VDD VDD PMOS W=960n L=180n
M18 net1006 net1006 VDD VDD PMOS W=3.84u L=360n
M19 VB3 net1006 VDD VDD PMOS W=360n L=720n
R0 net15 VSS 820
M20 VB3 VB3 VSS VSS NMOS W=960n L=1u
M21 net1006 VB3 net15 VSS NMOS W=360n L=360n
M22 VIN1 VCLK1 net11 VSS NMOS W=720n L=250n
M23 net11 VCLK2 net12 VSS NMOS W=960n L=500n
C0 net12 VOUT1 100f
C1 net11 VSS 500f
.end

* medium_device_add_077
* source_path=corpus/db/medium/2704.sp
M0 net9 net9 VSS VSS NMOS W=720n L=250n
M1 VOUT1 net9 VSS VSS NMOS W=3.84u L=250n
M2 net20 VSS net16 VSS NMOS W=5.76u L=180n
M3 net11 net12 net16 VSS NMOS W=480n L=360n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=500n
M5 net9 net11 VDD VDD PMOS W=360n L=180n
M6 VOUT1 net20 VDD VDD PMOS W=2.88u L=500n
M7 net20 net20 VDD VDD PMOS W=480n L=1u
M8 net11 net11 VDD VDD PMOS W=5.76u L=250n
M9 VB1 net1005 VSS VSS NMOS W=480n L=500n
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=1u
M11 neta net1007 VSS VSS NMOS W=360n L=500n
M12 VB1 VB1 VDD VDD PMOS W=720n L=1u
M13 net1005 neta VDD VDD PMOS W=720n L=130n
M14 neta neta VDD VDD PMOS W=1.44u L=130n
M15 net1007 net1007 VSS VSS NMOS W=7.68u L=1u
M16 net10 net1007 VSS VSS NMOS W=960n L=500n
M17 net1007 net10 VDD VDD PMOS W=1.92u L=130n
R0 VDD net1007 27k
R1 VDD net10 220
M18 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=130n
M19 net11 VCLK2 net12 VSS NMOS W=360n L=360n
C0 net12 VOUT1 1p
C1 net11 VSS 1p
.end

* medium_device_add_078
* source_path=corpus/db/medium/3164.sp
M0 net12 VB1 net37 VDD PMOS W=5.76u L=180n
M1 net23 VB1 net36 VDD PMOS W=480n L=180n
M2 net10 VB1 net35 VDD PMOS W=960n L=130n
M3 VOUT1 VB1 net34 VDD PMOS W=2.88u L=720n
M4 net37 net12 VDD VDD PMOS W=5.76u L=1u
M5 net36 net23 VDD VDD PMOS W=7.68u L=500n
M6 net35 net12 VDD VDD PMOS W=720n L=1u
M7 net34 net23 VDD VDD PMOS W=5.76u L=720n
M8 net10 net1003 net33 VSS NMOS W=1.44u L=360n
M9 VOUT1 net1003 net31 VSS NMOS W=2.88u L=180n
M10 net23 VSS net17 VSS NMOS W=2.88u L=250n
M11 net12 net23 net17 VSS NMOS W=480n L=250n
M12 net17 VB2 VSS VSS NMOS W=1.44u L=180n
M13 net33 net10 VSS VSS NMOS W=480n L=720n
M14 net31 net10 VSS VSS NMOS W=7.68u L=180n
M15 net9 net1003 VSS VSS NMOS W=960n L=720n
M16 net1003 net1003 net9 VSS NMOS W=360n L=1u
M17 net1003 net1006 VDD VDD PMOS W=5.76u L=360n
M18 net1006 VB3 VSS VSS NMOS W=1.92u L=1u
M19 VB3 VB3 VSS VSS NMOS W=7.68u L=500n
M20 net1006 net1006 VDD VDD PMOS W=7.68u L=360n
M21 VB3 net1006 VDD VDD PMOS W=2.88u L=360n
M22 VIN1 VCLK1 net21 VSS NMOS W=7.68u L=130n
M23 net22 VCLK2 net23 VSS NMOS W=960n L=720n
M24 net22 VCLK1 VSS VSS NMOS W=720n L=180n
M25 net21 VCLK2 VSS VSS NMOS W=7.68u L=180n
C0 net23 VOUT1 2p
C1 net22 net21 200f
.end

* medium_device_add_079
* source_path=corpus/db/medium/2793.sp
M0 VOUT1 VSS net16 VSS NMOS W=960n L=250n
M1 net1004 net12 net16 VSS NMOS W=360n L=360n
M2 net16 net1005 VSS VSS NMOS W=7.68u L=250n
M3 VOUT1 net1004 VDD VDD PMOS W=1.44u L=360n
M4 net1004 net1004 VDD VDD PMOS W=480n L=130n
M5 net1005 net1005 VSS VSS NMOS W=1.92u L=1u
M6 net1004 net1007 VSS VSS NMOS W=5.76u L=500n
M7 net1005 net1004 VDD VDD PMOS W=5.76u L=720n
M8 net1004 net1004 VDD VDD PMOS W=3.84u L=250n
M9 net1007 net1007 VSS VSS NMOS W=1.92u L=180n
M10 net10 net1007 VSS VSS NMOS W=2.88u L=360n
M11 net1007 net10 VDD VDD PMOS W=480n L=720n
R0 VDD net1007 56k
R1 VDD net10 100
M12 VIN1 VCLK1 net11 VSS NMOS W=480n L=720n
M13 net11 VCLK2 net12 VSS NMOS W=720n L=250n
C0 net12 VOUT1 1p
C1 net11 VSS 100f
.end

* medium_device_add_080
* source_path=corpus/db/medium/2255.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=1u
M1 net10 net9 VSS VSS NMOS W=960n L=130n
M2 net20 VREF1 net16 VSS NMOS W=960n L=500n
M3 net11 net7 net16 VSS NMOS W=1.44u L=250n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=360n
M5 net9 net11 VDD VDD PMOS W=360n L=1u
M6 net10 net20 VDD VDD PMOS W=7.68u L=250n
M7 net20 net20 VDD VDD PMOS W=7.68u L=250n
M8 net11 net11 VDD VDD PMOS W=3.84u L=1u
M9 VB1 net1005 VSS VSS NMOS W=5.76u L=130n
M10 net1005 net1005 VSS VSS NMOS W=480n L=500n
M11 neta net1007 VSS VSS NMOS W=360n L=1u
M12 VB1 VB1 VDD VDD PMOS W=720n L=500n
M13 net1005 neta VDD VDD PMOS W=360n L=500n
M14 neta neta VDD VDD PMOS W=3.84u L=1u
R0 VDD net1007 270
M15 net9 net1007 VSS VSS NMOS W=480n L=360n
M16 net1007 net1007 VSS VSS NMOS W=2.88u L=250n
M17 net9 net9 VDD VDD PMOS W=360n L=180n
M18 net1007 net9 VDD VDD PMOS W=7.68u L=1u
M19 VIN1 net10 VOUT1 VOUT1 NMOS W=360n L=360n
R1 net11 VSS 18k
R2 net7 VSS 4.7k
R3 VOUT1 net7 120
C0 VOUT1 net11 10f
.end

* complex_device_add_081
* source_path=corpus/db/complex/1337.sp
M0 net38 net17 VDD VDD PMOS W=1.44u L=180n
M1 net17 net17 VDD VDD PMOS W=3.84u L=500n
M2 net9 net35 net13 net22 PMOS W=720n L=250n
M3 net15 VREF1 net13 net22 PMOS W=1.92u L=1u
M4 net13 net1004 VDD VDD PMOS W=960n L=720n
M5 net38 net9 VSS VSS NMOS W=2.88u L=720n
M6 net17 net15 VSS VSS NMOS W=5.76u L=130n
M7 net9 net9 VSS VSS NMOS W=480n L=720n
M8 net15 net15 VSS VSS NMOS W=2.88u L=1u
M9 VB1 VB1 VSS VSS NMOS W=360n L=360n
M10 net1004 net6 VSS VSS NMOS W=960n L=250n
M11 net6 net6 VSS VSS NMOS W=1.92u L=130n
M12 VB1 net1004 VDD VDD PMOS W=1.92u L=720n
M13 net1004 net1004 VDD VDD PMOS W=3.84u L=1u
M14 net6 net1006 VDD VDD PMOS W=7.68u L=500n
M15 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M16 VB2 net1006 VDD VDD PMOS W=480n L=360n
R0 net15 VSS 470
M17 VB2 VB2 VSS VSS NMOS W=7.68u L=1u
M18 net1006 VB2 net15 VSS NMOS W=360n L=130n
M19 net33 net18 net014 net014 PMOS W=960n L=130n
M20 net18 net18 net014 net014 PMOS W=1.44u L=180n
M21 net27 net38 net014 net014 PMOS W=1.92u L=1u
M22 net20 VCONT5 VOUT1 VOUT1 PMOS W=720n L=250n
M23 net15 VCONT3 VIN1 VIN1 PMOS W=480n L=360n
M24 net33 VCONT2 VIN1 VIN1 PMOS W=720n L=500n
M25 net014 VCONT1 VIN1 VIN1 PMOS W=360n L=180n
C0 VOUT1 VSS 200f
C1 VOUT1 net36 10f
C2 net33 net15 20f
L0 net33 net20 68n
M26 net27 VB3 VSS VSS NMOS W=5.76u L=1u
M27 net18 net27 VSS VSS NMOS W=1.92u L=360n
M28 net27 net27 VSS VSS NMOS W=5.76u L=1u
M29 net20 VCONT4 VSS VSS NMOS W=1.44u L=250n
R1 net35 VSS 82k
R2 VOUT1 net35 8.2k
D0 net36 net15 DIODE
.end

* complex_device_add_082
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

* complex_device_add_083
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr1_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=5.76u L=180n
M1 net3 net4 net5 gnd! NMOS W=1.44u L=720n
M2 net2 net6 net7 gnd! NMOS W=2.88u L=360n
M3 net5 net8 net7 gnd! NMOS W=480n L=720n
M4 net7 net9 gnd! gnd! NMOS W=960n L=360n
M5 net0 net10 net11 vdd PMOS W=1.92u L=250n
M6 net3 net12 net13 vdd PMOS W=1.44u L=1u
M7 net11 net14 vdd! vdd! PMOS W=1.92u L=720n
M8 net13 net14 vdd! vdd! PMOS W=360n L=180n
M9 net10 net15 vdd! vdd! PMOS W=5.76u L=500n
M10 net12 net15 vdd! vdd! PMOS W=7.68u L=720n
M11 net16 net17 gnd! gnd! NMOS W=720n L=250n
M12 net10 net11 net16 gnd! NMOS W=2.88u L=180n
M13 net12 net13 net16 gnd! NMOS W=7.68u L=720n
M14 net4 net18 vdd! vdd! PMOS W=360n L=1u
M15 net1 net18 vdd! vdd! PMOS W=1.92u L=130n
M16 net19 net20 gnd! gnd! NMOS W=2.88u L=720n
M17 net4 net5 net19 gnd! NMOS W=1.92u L=250n
M18 net1 net2 net19 gnd! NMOS W=480n L=360n
M19 net14 net21 gnd! gnd! NMOS W=7.68u L=720n
M20 net14 net14 vdd! vdd! PMOS W=360n L=500n
M21 net21 net21 gnd! gnd! NMOS W=3.84u L=360n
.end

* complex_device_add_084
* source_path=corpus/db/complex/3456.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=180n
M1 VOUT1 net9 VSS VSS NMOS W=960n L=1u
M2 net20 net93 net16 VSS NMOS W=360n L=720n
M3 net11 VOUT1 net16 VSS NMOS W=5.76u L=1u
M4 net16 net1005 VSS VSS NMOS W=2.88u L=720n
M5 net9 net11 VDD VDD PMOS W=1.92u L=720n
M6 VOUT1 net20 VDD VDD PMOS W=7.68u L=180n
M7 net20 net20 VDD VDD PMOS W=7.68u L=500n
M8 net11 net11 VDD VDD PMOS W=480n L=250n
M9 net1005 net1005 VSS VSS NMOS W=960n L=360n
M10 VB1 net6 VSS VSS NMOS W=7.68u L=250n
M11 net6 net6 VSS VSS NMOS W=1.92u L=1u
M12 net1005 VB1 VDD VDD PMOS W=720n L=1u
M13 VB1 VB1 VDD VDD PMOS W=360n L=130n
M14 net6 net1006 VDD VDD PMOS W=720n L=1u
M15 net023 net024 VB2 VSS NMOS W=3.84u L=1u
M16 net025 net010 net023 VSS NMOS W=1.44u L=180n
M17 net024 net024 net023 VSS NMOS W=360n L=720n
M18 net010 net010 net025 VSS NMOS W=480n L=130n
M19 VB2 VB2 VSS VSS NMOS W=480n L=130n
M20 net1006 net025 VSS VSS NMOS W=1.44u L=130n
M21 net024 net1006 VDD VDD PMOS W=480n L=500n
M22 net010 net1006 VDD VDD PMOS W=7.68u L=130n
M23 VB2 net1006 VDD VDD PMOS W=480n L=1u
M24 net1006 net1006 VDD VDD PMOS W=1.44u L=1u
M25 net97 VCLK3 VSS VSS NMOS W=7.68u L=1u
M26 net94 VCLK2 VSS VSS NMOS W=7.68u L=500n
M27 net97 VCLK4 VOUT1 VSS NMOS W=480n L=360n
M28 net94 VCLK1 VOUT1 VOUT1 NMOS W=2.88u L=500n
M29 VIN1 VCLK2 net95 VSS NMOS W=5.76u L=180n
M30 net95 VCLK1 VSS VSS NMOS W=5.76u L=720n
M31 VIN2 VCLK2 net96 VSS NMOS W=720n L=180n
M32 net92 VCLK2 VSS VSS NMOS W=1.44u L=130n
M33 net92 VCLK1 VSS VSS NMOS W=5.76u L=720n
M34 net93 VCLK4 net91 VSS NMOS W=2.88u L=250n
M35 net96 VCLK1 VSS VSS NMOS W=720n L=130n
M36 net91 VCLK3 VSS VSS NMOS W=1.44u L=500n
C0 net97 VOUT1 500f
C1 VOUT1 net94 2p
C2 VOUT1 net95 500f
C3 net92 net93 1p
C4 net93 net96 10p
C5 VSS net91 10p
.end

* complex_device_add_085
* source_path=corpus/db/complex/2346.sp
M0 net9 net9 VSS VSS NMOS W=720n L=500n
M1 net14 net9 VSS VSS NMOS W=2.88u L=500n
M2 net20 VREF1 net16 VSS NMOS W=1.92u L=250n
M3 net11 net38 net16 VSS NMOS W=1.92u L=360n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=360n
M5 net9 net11 VDD VDD PMOS W=5.76u L=720n
M6 net14 net20 VDD VDD PMOS W=360n L=130n
M7 net20 net20 VDD VDD PMOS W=720n L=500n
M8 net11 net11 VDD VDD PMOS W=720n L=130n
M9 VB1 net1005 VSS VSS NMOS W=360n L=1u
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=1u
M11 neta net1007 VSS VSS NMOS W=720n L=720n
M12 VB1 VB1 VDD VDD PMOS W=7.68u L=720n
M13 net1005 neta VDD VDD PMOS W=960n L=250n
M14 neta neta VDD VDD PMOS W=1.44u L=360n
M15 net1007 net1007 VSS VSS NMOS W=2.88u L=130n
M16 net10 net1007 VSS VSS NMOS W=2.88u L=360n
M17 net1007 net10 VDD VDD PMOS W=1.92u L=720n
R0 VDD net1007 2.2k
R1 VDD net10 27k
R2 VOUT1 VSS 150
R3 net44 VSS 560
R4 net38 VSS 2.2k
R5 VOUT1 net38 68k
C0 VOUT1 net44 10f
M18 net30 net16 VSS VSS NMOS W=5.76u L=500n
M19 net24 net14 IB1 IB1 NMOS W=1.92u L=130n
M20 VDD net17 net30 VSS NMOS W=960n L=500n
M21 net16 net16 VSS VSS NMOS W=720n L=1u
M22 VIN1 net30 VOUT1 VOUT1 NMOS W=360n L=500n
M23 VSS IB1 net30 VSS PMOS W=5.76u L=500n
M24 net30 net24 VDD VDD PMOS W=1.44u L=500n
M25 net24 net24 VDD VDD PMOS W=360n L=360n
M26 net16 net14 net17 VDD PMOS W=720n L=500n
M27 net17 VB2 VDD VDD PMOS W=7.68u L=180n
.end

* complex_device_add_086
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

* complex_device_add_087
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=3.84u L=250n
M1 net1 net0 gnd! gnd! NMOS W=360n L=1u
M2 net2 net3 net4 gnd! NMOS W=3.84u L=360n
M3 net5 net6 net4 gnd! NMOS W=3.84u L=500n
M4 net4 net7 gnd! gnd! NMOS W=960n L=250n
M5 net0 net5 vdd! vdd! PMOS W=7.68u L=130n
M6 net1 net2 vdd! vdd! PMOS W=3.84u L=130n
M7 net2 net2 vdd! vdd! PMOS W=480n L=1u
M8 net5 net5 vdd! vdd! PMOS W=480n L=180n
M9 net8 net7 gnd! gnd! NMOS W=360n L=500n
M10 net7 net7 gnd! gnd! NMOS W=360n L=500n
M11 net8 net8 vdd! vdd! PMOS W=360n L=500n
M12 net7 net9 vdd! vdd! PMOS W=360n L=130n
M13 net9 net10 net11 gnd! NMOS W=2.88u L=180n
M14 net10 net11 gnd! gnd! NMOS W=1.44u L=1u
M15 net11 net12 gnd! gnd! NMOS W=480n L=360n
M16 net12 net12 gnd! gnd! NMOS W=2.88u L=180n
M17 net9 net9 vdd! vdd! PMOS W=2.88u L=500n
M18 net10 net9 vdd! vdd! PMOS W=3.84u L=360n
M19 net12 net9 vdd! vdd! PMOS W=3.84u L=180n
.end

* complex_device_add_088
* source_path=corpus/db/complex/2304.sp
M0 net27 net12 VSS VSS NMOS W=2.88u L=500n
M1 net21 net12 VSS VSS NMOS W=1.92u L=180n
M2 net12 net1003 net27 VSS NMOS W=2.88u L=130n
M3 net14 net1003 net21 VSS NMOS W=480n L=500n
M4 net32 VREF1 net10 VSS NMOS W=720n L=180n
M5 net26 net38 net10 VSS NMOS W=960n L=130n
M6 net10 VB2 VSS VSS NMOS W=1.44u L=180n
M7 net12 VB3 net26 VDD PMOS W=480n L=500n
M8 net14 VB3 net32 VDD PMOS W=720n L=720n
M9 net32 VB1 VDD VDD PMOS W=3.84u L=130n
M10 net26 VB1 VDD VDD PMOS W=720n L=1u
M11 net9 net1003 VSS VSS NMOS W=2.88u L=250n
M12 net1003 net1003 net9 VSS NMOS W=960n L=1u
M13 net1003 net1006 VDD VDD PMOS W=480n L=130n
M14 net023 net024 VB4 VSS NMOS W=2.88u L=250n
M15 net025 net010 net023 VSS NMOS W=480n L=180n
M16 net024 net024 net023 VSS NMOS W=360n L=500n
M17 net010 net010 net025 VSS NMOS W=480n L=360n
M18 VB4 VB4 VSS VSS NMOS W=480n L=720n
M19 net1006 net025 VSS VSS NMOS W=3.84u L=360n
M20 net024 net1006 VDD VDD PMOS W=960n L=130n
M21 net010 net1006 VDD VDD PMOS W=960n L=1u
M22 VB4 net1006 VDD VDD PMOS W=360n L=500n
M23 net1006 net1006 VDD VDD PMOS W=960n L=360n
R0 VOUT1 VSS 100k
R1 net44 VSS 330
R2 net38 VSS 18k
R3 VOUT1 net38 180
C0 VOUT1 net44 5p
M24 net30 net16 VSS VSS NMOS W=480n L=250n
M25 net24 net14 IB1 IB1 NMOS W=2.88u L=130n
M26 VDD net17 net30 VSS NMOS W=2.88u L=720n
M27 net16 net16 VSS VSS NMOS W=480n L=180n
M28 VIN1 net30 VOUT1 VOUT1 NMOS W=3.84u L=500n
M29 VSS IB1 net30 VSS PMOS W=360n L=500n
M30 net30 net24 VDD VDD PMOS W=1.44u L=250n
M31 net24 net24 VDD VDD PMOS W=1.44u L=360n
M32 net16 net14 net17 VDD PMOS W=1.44u L=130n
M33 net17 VB5 VDD VDD PMOS W=960n L=720n
.end

* complex_device_add_089
* source_path=corpus/db/complex/3384.sp
M0 VOUT1 VSS net13 VSS NMOS W=1.44u L=500n
M1 net11 net23 net13 VSS NMOS W=720n L=130n
M2 net13 net1005 VSS VSS NMOS W=1.92u L=720n
M3 net11 net18 net19 VDD PMOS W=1.44u L=500n
M4 VOUT1 net18 net20 VDD PMOS W=960n L=180n
M5 net20 net11 VDD VDD PMOS W=720n L=360n
M6 net19 net11 VDD VDD PMOS W=3.84u L=180n
M7 VB1 net1005 VSS VSS NMOS W=480n L=360n
M8 net1005 net1005 VSS VSS NMOS W=2.88u L=1u
M9 neta net1007 VSS VSS NMOS W=1.44u L=360n
M10 VB1 VB1 VDD VDD PMOS W=720n L=250n
M11 net1005 neta VDD VDD PMOS W=1.44u L=1u
M12 neta neta VDD VDD PMOS W=360n L=1u
M13 net023 net024 net1007 VSS NMOS W=480n L=180n
M14 net025 net010 net023 VSS NMOS W=360n L=130n
M15 net024 net024 net023 VSS NMOS W=480n L=360n
M16 net010 net010 net025 VSS NMOS W=5.76u L=180n
M17 net1007 net1007 VSS VSS NMOS W=3.84u L=250n
M18 VB2 net025 VSS VSS NMOS W=1.44u L=360n
M19 net024 VB2 VDD VDD PMOS W=1.44u L=180n
M20 net010 VB2 VDD VDD PMOS W=2.88u L=720n
M21 net1007 VB2 VDD VDD PMOS W=2.88u L=500n
M22 VB2 VB2 VDD VDD PMOS W=1.92u L=1u
M23 VIN1 VCLK1 net21 VSS NMOS W=1.44u L=360n
M24 net22 VCLK2 net23 VSS NMOS W=1.92u L=500n
M25 net22 VCLK1 VSS VSS NMOS W=3.84u L=130n
M26 net21 VCLK2 VSS VSS NMOS W=720n L=360n
C0 net23 VOUT1 20f
C1 net22 net21 20f
.end

* complex_device_add_090
* source_path=corpus/db/complex/2291.sp
M0 net27 net12 VSS VSS NMOS W=360n L=1u
M1 net21 net12 VSS VSS NMOS W=1.44u L=500n
M2 net12 net1003 net27 VSS NMOS W=720n L=500n
M3 net14 net1003 net21 VSS NMOS W=7.68u L=1u
M4 net32 VREF1 net10 VSS NMOS W=1.44u L=250n
M5 net26 net38 net10 VSS NMOS W=3.84u L=180n
M6 net10 net1001 VSS VSS NMOS W=5.76u L=250n
M7 net12 VB2 net26 VDD PMOS W=480n L=500n
M8 net14 VB2 net32 VDD PMOS W=7.68u L=360n
M9 net32 VB1 VDD VDD PMOS W=5.76u L=500n
M10 net26 VB1 VDD VDD PMOS W=1.44u L=130n
M11 net1003 net1003 net1001 VSS NMOS W=7.68u L=360n
M12 net1001 net1001 VSS VSS NMOS W=3.84u L=180n
M13 net1003 net1006 VDD VDD PMOS W=7.68u L=360n
R0 net1006 VSS 330
M14 net1006 net1006 VDD VDD PMOS W=960n L=180n
R1 VOUT1 VSS 1.8k
R2 net44 VSS 22k
R3 net38 VSS 47k
R4 VOUT1 net38 100
C0 VOUT1 net44 10p
M15 net30 net16 VSS VSS NMOS W=3.84u L=360n
M16 net24 net14 IB1 IB1 NMOS W=480n L=500n
M17 VDD net17 net30 VSS NMOS W=5.76u L=360n
M18 net16 net16 VSS VSS NMOS W=1.92u L=1u
M19 VIN1 net30 VOUT1 VOUT1 NMOS W=3.84u L=1u
M20 VSS IB1 net30 VSS PMOS W=960n L=1u
M21 net30 net24 VDD VDD PMOS W=1.92u L=250n
M22 net24 net24 VDD VDD PMOS W=960n L=500n
M23 net16 net14 net17 VDD PMOS W=960n L=130n
M24 net17 VB3 VDD VDD PMOS W=1.92u L=720n
.end

* complex_device_add_091
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr9_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=480n L=500n
M1 net3 net4 net5 gnd! NMOS W=720n L=720n
M2 net2 net6 net7 gnd! NMOS W=1.92u L=180n
M3 net5 net8 net7 gnd! NMOS W=1.44u L=360n
M4 net7 net9 gnd! gnd! NMOS W=7.68u L=720n
M5 net0 net10 net11 vdd PMOS W=7.68u L=130n
M6 net3 net12 net13 vdd PMOS W=1.92u L=360n
M7 net11 net14 vdd! vdd! PMOS W=960n L=250n
M8 net13 net14 vdd! vdd! PMOS W=360n L=130n
M9 net10 net15 vdd! vdd! PMOS W=1.92u L=130n
M10 net12 net15 vdd! vdd! PMOS W=720n L=180n
M11 net16 net17 gnd! gnd! NMOS W=360n L=130n
M12 net10 net11 net16 gnd! NMOS W=2.88u L=180n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=360n
M14 net4 net18 vdd! vdd! PMOS W=1.44u L=180n
M15 net1 net18 vdd! vdd! PMOS W=5.76u L=250n
M16 net19 net20 gnd! gnd! NMOS W=7.68u L=500n
M17 net4 net5 net19 gnd! NMOS W=360n L=180n
M18 net1 net2 net19 gnd! NMOS W=960n L=360n
M19 net14 net21 gnd! gnd! NMOS W=360n L=720n
M20 net14 net14 vdd! vdd! PMOS W=480n L=1u
M21 net21 net21 net22 gnd! NMOS W=960n L=360n
.end

* complex_device_add_092
* source_path=corpus/db/complex/1224.sp
M0 net27 net12 VSS VSS NMOS W=960n L=720n
M1 net21 net12 VSS VSS NMOS W=1.44u L=1u
M2 net12 net1003 net27 VSS NMOS W=720n L=1u
M3 net38 net1003 net21 VSS NMOS W=960n L=720n
M4 net32 VREF1 net10 VSS NMOS W=480n L=1u
M5 net26 net35 net10 VSS NMOS W=3.84u L=1u
M6 net10 VB2 VSS VSS NMOS W=7.68u L=360n
M7 net12 VB3 net26 VDD PMOS W=7.68u L=1u
M8 net38 VB3 net32 VDD PMOS W=480n L=720n
M9 net32 VB1 VDD VDD PMOS W=720n L=180n
M10 net26 VB1 VDD VDD PMOS W=480n L=130n
M11 net9 net1003 VSS VSS NMOS W=2.88u L=1u
M12 net1003 net1003 net9 VSS NMOS W=5.76u L=360n
M13 net1003 net1006 VDD VDD PMOS W=3.84u L=500n
M14 net023 net024 VB4 VSS NMOS W=1.44u L=500n
M15 net025 net010 net023 VSS NMOS W=3.84u L=720n
M16 net024 net024 net023 VSS NMOS W=7.68u L=500n
M17 net010 net010 net025 VSS NMOS W=720n L=500n
M18 VB4 VB4 VSS VSS NMOS W=7.68u L=720n
M19 net1006 net025 VSS VSS NMOS W=2.88u L=250n
M20 net024 net1006 VDD VDD PMOS W=7.68u L=250n
M21 net010 net1006 VDD VDD PMOS W=1.92u L=720n
M22 VB4 net1006 VDD VDD PMOS W=1.44u L=130n
M23 net1006 net1006 VDD VDD PMOS W=720n L=500n
M24 net33 net18 net014 net014 PMOS W=960n L=1u
M25 net18 net18 net014 net014 PMOS W=1.92u L=180n
M26 net27 net38 net014 net014 PMOS W=1.44u L=1u
M27 net20 VCONT5 VOUT1 VOUT1 PMOS W=7.68u L=130n
M28 net15 VCONT3 VIN1 VIN1 PMOS W=1.92u L=500n
M29 net33 VCONT2 VIN1 VIN1 PMOS W=360n L=130n
M30 net014 VCONT1 VIN1 VIN1 PMOS W=1.44u L=250n
C0 VOUT1 VSS 50f
C1 VOUT1 net36 1p
C2 net33 net15 2p
L0 net33 net20 1n
M31 net27 VB5 VSS VSS NMOS W=480n L=250n
M32 net18 net27 VSS VSS NMOS W=2.88u L=130n
M33 net27 net27 VSS VSS NMOS W=480n L=180n
M34 net20 VCONT4 VSS VSS NMOS W=720n L=250n
R0 net35 VSS 6.8k
R1 VOUT1 net35 100k
D0 net36 net15 DIODE
.end

* complex_device_add_093
* source_path=corpus/db/complex/1208.sp
M0 net025 net012 VDD VDD PMOS W=720n L=360n
M1 net024 net012 VDD VDD PMOS W=720n L=250n
M2 net38 VB1 net025 VDD PMOS W=1.92u L=250n
M3 net012 VB1 net024 VDD PMOS W=1.44u L=720n
M4 net11 net35 net14 net27 PMOS W=3.84u L=1u
M5 net16 VREF1 net14 net27 PMOS W=360n L=500n
M6 net14 VB2 VDD VDD PMOS W=720n L=130n
M7 net29 net11 VSS VSS NMOS W=7.68u L=130n
M8 net32 net16 VSS VSS NMOS W=3.84u L=500n
M9 net33 net11 VSS VSS NMOS W=2.88u L=720n
M10 net26 net16 VSS VSS NMOS W=1.44u L=250n
M11 net38 net1003 net29 VSS NMOS W=360n L=130n
M12 net012 net1003 net32 VSS NMOS W=1.44u L=180n
M13 net11 net1003 net33 VSS NMOS W=2.88u L=250n
M14 net16 net1003 net26 VSS NMOS W=960n L=250n
M15 net9 net1003 VSS VSS NMOS W=1.92u L=130n
M16 net1003 net1003 net9 VSS NMOS W=3.84u L=720n
M17 net1003 net1006 VDD VDD PMOS W=1.92u L=720n
M18 net1006 VB4 VB3 VSS NMOS W=1.44u L=360n
M19 VB4 VB3 VSS VSS NMOS W=3.84u L=250n
M20 VB3 net15 VSS VSS NMOS W=480n L=1u
M21 net15 net15 VSS VSS NMOS W=960n L=720n
M22 net1006 net1006 VDD VDD PMOS W=7.68u L=1u
M23 VB4 net1006 VDD VDD PMOS W=1.44u L=720n
M24 net15 net1006 VDD VDD PMOS W=720n L=1u
M25 net33 net18 net014 net014 PMOS W=960n L=1u
M26 net18 net18 net014 net014 PMOS W=720n L=180n
M27 net27 net38 net014 net014 PMOS W=1.92u L=130n
M28 net20 VCONT5 VOUT1 VOUT1 PMOS W=360n L=130n
M29 net15 VCONT3 VIN1 VIN1 PMOS W=480n L=720n
M30 net33 VCONT2 VIN1 VIN1 PMOS W=5.76u L=250n
M31 net014 VCONT1 VIN1 VIN1 PMOS W=3.84u L=130n
C0 VOUT1 VSS 50f
C1 VOUT1 net36 5p
C2 net33 net15 1p
L0 net33 net20 3.3n
M32 net27 VB5 VSS VSS NMOS W=7.68u L=130n
M33 net18 net27 VSS VSS NMOS W=5.76u L=720n
M34 net27 net27 VSS VSS NMOS W=720n L=130n
M35 net20 VCONT4 VSS VSS NMOS W=5.76u L=1u
R0 net35 VSS 560
R1 VOUT1 net35 2.7k
D0 net36 net15 DIODE
.end

* complex_device_add_094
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

* complex_device_add_095
* source_path=corpus/db/complex/2364.sp
M0 net12 VB1 net37 VDD PMOS W=2.88u L=500n
M1 net23 VB1 net36 VDD PMOS W=1.92u L=1u
M2 net10 VB1 net35 VDD PMOS W=1.44u L=500n
M3 net9 VB1 net34 VDD PMOS W=7.68u L=360n
M4 net37 net12 VDD VDD PMOS W=480n L=360n
M5 net36 net23 VDD VDD PMOS W=2.88u L=720n
M6 net35 net12 VDD VDD PMOS W=3.84u L=720n
M7 net34 net23 VDD VDD PMOS W=960n L=720n
M8 net10 net1003 net33 VSS NMOS W=5.76u L=360n
M9 net9 net1003 net31 VSS NMOS W=7.68u L=360n
M10 net23 VREF1 net17 VSS NMOS W=360n L=360n
M11 net12 net9 net17 VSS NMOS W=720n L=500n
M12 net17 VB2 VSS VSS NMOS W=720n L=360n
M13 net33 net10 VSS VSS NMOS W=720n L=130n
M14 net31 net10 VSS VSS NMOS W=5.76u L=250n
M15 net9 net1003 VSS VSS NMOS W=480n L=250n
M16 net1003 net1003 net9 VSS NMOS W=1.92u L=180n
M17 net1003 net1006 VDD VDD PMOS W=480n L=720n
R0 VDD net6 47k
R1 net1006 VSS 12k
M18 net1006 net1006 net6 VDD PMOS W=360n L=360n
M19 VOUT2 net12 VOUT1 VDD PMOS W=480n L=500n
M20 VOUT1 VOUT2 VIN1 VDD PMOS W=720n L=1u
M21 net25 net9 net28 VDD PMOS W=3.84u L=1u
M22 net28 VB4 VIN1 VDD PMOS W=3.84u L=250n
M23 net12 net12 net29 VDD PMOS W=7.68u L=720n
M24 net29 net9 VIN1 VDD PMOS W=1.44u L=1u
M25 VOUT2 net25 VSS VSS NMOS W=5.76u L=130n
M26 VOUT2 VB3 VSS VSS NMOS W=1.92u L=250n
M27 net25 net25 VSS VSS NMOS W=5.76u L=720n
M28 net12 VB3 VSS VSS NMOS W=2.88u L=130n
.end

* complex_device_add_096
* source_path=corpus/db/complex/2534.sp
M0 net9 net9 VSS VSS NMOS W=2.88u L=250n
M1 net8 net9 VSS VSS NMOS W=480n L=130n
M2 net20 net38 net16 VSS NMOS W=7.68u L=720n
M3 net11 VREF1 net16 VSS NMOS W=2.88u L=360n
M4 net16 net1005 VSS VSS NMOS W=360n L=1u
M5 net9 net11 VIN1 VIN1 PMOS W=5.76u L=500n
M6 net8 net20 VIN1 VIN1 PMOS W=960n L=500n
M7 net20 net20 VIN1 VIN1 PMOS W=5.76u L=720n
M8 net11 net11 VIN1 VIN1 PMOS W=1.44u L=250n
M9 VB1 net1005 VSS VSS NMOS W=720n L=130n
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=1u
M11 neta net1007 VSS VSS NMOS W=7.68u L=720n
M12 VB1 VB1 VIN1 VIN1 PMOS W=720n L=720n
M13 net1005 neta VIN1 VIN1 PMOS W=3.84u L=250n
M14 neta neta VIN1 VIN1 PMOS W=720n L=1u
R0 net1007 net7 68k
R1 VIN1 net7 39k
R2 VIN1 net1007 18k
M15 net7 net1007 VSS VSS NMOS W=2.88u L=180n
M16 net1007 net1007 VSS VSS NMOS W=2.88u L=720n
M17 VOUT1 net36 VIN1 VIN1 PMOS W=1.44u L=180n
M18 net36 net34 VIN1 VIN1 PMOS W=7.68u L=130n
M19 net34 net34 VIN1 VIN1 PMOS W=1.44u L=250n
M20 net26 net26 VIN1 VIN1 PMOS W=1.44u L=500n
M21 net20 net20 VIN1 VIN1 PMOS W=3.84u L=180n
M22 net17 net20 VIN1 VIN1 PMOS W=7.68u L=250n
M23 net11 VB4 VIN1 VIN1 PMOS W=5.76u L=720n
M24 net36 net11 VSS VSS NMOS W=1.92u L=720n
M25 net34 net8 VSS VSS NMOS W=960n L=360n
M26 net25 VB2 VSS VSS NMOS W=3.84u L=720n
M27 net20 VB3 net25 VSS NMOS W=2.88u L=130n
M28 net26 net17 net25 VSS NMOS W=5.76u L=720n
M29 net17 net8 VSS VSS NMOS W=960n L=500n
M30 net11 net11 VSS VSS NMOS W=7.68u L=130n
M31 net11 net8 VSS VSS NMOS W=360n L=360n
C0 VOUT1 net38 200f
C1 VOUT1 net8 10f
C2 net8 net17 5p
R3 net38 VSS 470
R4 VOUT1 net38 2.7k
.end

* complex_device_add_097
* source_path=corpus/db/complex/3171.sp
M0 net025 net012 VDD VDD PMOS W=7.68u L=1u
M1 net024 net012 VDD VDD PMOS W=5.76u L=720n
M2 VOUT1 VB1 net025 VDD PMOS W=2.88u L=1u
M3 net012 VB1 net024 VDD PMOS W=480n L=720n
M4 net11 net23 net14 net27 PMOS W=360n L=1u
M5 net16 VSS net14 net27 PMOS W=960n L=250n
M6 net14 VB2 VDD VDD PMOS W=960n L=180n
M7 net29 net11 VSS VSS NMOS W=5.76u L=720n
M8 net32 net16 VSS VSS NMOS W=1.92u L=180n
M9 net33 net11 VSS VSS NMOS W=2.88u L=720n
M10 net26 net16 VSS VSS NMOS W=2.88u L=180n
M11 VOUT1 net1003 net29 VSS NMOS W=2.88u L=1u
M12 net012 net1003 net32 VSS NMOS W=1.44u L=500n
M13 net11 net1003 net33 VSS NMOS W=960n L=720n
M14 net16 net1003 net26 VSS NMOS W=3.84u L=180n
M15 net9 net1003 VSS VSS NMOS W=960n L=1u
M16 net1003 net1003 net9 VSS NMOS W=1.44u L=180n
M17 net1003 net1006 VDD VDD PMOS W=1.44u L=250n
M18 net1006 VB3 VSS VSS NMOS W=3.84u L=360n
M19 net010 VB3 VSS VSS NMOS W=7.68u L=720n
M20 net1006 net1006 VDD VDD PMOS W=1.44u L=250n
M21 VB3 net1006 VDD VDD PMOS W=1.44u L=360n
R0 VB3 net010 12k
M22 VIN1 VCLK1 net21 VSS NMOS W=960n L=180n
M23 net22 VCLK2 net23 VSS NMOS W=720n L=180n
M24 net22 VCLK1 VSS VSS NMOS W=2.88u L=130n
M25 net21 VCLK2 VSS VSS NMOS W=960n L=180n
C0 net23 VOUT1 500f
C1 net22 net21 10f
.end

* complex_device_add_098
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr4_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=5.76u L=180n
M1 net4 net5 net2 net3 PMOS W=360n L=500n
M2 net2 net6 vdd! vdd! PMOS W=480n L=500n
M3 net0 net7 net8 gnd! NMOS W=1.44u L=130n
M4 net4 net7 net9 gnd! NMOS W=960n L=180n
M5 net8 net4 gnd! gnd! NMOS W=360n L=130n
M6 net9 net4 gnd! gnd! NMOS W=960n L=180n
M7 net6 net10 gnd! gnd! NMOS W=1.92u L=1u
M8 net10 net10 gnd! gnd! NMOS W=2.88u L=180n
M9 net11 net12 gnd! gnd! NMOS W=480n L=360n
M10 net6 net6 vdd! vdd! PMOS W=2.88u L=720n
M11 net10 net11 vdd! vdd! PMOS W=7.68u L=130n
M12 net11 net11 vdd! vdd! PMOS W=5.76u L=1u
M13 net13 net14 net12 gnd! NMOS W=7.68u L=1u
M14 net15 net16 net13 gnd! NMOS W=360n L=1u
M15 net14 net14 net13 gnd! NMOS W=480n L=360n
M16 net16 net16 net15 gnd! NMOS W=720n L=130n
M17 net12 net12 gnd! gnd! NMOS W=7.68u L=180n
M18 net17 net15 gnd! gnd! NMOS W=720n L=360n
M19 net14 net17 vdd! vdd! PMOS W=720n L=130n
M20 net16 net17 vdd! vdd! PMOS W=5.76u L=360n
M21 net12 net17 vdd! vdd! PMOS W=5.76u L=1u
M22 net17 net17 vdd! vdd! PMOS W=2.88u L=500n
.end

* complex_device_add_099
* source_path=corpus/db/complex/1275.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=250n
M1 net38 net9 VSS VSS NMOS W=1.92u L=130n
M2 net20 VREF1 net16 VSS NMOS W=720n L=500n
M3 net11 net35 net16 VSS NMOS W=3.84u L=130n
M4 net16 net1005 VSS VSS NMOS W=720n L=500n
M5 net9 net11 VDD VDD PMOS W=960n L=180n
M6 net38 net20 VDD VDD PMOS W=1.92u L=1u
M7 net20 net20 VDD VDD PMOS W=360n L=500n
M8 net11 net11 VDD VDD PMOS W=720n L=180n
M9 VB1 net1005 VSS VSS NMOS W=1.92u L=130n
M10 net1005 net1005 VSS VSS NMOS W=360n L=180n
M11 neta net1007 VSS VSS NMOS W=5.76u L=1u
M12 VB1 VB1 VDD VDD PMOS W=720n L=1u
M13 net1005 neta VDD VDD PMOS W=480n L=360n
M14 neta neta VDD VDD PMOS W=1.92u L=720n
R0 net05 VSS 270
R1 VDD net1007 5.6k
M15 net1007 net1007 net05 VSS NMOS W=3.84u L=360n
M16 net33 net18 net014 net014 PMOS W=5.76u L=250n
M17 net18 net18 net014 net014 PMOS W=480n L=130n
M18 net27 net38 net014 net014 PMOS W=1.92u L=360n
M19 net20 VCONT5 VOUT1 VOUT1 PMOS W=7.68u L=250n
M20 net15 VCONT3 VIN1 VIN1 PMOS W=7.68u L=720n
M21 net33 VCONT2 VIN1 VIN1 PMOS W=960n L=360n
M22 net014 VCONT1 VIN1 VIN1 PMOS W=3.84u L=250n
C0 VOUT1 VSS 100f
C1 VOUT1 net36 1p
C2 net33 net15 10f
L0 net33 net20 10n
M23 net27 VB2 VSS VSS NMOS W=360n L=720n
M24 net18 net27 VSS VSS NMOS W=960n L=1u
M25 net27 net27 VSS VSS NMOS W=1.92u L=720n
M26 net20 VCONT4 VSS VSS NMOS W=960n L=250n
R2 net35 VSS 56k
R3 VOUT1 net35 680
D0 net36 net15 DIODE
.end

* complex_device_add_100
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=180n
M1 net2 net3 vdd! vdd! PMOS W=5.76u L=360n
M2 net1 net3 vdd! vdd! PMOS W=1.44u L=1u
M3 net4 net2 vdd! vdd! PMOS W=960n L=250n
M4 net0 net5 gnd! gnd! NMOS W=720n L=500n
M5 net2 net6 net7 gnd! NMOS W=2.88u L=180n
M6 net1 net8 net7 gnd! NMOS W=1.44u L=500n
M7 net7 net5 gnd! gnd! NMOS W=480n L=720n
M8 net4 net5 gnd! gnd! NMOS W=720n L=130n
M9 net3 net5 gnd! gnd! NMOS W=720n L=1u
M10 net5 net5 gnd! gnd! NMOS W=960n L=720n
M11 net3 net3 vdd! vdd! PMOS W=3.84u L=500n
M12 net5 net9 vdd! vdd! PMOS W=7.68u L=500n
M13 net9 net10 net11 gnd! NMOS W=480n L=250n
M14 net10 net11 gnd! gnd! NMOS W=720n L=130n
M15 net11 net12 gnd! gnd! NMOS W=2.88u L=250n
M16 net12 net12 gnd! gnd! NMOS W=720n L=500n
M17 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M18 net10 net9 vdd! vdd! PMOS W=5.76u L=1u
M19 net12 net9 vdd! vdd! PMOS W=1.92u L=130n
.end
