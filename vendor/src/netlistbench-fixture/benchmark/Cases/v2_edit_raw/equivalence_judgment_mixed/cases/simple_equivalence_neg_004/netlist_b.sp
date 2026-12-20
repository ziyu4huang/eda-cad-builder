* simple_equivalence_neg_004
* source_path=corpus/db/simple/480.sp
MEQ002 n_eq_004 n_eq_005 VDD VDD PMOS W=360n L=180n
MEQ003 n_eq_004 n_eq_006 n_eq_002 VSS NMOS W=7.68u L=1u
MEQ001 n_eq_004 n_eq_003 VDD VDD PMOS W=480n L=500n
REQ001 VDD n_eq_004 10k
LEQ001 VDD n_eq_004 2n
REQ002 n_eq_006 n_eq_002 1.5k
.end
