* simple_device_replace_001
* source_path=corpus/db/simple/973.sp
M3 IB1 IB1 VSS VSS NMOS W=480n L=1u
M2 IIN1 IB1 VSS VSS NMOS W=1.44u L=360n
M1 IB2 IIN1 VSS VSS NMOS W=5.76u L=720n
M0 IOUT1 IB2 IIN1 VSS NMOS W=2.88u L=250n
R0 VDD IOUT1 18k
.end

* simple_device_replace_002
* source_path=corpus/db/simple/609.sp
M3 IOUT3 IB1 VSS VSS NMOS W=360n L=1u
M2 IOUT2 IB1 VSS VSS NMOS W=7.68u L=180n
M1 IOUT1 IB1 VSS VSS NMOS W=360n L=130n
M0 IB1 IB1 VSS VSS NMOS W=960n L=130n
.end

* simple_device_replace_003
* source_path=corpus/db/simple/554.sp
R0 VDD VOUT1 12k
R1 VDD VOUT2 560
M5 VOUT1 LOGICA1 net1 VSS NMOS W=720n L=1u
M6 VOUT2 LOGICA2 net1 VSS NMOS W=720n L=180n
M0 VOUT2 LOGICB2 IB1 VSS NMOS W=960n L=720n
M1 net1 LOGICB1 IB1 VSS NMOS W=960n L=360n
.end

* simple_device_replace_004
* source_path=corpus/db/simple/427.sp
M0 net6 VB1 IB1 VSS NMOS W=1.44u L=1u
C1 net6 IB1 200f
C0 IB1 VSS 200f
L0 VDD net6 15n
.end

* simple_device_replace_005
* source_path=corpus/db/simple/199.sp
M0 VOUT1 VIN1 net4 VSS NMOS W=5.76u L=1u
R0 net4 VSS 330
M1 VOUT1 VOUT1 VDD VDD PMOS W=1.92u L=720n
.end

* simple_device_replace_006
* source_path=corpus/db/simple/469.sp
M2 VOUT1 VB1 net06 VSS NMOS W=480n L=360n
C0 net07 net06 20f
L0 VDD VOUT1 3.3n
R1 net06 VSS 1.8k
R0 VIN1 net07 33k
.end

* simple_device_replace_007
* source_path=corpus/db/simple/1022.sp
M3 net14 VDD VSS net6 NMOS W=960n L=500n
M2 net6 VDD VSS net6 NMOS W=360n L=250n
M1 IOUT1 VB1 net14 IIN1 NMOS W=5.76u L=180n
M0 IIN1 VB1 net6 IIN1 NMOS W=3.84u L=130n
.end

* simple_device_replace_008
* source_path=corpus/db/simple/955.sp
M1 VOUT1 IB2 VDD VDD PMOS W=3.84u L=360n
M0 IB2 IB2 VDD VDD PMOS W=1.44u L=250n
M4 IB1 IB1 VSS VSS NMOS W=720n L=250n
M3 net16 VIN1 VSS VSS NMOS W=960n L=250n
M2 VOUT1 IB1 net16 VSS NMOS W=960n L=720n
.end

* simple_device_replace_009
* source_path=corpus/db/simple/221.sp
M10 VOUT2 VIN2 net05 VSS NMOS W=2.88u L=250n
M9 VOUT1 VIN1 net04 VSS NMOS W=7.68u L=1u
M8 net05 VB1 VSS VSS NMOS W=2.88u L=720n
M7 net04 VB1 VSS VSS NMOS W=1.44u L=180n
R3 net04 net05 27k
R2 VOUT2 VDD 22k
R1 VOUT1 VDD 100
.end

* simple_device_replace_010
* source_path=corpus/db/simple/403.sp
M0 VOUT1 VOUT1 VSS VSS NMOS W=5.76u L=360n
R0 VDD VOUT1 1.8k
C0 VOUT1 VSS 20f
.end

* simple_device_replace_011
* source_path=corpus/db/simple/235.sp
M1 VOUT1 VIN1 VSS VSS NMOS W=480n L=180n
R0 VOUT1 VDD 1.2k
.end

* simple_device_replace_012
* source_path=corpus/db/simple/466.sp
R1 net07 VOUT1 68k
R0 VIN1 net09 15k
C1 VSS IB1 2p
C0 net09 net07 20f
M0 VOUT1 net07 VSS VSS NMOS W=480n L=250n
M2 VOUT1 net07 IB1 VDD PMOS W=1.92u L=720n
.end

* simple_device_replace_013
* source_path=corpus/db/simple/422.sp
M0 net11 VB1 IB1 VSS NMOS W=1.44u L=180n
M1 VDD net11 IB1 VSS NMOS W=5.76u L=1u
L0 VDD net11 47n
R0 VDD net11 1.8k
C0 VDD net11 100f
.end

* simple_device_replace_014
* source_path=corpus/db/simple/202.sp
M0 VOUT1 VB1 VDD VDD PMOS W=2.88u L=360n
M1 VOUT1 VIN1 net1 VSS NMOS W=7.68u L=360n
R3 net1 VSS 220
R2 VOUT1 net1 6.8k
.end

* simple_device_replace_015
* source_path=corpus/db/simple/342.sp
R3 net08 net010 10k
R2 VOUT1 VSS 180
R0 net010 VIN1 68k
C3 VOUT1 net08 10f
C0 VDD net010 500f
C2 VOUT1 VSS 100f
M1 VOUT1 net010 VDD VDD PMOS W=3.84u L=180n
.end

* simple_device_replace_016
* source_path=corpus/db/simple/672.sp
M3 IIN1 IIN1 net6 VSS NMOS W=480n L=130n
M2 net6 net6 VSS VSS NMOS W=1.92u L=130n
M1 IOUT1 IIN1 net12 VSS NMOS W=1.44u L=360n
M0 net12 net6 VSS VSS NMOS W=480n L=500n
.end

* simple_device_replace_017
* source_path=corpus/db/simple/413.sp
M1 VOUT1 net32 VSS VSS NMOS W=360n L=360n
M0 net32 VOUT1 VSS VSS NMOS W=7.68u L=1u
R1 VDD VOUT1 1.5k
R0 VDD net32 820
C1 VDD VOUT1 100f
C0 VDD net32 50f
L1 VDD VOUT1 22n
L0 VDD net32 3.3n
.end

* simple_device_replace_018
* source_path=corpus/db/simple/114.sp
M2 IOUT1 net07 net016 VSS NMOS W=3.84u L=360n
M1 net016 IOUT1 VSS VSS NMOS W=960n L=1u
M4 net07 net09 net010 VSS NMOS W=1.92u L=180n
M0 net010 net010 VSS VSS NMOS W=960n L=180n
R1 VDD net09 470
R0 net09 net07 82k
.end

* simple_device_replace_019
* source_path=corpus/db/simple/163.sp
M1 VOUT2 VIN2 IB1 VSS NMOS W=2.88u L=360n
M0 VOUT1 VIN1 IB1 VSS NMOS W=480n L=500n
M2 VOUT1 IB2 VDD VDD PMOS W=3.84u L=360n
M3 VOUT2 IB2 VDD VDD PMOS W=960n L=1u
M4 IB2 IB2 VDD VDD PMOS W=5.76u L=180n
C1 VOUT1 VSS 20f
C0 VOUT2 VSS 100f
.end

* simple_device_replace_020
* source_path=corpus/db/simple/661.sp
M5 VDD IB2 net012 VSS NMOS W=360n L=250n
M4 IB2 net16 VSS VSS NMOS W=720n L=360n
M2 net18 net18 VSS VSS NMOS W=960n L=360n
M3 net16 net18 VSS VSS NMOS W=480n L=250n
M1 net18 VOUT1 IB1 VDD PMOS W=480n L=130n
M0 net16 VIN1 IB1 VDD PMOS W=5.76u L=360n
R1 net012 VOUT1 1.5k
C0 VOUT1 VSS 5p
.end

* simple_device_replace_021
* source_path=corpus/db/simple/176.sp
M0 VOUT1 VB1 IB1 VSS NMOS W=1.44u L=180n
M1 VDD VOUT1 IB1 VSS NMOS W=480n L=1u
R1 VDD VOUT1 6.8k
R0 VIN1 IB1 5.6k
.end

* simple_device_replace_022
* source_path=corpus/db/simple/110.sp
R0 net03 net015 12k
M5 IOUT1 VB1 net35 VSS NMOS W=720n L=360n
M4 net015 net03 VSS VSS NMOS W=960n L=1u
M3 net35 net03 VSS VSS NMOS W=480n L=500n
R1 VDD net03 120
.end

* simple_device_replace_023
* source_path=corpus/db/simple/588.sp
C0 net5 VSS 2p
R0 net5 VOUT1 560
L0 VDD VOUT1 33n
M1 VOUT1 net5 net7 VSS NMOS W=480n L=500n
M0 net7 VIN1 VSS VSS NMOS W=1.92u L=180n
.end

* simple_device_replace_024
* source_path=corpus/db/simple/192.sp
M1 VOUT2 VIN2 IB1 VSS NMOS W=1.92u L=250n
M0 VOUT1 VIN1 IB1 VSS NMOS W=360n L=1u
M2 VOUT1 VB1 VDD VDD PMOS W=7.68u L=360n
M3 VOUT2 VB1 VDD VDD PMOS W=5.76u L=720n
.end

* simple_device_replace_025
* source_path=corpus/db/simple/461.sp
L0 net8 net5 3.3n
R2 VIN1 net8 560
R1 net5 VSS 6.8k
R0 VDD VOUT1 1k
M1 VOUT1 net5 VSS VSS NMOS W=2.88u L=250n
.end

* simple_device_replace_026
* source_path=corpus/db/simple/677.sp
R0 net7 net13 2.7k
M1 net7 net7 VDD VDD PMOS W=480n L=720n
M0 VOUT1 net7 VDD VDD PMOS W=720n L=500n
M2 net13 net13 VSS VSS NMOS W=1.44u L=1u
.end

* simple_device_replace_027
* source_path=corpus/db/simple/428.sp
M0 net5 net3 VSS VSS NMOS W=360n L=720n
L0 net5 net3 10n
C1 net5 VSS 50f
C0 net3 VSS 50f
R0 VDD net5 56k
.end

* simple_device_replace_028
* source_path=corpus/db/simple/456.sp
R1 VIN1 VSS 33k
R0 VDD VOUT1 15k
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=1u
M2 VIN1 VOUT1 VDD VDD PMOS W=960n L=180n
.end

* simple_device_replace_029
* source_path=corpus/db/simple/536.sp
L0 net013 IB1 6.8n
L1 net015 IB1 3.3n
M4 VCONT1 net015 VCONT1 VSS NMOS W=7.68u L=720n
M1 VCONT1 net013 VCONT1 VSS NMOS W=2.88u L=250n
M0 net015 net013 VDD VDD PMOS W=7.68u L=250n
M3 net013 net015 VDD VDD PMOS W=480n L=720n
.end

* simple_device_replace_030
* source_path=corpus/db/simple/839.sp
M5 IOUT1 IIN1 net16 VSS NMOS W=1.92u L=180n
M4 net16 IIN2 VSS VSS NMOS W=3.84u L=720n
M3 net17 IIN2 VSS VSS NMOS W=720n L=720n
M2 net18 IIN1 VSS VSS NMOS W=5.76u L=360n
M1 IIN2 IIN1 net17 VSS NMOS W=5.76u L=1u
M0 IIN1 IIN1 net18 VSS NMOS W=1.44u L=130n
.end

* medium_device_replace_031
* source_path=corpus/db/medium/3236.sp
M0 net9 net9 VSS VSS NMOS W=960n L=180n
M1 VOUT1 net9 VSS VSS NMOS W=720n L=720n
M2 net20 VSS net16 VSS NMOS W=360n L=250n
M3 net11 net23 net16 VSS NMOS W=2.88u L=360n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=180n
M5 net9 net11 VDD VDD PMOS W=3.84u L=500n
M6 VOUT1 net20 VDD VDD PMOS W=720n L=360n
M7 net20 net20 VDD VDD PMOS W=2.88u L=500n
M8 net11 net11 VDD VDD PMOS W=5.76u L=1u
M9 VB1 net1005 VSS VSS NMOS W=480n L=360n
M10 net1005 net1005 VSS VSS NMOS W=5.76u L=720n
M11 neta net1007 VSS VSS NMOS W=7.68u L=1u
M12 VB1 VB1 VDD VDD PMOS W=5.76u L=360n
M13 net1005 neta VDD VDD PMOS W=5.76u L=180n
M14 neta neta VDD VDD PMOS W=1.92u L=720n
R0 VDD net1007 120
M15 net1007 net1007 VSS VSS NMOS W=1.44u L=720n
M16 VIN1 VCLK1 net21 VSS NMOS W=5.76u L=360n
M17 net22 VCLK2 net23 VSS NMOS W=360n L=250n
M18 net22 VCLK1 VSS VSS NMOS W=3.84u L=720n
M19 net21 VCLK2 VSS VSS NMOS W=1.92u L=130n
C0 net23 VOUT1 50f
C1 net22 net21 100f
.end

* medium_device_replace_032
* source_path=corpus/db/medium/1179.sp
M6 net28 net23 VDD VDD PMOS W=360n L=360n
M5 net29 net9 VDD VDD PMOS W=1.44u L=500n
M4 VSS VB1 net26 VDD PMOS W=7.68u L=130n
M1 net23 net9 VDD VDD PMOS W=7.68u L=250n
M0 net9 net23 VDD VDD PMOS W=7.68u L=1u
C2 VCONT1 VSS 5p
C1 VCONT1 net23 2p
C0 VCONT1 net9 5p
L5 net28 VSS 6.8n
L4 net29 VSS 10n
L3 net27 net26 33n
L2 net23 net27 4.7n
L1 net8 net26 47n
L0 net9 net8 68n
M3 net27 VCONT2 net26 VSS NMOS W=7.68u L=180n
M2 net8 VCONT2 net26 VSS NMOS W=7.68u L=360n
.end

