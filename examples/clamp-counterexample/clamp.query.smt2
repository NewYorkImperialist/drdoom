; drdoom equivalence certificate (x86_64)
; A = original clamp @ 0x201190 (13 bytes), B = recovered clamp @ 0x310000 (13 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them.
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_RSI () (_ BitVec 64))
(declare-fun in_RDX () (_ BitVec 64))
(declare-fun in_RCX () (_ BitVec 64))
(declare-fun in_R8 () (_ BitVec 64))
(declare-fun in_R9 () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun probe_mem () (_ BitVec 64))
(assert
 (let ((?x6169 (bvand in_RSP (_ bv15 64))))
 (= ?x6169 (_ bv8 64))))
(assert
 (bvuge in_RSP (_ bv123145302310912 64)))
(assert
 (bvult in_RSP (_ bv140737488289792 64)))
(assert
 (let (($x6582 (bvult in_RDI in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x619 (bvule ?x609 in_RDI)))
 (let (($x568 (and $x619 $x6582)))
 (not $x568))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x6366 (bvult in_RDI ?x6199)))
 (let (($x6524 (bvuge in_RDI in_RSP)))
 (let (($x6433 (and $x6524 $x6366)))
 (not $x6433))))))
(assert
 (let (($x6541 (bvult in_RSI in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x711 (bvule ?x609 in_RSI)))
 (let (($x81 (and $x711 $x6541)))
 (not $x81))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x6457 (bvult in_RSI ?x6199)))
 (let (($x6760 (bvuge in_RSI in_RSP)))
 (let (($x6428 (and $x6760 $x6457)))
 (not $x6428))))))
(assert
 (let (($x6167 (bvult in_RDX in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x624 (bvule ?x609 in_RDX)))
 (let (($x403 (and $x624 $x6167)))
 (not $x403))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x6219 (bvult in_RDX ?x6199)))
 (let (($x6273 (bvuge in_RDX in_RSP)))
 (let (($x6500 (and $x6273 $x6219)))
 (not $x6500))))))
(assert
 (let (($x6240 (bvult in_RCX in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x614 (bvule ?x609 in_RCX)))
 (let (($x723 (and $x614 $x6240)))
 (not $x723))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x6150 (bvult in_RCX ?x6199)))
 (let (($x6237 (bvuge in_RCX in_RSP)))
 (let (($x6159 (and $x6237 $x6150)))
 (not $x6159))))))
(assert
 (let (($x6148 (bvult in_R8 in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x725 (bvule ?x609 in_R8)))
 (let (($x561 (and $x725 $x6148)))
 (not $x561))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x1083 (bvult in_R8 ?x6199)))
 (let (($x1097 (bvuge in_R8 in_RSP)))
 (let (($x1084 (and $x1097 $x1083)))
 (not $x1084))))))
(assert
 (let (($x1087 (bvult in_R9 in_RSP)))
 (let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x719 (bvule ?x609 in_R9)))
 (let (($x726 (and $x719 $x1087)))
 (not $x726))))))
(assert
 (let ((?x6199 (bvadd in_RSP (_ bv8 64))))
 (let (($x562 (bvult in_R9 ?x6199)))
 (let (($x975 (bvuge in_R9 in_RSP)))
 (let (($x615 (and $x975 $x562)))
 (not $x615))))))
(assert
 (= in_DF (_ bv0 8)))
(assert
 (let ((?x222 (select mem0 (_ bv2097496 64))))
 (= (_ bv94 8) ?x222)))
(assert
 (let ((?x6887 (select mem0 (_ bv2097497 64))))
 (= (_ bv18 8) ?x6887)))
(assert
 (let ((?x6709 (select mem0 (_ bv2097498 64))))
 (= (_ bv32 8) ?x6709)))
(assert
 (let ((?x105 (select mem0 (_ bv2097499 64))))
 (= (_ bv0 8) ?x105)))
(assert
 (let ((?x286 (select mem0 (_ bv2097500 64))))
 (= (_ bv0 8) ?x286)))
(assert
 (let ((?x712 (select mem0 (_ bv2097501 64))))
 (= (_ bv0 8) ?x712)))
(assert
 (let ((?x535 (select mem0 (_ bv2097502 64))))
 (= (_ bv0 8) ?x535)))
(assert
 (let ((?x635 (select mem0 (_ bv2097503 64))))
 (= (_ bv0 8) ?x635)))
(assert
 (let ((?x632 (select mem0 (_ bv2097504 64))))
 (= (_ bv144 8) ?x632)))
