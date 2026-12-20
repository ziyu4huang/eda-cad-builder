* simple_device_add_029
* source_path=corpus/db/simple/194.sp
R2 net1 VB2 8.2k
R1 VDD VB2 39k
R0 VDD net1 6.8k
M1 VB2 net1 VSS VSS NMOS W=480n L=360n
M0 net1 VB1 VSS VSS NMOS W=720n L=1u
M100 net1 net1 VDD 0 NMOS w=1u l=0.35u
.end