* medium_device_replace_033
* source_path=corpus/db/medium/3217.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=360n
M1 VOUT1 net9 VSS VSS NMOS W=360n L=500n
M2 net20 VSS net16 VSS NMOS W=5.76u L=360n
M3 net11 net23 net16 VSS NMOS W=480n L=130n
M4 net16 net1005 VSS VSS NMOS W=360n L=250n
M5 net9 net11 VDD VDD PMOS W=960n L=180n
M6 VOUT1 net20 VDD VDD PMOS W=480n L=130n
M7 net20 net20 VDD VDD PMOS W=3.84u L=1u
M8 net11 net11 VDD VDD PMOS W=720n L=720n
M9 net1005 net1005 VSS VSS NMOS W=2.88u L=180n
M10 net1005 net1006 VDD VDD PMOS W=2.88u L=250n
M11 net1006 net1006 VDD VDD PMOS W=720n L=360n
M12 VB1 net1006 VDD VDD PMOS W=720n L=360n
R0 net15 VSS 3.3k
M13 VB1 VB1 VSS VSS NMOS W=480n L=720n
M14 net1006 VB1 net15 VSS NMOS W=480n L=720n
M15 VIN1 VCLK1 net21 VSS NMOS W=1.44u L=500n
M16 net22 VCLK2 net23 VSS NMOS W=960n L=500n
M17 net22 VCLK1 VSS VSS NMOS W=360n L=180n
M18 net21 VCLK2 VSS VSS NMOS W=360n L=360n
C0 net23 VOUT1 5p
C1 net22 net21 50f
.end

* medium_device_replace_034
* source_path=corpus/db/medium/2854.sp
M0 VOUT1 VSS net13 VSS NMOS W=2.88u L=250n
M1 net11 net12 net13 VSS NMOS W=720n L=720n
M2 net13 net1005 VSS VSS NMOS W=720n L=180n
M3 net11 net18 net19 VDD PMOS W=960n L=500n
M4 VOUT1 net18 net20 VDD PMOS W=480n L=1u
M5 net20 net11 VDD VDD PMOS W=480n L=500n
M6 net19 net11 VDD VDD PMOS W=7.68u L=720n
M7 VB1 net1005 VSS VSS NMOS W=1.44u L=500n
M8 net1005 net1005 VSS VSS NMOS W=960n L=360n
M9 neta net1007 VSS VSS NMOS W=2.88u L=250n
M10 VB1 VB1 VDD VDD PMOS W=1.92u L=130n
M11 net1005 neta VDD VDD PMOS W=720n L=500n
M12 neta neta VDD VDD PMOS W=5.76u L=180n
M13 VB2 net1007 VSS VSS NMOS W=480n L=130n
M14 net1007 net1007 VSS VSS NMOS W=960n L=250n
M15 VB2 VB2 VDD VDD PMOS W=360n L=180n
M16 net1007 VB2 VDD VDD PMOS W=480n L=250n
M17 VIN1 VCLK1 net11 VSS NMOS W=2.88u L=250n
M18 net11 VCLK2 net12 VSS NMOS W=960n L=360n
C0 net12 VOUT1 1p
C1 net11 VSS 100f
.end

* medium_device_replace_035
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=130n
M1 net3 net1 net4 gnd! NMOS W=720n L=250n
M2 net4 net0 gnd! gnd! NMOS W=480n L=360n
M3 net2 net0 gnd! gnd! NMOS W=960n L=180n
M4 net5 net6 vdd! vdd! PMOS W=1.44u L=130n
M5 net3 net7 net5 net8 PMOS W=3.84u L=500n
M6 net0 net9 net5 net8 PMOS W=7.68u L=130n
M7 net10 net11 gnd! gnd! NMOS W=2.88u L=180n
M8 net11 net11 net10 gnd! NMOS W=960n L=500n
M9 net11 net1 vdd! vdd! PMOS W=1.44u L=500n
M10 net11 net12 net13 gnd! NMOS W=480n L=180n
M11 net12 net13 gnd! gnd! NMOS W=1.92u L=130n
M12 net11 net11 vdd! vdd! PMOS W=960n L=250n
M13 net12 net11 vdd! vdd! PMOS W=7.68u L=500n
.end

* medium_device_replace_036
* source_path=corpus/db/medium/2783.sp
M0 VOUT1 VSS net16 VSS NMOS W=720n L=180n
M1 VB1 net12 net16 VSS NMOS W=1.92u L=250n
M2 net16 net1005 VSS VSS NMOS W=720n L=360n
M3 VOUT1 VB1 VDD VDD PMOS W=5.76u L=500n
M4 VB1 VB1 VDD VDD PMOS W=960n L=250n
M5 net1005 net1005 VSS VSS NMOS W=1.44u L=500n
M6 net1005 net1006 VDD VDD PMOS W=2.88u L=180n
M7 net1006 VB2 VSS VSS NMOS W=3.84u L=130n
M8 VB2 VB2 VSS VSS NMOS W=1.44u L=1u
M9 net1006 net1006 VDD VDD PMOS W=3.84u L=180n
M10 VB2 net1006 VDD VDD PMOS W=480n L=130n
M11 VIN1 VCLK1 net11 VSS NMOS W=720n L=180n
M12 net11 VCLK2 net12 VSS NMOS W=1.44u L=360n
C0 net12 VOUT1 500f
C1 net11 VSS 100f
.end

* medium_device_replace_037
* source_path=corpus/db/medium/2657.sp
M0 net27 net12 VSS VSS NMOS W=5.76u L=360n
M1 net21 net12 VSS VSS NMOS W=960n L=500n
M2 net12 net1003 net27 VSS NMOS W=360n L=130n
M3 VOUT1 net1003 net21 VSS NMOS W=5.76u L=500n
M4 net32 VSS net10 VSS NMOS W=3.84u L=360n
M5 net26 net12 net10 VSS NMOS W=360n L=130n
M6 net10 VB2 VSS VSS NMOS W=720n L=130n
M7 net12 VB3 net26 VDD PMOS W=1.44u L=720n
M8 VOUT1 VB3 net32 VDD PMOS W=7.68u L=500n
M9 net32 VB1 VDD VDD PMOS W=5.76u L=500n
M10 net26 VB1 VDD VDD PMOS W=960n L=180n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=180n
M12 net1003 net1003 net9 VSS NMOS W=360n L=500n
M13 net1003 net1006 VDD VDD PMOS W=1.44u L=130n
M14 net1006 VB4 VSS VSS NMOS W=960n L=720n
M15 net010 VB4 VSS VSS NMOS W=5.76u L=1u
M16 net1006 net1006 VDD VDD PMOS W=2.88u L=360n
M17 VB4 net1006 VDD VDD PMOS W=1.92u L=360n
R0 VB4 net010 18k
M18 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=1u
M19 net11 VCLK2 net12 VSS NMOS W=5.76u L=130n
C0 net12 VOUT1 50f
C1 net11 VSS 10p
.end

* medium_device_replace_038
* source_path=corpus/db/medium/3003.sp
M0 VOUT1 net38 VSS VSS NMOS W=1.44u L=720n
M1 net38 net35 VSS VSS NMOS W=720n L=720n
M2 net35 net35 VSS VSS NMOS W=5.76u L=1u
M3 VOUT1 net1004 VDD VDD PMOS W=960n L=500n
M4 net33 net1004 VDD VDD PMOS W=3.84u L=720n
M5 net38 net12 net33 net39 PMOS W=1.44u L=250n
M6 net35 VSS net33 net39 PMOS W=960n L=500n
C0 VOUT1 net38 100f
M7 net1004 net1007 VSS VSS NMOS W=360n L=180n
M8 net1004 net1004 VDD VDD PMOS W=5.76u L=1u
R0 VDD net1007 120
M9 net9 net1007 VSS VSS NMOS W=360n L=250n
M10 net1007 net1007 VSS VSS NMOS W=3.84u L=360n
M11 net9 net9 VDD VDD PMOS W=1.44u L=180n
M12 net1007 net9 VDD VDD PMOS W=3.84u L=500n
M13 VIN1 VCLK1 net11 VSS NMOS W=5.76u L=130n
M14 net11 VCLK2 net12 VSS NMOS W=480n L=500n
C1 net12 VOUT1 10p
C2 net11 VSS 20f
.end

* medium_device_replace_039
* source_path=corpus/db/medium/3264.sp
M0 VOUT1 net17 VDD VDD PMOS W=2.88u L=250n
M1 net17 net17 VDD VDD PMOS W=480n L=130n
M2 net9 net23 net13 net22 PMOS W=960n L=180n
M3 net15 VSS net13 net22 PMOS W=5.76u L=130n
M4 net13 net1004 VDD VDD PMOS W=1.92u L=1u
M5 VOUT1 net9 VSS VSS NMOS W=5.76u L=130n
M6 net17 net15 VSS VSS NMOS W=5.76u L=1u
M7 net9 net9 VSS VSS NMOS W=1.44u L=180n
M8 net15 net15 VSS VSS NMOS W=7.68u L=720n
M9 VB1 VB1 VSS VSS NMOS W=960n L=360n
M10 net1004 net1007 VSS VSS NMOS W=7.68u L=1u
M11 VB1 net1004 VDD VDD PMOS W=960n L=720n
M12 net1004 net1004 VDD VDD PMOS W=360n L=360n
R0 net1007 VSS 56k
M13 VB2 net12 net1007 VSS NMOS W=2.88u L=250n
M14 net12 net1007 VSS VSS NMOS W=5.76u L=500n
M15 VB2 VB2 VDD VDD PMOS W=720n L=1u
M16 net12 VB2 VDD VDD PMOS W=1.44u L=1u
M17 VIN1 VCLK1 net21 VSS NMOS W=2.88u L=360n
M18 net22 VCLK2 net23 VSS NMOS W=3.84u L=180n
M19 net22 VCLK1 VSS VSS NMOS W=5.76u L=180n
M20 net21 VCLK2 VSS VSS NMOS W=1.92u L=1u
C0 net23 VOUT1 2p
C1 net22 net21 50f
.end

* medium_device_replace_040
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr12_1_flat.sp
M0 net0 net1 net2 net3 PMOS W=480n L=1u
M1 net4 net5 net2 net3 PMOS W=720n L=180n
M2 net2 net6 vdd! vdd! PMOS W=480n L=1u
M3 net0 net7 gnd! gnd! NMOS W=480n L=130n
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=360n
M5 net6 net8 gnd! gnd! NMOS W=960n L=500n
M6 net6 net6 vdd! vdd! PMOS W=720n L=180n
M7 net8 net8 gnd! gnd! NMOS W=2.88u L=500n
M8 net9 net8 gnd! gnd! NMOS W=5.76u L=500n
M9 net8 net9 vdd! vdd! PMOS W=3.84u L=500n
.end

* medium_device_replace_041
* source_path=corpus/db/medium/769.sp
M8 net15 VCONT1 net12 VSS NMOS W=480n L=180n
M7 IOUT2 IB2 VSS VSS NMOS W=5.76u L=500n
M6 IOUT1 IB2 VSS VSS NMOS W=2.88u L=130n
M5 net15 IB2 VSS VSS NMOS W=960n L=1u
M4 net12 IB2 VSS VSS NMOS W=360n L=1u
M3 IB1 VIN2 net15 VSS NMOS W=480n L=500n
M2 IB1 VIN1 net12 VSS NMOS W=1.92u L=250n
M1 VDD IB1 IB2 VSS NMOS W=3.84u L=250n
M0 VDD IB1 IB2 VSS NMOS W=7.68u L=250n
.end

* medium_device_replace_042
* source_path=corpus/db/medium/2089.sp
M0 VOUT1 net38 VSS VSS NMOS W=2.88u L=720n
M1 net38 net35 VSS VSS NMOS W=1.92u L=180n
M2 net35 net35 VSS VSS NMOS W=720n L=360n
M3 VOUT1 net1004 VDD VDD PMOS W=2.88u L=720n
M4 net33 net1004 VDD VDD PMOS W=1.92u L=360n
M5 net38 VIN2 net33 net39 PMOS W=1.92u L=1u
M6 net35 VIN1 net33 net39 PMOS W=7.68u L=1u
C0 VOUT1 net38 5p
M7 net1004 VB1 VSS VSS NMOS W=1.44u L=360n
M8 VB1 VB1 VSS VSS NMOS W=1.92u L=1u
M9 neta net1007 VSS VSS NMOS W=360n L=360n
M10 net1004 net1004 VDD VDD PMOS W=1.44u L=360n
M11 VB1 neta VDD VDD PMOS W=2.88u L=720n
M12 neta neta VDD VDD PMOS W=2.88u L=1u
R0 net1007 net7 47k
R1 VDD net7 390
R2 VDD net1007 56k
M13 net7 net1007 VSS VSS NMOS W=480n L=250n
M14 net1007 net1007 VSS VSS NMOS W=1.44u L=250n
.end

* medium_device_replace_043
* source_path=corpus/db/medium/1935.sp
M0 VOUT1 VIN1 net16 VSS NMOS W=3.84u L=180n
M1 net1004 VIN2 net16 VSS NMOS W=5.76u L=360n
M2 net16 net1005 VSS VSS NMOS W=7.68u L=1u
M3 VOUT1 net1004 VDD VDD PMOS W=3.84u L=500n
M4 net1004 net1004 VDD VDD PMOS W=720n L=250n
M5 net1005 net1005 VSS VSS NMOS W=1.92u L=1u
M6 net1004 net6 VSS VSS NMOS W=360n L=250n
M7 net6 net6 VSS VSS NMOS W=960n L=720n
M8 net1005 net1004 VDD VDD PMOS W=960n L=250n
M9 net1004 net1004 VDD VDD PMOS W=1.92u L=500n
M10 net6 net1006 VDD VDD PMOS W=360n L=1u
M11 net014 net014 VSS VSS NMOS W=3.84u L=720n
M12 net15 net014 VSS VSS NMOS W=960n L=1u
M13 net1006 VB1 net15 VSS NMOS W=360n L=1u
M14 VB1 VB1 VSS VSS NMOS W=720n L=250n
M15 net014 net1006 VDD VDD PMOS W=5.76u L=1u
M16 net1006 net1006 VDD VDD PMOS W=1.92u L=360n
M17 VB1 net1006 VDD VDD PMOS W=480n L=360n
.end