(assert
 (let ((?x342 (select mem0 (_ bv2097505 64))))
 (= (_ bv18 8) ?x342)))
(assert
 (let ((?x331 (select mem0 (_ bv2097506 64))))
 (= (_ bv32 8) ?x331)))
(assert
 (let ((?x530 (select mem0 (_ bv2097507 64))))
 (= (_ bv0 8) ?x530)))
(assert
 (let ((?x811 (select mem0 (_ bv2097508 64))))
 (= (_ bv0 8) ?x811)))
(assert
 (let ((?x358 (select mem0 (_ bv2097509 64))))
 (= (_ bv0 8) ?x358)))
(assert
 (let ((?x418 (select mem0 (_ bv2097510 64))))
 (= (_ bv0 8) ?x418)))
(assert
 (let ((?x544 (select mem0 (_ bv2097511 64))))
 (= (_ bv0 8) ?x544)))
(assert
 (let ((?x572 (select mem0 (_ bv2097512 64))))
 (= (_ bv106 8) ?x572)))
(assert
 (let ((?x707 (select mem0 (_ bv2097513 64))))
 (= (_ bv18 8) ?x707)))
(assert
 (let ((?x78 (select mem0 (_ bv2097514 64))))
 (= (_ bv32 8) ?x78)))
(assert
 (let ((?x80 (select mem0 (_ bv2097515 64))))
 (= (_ bv0 8) ?x80)))
(assert
 (let ((?x1047 (select mem0 (_ bv2097516 64))))
 (= (_ bv0 8) ?x1047)))
(assert
 (let ((?x586 (select mem0 (_ bv2097517 64))))
 (= (_ bv0 8) ?x586)))
(assert
 (let ((?x463 (select mem0 (_ bv2097518 64))))
 (= (_ bv0 8) ?x463)))
(assert
 (let ((?x720 (select mem0 (_ bv2097519 64))))
 (= (_ bv0 8) ?x720)))
(assert
 (let ((?x826 (select mem0 (_ bv2097520 64))))
 (= (_ bv122 8) ?x826)))
(assert
 (let ((?x587 (select mem0 (_ bv2097521 64))))
 (= (_ bv18 8) ?x587)))
(assert
 (let ((?x579 (select mem0 (_ bv2097522 64))))
 (= (_ bv32 8) ?x579)))
(assert
 (let ((?x7122 (select mem0 (_ bv2097523 64))))
 (= (_ bv0 8) ?x7122)))
(assert
 (let ((?x6315 (select mem0 (_ bv2097524 64))))
 (= (_ bv0 8) ?x6315)))
(assert
 (let ((?x7002 (select mem0 (_ bv2097525 64))))
 (= (_ bv0 8) ?x7002)))
(assert
 (let ((?x6519 (select mem0 (_ bv2097526 64))))
 (= (_ bv0 8) ?x6519)))
(assert
 (let ((?x6959 (select mem0 (_ bv2097527 64))))
 (= (_ bv0 8) ?x6959)))
(assert
 (let ((?x6215 (select mem0 (_ bv2097528 64))))
 (= (_ bv103 8) ?x6215)))
(assert
 (let ((?x925 (select mem0 (_ bv2097529 64))))
 (= (_ bv18 8) ?x925)))
(assert
 (let ((?x963 (select mem0 (_ bv2097530 64))))
 (= (_ bv32 8) ?x963)))
(assert
 (let ((?x217 (select mem0 (_ bv2097531 64))))
 (= (_ bv0 8) ?x217)))
(assert
 (let ((?x918 (select mem0 (_ bv2097532 64))))
 (= (_ bv0 8) ?x918)))
(assert
 (let ((?x954 (select mem0 (_ bv2097533 64))))
 (= (_ bv0 8) ?x954)))
(assert
 (let ((?x1002 (select mem0 (_ bv2097534 64))))
 (= (_ bv0 8) ?x1002)))
(assert
 (let ((?x6677 (select mem0 (_ bv2097535 64))))
 (= (_ bv0 8) ?x6677)))
(assert
 (let ((?x6695 (select mem0 (_ bv2097536 64))))
 (= (_ bv159 8) ?x6695)))
(assert
 (let ((?x6693 (select mem0 (_ bv2097537 64))))
 (= (_ bv18 8) ?x6693)))
(assert
 (let ((?x6673 (select mem0 (_ bv2097538 64))))
 (= (_ bv32 8) ?x6673)))
