* medium_equivalence_neg_012
* source_path=corpus/db/medium/564.sp
M5 net16 VCLK2 IB1 VSS NMOS W=360n L=250n
M4 net6 VCLK1 IB1 VSS NMOS W=2.88u L=720n
M3 net5 net7 net16 VSS NMOS W=1.92u L=180n
M2 net7 net5 net16 VSS NMOS W=3.84u L=360n
M1 net7 LOGICD2 net6 VSS NMOS W=3.84u L=180n
M0 net5 LOGICD1 net6 VSS NMOS W=720n L=720n
R0 net013 net5 3.9k
R1 net012 net7 120
C1 VSS net7 500f
C0 VSS net5 1p
L0 VDD net013 10n
L1 VDD net012 2n
.end