* medium_device_replace_044
* source_path=corpus/db/medium/1996.sp
M0 VOUT1 VIN2 net11 net18 PMOS W=480n L=360n
M1 net13 VIN1 net11 net18 PMOS W=480n L=130n
M2 net11 net1004 VDD VDD PMOS W=5.76u L=500n
M3 VOUT1 net17 net20 VSS NMOS W=7.68u L=130n
M4 net13 net17 net19 VSS NMOS W=960n L=180n
M5 net20 net13 VSS VSS NMOS W=1.92u L=130n
M6 net19 net13 VSS VSS NMOS W=1.44u L=130n
M7 net1004 VB1 VSS VSS NMOS W=1.92u L=360n
M8 VB1 VB1 VSS VSS NMOS W=5.76u L=130n
M9 neta net1007 VSS VSS NMOS W=360n L=360n
M10 net1004 net1004 VDD VDD PMOS W=3.84u L=1u
M11 VB1 neta VDD VDD PMOS W=3.84u L=1u
M12 neta neta VDD VDD PMOS W=1.92u L=500n
M13 VB2 net1007 VSS VSS NMOS W=1.92u L=130n
M14 net010 net1007 VSS VSS NMOS W=1.92u L=720n
M15 VB2 VB2 VDD VDD PMOS W=480n L=360n
M16 net1007 VB2 VDD VDD PMOS W=1.92u L=720n
R0 net1007 net010 100k
.end

* medium_device_replace_045
* source_path=corpus/db/medium/1139.sp
L0 VDD net42 10n
L2 net44 net45 2n
L1 VDD net47 10n
C3 VDD net45 100f
C2 net45 VSS 500f
C0 net47 net42 10p
M3 IB1 IB1 VSS VSS NMOS W=360n L=500n
M2 net45 IB1 VSS VSS NMOS W=360n L=720n
M1 net47 net42 net44 VSS NMOS W=360n L=250n
M0 net42 net47 net44 VSS NMOS W=5.76u L=250n
.end

* medium_device_replace_046
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_nmos_l1_cr9_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=250n
M1 net1 net1 vdd! vdd! PMOS W=5.76u L=180n
M2 net2 net3 net4 net5 PMOS W=2.88u L=1u
M3 net6 net7 net4 net5 PMOS W=480n L=130n
M4 net4 net8 vdd! vdd! PMOS W=1.44u L=180n
M5 net0 net2 gnd! gnd! NMOS W=480n L=360n
M6 net1 net6 gnd! gnd! NMOS W=3.84u L=180n
M7 net2 net2 gnd! gnd! NMOS W=5.76u L=360n
M8 net6 net6 gnd! gnd! NMOS W=360n L=500n
M9 net9 net9 gnd! gnd! NMOS W=960n L=180n
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=250n
M11 net9 net8 vdd! vdd! PMOS W=2.88u L=500n
M12 net8 net8 vdd! vdd! PMOS W=1.44u L=180n
M13 net10 net10 net11 gnd! NMOS W=480n L=130n
.end

* medium_device_replace_047
* source_path=corpus/db/medium/align_single_ended_pmos_LG_nmos_l1_cr11_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=5.76u L=130n
M1 net1 net1 gnd! gnd! NMOS W=1.44u L=250n
M2 net0 net2 net3 net4 PMOS W=2.88u L=130n
M3 net1 net5 net3 net4 PMOS W=2.88u L=500n
M4 net3 net6 vdd! vdd! PMOS W=1.44u L=500n
M5 net7 net7 gnd! gnd! NMOS W=960n L=360n
M6 net6 net8 gnd! gnd! NMOS W=960n L=720n
M7 net7 net6 vdd! vdd! PMOS W=7.68u L=250n
M8 net6 net6 vdd! vdd! PMOS W=720n L=180n
M9 net9 net8 gnd! gnd! NMOS W=5.76u L=720n
M10 net8 net8 gnd! gnd! NMOS W=1.92u L=360n
M11 net9 net9 vdd! vdd! PMOS W=480n L=1u
M12 net8 net9 vdd! vdd! PMOS W=720n L=360n
.end

* medium_device_replace_048
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_pnmos_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=1u
M1 net3 net4 net2 gnd! NMOS W=3.84u L=360n
M2 net2 net5 gnd! gnd! NMOS W=5.76u L=130n
M3 net3 net6 net7 vdd! PMOS W=2.88u L=130n
M4 net0 net6 net8 vdd! PMOS W=360n L=250n
M5 net8 net3 vdd! vdd! PMOS W=360n L=130n
M6 net7 net3 vdd! vdd! PMOS W=3.84u L=1u
M7 net5 net5 gnd! gnd! NMOS W=960n L=130n
M8 net9 net10 gnd! gnd! NMOS W=360n L=180n
M9 net10 net10 gnd! gnd! NMOS W=360n L=130n
M10 net5 net9 vdd! vdd! PMOS W=2.88u L=180n
M11 net9 net9 vdd! vdd! PMOS W=720n L=500n
M12 net10 net11 vdd! vdd! PMOS W=480n L=1u
M13 net11 net12 gnd! gnd! NMOS W=360n L=360n
M14 net13 net12 gnd! gnd! NMOS W=1.92u L=250n
M15 net11 net11 vdd! vdd! PMOS W=5.76u L=180n
M16 net12 net11 vdd! vdd! PMOS W=5.76u L=500n
.end

* medium_device_replace_049
* source_path=corpus/db/medium/2147.sp
M9 VOUT1 net12 VSS VSS NMOS W=480n L=360n
M8 net12 net12 VSS VSS NMOS W=960n L=500n
M7 VOUT1 VIN2 net10 net14 PMOS W=1.44u L=1u
M6 net12 VIN1 net10 net14 PMOS W=1.44u L=360n
M5 net10 net1004 VDD VDD PMOS W=5.76u L=720n
M10 net1004 net1007 VSS VSS NMOS W=2.88u L=180n
M3 net1004 net1004 VDD VDD PMOS W=7.68u L=130n
RR1 net05 VSS 560
RRF VDD net1007 5.6k
M0 net1007 net1007 net05 VSS NMOS W=480n L=180n
.end

* medium_device_replace_050
* source_path=corpus/db/medium/3368.sp
M0 VOUT1 VSS net13 VSS NMOS W=1.44u L=1u
M1 net11 net23 net13 VSS NMOS W=360n L=360n
M2 net13 net1005 VSS VSS NMOS W=3.84u L=180n
M3 net11 net18 net19 VDD PMOS W=480n L=1u
M4 VOUT1 net18 net20 VDD PMOS W=3.84u L=180n
M5 net20 net11 VDD VDD PMOS W=7.68u L=130n
M6 net19 net11 VDD VDD PMOS W=960n L=250n
M7 net1005 net1005 VSS VSS NMOS W=2.88u L=720n
M8 VB1 net1007 VSS VSS NMOS W=1.92u L=250n
M9 net1005 VB1 VDD VDD PMOS W=1.92u L=250n
M10 VB1 VB1 VDD VDD PMOS W=5.76u L=360n
M11 VB2 net1007 VSS VSS NMOS W=480n L=500n
M12 net1007 net1007 VSS VSS NMOS W=1.92u L=500n
M13 VB2 VB2 VDD VDD PMOS W=1.44u L=1u
M14 net1007 VB2 VDD VDD PMOS W=3.84u L=1u
M15 VIN1 VCLK1 net21 VSS NMOS W=5.76u L=1u
M16 net22 VCLK2 net23 VSS NMOS W=720n L=130n
M17 net22 VCLK1 VSS VSS NMOS W=960n L=360n
M18 net21 VCLK2 VSS VSS NMOS W=480n L=360n
C0 net23 VOUT1 5p
C1 net22 net21 20f
.end

* medium_device_replace_051
* source_path=corpus/db/medium/1427.sp
M0 net9 net9 VSS VSS NMOS W=360n L=1u
M1 net20 net9 VSS VSS NMOS W=720n L=1u
M2 net20 net20 net16 VSS NMOS W=3.84u L=360n
M3 net11 net13 net16 VSS NMOS W=1.44u L=250n
M4 net16 net1005 VSS VSS NMOS W=480n L=360n
M5 net9 net11 VDD VDD PMOS W=7.68u L=500n
M6 net20 net20 VDD VDD PMOS W=960n L=130n
M7 net20 net20 VDD VDD PMOS W=1.92u L=250n
M8 net11 net11 VDD VDD PMOS W=3.84u L=500n
M9 net1005 net1005 VSS VSS NMOS W=480n L=720n
M10 VB1 net1007 VSS VSS NMOS W=5.76u L=500n
M11 net1005 VB1 VDD VDD PMOS W=960n L=130n
M12 VB1 VB1 VDD VDD PMOS W=3.84u L=1u
R0 net05 VSS 15k
R1 VDD net1007 1.5k
M13 net1007 net1007 net05 VSS NMOS W=3.84u L=500n
C0 VOUT1 VSS 200f
C1 VIN1 VSS 50f
M14 net13 net20 VOUT1 VOUT1 PMOS W=3.84u L=360n
M15 net10 VCONT1 VIN1 VIN1 PMOS W=3.84u L=180n
M16 net13 VCONT3 VSS VSS NMOS W=5.76u L=1u
M17 net10 VCONT2 VSS VSS NMOS W=360n L=500n
L0 net10 net13 68n
.end

* medium_device_replace_052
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

* medium_device_replace_053
* source_path=corpus/db/medium/365.sp
M1 VOUT1 net048 VSS VSS NMOS W=480n L=1u
M8 net050 VB4 VSS VSS NMOS W=1.44u L=500n
M3 net054 VIN1 net050 VSS NMOS W=2.88u L=250n
M4 net051 VB1 net055 VSS NMOS W=7.68u L=720n
M11 net049 VB1 net054 VSS NMOS W=3.84u L=720n
M6 VOUT2 net048 VSS VSS NMOS W=5.76u L=500n
M10 net055 VIN2 net050 VSS NMOS W=2.88u L=130n
M5 VOUT1 net049 VDD VDD PMOS W=2.88u L=500n
M7 VOUT2 net051 VDD VDD PMOS W=2.88u L=1u
M12 net049 VB2 net45 net45 PMOS W=360n L=720n
M13 net051 VB2 net42 net42 PMOS W=5.76u L=130n
M14 net45 VB3 VDD VDD PMOS W=3.84u L=180n
M15 net42 VB3 VDD VDD PMOS W=3.84u L=180n
R1 net048 VOUT2 15k
R0 VOUT1 net048 180
.end

* medium_device_replace_054
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=3.84u L=250n
M1 net2 net1 vdd! vdd! PMOS W=7.68u L=250n
M2 net3 net4 gnd! gnd! NMOS W=2.88u L=720n
M3 net0 net5 net3 gnd! NMOS W=7.68u L=1u
M4 net2 net6 net3 gnd! NMOS W=480n L=500n
M5 net4 net4 gnd! gnd! NMOS W=720n L=360n
M6 net1 net7 gnd! gnd! NMOS W=1.92u L=1u
M7 net7 net7 gnd! gnd! NMOS W=7.68u L=720n
M8 net4 net1 vdd! vdd! PMOS W=3.84u L=130n
M9 net1 net1 vdd! vdd! PMOS W=7.68u L=180n
M10 net7 net8 vdd! vdd! PMOS W=2.88u L=180n
M11 net8 net9 gnd! gnd! NMOS W=5.76u L=720n
M12 net9 net9 gnd! gnd! NMOS W=720n L=360n
M13 net8 net8 vdd! vdd! PMOS W=360n L=720n
M14 net9 net8 vdd! vdd! PMOS W=720n L=130n
.end

* medium_device_replace_055
* source_path=corpus/db/medium/3428.sp
M0 VOUT1 net23 net11 net18 PMOS W=7.68u L=250n
M1 net13 VSS net11 net18 PMOS W=720n L=720n
M2 net11 net1004 VDD VDD PMOS W=360n L=360n
M3 VOUT1 net17 net20 VSS NMOS W=1.92u L=1u
M4 net13 net17 net19 VSS NMOS W=7.68u L=720n
M5 net20 net13 VSS VSS NMOS W=960n L=180n
M6 net19 net13 VSS VSS NMOS W=1.44u L=720n
M7 net1004 net1007 VSS VSS NMOS W=1.44u L=720n
M8 net1004 net1004 VDD VDD PMOS W=1.92u L=1u
R0 VDD net1007 5.6k
M9 net9 net1007 VSS VSS NMOS W=720n L=180n
M10 net1007 net1007 VSS VSS NMOS W=5.76u L=250n
M11 net9 net9 VDD VDD PMOS W=720n L=500n
M12 net1007 net9 VDD VDD PMOS W=5.76u L=130n
M13 VIN1 VCLK1 net21 VSS NMOS W=2.88u L=720n
M14 net22 VCLK2 net23 VSS NMOS W=480n L=360n
M15 net22 VCLK1 VSS VSS NMOS W=960n L=130n
M16 net21 VCLK2 VSS VSS NMOS W=5.76u L=360n
C0 net23 VOUT1 10f
C1 net22 net21 5p
.end

* medium_device_replace_056
* source_path=corpus/db/medium/1847.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=500n
M1 VOUT1 net9 VSS VSS NMOS W=960n L=130n
M2 net20 VIN1 net16 VSS NMOS W=5.76u L=1u
M3 net11 VIN2 net16 VSS NMOS W=480n L=360n
M4 net16 net1005 VSS VSS NMOS W=1.92u L=130n
M5 net9 net11 VDD VDD PMOS W=2.88u L=180n
M6 VOUT1 net20 VDD VDD PMOS W=360n L=130n
M7 net20 net20 VDD VDD PMOS W=480n L=1u
M8 net11 net11 VDD VDD PMOS W=1.92u L=250n
M9 net1005 net1005 VSS VSS NMOS W=5.76u L=500n
M10 VB1 net6 VSS VSS NMOS W=5.76u L=720n
M11 net6 net6 VSS VSS NMOS W=1.92u L=180n
M12 net1005 VB1 VDD VDD PMOS W=480n L=720n
M13 VB1 VB1 VDD VDD PMOS W=7.68u L=250n
M14 net6 net1006 VDD VDD PMOS W=720n L=360n
M15 net1006 net1006 VDD VDD PMOS W=960n L=250n
M16 VB2 net1006 VDD VDD PMOS W=2.88u L=250n
R0 net15 VSS 330
M17 VB2 VB2 VSS VSS NMOS W=360n L=360n
M18 net1006 VB2 net15 VSS NMOS W=480n L=360n
.end