(assert
 (let ((?x6610 (select mem0 (_ bv2097539 64))))
 (= (_ bv0 8) ?x6610)))
(assert
 (let ((?x6342 (select mem0 (_ bv2097540 64))))
 (= (_ bv0 8) ?x6342)))
(assert
 (let ((?x6800 (select mem0 (_ bv2097541 64))))
 (= (_ bv0 8) ?x6800)))
(assert
 (let ((?x6538 (select mem0 (_ bv2097542 64))))
 (= (_ bv0 8) ?x6538)))
(assert
 (let ((?x6884 (select mem0 (_ bv2097543 64))))
 (= (_ bv0 8) ?x6884)))
(assert
 (let ((?x6748 (select mem0 (_ bv2097544 64))))
 (= (_ bv170 8) ?x6748)))
(assert
 (let ((?x6325 (select mem0 (_ bv2097545 64))))
 (= (_ bv18 8) ?x6325)))
(assert
 (let ((?x6920 (select mem0 (_ bv2097546 64))))
 (= (_ bv32 8) ?x6920)))
(assert
 (let ((?x6339 (select mem0 (_ bv2097547 64))))
 (= (_ bv0 8) ?x6339)))
(assert
 (let ((?x6305 (select mem0 (_ bv2097548 64))))
 (= (_ bv0 8) ?x6305)))
(assert
 (let ((?x6634 (select mem0 (_ bv2097549 64))))
 (= (_ bv0 8) ?x6634)))
(assert
 (let ((?x6437 (select mem0 (_ bv2097550 64))))
 (= (_ bv0 8) ?x6437)))
(assert
 (let ((?x6449 (select mem0 (_ bv2097551 64))))
 (= (_ bv0 8) ?x6449)))
(assert
 (let (($x640 (bvult probe_mem in_RSP)))
(let ((?x609 (bvadd in_RSP (_ bv18446744073709486080 64))))
(let (($x457 (bvule ?x609 probe_mem)))
(let (($x843 (and $x457 $x640)))
(let (($x886 (not $x843)))
(let (($x845 (and $x886 false)))
(let ((?x6823 ((_ extract 31 0) in_RDI)))
(let ((?x1079 ((_ extract 31 0) in_RDX)))
(let ((?x940 (bvadd (bvneg ?x1079) ?x6823)))
(let (($x941 (bvsle (_ bv0 32) ?x940)))
(let (($x958 (not $x941)))
(let ((?x6355 ((_ extract 31 31) in_RDI)))
(let ((?x938 ((_ extract 31 31) ?x940)))
(let (($x911 (= ?x938 ?x6355)))
(let (($x980 (not $x911)))
(let ((?x6786 ((_ extract 31 31) in_RDX)))
(let (($x7085 (= ?x6355 ?x6786)))
(let (($x6229 (not $x7085)))
(let (($x1082 (and $x6229 $x980)))
(let (($x957 (not $x1082)))
(let (($x976 (or $x957 $x958)))
(let (($x956 (or $x941 $x1082)))
(let (($x920 (and $x956 $x976)))
(let ((?x1078 (ite $x920 ?x1079 ?x6823)))
(let ((?x6735 ((_ extract 31 0) in_RSI)))
(let (($x6698 (= ?x6823 ?x6735)))
(let ((?x261 (bvadd (bvneg ?x6735) ?x6823)))
(let (($x72 (bvsle (_ bv0 32) ?x261)))
(let (($x27 (not $x72)))
(let ((?x70 ((_ extract 31 31) ?x261)))
(let (($x257 (= ?x70 ?x6355)))
(let (($x71 (not $x257)))
(let ((?x6522 ((_ extract 31 31) in_RSI)))
(let (($x7067 (= ?x6355 ?x6522)))
(let (($x7499 (not $x7067)))
(let (($x251 (and $x7499 $x71)))
(let (($x67 (not $x251)))
(let (($x913 (or $x67 $x27)))
(let (($x247 (or $x251 $x72)))
(let (($x945 (and $x247 $x913)))
(let (($x914 (not $x945)))
(let (($x1001 (or $x914 $x6698)))
(let ((?x1046 (ite $x1001 ?x6735 ?x1078)))
(let ((?x214 (ite $x945 ?x1078 ?x6735)))
(let (($x895 (and (distinct ?x214 ?x1046) true)))
(let (($x833 (or false $x895 false false false false false false false $x845)))
(and $x833))))))))))))))))))))))))))))))))))))))))))))))))
(check-sat)