* medium_device_replace_057
* source_path=corpus/db/medium/2950.sp
M0 VOUT1 net1005 VSS VSS NMOS W=360n L=500n
M1 net011 VSS net16 VSS NMOS W=360n L=130n
M2 net07 net12 net16 VSS NMOS W=1.44u L=500n
M3 net16 net1005 VSS VSS NMOS W=1.44u L=720n
M4 net011 net07 VDD VDD PMOS W=480n L=360n
M5 net07 net07 VDD VDD PMOS W=360n L=360n
M6 VOUT1 net011 VDD VDD PMOS W=1.44u L=180n
C0 VOUT1 net011 10p
M7 net1005 net1005 VSS VSS NMOS W=2.88u L=1u
M8 VB1 net1007 VSS VSS NMOS W=3.84u L=180n
M9 net1005 VB1 VDD VDD PMOS W=720n L=360n
M10 VB1 VB1 VDD VDD PMOS W=7.68u L=130n
R0 net1007 net7 680
R1 VDD net7 2.2k
R2 VDD net1007 33k
M11 net7 net1007 VSS VSS NMOS W=1.92u L=250n
M12 net1007 net1007 VSS VSS NMOS W=1.44u L=360n
M13 VIN1 VCLK1 net11 VSS NMOS W=480n L=500n
M14 net11 VCLK2 net12 VSS NMOS W=1.44u L=1u
C1 net12 VOUT1 10f
C2 net11 VSS 5p
.end

* medium_device_replace_058
* source_path=corpus/db/medium/2821.sp
M0 VOUT1 VSS net16 VSS NMOS W=5.76u L=130n
M1 net1004 net12 net16 VSS NMOS W=480n L=360n
M2 net16 net1005 VSS VSS NMOS W=960n L=360n
M3 VOUT1 net1004 VDD VDD PMOS W=1.44u L=360n
M4 net1004 net1004 VDD VDD PMOS W=1.44u L=500n
M5 net1004 net1005 VSS VSS NMOS W=3.84u L=180n
M6 net1005 net1005 VSS VSS NMOS W=480n L=250n
M7 net1004 net1004 VDD VDD PMOS W=1.44u L=180n
M8 net1005 net1006 VDD VDD PMOS W=480n L=180n
M9 net014 net014 VSS VSS NMOS W=5.76u L=720n
M10 net15 net014 VSS VSS NMOS W=720n L=180n
M11 net1006 VB1 net15 VSS NMOS W=7.68u L=720n
M12 VB1 VB1 VSS VSS NMOS W=1.92u L=180n
M13 net014 net1006 VDD VDD PMOS W=960n L=250n
M14 net1006 net1006 VDD VDD PMOS W=2.88u L=720n
M15 VB1 net1006 VDD VDD PMOS W=480n L=720n
M16 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=250n
M17 net11 VCLK2 net12 VSS NMOS W=360n L=1u
C0 net12 VOUT1 5p
C1 net11 VSS 1p
.end

* medium_device_replace_059
* source_path=corpus/db/medium/2252.sp
M0 net9 net9 VSS VSS NMOS W=960n L=360n
M1 net10 net9 VSS VSS NMOS W=2.88u L=180n
M2 net20 VREF1 net16 VSS NMOS W=1.44u L=500n
M3 net11 net7 net16 VSS NMOS W=7.68u L=360n
M4 net16 net1005 VSS VSS NMOS W=960n L=1u
M5 net9 net11 VDD VDD PMOS W=3.84u L=1u
M6 net10 net20 VDD VDD PMOS W=480n L=720n
M7 net20 net20 VDD VDD PMOS W=360n L=360n
M8 net11 net11 VDD VDD PMOS W=7.68u L=180n
M9 net1005 net1005 VSS VSS NMOS W=1.92u L=180n
M10 VB1 net1007 VSS VSS NMOS W=2.88u L=130n
M11 net1005 VB1 VDD VDD PMOS W=720n L=720n
M12 VB1 VB1 VDD VDD PMOS W=360n L=180n
M13 net014 net014 VSS VSS NMOS W=7.68u L=180n
M14 net15 net014 VSS VSS NMOS W=480n L=180n
M15 VB2 net1007 net15 VSS NMOS W=480n L=130n
M16 net1007 net1007 VSS VSS NMOS W=360n L=1u
M17 net014 VB2 VDD VDD PMOS W=360n L=130n
M18 VB2 VB2 VDD VDD PMOS W=5.76u L=1u
M19 net1007 VB2 VDD VDD PMOS W=5.76u L=500n
M20 VIN1 net10 VOUT1 VOUT1 NMOS W=5.76u L=500n
R0 net11 VSS 2.7k
R1 net7 VSS 4.7k
R2 VOUT1 net7 120
C0 VOUT1 net11 10f
.end

* medium_device_replace_060
* source_path=corpus/db/medium/810.sp
M11 VIN1 VCLK1 net29 VSS NMOS W=7.68u L=130n
M10 net29 VCLK2 net41 VSS NMOS W=2.88u L=1u
M9 net35 net41 IB1 VSS NMOS W=3.84u L=360n
M8 net36 VSS IB1 VSS NMOS W=1.92u L=1u
M5 VOUT1 VB2 net39 VSS NMOS W=7.68u L=500n
M4 net31 VB2 net40 VSS NMOS W=960n L=360n
M7 net39 net31 VSS VSS NMOS W=1.44u L=130n
M6 net40 net31 VSS VSS NMOS W=5.76u L=500n
C0 net41 net29 500f
C4 net41 VOUT1 100f
M1 net35 VB3 VDD VDD PMOS W=960n L=360n
M0 net36 VB3 VDD VDD PMOS W=960n L=180n
M3 VOUT1 VB1 net35 VDD PMOS W=1.92u L=130n
M2 net31 VB1 net36 VDD PMOS W=7.68u L=250n
.end

* medium_device_replace_061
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

* medium_device_replace_062
* source_path=corpus/db/medium/980.sp
M5 net36 net12 net27 VDD PMOS W=720n L=360n
M4 VOUT1 net27 VDD VDD PMOS W=7.68u L=250n
M3 net12 net12 net13 VDD PMOS W=480n L=1u
M2 net13 net13 VDD VDD PMOS W=2.88u L=500n
M1 net27 net23 VDD VDD PMOS W=480n L=720n
M0 net23 net23 VDD VDD PMOS W=1.92u L=180n
C2 VOUT1 VSS 1p
C1 net23 VSS 10f
C0 VOUT1 net36 200f
M11 VOUT1 IB1 VSS VSS NMOS W=3.84u L=720n
M10 IB1 IB1 VSS VSS NMOS W=1.44u L=1u
M9 net12 IB1 VSS VSS NMOS W=2.88u L=250n
M8 net21 IB1 VSS VSS NMOS W=480n L=180n
M7 net27 VIN1 net21 VSS NMOS W=2.88u L=720n
M6 net23 VIN2 net21 VSS NMOS W=3.84u L=130n
.end

* medium_device_replace_063
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=3.84u L=720n
M1 net3 net4 net2 gnd! NMOS W=960n L=500n
M2 net2 net5 gnd! gnd! NMOS W=5.76u L=130n
M3 net3 net6 net7 vdd! PMOS W=1.44u L=250n
M4 net0 net6 net8 vdd! PMOS W=2.88u L=500n
M5 net8 net3 vdd! vdd! PMOS W=1.92u L=250n
M6 net7 net3 vdd! vdd! PMOS W=3.84u L=130n
M7 net5 net5 gnd! gnd! NMOS W=720n L=1u
M8 net5 net9 vdd! vdd! PMOS W=2.88u L=1u
M9 net9 net10 net11 gnd! NMOS W=1.92u L=250n
M10 net10 net11 gnd! gnd! NMOS W=360n L=180n
M11 net9 net9 vdd! vdd! PMOS W=480n L=360n
M12 net10 net9 vdd! vdd! PMOS W=480n L=1u
.end

* medium_device_replace_064
* source_path=corpus/db/medium/729.sp
M21 net032 VDD VSS VSS NMOS W=2.88u L=180n
M17 VB4 VB4 VSS VSS NMOS W=720n L=360n
M16 net039 VB1 VSS VSS NMOS W=2.88u L=130n
M15 VB3 VB4 net039 VSS NMOS W=1.44u L=250n
M11 net9 VB1 VSS VSS NMOS W=7.68u L=180n
M8 VB2 VB1 VSS VSS NMOS W=5.76u L=250n
M3 VB1 VB2 IB1 VSS NMOS W=2.88u L=720n
M2 net5 net9 IB1 VSS NMOS W=7.68u L=130n
M20 net032 VB3 VDD VDD PMOS W=360n L=1u
M19 VB4 net032 VDD VDD PMOS W=360n L=130n
M18 VB1 net032 VDD VDD PMOS W=3.84u L=250n
M14 VB3 VB2 net038 VDD PMOS W=7.68u L=500n
M13 VB4 VB2 net037 VDD PMOS W=1.44u L=250n
M12 net038 VB3 VDD VDD PMOS W=720n L=720n
M10 net037 VB3 VDD VDD PMOS W=2.88u L=360n
M9 VB2 VB2 VDD VDD PMOS W=960n L=360n
M7 net9 VB2 net012 net012 PMOS W=720n L=130n
M1 net5 net5 VDD VDD PMOS W=960n L=500n
M0 VB1 net5 VDD VDD PMOS W=2.88u L=250n
R0 VDD net012 150
C0 VB1 VSS 1p
.end

* medium_device_replace_065
* source_path=corpus/db/medium/3432.sp
M0 VOUT1 net23 net11 net18 PMOS W=7.68u L=250n
M1 net13 VSS net11 net18 PMOS W=960n L=130n
M2 net11 net1004 VDD VDD PMOS W=1.44u L=500n
M3 VOUT1 net17 net20 VSS NMOS W=1.44u L=500n
M4 net13 net17 net19 VSS NMOS W=1.92u L=1u
M5 net20 net13 VSS VSS NMOS W=960n L=720n
M6 net19 net13 VSS VSS NMOS W=3.84u L=360n
M7 net1004 net1007 VSS VSS NMOS W=720n L=180n
M8 net1004 net1004 VDD VDD PMOS W=720n L=250n
R0 VDD net1007 120
M9 net1007 net1007 VSS VSS NMOS W=5.76u L=250n
M10 VIN1 VCLK1 net21 VSS NMOS W=5.76u L=720n
M11 net22 VCLK2 net23 VSS NMOS W=1.92u L=1u
M12 net22 VCLK1 VSS VSS NMOS W=1.44u L=720n
M13 net21 VCLK2 VSS VSS NMOS W=1.92u L=360n
C0 net23 VOUT1 1p
C1 net22 net21 20f
.end

* medium_device_replace_066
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

* medium_device_replace_067
* source_path=corpus/db/medium/3050.sp
M0 VOUT1 net12 VSS VSS NMOS W=360n L=180n
M1 net12 net12 VSS VSS NMOS W=720n L=720n
M2 VOUT1 net12 net10 net14 PMOS W=2.88u L=360n
M3 net12 VSS net10 net14 PMOS W=7.68u L=1u
M4 net10 net1004 VDD VDD PMOS W=480n L=130n
M5 net1004 VB1 VSS VSS NMOS W=360n L=720n
M6 VB1 VB1 VSS VSS NMOS W=720n L=1u
M7 neta net1007 VSS VSS NMOS W=1.44u L=1u
M8 net1004 net1004 VDD VDD PMOS W=720n L=360n
M9 VB1 neta VDD VDD PMOS W=960n L=720n
M10 neta neta VDD VDD PMOS W=3.84u L=500n
M11 net023 net024 net1007 VSS NMOS W=5.76u L=1u
M12 net025 net010 net023 VSS NMOS W=3.84u L=500n
M13 net024 net024 net023 VSS NMOS W=7.68u L=130n
M14 net010 net010 net025 VSS NMOS W=480n L=720n
M15 net1007 net1007 VSS VSS NMOS W=2.88u L=500n
M16 VB2 net025 VSS VSS NMOS W=1.92u L=720n
M17 net024 VB2 VDD VDD PMOS W=3.84u L=130n
M18 net010 VB2 VDD VDD PMOS W=5.76u L=250n
M19 net1007 VB2 VDD VDD PMOS W=1.92u L=180n
M20 VB2 VB2 VDD VDD PMOS W=360n L=1u
M21 VIN1 VCLK1 net11 VSS NMOS W=960n L=1u
M22 net11 VCLK2 net12 VSS NMOS W=960n L=360n
C0 net12 VOUT1 200f
C1 net11 VSS 500f
.end

* medium_device_replace_068
* source_path=corpus/db/medium/1130.sp
M1 VOUT2 VOUT1 VDD VDD PMOS W=5.76u L=1u
M0 VOUT1 VOUT2 VDD VDD PMOS W=7.68u L=360n
L1 net25 VOUT2 33n
L0 VOUT1 net25 6.8n
C1 VB1 VOUT2 100f
C0 VB1 VOUT1 10f
M5 IB1 IB1 VSS VSS NMOS W=720n L=500n
M4 net15 IB1 VSS VSS NMOS W=360n L=180n
M3 VOUT2 VOUT1 net15 VSS NMOS W=5.76u L=130n
M2 VOUT1 VOUT2 net15 VSS NMOS W=960n L=130n
.end

* medium_device_replace_069
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr16_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=130n
M1 net3 net4 net2 gnd! NMOS W=480n L=500n
M2 net2 net5 gnd! gnd! NMOS W=360n L=500n
M3 net3 net6 net7 vdd! PMOS W=960n L=360n
M4 net0 net6 net8 vdd! PMOS W=480n L=1u
M5 net8 net3 vdd! vdd! PMOS W=480n L=500n
M6 net7 net3 vdd! vdd! PMOS W=5.76u L=250n
M7 net5 net5 gnd! gnd! NMOS W=480n L=250n
M8 net5 net9 vdd! vdd! PMOS W=360n L=130n
M9 net9 net9 net10 vdd! PMOS W=1.92u L=180n
.end

* medium_device_replace_070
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

* medium_device_replace_071
* source_path=corpus/db/medium/366.sp
M6 VOUT2 IB1 VSS VSS NMOS W=3.84u L=250n
M10 net052 VIN2 net044 VSS NMOS W=5.76u L=180n
M3 net053 VIN1 net044 VSS NMOS W=7.68u L=500n
M1 VOUT1 IB1 VSS VSS NMOS W=480n L=360n
M8 net044 VB4 VSS VSS NMOS W=5.76u L=250n
M11 net048 VB1 net053 VSS NMOS W=480n L=500n
M4 net045 VB1 net052 VSS NMOS W=3.84u L=500n
M15 net26 VB3 VDD VDD PMOS W=5.76u L=500n
M14 net8 VB3 VDD VDD PMOS W=480n L=1u
M13 net045 VB2 net26 net26 PMOS W=1.44u L=250n
M12 net048 VB2 net8 net8 PMOS W=720n L=500n
M7 VOUT2 net045 VDD VDD PMOS W=720n L=130n
M5 VOUT1 net048 VDD VDD PMOS W=960n L=180n
R3 VOUT1 net050 180
R2 net051 VOUT2 390
R0 VOUT1 IB1 33k
R1 IB1 VOUT2 180
C1 net050 net048 100f
C0 net045 net051 10p
.end

* medium_device_replace_072
* source_path=corpus/db/medium/align_single_ended_LG_npmos_cr7_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=360n
M1 net3 net4 net2 gnd! NMOS W=7.68u L=1u
M2 net2 net5 gnd! gnd! NMOS W=2.88u L=360n
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=360n
M4 net3 net3 vdd! vdd! PMOS W=360n L=180n
M5 net6 net5 gnd! gnd! NMOS W=7.68u L=360n
M6 net5 net5 gnd! gnd! NMOS W=5.76u L=130n
M7 net7 net8 gnd! gnd! NMOS W=360n L=720n
M8 net6 net6 vdd! vdd! PMOS W=1.44u L=720n
M9 net5 net7 vdd! vdd! PMOS W=5.76u L=180n
M10 net7 net7 vdd! vdd! PMOS W=1.92u L=180n
M11 net9 net8 gnd! gnd! NMOS W=2.88u L=130n
M12 net8 net8 gnd! gnd! NMOS W=1.92u L=500n
.end

* medium_device_replace_073
* source_path=corpus/db/medium/1392.sp
M0 net28 net13 net12 net22 PMOS W=360n L=360n
M1 net29 net20 net12 net22 PMOS W=720n L=1u
M2 net12 VB1 VDD VDD PMOS W=5.76u L=360n
M3 net16 VB2 net25 VDD PMOS W=720n L=130n
M4 net20 VB2 net24 VDD PMOS W=3.84u L=720n
M5 net25 net16 VDD VDD PMOS W=1.92u L=720n
M6 net24 net16 VDD VDD PMOS W=360n L=360n
M7 net29 net1001 VSS VSS NMOS W=720n L=360n
M8 net28 net1001 VSS VSS NMOS W=480n L=360n
M9 net16 net1003 net29 VSS NMOS W=960n L=180n
M10 net20 net1003 net28 VSS NMOS W=480n L=130n
M11 net1003 net1003 net1001 VSS NMOS W=480n L=500n
M12 net1001 net1001 VSS VSS NMOS W=480n L=180n
M13 net1003 net1006 VDD VDD PMOS W=2.88u L=720n
R0 net1006 VSS 12k
M14 net1006 net1006 VDD VDD PMOS W=720n L=1u
C0 VOUT1 VSS 10p
C1 VIN1 VSS 50f
M15 net13 net20 VOUT1 VOUT1 PMOS W=5.76u L=720n
M16 net10 VCONT1 VIN1 VIN1 PMOS W=960n L=360n
M17 net13 VCONT3 VSS VSS NMOS W=3.84u L=360n
M18 net10 VCONT2 VSS VSS NMOS W=7.68u L=180n
L0 net10 net13 2n
.end

* medium_device_replace_074
* source_path=corpus/db/medium/988.sp
M12 net25 net25 net18 net18 PMOS W=360n L=360n
M4 VOUT1 net18 VDD VDD PMOS W=7.68u L=180n
M3 net26 net26 VDD VDD PMOS W=960n L=360n
M2 net18 net26 VDD VDD PMOS W=5.76u L=1u
M1 net18 net11 VDD VDD PMOS W=2.88u L=1u
M0 net11 net11 VDD VDD PMOS W=480n L=360n
M11 VOUT1 VB1 VSS VSS NMOS W=720n L=1u
M10 net26 VB1 VSS VSS NMOS W=960n L=130n
M9 net25 VB1 VSS VSS NMOS W=7.68u L=180n
M8 net10 VB1 VSS VSS NMOS W=720n L=130n
M7 net18 VIN1 net10 VSS NMOS W=1.44u L=1u
M6 net11 VIN2 net10 VSS NMOS W=1.92u L=360n
C1 VOUT1 VSS 200f
C0 VOUT1 net25 1p
.end

* medium_device_replace_075
* source_path=corpus/db/medium/3082.sp
M0 VOUT1 net12 VSS VSS NMOS W=720n L=500n
M1 net12 net12 VSS VSS NMOS W=720n L=250n
M2 VOUT1 net12 net10 net14 PMOS W=3.84u L=500n
M3 net12 VSS net10 net14 PMOS W=1.44u L=720n
M4 net10 net1004 VDD VDD PMOS W=720n L=180n
M5 VB1 VB1 VSS VSS NMOS W=480n L=180n
M6 net1004 net6 VSS VSS NMOS W=2.88u L=250n
M7 net6 net6 VSS VSS NMOS W=360n L=250n
M8 VB1 net1004 VDD VDD PMOS W=360n L=720n
M9 net1004 net1004 VDD VDD PMOS W=960n L=720n
M10 net6 net1006 VDD VDD PMOS W=1.44u L=130n
M11 net1006 VB3 VB2 VSS NMOS W=3.84u L=130n
M12 VB3 VB2 VSS VSS NMOS W=1.92u L=360n
M13 VB2 net15 VSS VSS NMOS W=720n L=360n
M14 net15 net15 VSS VSS NMOS W=2.88u L=180n
M15 net1006 net1006 VDD VDD PMOS W=1.92u L=500n
M16 VB3 net1006 VDD VDD PMOS W=5.76u L=720n
M17 net15 net1006 VDD VDD PMOS W=960n L=360n
M18 VIN1 VCLK1 net11 VSS NMOS W=3.84u L=500n
M19 net11 VCLK2 net12 VSS NMOS W=480n L=360n
C0 net12 VOUT1 5p
C1 net11 VSS 20f
.end

* medium_device_replace_076
* source_path=corpus/db/medium/3157.sp
M0 net16 net20 VDD VDD PMOS W=960n L=720n
M1 net12 net20 VDD VDD PMOS W=2.88u L=130n
M2 net9 net12 VDD VDD PMOS W=2.88u L=360n
M3 VOUT1 net16 VDD VDD PMOS W=1.44u L=720n
M4 net9 net9 VSS VSS NMOS W=720n L=1u
M5 net16 VSS net15 VSS NMOS W=720n L=1u
M6 net12 net12 net15 VSS NMOS W=1.92u L=360n
M7 net15 net1005 VSS VSS NMOS W=960n L=250n
M8 VOUT1 net9 VSS VSS NMOS W=1.92u L=130n
M9 net1005 net1005 VSS VSS NMOS W=1.44u L=720n
M10 VB1 net6 VSS VSS NMOS W=7.68u L=360n
M11 net6 net6 VSS VSS NMOS W=2.88u L=500n
M12 net1005 VB1 VDD VDD PMOS W=5.76u L=180n
M13 VB1 VB1 VDD VDD PMOS W=360n L=500n
M14 net6 net1006 VDD VDD PMOS W=5.76u L=500n
M15 net1006 net1006 VDD VDD PMOS W=720n L=180n
M16 VB2 net1006 VDD VDD PMOS W=7.68u L=180n
R0 net15 VSS 180
M17 VB2 VB2 VSS VSS NMOS W=1.44u L=180n
M18 net1006 VB2 net15 VSS NMOS W=3.84u L=250n
M19 VIN1 VCLK1 net11 VSS NMOS W=1.44u L=180n
M20 net11 VCLK2 net12 VSS NMOS W=720n L=1u
C0 net12 VOUT1 10p
C1 net11 VSS 2p
.end

* medium_device_replace_077
* source_path=corpus/db/medium/740.sp
M15 VOUT1 VLATCH1 VDD VDD PMOS W=480n L=250n
M14 VOUT1 VOUT2 VDD VDD PMOS W=1.92u L=500n
M3 VOUT2 VLATCH1 VDD VDD PMOS W=1.92u L=360n
M4 VOUT2 VOUT1 VDD VDD PMOS W=1.92u L=250n
M17 net036 VIN2 VSS VSS NMOS W=1.44u L=250n
M16 net036 VREF2 VSS VSS NMOS W=1.92u L=360n
M13 VOUT1 VLATCH1 net032 VSS NMOS W=720n L=180n
M12 net032 VOUT2 net036 VSS NMOS W=2.88u L=360n
M11 net019 VIN1 VSS VSS NMOS W=720n L=500n
M10 net019 VREF1 VSS VSS NMOS W=720n L=720n
M5 VOUT2 VLATCH1 net035 VSS NMOS W=3.84u L=180n
M9 net035 VOUT1 net019 VSS NMOS W=2.88u L=720n
.end

* medium_device_replace_078
* source_path=corpus/db/medium/1097.sp
M8 net19 VB1 VSS VSS NMOS W=480n L=360n
M7 net24 net27 net38 net38 NMOS W=720n L=180n
M6 VDD VOUT2 net36 VSS NMOS W=7.68u L=130n
M4 net24 VCLK1 VOUT2 VSS NMOS W=960n L=360n
M3 VDD VOUT1 net37 VSS NMOS W=480n L=180n
M2 net12 VCLK1 VOUT1 VSS NMOS W=5.76u L=720n
M0 net12 net10 net39 net39 NMOS W=720n L=360n
M5 VOUT2 VCLK2 net24 VDD PMOS W=1.44u L=500n
M1 VOUT1 VCLK2 net12 VDD PMOS W=360n L=250n
R1 net36 VSS 39k
R0 net37 VSS 3.9k
L5 net38 net19 33n
L4 VIN2 net27 6.8n
L3 VDD net24 68n
L2 net39 net19 15n
L1 VIN1 net10 10n
L0 VDD net12 100n
C3 net27 net38 5p
C2 VDD VOUT2 5p
C1 net10 net39 100f
C0 VDD VOUT1 100f
.end

* medium_device_replace_079
* source_path=corpus/db/medium/2819.sp
M0 VOUT1 VSS net16 VSS NMOS W=1.92u L=500n
M1 net1004 net12 net16 VSS NMOS W=720n L=1u
M2 net16 net1005 VSS VSS NMOS W=3.84u L=360n
M3 VOUT1 net1004 VDD VDD PMOS W=1.92u L=720n
M4 net1004 net1004 VDD VDD PMOS W=720n L=130n
M5 net1004 net1005 VSS VSS NMOS W=2.88u L=130n
M6 net1005 net1005 VSS VSS NMOS W=5.76u L=180n
M7 net1004 net1004 VDD VDD PMOS W=960n L=130n
M8 net1005 net1006 VDD VDD PMOS W=480n L=720n
M9 net1006 net1006 VDD VDD PMOS W=960n L=500n
M10 VB1 net1006 VDD VDD PMOS W=360n L=130n
R0 net15 VSS 1k
M11 VB1 VB1 VSS VSS NMOS W=5.76u L=130n
M12 net1006 VB1 net15 VSS NMOS W=720n L=1u
M13 VIN1 VCLK1 net11 VSS NMOS W=720n L=720n
M14 net11 VCLK2 net12 VSS NMOS W=960n L=130n
C0 net12 VOUT1 20f
C1 net11 VSS 20f
.end

* medium_device_replace_080
* source_path=corpus/db/medium/2714.sp
M0 net9 net9 VSS VSS NMOS W=3.84u L=130n
M1 VOUT1 net9 VSS VSS NMOS W=5.76u L=250n
M2 net20 VSS net16 VSS NMOS W=7.68u L=360n
M3 net11 net12 net16 VSS NMOS W=3.84u L=250n
M4 net16 net1005 VSS VSS NMOS W=1.44u L=250n
M5 net9 net11 VDD VDD PMOS W=5.76u L=180n
M6 VOUT1 net20 VDD VDD PMOS W=360n L=250n
M7 net20 net20 VDD VDD PMOS W=1.44u L=130n
M8 net11 net11 VDD VDD PMOS W=720n L=1u
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=720n
M10 net1005 net1005 VSS VSS NMOS W=1.44u L=180n
M11 VB1 VB1 VDD VDD PMOS W=1.92u L=1u
M12 net1005 net1006 VDD VDD PMOS W=720n L=180n
M13 net1006 VB2 VSS VSS NMOS W=480n L=250n
M14 VB2 VB2 VSS VSS NMOS W=5.76u L=720n
M15 net1006 net1006 VDD VDD PMOS W=1.44u L=360n
M16 VB2 net1006 VDD VDD PMOS W=960n L=500n
M17 VIN1 VCLK1 net11 VSS NMOS W=7.68u L=360n
M18 net11 VCLK2 net12 VSS NMOS W=7.68u L=720n
C0 net12 VOUT1 2p
C1 net11 VSS 200f
.end

* complex_device_replace_081
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr5_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=3.84u L=720n
M1 net1 net1 vdd! vdd! PMOS W=1.44u L=250n
M2 net2 net3 net4 net5 PMOS W=1.44u L=720n
M3 net6 net7 net4 net5 PMOS W=5.76u L=250n
M4 net4 net8 vdd! vdd! PMOS W=480n L=360n
M5 net0 net2 gnd! gnd! NMOS W=360n L=250n
M6 net1 net6 gnd! gnd! NMOS W=1.92u L=130n
M7 net2 net2 gnd! gnd! NMOS W=7.68u L=360n
M8 net6 net6 gnd! gnd! NMOS W=480n L=500n
M9 net8 net9 gnd! gnd! NMOS W=1.92u L=500n
M10 net9 net9 gnd! gnd! NMOS W=360n L=360n
M11 net8 net8 vdd! vdd! PMOS W=1.92u L=130n
M12 net9 net10 vdd! vdd! PMOS W=1.44u L=500n
M13 net11 net11 gnd! gnd! NMOS W=360n L=500n
M14 net12 net11 gnd! gnd! NMOS W=1.44u L=360n
M15 net10 net13 net12 gnd! NMOS W=1.92u L=250n
M16 net13 net13 gnd! gnd! NMOS W=720n L=720n
M17 net11 net10 vdd! vdd! PMOS W=960n L=720n
M18 net10 net10 vdd! vdd! PMOS W=960n L=180n
M19 net13 net10 vdd! vdd! PMOS W=2.88u L=1u
.end

* complex_device_replace_082
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_LV_cr5_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=3.84u L=500n
M1 net2 net1 gnd! gnd! NMOS W=720n L=720n
M2 net1 net3 net0 gnd! NMOS W=360n L=720n
M3 net4 net3 net2 gnd! NMOS W=720n L=720n
M4 net5 net6 net7 gnd! NMOS W=360n L=130n
M5 net8 net9 net7 gnd! NMOS W=720n L=130n
M6 net7 net10 gnd! gnd! NMOS W=480n L=720n
M7 net1 net11 net8 vdd! PMOS W=1.44u L=130n
M8 net4 net11 net5 vdd! PMOS W=7.68u L=180n
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=1u
M10 net8 net12 vdd! vdd! PMOS W=2.88u L=1u
M11 net13 net14 gnd! gnd! NMOS W=2.88u L=180n
M12 net14 net14 net13 gnd! NMOS W=1.44u L=250n
M13 net14 net3 vdd! vdd! PMOS W=5.76u L=180n
M14 net15 net15 gnd! gnd! NMOS W=1.44u L=500n
M15 net16 net15 gnd! gnd! NMOS W=360n L=500n
M16 net14 net17 net16 gnd! NMOS W=2.88u L=250n
M17 net17 net17 gnd! gnd! NMOS W=7.68u L=720n
M18 net15 net14 vdd! vdd! PMOS W=7.68u L=1u
M19 net14 net14 vdd! vdd! PMOS W=1.92u L=360n
M20 net17 net14 vdd! vdd! PMOS W=480n L=130n
.end

* complex_device_replace_083
* source_path=corpus/db/complex/2496.sp
M0 net28 VREF1 net12 net22 PMOS W=7.68u L=360n
M1 net29 net38 net12 net22 PMOS W=1.44u L=720n
M2 net12 VB1 VIN1 VIN1 PMOS W=7.68u L=360n
M3 net16 VB3 net25 VIN1 PMOS W=1.92u L=180n
M4 net8 VB3 net24 VIN1 PMOS W=960n L=180n
M5 net25 net16 VIN1 VIN1 PMOS W=720n L=360n
M6 net24 net16 VIN1 VIN1 PMOS W=1.92u L=1u
M7 net29 VB2 VSS VSS NMOS W=7.68u L=250n
M8 net28 VB2 VSS VSS NMOS W=1.92u L=250n
M9 net16 net1003 net29 VSS NMOS W=3.84u L=720n
M10 net8 net1003 net28 VSS NMOS W=360n L=130n
M11 net9 net1003 VSS VSS NMOS W=720n L=500n
M12 net1003 net1003 net9 VSS NMOS W=360n L=250n
M13 net1003 net1006 VIN1 VIN1 PMOS W=480n L=360n
M14 net1006 VB4 VSS VSS NMOS W=5.76u L=250n
M15 VB4 VB4 VSS VSS NMOS W=960n L=130n
M16 net1006 net1006 VIN1 VIN1 PMOS W=5.76u L=250n
M17 VB4 net1006 VIN1 VIN1 PMOS W=1.44u L=500n
M18 VOUT1 net36 VIN1 VIN1 PMOS W=7.68u L=250n
M19 net36 net34 VIN1 VIN1 PMOS W=2.88u L=250n
M20 net34 net34 VIN1 VIN1 PMOS W=480n L=1u
M21 net26 net26 VIN1 VIN1 PMOS W=1.44u L=130n
M22 net20 net20 VIN1 VIN1 PMOS W=360n L=1u
M23 net17 net20 VIN1 VIN1 PMOS W=1.92u L=500n
M24 net11 VB5 VIN1 VIN1 PMOS W=3.84u L=360n
M25 net36 net11 VSS VSS NMOS W=360n L=720n
M26 net34 net8 VSS VSS NMOS W=480n L=360n
M27 net25 VB6 VSS VSS NMOS W=3.84u L=500n
M28 net20 VB7 net25 VSS NMOS W=3.84u L=500n
M29 net26 net17 net25 VSS NMOS W=5.76u L=1u
M30 net17 net8 VSS VSS NMOS W=1.44u L=180n
M31 net11 net11 VSS VSS NMOS W=3.84u L=500n
M32 net11 net8 VSS VSS NMOS W=480n L=180n
C0 VOUT1 net38 100f
C1 VOUT1 net8 500f
C2 net8 net17 20f
R0 net38 VSS 820
R1 VOUT1 net38 68k
.end

* complex_device_replace_084
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=360n
M1 net2 net3 vdd! vdd! PMOS W=960n L=500n
M2 net1 net3 vdd! vdd! PMOS W=960n L=360n
M3 net4 net2 vdd! vdd! PMOS W=720n L=180n
M4 net0 net5 gnd! gnd! NMOS W=480n L=720n
M5 net2 net6 net7 gnd! NMOS W=1.92u L=500n
M6 net1 net8 net7 gnd! NMOS W=2.88u L=180n
M7 net7 net5 gnd! gnd! NMOS W=960n L=500n
M8 net4 net5 gnd! gnd! NMOS W=960n L=180n
M9 net3 net5 gnd! gnd! NMOS W=3.84u L=360n
M10 net5 net5 gnd! gnd! NMOS W=7.68u L=180n
M11 net3 net3 vdd! vdd! PMOS W=7.68u L=1u
M12 net5 net9 vdd! vdd! PMOS W=2.88u L=250n
M13 net9 net10 gnd! gnd! NMOS W=5.76u L=360n
M14 net11 net10 gnd! gnd! NMOS W=480n L=500n
M15 net9 net9 vdd! vdd! PMOS W=480n L=360n
M16 net10 net9 vdd! vdd! PMOS W=7.68u L=180n
.end

* complex_device_replace_085
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr4_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M1 net1 net1 vdd! vdd! PMOS W=1.44u L=1u
M2 net2 net3 net4 net5 PMOS W=480n L=180n
M3 net6 net7 net4 net5 PMOS W=2.88u L=720n
M4 net4 net8 vdd! vdd! PMOS W=1.44u L=180n
M5 net0 net2 gnd! gnd! NMOS W=1.44u L=130n
M6 net1 net6 gnd! gnd! NMOS W=360n L=500n
M7 net2 net2 gnd! gnd! NMOS W=1.44u L=180n
M8 net6 net6 gnd! gnd! NMOS W=360n L=250n
M9 net9 net9 gnd! gnd! NMOS W=480n L=500n
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=1u
M11 net10 net10 gnd! gnd! NMOS W=3.84u L=1u
M12 net9 net8 vdd! vdd! PMOS W=1.92u L=500n
M13 net8 net8 vdd! vdd! PMOS W=5.76u L=720n
M14 net10 net11 vdd! vdd! PMOS W=1.92u L=720n
M15 net12 net13 net14 gnd! NMOS W=2.88u L=250n
M16 net15 net16 net12 gnd! NMOS W=5.76u L=720n
M17 net13 net13 net12 gnd! NMOS W=7.68u L=500n
M18 net16 net16 net15 gnd! NMOS W=360n L=180n
M19 net14 net14 gnd! gnd! NMOS W=360n L=720n
M20 net11 net15 gnd! gnd! NMOS W=2.88u L=360n
M21 net13 net11 vdd! vdd! PMOS W=960n L=130n
M22 net16 net11 vdd! vdd! PMOS W=960n L=250n
M23 net14 net11 vdd! vdd! PMOS W=2.88u L=360n
M24 net11 net11 vdd! vdd! PMOS W=360n L=180n
.end

* complex_device_replace_086
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_npmos_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.44u L=130n
M1 net3 net4 net5 gnd! NMOS W=2.88u L=180n
M2 net2 net6 net7 gnd! NMOS W=360n L=250n
M3 net5 net8 net7 gnd! NMOS W=360n L=180n
M4 net7 net9 gnd! gnd! NMOS W=360n L=1u
M5 net0 net10 net11 vdd PMOS W=7.68u L=360n
M6 net3 net12 net13 vdd PMOS W=3.84u L=720n
M7 net11 net14 vdd! vdd! PMOS W=5.76u L=360n
M8 net13 net14 vdd! vdd! PMOS W=1.44u L=500n
M9 net10 net15 vdd! vdd! PMOS W=1.44u L=180n
M10 net12 net15 vdd! vdd! PMOS W=2.88u L=130n
M11 net16 net17 gnd! gnd! NMOS W=3.84u L=180n
M12 net10 net11 net16 gnd! NMOS W=480n L=1u
M13 net12 net13 net16 gnd! NMOS W=7.68u L=130n
M14 net4 net18 vdd! vdd! PMOS W=1.44u L=1u
M15 net1 net18 vdd! vdd! PMOS W=2.88u L=500n
M16 net19 net20 gnd! gnd! NMOS W=5.76u L=500n
M17 net4 net5 net19 gnd! NMOS W=960n L=500n
M18 net1 net2 net19 gnd! NMOS W=5.76u L=360n
M19 net14 net9 gnd! gnd! NMOS W=3.84u L=360n
M20 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M21 net21 net22 gnd! gnd! NMOS W=360n L=250n
M22 net14 net14 vdd! vdd! PMOS W=2.88u L=130n
M23 net9 net21 vdd! vdd! PMOS W=7.68u L=1u
M24 net21 net21 vdd! vdd! PMOS W=720n L=250n
M25 net23 net24 net22 gnd! NMOS W=2.88u L=360n
M26 net25 net26 net23 gnd! NMOS W=720n L=130n
M27 net24 net24 net23 gnd! NMOS W=5.76u L=720n
M28 net26 net26 net25 gnd! NMOS W=480n L=250n
M29 net22 net22 gnd! gnd! NMOS W=2.88u L=500n
M30 net27 net25 gnd! gnd! NMOS W=960n L=250n
M31 net24 net27 vdd! vdd! PMOS W=480n L=180n
M32 net26 net27 vdd! vdd! PMOS W=960n L=250n
M33 net22 net27 vdd! vdd! PMOS W=720n L=250n
M34 net27 net27 vdd! vdd! PMOS W=5.76u L=360n
.end

* complex_device_replace_087
* source_path=corpus/db/complex/1236.sp
M0 net28 net35 net12 net22 PMOS W=360n L=720n
M1 net29 VREF1 net12 net22 PMOS W=480n L=180n
M2 net12 VB1 VDD VDD PMOS W=5.76u L=360n
M3 net16 VB3 net25 VDD PMOS W=3.84u L=500n
M4 net38 VB3 net24 VDD PMOS W=480n L=500n
M5 net25 net16 VDD VDD PMOS W=480n L=500n
M6 net24 net16 VDD VDD PMOS W=2.88u L=1u
M7 net29 VB2 VSS VSS NMOS W=1.92u L=360n
M8 net28 VB2 VSS VSS NMOS W=3.84u L=360n
M9 net16 net1003 net29 VSS NMOS W=7.68u L=250n
M10 net38 net1003 net28 VSS NMOS W=7.68u L=180n
M11 net9 net1003 VSS VSS NMOS W=1.44u L=720n
M12 net1003 net1003 net9 VSS NMOS W=1.44u L=1u
M13 net1003 net1006 VDD VDD PMOS W=5.76u L=720n
M14 net1006 VB4 VSS VSS NMOS W=720n L=1u
M15 VB4 VB4 VSS VSS NMOS W=5.76u L=500n
M16 net1006 net1006 VDD VDD PMOS W=720n L=250n
M17 VB4 net1006 VDD VDD PMOS W=3.84u L=250n
M18 net33 net18 net014 net014 PMOS W=720n L=1u
M19 net18 net18 net014 net014 PMOS W=7.68u L=1u
M20 net27 net38 net014 net014 PMOS W=1.44u L=130n
M21 net20 VCONT5 VOUT1 VOUT1 PMOS W=7.68u L=130n
M22 net15 VCONT3 VIN1 VIN1 PMOS W=480n L=130n
M23 net33 VCONT2 VIN1 VIN1 PMOS W=2.88u L=180n
M24 net014 VCONT1 VIN1 VIN1 PMOS W=1.92u L=130n
C0 VOUT1 VSS 50f
C1 VOUT1 net36 50f
C2 net33 net15 200f
L0 net33 net20 68n
M25 net27 VB5 VSS VSS NMOS W=360n L=360n
M26 net18 net27 VSS VSS NMOS W=480n L=250n
M27 net27 net27 VSS VSS NMOS W=1.44u L=500n
M28 net20 VCONT4 VSS VSS NMOS W=7.68u L=360n
R0 net35 VSS 220
R1 VOUT1 net35 150
D0 net36 net15 DIODE
.end

* complex_device_replace_088
* source_path=corpus/db/complex/3483.sp
M0 net025 net012 VDD VDD PMOS W=1.92u L=1u
M1 net024 net012 VDD VDD PMOS W=2.88u L=500n
M2 net75 VB1 net025 VDD PMOS W=1.44u L=130n
M3 net012 VB1 net024 VDD PMOS W=960n L=130n
M4 net11 net60 net14 net27 PMOS W=960n L=500n
M5 net16 VSS net14 net27 PMOS W=5.76u L=130n
M6 net14 VB2 VDD VDD PMOS W=360n L=360n
M7 net29 net11 VSS VSS NMOS W=480n L=720n
M8 net32 net16 VSS VSS NMOS W=5.76u L=250n
M9 net33 net11 VSS VSS NMOS W=1.92u L=250n
M10 net26 net16 VSS VSS NMOS W=720n L=250n
M11 net75 net1003 net29 VSS NMOS W=1.92u L=360n
M12 net012 net1003 net32 VSS NMOS W=2.88u L=1u
M13 net11 net1003 net33 VSS NMOS W=2.88u L=180n
M14 net16 net1003 net26 VSS NMOS W=720n L=180n
M15 net9 net1003 VSS VSS NMOS W=7.68u L=250n
M16 net1003 net1003 net9 VSS NMOS W=2.88u L=360n
M17 net1003 net1006 VDD VDD PMOS W=5.76u L=500n
M18 net1006 net1006 VDD VDD PMOS W=5.76u L=500n
M19 VB3 net1006 VDD VDD PMOS W=7.68u L=500n
R0 net15 VSS 100k
M20 VB3 VB3 VSS VSS NMOS W=720n L=250n
M21 net1006 VB3 net15 VSS NMOS W=5.76u L=720n
M22 net63 VCLK2 VOUT1 VSS NMOS W=5.76u L=130n
M23 net60 VCLK3 net62 VSS NMOS W=1.44u L=250n
M24 net63 VCLK3 VSS VSS NMOS W=720n L=360n
M25 net62 VCLK2 VSS VSS NMOS W=720n L=250n
M26 VOUT1 net72 net68 VSS NMOS W=3.84u L=720n
M27 net72 VOUT1 net71 VSS NMOS W=480n L=180n
M28 net68 net75 net67 VSS NMOS W=480n L=360n
M29 net71 VSS net67 VSS NMOS W=1.92u L=360n
M30 net67 VCLK1 VSS VSS NMOS W=960n L=180n
C0 net60 net75 5p
C1 net62 net63 1p
C2 net60 VOUT1 500f
M31 net71 VCLK1 VDD VDD PMOS W=360n L=180n
M32 net68 VCLK1 VDD VDD PMOS W=1.44u L=360n
M33 VOUT1 VCLK1 VDD VDD PMOS W=720n L=360n
M34 VOUT1 net72 VDD VDD PMOS W=360n L=1u
M35 net72 VOUT1 VDD VDD PMOS W=5.76u L=720n
M36 net72 VCLK1 VDD VDD PMOS W=480n L=1u
.end

* complex_device_replace_089
* source_path=corpus/db/complex/3209.sp
M0 net28 net23 net12 net22 PMOS W=2.88u L=360n
M1 net29 VSS net12 net22 PMOS W=2.88u L=130n
M2 net12 VB1 VDD VDD PMOS W=360n L=130n
M3 net16 VB3 net25 VDD PMOS W=5.76u L=500n
M4 VOUT1 VB3 net24 VDD PMOS W=5.76u L=720n
M5 net25 net16 VDD VDD PMOS W=360n L=720n
M6 net24 net16 VDD VDD PMOS W=5.76u L=180n
M7 net29 VB2 VSS VSS NMOS W=960n L=720n
M8 net28 VB2 VSS VSS NMOS W=7.68u L=360n
M9 net16 net1003 net29 VSS NMOS W=480n L=720n
M10 VOUT1 net1003 net28 VSS NMOS W=1.44u L=250n
M11 net9 net1003 VSS VSS NMOS W=2.88u L=500n
M12 net1003 net1003 net9 VSS NMOS W=360n L=180n
M13 net1003 net1006 VDD VDD PMOS W=360n L=360n
M14 net023 net024 VB4 VSS NMOS W=1.92u L=720n
M15 net025 net010 net023 VSS NMOS W=960n L=360n
M16 net024 net024 net023 VSS NMOS W=1.92u L=1u
M17 net010 net010 net025 VSS NMOS W=960n L=360n
M18 VB4 VB4 VSS VSS NMOS W=5.76u L=360n
M19 net1006 net025 VSS VSS NMOS W=480n L=1u
M20 net024 net1006 VDD VDD PMOS W=960n L=130n
M21 net010 net1006 VDD VDD PMOS W=2.88u L=360n
M22 VB4 net1006 VDD VDD PMOS W=5.76u L=130n
M23 net1006 net1006 VDD VDD PMOS W=960n L=250n
M24 VIN1 VCLK1 net21 VSS NMOS W=960n L=1u
M25 net22 VCLK2 net23 VSS NMOS W=5.76u L=720n
M26 net22 VCLK1 VSS VSS NMOS W=5.76u L=1u
M27 net21 VCLK2 VSS VSS NMOS W=1.44u L=130n
C0 net23 VOUT1 5p
C1 net22 net21 500f
.end

* complex_device_replace_090
* source_path=corpus/db/complex/2485.sp
M0 net27 net12 VSS VSS NMOS W=720n L=250n
M1 net21 net12 VSS VSS NMOS W=1.44u L=500n
M2 net12 net1003 net27 VSS NMOS W=720n L=500n
M3 net8 net1003 net21 VSS NMOS W=5.76u L=130n
M4 net32 net38 net10 VSS NMOS W=960n L=1u
M5 net26 VREF1 net10 VSS NMOS W=7.68u L=720n
M6 net10 VB2 VSS VSS NMOS W=3.84u L=360n
M7 net12 VB3 net26 VIN1 PMOS W=5.76u L=250n
M8 net8 VB3 net32 VIN1 PMOS W=5.76u L=720n
M9 net32 VB1 VIN1 VIN1 PMOS W=480n L=130n
M10 net26 VB1 VIN1 VIN1 PMOS W=1.92u L=500n
M11 net9 net1003 VSS VSS NMOS W=5.76u L=130n
M12 net1003 net1003 net9 VSS NMOS W=1.44u L=250n
M13 net1003 net1006 VIN1 VIN1 PMOS W=5.76u L=1u
M14 net014 net014 VSS VSS NMOS W=5.76u L=1u
M15 net15 net014 VSS VSS NMOS W=5.76u L=500n
M16 net1006 VB4 net15 VSS NMOS W=1.92u L=250n
M17 VB4 VB4 VSS VSS NMOS W=5.76u L=720n
M18 net014 net1006 VIN1 VIN1 PMOS W=3.84u L=360n
M19 net1006 net1006 VIN1 VIN1 PMOS W=960n L=720n
M20 VB4 net1006 VIN1 VIN1 PMOS W=360n L=500n
M21 VOUT1 net36 VIN1 VIN1 PMOS W=1.44u L=500n
M22 net36 net34 VIN1 VIN1 PMOS W=1.44u L=1u
M23 net34 net34 VIN1 VIN1 PMOS W=2.88u L=250n
M24 net26 net26 VIN1 VIN1 PMOS W=1.44u L=180n
M25 net20 net20 VIN1 VIN1 PMOS W=3.84u L=360n
M26 net17 net20 VIN1 VIN1 PMOS W=960n L=500n
M27 net11 VB5 VIN1 VIN1 PMOS W=5.76u L=1u
M28 net36 net11 VSS VSS NMOS W=7.68u L=500n
M29 net34 net8 VSS VSS NMOS W=5.76u L=720n
M30 net25 VB6 VSS VSS NMOS W=1.44u L=720n
M31 net20 VB7 net25 VSS NMOS W=480n L=720n
M32 net26 net17 net25 VSS NMOS W=5.76u L=180n
M33 net17 net8 VSS VSS NMOS W=720n L=250n
M34 net11 net11 VSS VSS NMOS W=720n L=130n
M35 net11 net8 VSS VSS NMOS W=960n L=1u
C0 VOUT1 net38 500f
C1 VOUT1 net8 200f
C2 net8 net17 1p
R0 net38 VSS 15k
R1 VOUT1 net38 22k
.end

* complex_device_replace_091
* source_path=corpus/db/complex/3465.sp
M0 VOUT1 net1005 VSS VSS NMOS W=720n L=180n
M1 net011 net93 net16 VSS NMOS W=720n L=1u
M2 net07 VOUT1 net16 VSS NMOS W=2.88u L=500n
M3 net16 net1005 VSS VSS NMOS W=480n L=130n
M4 net011 net07 VDD VDD PMOS W=960n L=130n
M5 net07 net07 VDD VDD PMOS W=3.84u L=360n
M6 VOUT1 net011 VDD VDD PMOS W=1.44u L=130n
C0 VOUT1 net011 1p
M7 VB1 net1005 VSS VSS NMOS W=3.84u L=180n
M8 net1005 net1005 VSS VSS NMOS W=960n L=720n
M9 neta net1007 VSS VSS NMOS W=480n L=250n
M10 VB1 VB1 VDD VDD PMOS W=1.92u L=1u
M11 net1005 neta VDD VDD PMOS W=1.44u L=250n
M12 neta neta VDD VDD PMOS W=480n L=500n
M13 net023 net024 net1007 VSS NMOS W=1.44u L=720n
M14 net025 net010 net023 VSS NMOS W=7.68u L=360n
M15 net024 net024 net023 VSS NMOS W=360n L=1u
M16 net010 net010 net025 VSS NMOS W=960n L=250n
M17 net1007 net1007 VSS VSS NMOS W=480n L=500n
M18 VB2 net025 VSS VSS NMOS W=2.88u L=500n
M19 net024 VB2 VDD VDD PMOS W=5.76u L=720n
M20 net010 VB2 VDD VDD PMOS W=360n L=1u
M21 net1007 VB2 VDD VDD PMOS W=360n L=250n
M22 VB2 VB2 VDD VDD PMOS W=480n L=720n
M23 net97 VCLK3 VSS VSS NMOS W=5.76u L=250n
M24 net94 VCLK2 VSS VSS NMOS W=7.68u L=1u
M25 net97 VCLK4 VOUT1 VSS NMOS W=720n L=250n
M26 net94 VCLK1 VOUT1 VOUT1 NMOS W=720n L=720n
M27 VIN1 VCLK2 net95 VSS NMOS W=480n L=1u
M28 net95 VCLK1 VSS VSS NMOS W=480n L=180n
M29 VIN2 VCLK2 net96 VSS NMOS W=3.84u L=720n
M30 net92 VCLK2 VSS VSS NMOS W=7.68u L=180n
M31 net92 VCLK1 VSS VSS NMOS W=960n L=250n
M32 net93 VCLK4 net91 VSS NMOS W=1.44u L=250n
M33 net96 VCLK1 VSS VSS NMOS W=1.44u L=500n
M34 net91 VCLK3 VSS VSS NMOS W=480n L=360n
C1 net97 VOUT1 2p
C2 VOUT1 net94 1p
C3 VOUT1 net95 50f
C4 net92 net93 200f
C5 net93 net96 5p
C6 VSS net91 10p
.end

* complex_device_replace_092
* source_path=corpus/db/complex/2533.sp
M0 net9 net9 VSS VSS NMOS W=1.44u L=130n
M1 net8 net9 VSS VSS NMOS W=720n L=130n
M2 net20 net38 net16 VSS NMOS W=2.88u L=130n
M3 net11 VREF1 net16 VSS NMOS W=480n L=1u
M4 net16 net1005 VSS VSS NMOS W=5.76u L=500n
M5 net9 net11 VIN1 VIN1 PMOS W=7.68u L=360n
M6 net8 net20 VIN1 VIN1 PMOS W=720n L=180n
M7 net20 net20 VIN1 VIN1 PMOS W=7.68u L=180n
M8 net11 net11 VIN1 VIN1 PMOS W=2.88u L=720n
M9 VB1 net1005 VSS VSS NMOS W=1.92u L=720n
M10 net1005 net1005 VSS VSS NMOS W=3.84u L=180n
M11 neta net1007 VSS VSS NMOS W=720n L=180n
M12 VB1 VB1 VIN1 VIN1 PMOS W=2.88u L=180n
M13 net1005 neta VIN1 VIN1 PMOS W=2.88u L=130n
M14 neta neta VIN1 VIN1 PMOS W=3.84u L=130n
M15 net014 net014 VSS VSS NMOS W=5.76u L=1u
M16 net15 net014 VSS VSS NMOS W=1.44u L=500n
M17 VB2 net1007 net15 VSS NMOS W=480n L=1u
M18 net1007 net1007 VSS VSS NMOS W=3.84u L=720n
M19 net014 VB2 VIN1 VIN1 PMOS W=1.92u L=500n
M20 VB2 VB2 VIN1 VIN1 PMOS W=5.76u L=360n
M21 net1007 VB2 VIN1 VIN1 PMOS W=7.68u L=360n
M22 VOUT1 net36 VIN1 VIN1 PMOS W=360n L=130n
M23 net36 net34 VIN1 VIN1 PMOS W=480n L=500n
M24 net34 net34 VIN1 VIN1 PMOS W=480n L=130n
M25 net26 net26 VIN1 VIN1 PMOS W=480n L=250n
M26 net20 net20 VIN1 VIN1 PMOS W=7.68u L=1u
M27 net17 net20 VIN1 VIN1 PMOS W=1.92u L=500n
M28 net11 VB4 VIN1 VIN1 PMOS W=960n L=1u
M29 net36 net11 VSS VSS NMOS W=7.68u L=130n
M30 net34 net8 VSS VSS NMOS W=720n L=180n
M31 net25 VB5 VSS VSS NMOS W=7.68u L=720n
M32 net20 VB3 net25 VSS NMOS W=1.44u L=250n
M33 net26 net17 net25 VSS NMOS W=360n L=360n
M34 net17 net8 VSS VSS NMOS W=3.84u L=180n
M35 net11 net11 VSS VSS NMOS W=720n L=180n
M36 net11 net8 VSS VSS NMOS W=1.92u L=1u
C0 VOUT1 net38 50f
C1 VOUT1 net8 10f
C2 net8 net17 2p
R0 net38 VSS 5.6k
R1 VOUT1 net38 100k
.end

* complex_device_replace_093
* source_path=corpus/db/complex/2507.sp
M0 net9 net9 VSS VSS NMOS W=7.68u L=1u
M1 net8 net9 VSS VSS NMOS W=720n L=130n
M2 net20 net38 net16 VSS NMOS W=480n L=720n
M3 net11 VREF1 net16 VSS NMOS W=480n L=720n
M4 net16 net1005 VSS VSS NMOS W=2.88u L=720n
M5 net9 net11 VIN1 VIN1 PMOS W=1.92u L=360n
M6 net8 net20 VIN1 VIN1 PMOS W=7.68u L=500n
M7 net20 net20 VIN1 VIN1 PMOS W=480n L=360n
M8 net11 net11 VIN1 VIN1 PMOS W=2.88u L=500n
M9 net1005 net1005 VSS VSS NMOS W=7.68u L=180n
M10 net1005 net1006 VIN1 VIN1 PMOS W=2.88u L=180n
R0 net1006 VSS 270
M11 net1006 net1006 VIN1 VIN1 PMOS W=1.44u L=250n
M12 VOUT1 net36 VIN1 VIN1 PMOS W=1.92u L=360n
M13 net36 net34 VIN1 VIN1 PMOS W=7.68u L=1u
M14 net34 net34 VIN1 VIN1 PMOS W=1.44u L=1u
M15 net26 net26 VIN1 VIN1 PMOS W=1.44u L=250n
M16 net20 net20 VIN1 VIN1 PMOS W=720n L=500n
M17 net17 net20 VIN1 VIN1 PMOS W=1.92u L=180n
M18 net11 VB1 VIN1 VIN1 PMOS W=7.68u L=180n
M19 net36 net11 VSS VSS NMOS W=3.84u L=130n
M20 net34 net8 VSS VSS NMOS W=960n L=720n
M21 net25 VB2 VSS VSS NMOS W=960n L=720n
M22 net20 VB3 net25 VSS NMOS W=5.76u L=500n
M23 net26 net17 net25 VSS NMOS W=1.44u L=180n
M24 net17 net8 VSS VSS NMOS W=960n L=360n
M25 net11 net11 VSS VSS NMOS W=1.92u L=720n
M26 net11 net8 VSS VSS NMOS W=360n L=1u
C0 VOUT1 net38 2p
C1 VOUT1 net8 10p
C2 net8 net17 50f
R1 net38 VSS 120
R2 VOUT1 net38 270
.end

* complex_device_replace_094
* source_path=corpus/db/complex/2354.sp
M0 net9 net9 VSS VSS NMOS W=5.76u L=180n
M1 net14 net9 VSS VSS NMOS W=960n L=360n
M2 net20 VREF1 net16 VSS NMOS W=720n L=180n
M3 net11 net38 net16 VSS NMOS W=5.76u L=1u
M4 net16 net1005 VSS VSS NMOS W=1.92u L=250n
M5 net9 net11 VDD VDD PMOS W=480n L=130n
M6 net14 net20 VDD VDD PMOS W=3.84u L=130n
M7 net20 net20 VDD VDD PMOS W=5.76u L=720n
M8 net11 net11 VDD VDD PMOS W=3.84u L=360n
M9 VB1 net1005 VSS VSS NMOS W=7.68u L=180n
M10 net1005 net1005 VSS VSS NMOS W=1.92u L=130n
M11 neta net1007 VSS VSS NMOS W=3.84u L=130n
M12 VB1 VB1 VDD VDD PMOS W=3.84u L=180n
M13 net1005 neta VDD VDD PMOS W=1.44u L=250n
M14 neta neta VDD VDD PMOS W=360n L=720n
R0 net1007 net7 39k
R1 VDD net7 1.5k
R2 VDD net1007 12k
M15 net7 net1007 VSS VSS NMOS W=7.68u L=1u
M16 net1007 net1007 VSS VSS NMOS W=360n L=1u
R3 VOUT1 VSS 390
R4 net44 VSS 2.2k
R5 net38 VSS 22k
R6 VOUT1 net38 560
C0 VOUT1 net44 10p
M17 net30 net16 VSS VSS NMOS W=1.92u L=1u
M18 net24 net14 IB1 IB1 NMOS W=7.68u L=250n
M19 VDD net17 net30 VSS NMOS W=720n L=250n
M20 net16 net16 VSS VSS NMOS W=2.88u L=250n
M21 VIN1 net30 VOUT1 VOUT1 NMOS W=5.76u L=250n
M22 VSS IB1 net30 VSS PMOS W=720n L=360n
M23 net30 net24 VDD VDD PMOS W=960n L=1u
M24 net24 net24 VDD VDD PMOS W=1.44u L=500n
M25 net16 net14 net17 VDD PMOS W=480n L=1u
M26 net17 VB2 VDD VDD PMOS W=960n L=360n
.end

* complex_device_replace_095
* source_path=corpus/db/complex/1042.sp
M14 net29 net29 VDD VDD PMOS W=360n L=720n
M13 net31 net20 VDD VDD PMOS W=2.88u L=360n
M12 net20 net20 VDD VDD PMOS W=3.84u L=180n
M11 net17 net20 VDD VDD PMOS W=5.76u L=720n
M6 net45 net29 net67 VDD PMOS W=960n L=130n
M5 VOUT1 net29 net66 VDD PMOS W=5.76u L=500n
M4 net66 net45 VDD VDD PMOS W=3.84u L=250n
M3 net67 net45 VDD VDD PMOS W=7.68u L=500n
M2 net60 net14 net35 VDD PMOS W=7.68u L=360n
M1 net59 VOUT1 net35 VDD PMOS W=1.92u L=360n
M0 net35 net20 VDD VDD PMOS W=720n L=180n
M20 IB2 VCLK2 IB3 VSS NMOS W=5.76u L=720n
M19 IB1 VCLK1 IB3 VSS NMOS W=1.44u L=500n
M18 net29 net17 VSS VSS NMOS W=360n L=720n
M17 net31 net31 VSS VSS NMOS W=960n L=250n
M16 net20 net17 net65 VSS NMOS W=2.88u L=130n
M15 net17 net17 VSS VSS NMOS W=7.68u L=720n
M10 net60 net17 VSS VSS NMOS W=3.84u L=180n
M9 net59 net17 VSS VSS NMOS W=7.68u L=250n
M8 VOUT1 net31 net60 VSS NMOS W=720n L=1u
M7 net45 net31 net59 VSS NMOS W=1.92u L=720n
C1 net14 VSS 50f
C0 VOUT1 VSS 100f
R0 net65 VSS 39k
D5 IB2 VOUT1 DIODE
D4 VOUT1 IB1 DIODE
D3 net14 IB2 DIODE
D2 IB1 net14 DIODE
D1 VIN1 IB2 DIODE
D0 IB1 VIN1 DIODE
.end

* complex_device_replace_096
* source_path=corpus/db/complex/1330.sp
M0 net38 net17 VDD VDD PMOS W=480n L=720n
M1 net17 net17 VDD VDD PMOS W=1.44u L=720n
M2 net9 net35 net13 net22 PMOS W=7.68u L=250n
M3 net15 VREF1 net13 net22 PMOS W=5.76u L=500n
M4 net13 net1004 VDD VDD PMOS W=1.44u L=1u
M5 net38 net9 VSS VSS NMOS W=5.76u L=250n
M6 net17 net15 VSS VSS NMOS W=2.88u L=720n
M7 net9 net9 VSS VSS NMOS W=1.44u L=1u
M8 net15 net15 VSS VSS NMOS W=1.92u L=1u
M9 net1004 VB1 VSS VSS NMOS W=7.68u L=1u
M10 VB1 VB1 VSS VSS NMOS W=5.76u L=1u
M11 net1004 net1004 VDD VDD PMOS W=1.44u L=250n
M12 VB1 net1006 VDD VDD PMOS W=480n L=1u
R0 VDD net6 3.9k
R1 net1006 VSS 18k
M13 net1006 net1006 net6 VDD PMOS W=1.44u L=500n
M14 net33 net18 net014 net014 PMOS W=720n L=720n
M15 net18 net18 net014 net014 PMOS W=5.76u L=360n
M16 net27 net38 net014 net014 PMOS W=1.44u L=130n
M17 net20 VCONT5 VOUT1 VOUT1 PMOS W=2.88u L=720n
M18 net15 VCONT3 VIN1 VIN1 PMOS W=360n L=720n
M19 net33 VCONT2 VIN1 VIN1 PMOS W=3.84u L=720n
M20 net014 VCONT1 VIN1 VIN1 PMOS W=7.68u L=1u
C0 VOUT1 VSS 50f
C1 VOUT1 net36 20f
C2 net33 net15 20f
L0 net33 net20 3.3n
M21 net27 VB2 VSS VSS NMOS W=480n L=360n
M22 net18 net27 VSS VSS NMOS W=480n L=1u
M23 net27 net27 VSS VSS NMOS W=2.88u L=720n
M24 net20 VCONT4 VSS VSS NMOS W=5.76u L=250n
R2 net35 VSS 180
R3 VOUT1 net35 330
D0 net36 net15 DIODE
.end

* complex_device_replace_097
* source_path=corpus/db/complex/795.sp
M49 net255 VCLK2 VOUT1 VSS NMOS W=5.76u L=250n
M48 net247 VCLK1 net252 VSS NMOS W=3.84u L=130n
M47 net246 VCLK2 VOUT1 VSS NMOS W=7.68u L=250n
M46 net259 VCLK1 net244 VSS NMOS W=7.68u L=1u
M45 net245 VCLK2 net247 VSS NMOS W=720n L=180n
M44 VCONT1 VCLK1 net243 VSS NMOS W=2.88u L=1u
M43 net237 VCLK2 net247 VSS NMOS W=7.68u L=1u
M42 VIN1 VCLK1 net235 VSS NMOS W=5.76u L=1u
M41 net233 VCLK2 net259 VSS NMOS W=480n L=130n
M40 VIN1 VCLK1 net232 VSS NMOS W=3.84u L=1u
M39 net255 VCLK1 VSS VSS NMOS W=7.68u L=130n
M38 net252 VCLK2 VSS VSS NMOS W=720n L=500n
M35 net246 VCLK1 VSS VSS NMOS W=3.84u L=180n
M34 net244 VCLK2 VSS VSS NMOS W=5.76u L=180n
M27 net254 net247 IB2 VSS NMOS W=3.84u L=1u
M26 net263 VSS IB2 VSS NMOS W=960n L=720n
M25 VOUT1 VB5 net265 VSS NMOS W=7.68u L=360n
M24 net249 VB5 net266 VSS NMOS W=2.88u L=360n
M23 net265 net249 VSS VSS NMOS W=7.68u L=130n
M22 net266 net249 VSS VSS NMOS W=5.76u L=500n
M21 net245 VCLK1 VSS VSS NMOS W=720n L=130n
M20 net243 VCLK2 VSS VSS NMOS W=5.76u L=130n
M17 net237 VCLK1 VSS VSS NMOS W=360n L=130n
M16 net235 VCLK2 VSS VSS NMOS W=960n L=180n
M13 net233 VCLK1 VSS VSS NMOS W=480n L=250n
M12 net232 VCLK2 VSS VSS NMOS W=5.76u L=250n
M9 net240 net259 IB1 VSS NMOS W=2.88u L=720n
M8 net260 VSS IB1 VSS NMOS W=1.92u L=130n
M5 VCONT1 VB2 net267 VSS NMOS W=2.88u L=360n
M4 net234 VB2 net268 VSS NMOS W=480n L=1u
M7 net267 net234 VSS VSS NMOS W=960n L=180n
M6 net268 net234 VSS VSS NMOS W=3.84u L=360n
C7 net255 net252 20f
C6 net246 net244 2p
C5 VOUT1 net247 100f
C3 net245 net243 10p
C1 net247 VIN1 500f
C0 net237 net235 5p
C2 net233 net232 10f
C4 VCONT1 net259 500f
M31 net254 VB6 VDD VDD PMOS W=2.88u L=130n
M30 net263 VB6 VDD VDD PMOS W=3.84u L=130n
M29 VOUT1 VB4 net254 VDD PMOS W=480n L=250n
M28 net249 VB4 net263 VDD PMOS W=960n L=1u
M1 net240 VB3 VDD VDD PMOS W=2.88u L=1u
M0 net260 VB3 VDD VDD PMOS W=2.88u L=500n
M3 VCONT1 VB1 net240 VDD PMOS W=960n L=1u
M2 net234 VB1 net260 VDD PMOS W=1.44u L=500n
.end

* complex_device_replace_098
* source_path=corpus/db/complex/2524.sp
M0 net9 net9 VSS VSS NMOS W=480n L=360n
M1 net8 net9 VSS VSS NMOS W=960n L=720n
M2 net20 net38 net16 VSS NMOS W=1.92u L=360n
M3 net11 VREF1 net16 VSS NMOS W=1.44u L=250n
M4 net16 net1005 VSS VSS NMOS W=360n L=360n
M5 net9 net11 VIN1 VIN1 PMOS W=480n L=1u
M6 net8 net20 VIN1 VIN1 PMOS W=5.76u L=500n
M7 net20 net20 VIN1 VIN1 PMOS W=720n L=360n
M8 net11 net11 VIN1 VIN1 PMOS W=1.92u L=250n
M9 net1005 net1005 VSS VSS NMOS W=5.76u L=250n
M10 VB1 net1007 VSS VSS NMOS W=7.68u L=130n
M11 net1005 VB1 VIN1 VIN1 PMOS W=7.68u L=720n
M12 VB1 VB1 VIN1 VIN1 PMOS W=7.68u L=180n
R0 net05 VSS 390
R1 VIN1 net1007 3.3k
M13 net1007 net1007 net05 VSS NMOS W=2.88u L=180n
M14 VOUT1 net36 VIN1 VIN1 PMOS W=7.68u L=180n
M15 net36 net34 VIN1 VIN1 PMOS W=360n L=250n
M16 net34 net34 VIN1 VIN1 PMOS W=960n L=1u
M17 net26 net26 VIN1 VIN1 PMOS W=1.44u L=130n
M18 net20 net20 VIN1 VIN1 PMOS W=480n L=500n
M19 net17 net20 VIN1 VIN1 PMOS W=480n L=500n
M20 net11 VB4 VIN1 VIN1 PMOS W=7.68u L=500n
M21 net36 net11 VSS VSS NMOS W=2.88u L=720n
M22 net34 net8 VSS VSS NMOS W=3.84u L=130n
M23 net25 VB2 VSS VSS NMOS W=360n L=720n
M24 net20 VB3 net25 VSS NMOS W=360n L=1u
M25 net26 net17 net25 VSS NMOS W=960n L=720n
M26 net17 net8 VSS VSS NMOS W=1.44u L=720n
M27 net11 net11 VSS VSS NMOS W=480n L=720n
M28 net11 net8 VSS VSS NMOS W=2.88u L=720n
C0 VOUT1 net38 500f
C1 VOUT1 net8 100f
C2 net8 net17 5p
R2 net38 VSS 22k
R3 VOUT1 net38 180
.end

* complex_device_replace_099
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_npmos_cr4_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=7.68u L=250n
M1 net2 net3 vdd! vdd! PMOS W=5.76u L=360n
M2 net1 net3 vdd! vdd! PMOS W=1.92u L=130n
M3 net4 net2 vdd! vdd! PMOS W=2.88u L=1u
M4 net0 net5 gnd! gnd! NMOS W=7.68u L=250n
M5 net2 net6 net7 gnd! NMOS W=960n L=250n
M6 net1 net8 net7 gnd! NMOS W=480n L=250n
M7 net7 net5 gnd! gnd! NMOS W=480n L=1u
M8 net4 net5 gnd! gnd! NMOS W=720n L=500n
M9 net3 net5 gnd! gnd! NMOS W=1.92u L=130n
M10 net5 net5 gnd! gnd! NMOS W=1.92u L=720n
M11 net9 net10 gnd! gnd! NMOS W=2.88u L=250n
M12 net3 net3 vdd! vdd! PMOS W=720n L=500n
M13 net5 net9 vdd! vdd! PMOS W=480n L=250n
M14 net9 net9 vdd! vdd! PMOS W=3.84u L=360n
M15 net11 net12 net10 gnd! NMOS W=1.44u L=1u
M16 net13 net14 net11 gnd! NMOS W=3.84u L=500n
M17 net12 net12 net11 gnd! NMOS W=1.44u L=250n
M18 net14 net14 net13 gnd! NMOS W=960n L=130n
M19 net10 net10 gnd! gnd! NMOS W=3.84u L=720n
M20 net15 net13 gnd! gnd! NMOS W=2.88u L=720n
M21 net12 net15 vdd! vdd! PMOS W=1.92u L=500n
M22 net14 net15 vdd! vdd! PMOS W=480n L=180n
M23 net10 net15 vdd! vdd! PMOS W=960n L=250n
M24 net15 net15 vdd! vdd! PMOS W=720n L=360n
.end

* complex_device_replace_100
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
