; drdoom equivalence certificate (x86_64)
; A = original str_len @ 0x2012e0 (28 bytes), B = recovered str_len @ 0x310000 (28 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; BOUNDED: loops unrolled 8 times: equal on every input where neither version runs any instruction more than 9 times.
; Paths past that bound are left out, so unsat covers exactly the inputs within it.
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them.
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
 (let ((?x589 (bvand in_RSP (_ bv15 64))))
 (= ?x589 (_ bv8 64))))
(assert
 (bvuge in_RSP (_ bv123145302310912 64)))
(assert
 (bvult in_RSP (_ bv140737488289792 64)))
(assert
 (let (($x152 (bvult in_RDI in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x450 (bvule ?x6244 in_RDI)))
 (let (($x5982 (and $x450 $x152)))
 (not $x5982))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x250 (bvult in_RDI ?x257)))
 (let (($x220 (bvuge in_RDI in_RSP)))
 (let (($x251 (and $x220 $x250)))
 (not $x251))))))
(assert
 (let (($x253 (bvult in_RSI in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x6279 (bvule ?x6244 in_RSI)))
 (let (($x6256 (and $x6279 $x253)))
 (not $x6256))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x7 (bvult in_RSI ?x257)))
 (let (($x252 (bvuge in_RSI in_RSP)))
 (let (($x246 (and $x252 $x7)))
 (not $x246))))))
(assert
 (let (($x504 (bvult in_RDX in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x6576 (bvule ?x6244 in_RDX)))
 (let (($x6427 (and $x6576 $x504)))
 (not $x6427))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x400 (bvult in_RDX ?x257)))
 (let (($x595 (bvuge in_RDX in_RSP)))
 (let (($x401 (and $x595 $x400)))
 (not $x401))))))
(assert
 (let (($x404 (bvult in_RCX in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x6134 (bvule ?x6244 in_RCX)))
 (let (($x5941 (and $x6134 $x404)))
 (not $x5941))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x94 (bvult in_RCX ?x257)))
 (let (($x110 (bvuge in_RCX in_RSP)))
 (let (($x190 (and $x110 $x94)))
 (not $x190))))))
(assert
 (let (($x234 (bvult in_R8 in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x6215 (bvule ?x6244 in_R8)))
 (let (($x6388 (and $x6215 $x234)))
 (not $x6388))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x144 (bvult in_R8 ?x257)))
 (let (($x239 (bvuge in_R8 in_RSP)))
 (let (($x132 (and $x239 $x144)))
 (not $x132))))))
(assert
 (let (($x235 (bvult in_R9 in_RSP)))
 (let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x515 (bvule ?x6244 in_R9)))
 (let (($x6412 (and $x515 $x235)))
 (not $x6412))))))
(assert
 (let ((?x257 (bvadd in_RSP (_ bv8 64))))
 (let (($x597 (bvult in_R9 ?x257)))
 (let (($x603 (bvuge in_R9 in_RSP)))
 (let (($x356 (and $x603 $x597)))
 (not $x356))))))
(assert
 (= in_DF (_ bv0 8)))
(assert
 (let ((?x92 (select mem0 (_ bv2097496 64))))
 (= (_ bv94 8) ?x92)))
(assert
 (let ((?x172 (select mem0 (_ bv2097497 64))))
 (= (_ bv18 8) ?x172)))
(assert
 (let ((?x123 (select mem0 (_ bv2097498 64))))
 (= (_ bv32 8) ?x123)))
(assert
 (let ((?x93 (select mem0 (_ bv2097499 64))))
 (= (_ bv0 8) ?x93)))
(assert
 (let ((?x140 (select mem0 (_ bv2097500 64))))
 (= (_ bv0 8) ?x140)))
(assert
 (let ((?x98 (select mem0 (_ bv2097501 64))))
 (= (_ bv0 8) ?x98)))
(assert
 (let ((?x124 (select mem0 (_ bv2097502 64))))
 (= (_ bv0 8) ?x124)))
(assert
 (let ((?x107 (select mem0 (_ bv2097503 64))))
 (= (_ bv0 8) ?x107)))
(assert
 (let ((?x117 (select mem0 (_ bv2097504 64))))
 (= (_ bv144 8) ?x117)))
(assert
 (let ((?x72 (select mem0 (_ bv2097505 64))))
 (= (_ bv18 8) ?x72)))
(assert
 (let ((?x131 (select mem0 (_ bv2097506 64))))
 (= (_ bv32 8) ?x131)))
(assert
 (let ((?x182 (select mem0 (_ bv2097507 64))))
 (= (_ bv0 8) ?x182)))
(assert
 (let ((?x111 (select mem0 (_ bv2097508 64))))
 (= (_ bv0 8) ?x111)))
(assert
 (let ((?x47 (select mem0 (_ bv2097509 64))))
 (= (_ bv0 8) ?x47)))
(assert
 (let ((?x222 (select mem0 (_ bv2097510 64))))
 (= (_ bv0 8) ?x222)))
(assert
 (let ((?x259 (select mem0 (_ bv2097511 64))))
 (= (_ bv0 8) ?x259)))
(assert
 (let ((?x85 (select mem0 (_ bv2097512 64))))
 (= (_ bv106 8) ?x85)))
(assert
 (let ((?x142 (select mem0 (_ bv2097513 64))))
 (= (_ bv18 8) ?x142)))
(assert
 (let ((?x53 (select mem0 (_ bv2097514 64))))
 (= (_ bv32 8) ?x53)))
(assert
 (let ((?x315 (select mem0 (_ bv2097515 64))))
 (= (_ bv0 8) ?x315)))
(assert
 (let ((?x65 (select mem0 (_ bv2097516 64))))
 (= (_ bv0 8) ?x65)))
(assert
 (let ((?x332 (select mem0 (_ bv2097517 64))))
 (= (_ bv0 8) ?x332)))
(assert
 (let ((?x113 (select mem0 (_ bv2097518 64))))
 (= (_ bv0 8) ?x113)))
(assert
 (let ((?x294 (select mem0 (_ bv2097519 64))))
 (= (_ bv0 8) ?x294)))
(assert
 (let ((?x181 (select mem0 (_ bv2097520 64))))
 (= (_ bv122 8) ?x181)))
(assert
 (let ((?x62 (select mem0 (_ bv2097521 64))))
 (= (_ bv18 8) ?x62)))
(assert
 (let ((?x176 (select mem0 (_ bv2097522 64))))
 (= (_ bv32 8) ?x176)))
(assert
 (let ((?x192 (select mem0 (_ bv2097523 64))))
 (= (_ bv0 8) ?x192)))
(assert
 (let ((?x196 (select mem0 (_ bv2097524 64))))
 (= (_ bv0 8) ?x196)))
(assert
 (let ((?x287 (select mem0 (_ bv2097525 64))))
 (= (_ bv0 8) ?x287)))
(assert
 (let ((?x269 (select mem0 (_ bv2097526 64))))
 (= (_ bv0 8) ?x269)))
(assert
 (let ((?x422 (select mem0 (_ bv2097527 64))))
 (= (_ bv0 8) ?x422)))
(assert
 (let ((?x303 (select mem0 (_ bv2097528 64))))
 (= (_ bv103 8) ?x303)))
(assert
 (let ((?x297 (select mem0 (_ bv2097529 64))))
 (= (_ bv18 8) ?x297)))
(assert
 (let ((?x300 (select mem0 (_ bv2097530 64))))
 (= (_ bv32 8) ?x300)))
(assert
 (let ((?x421 (select mem0 (_ bv2097531 64))))
 (= (_ bv0 8) ?x421)))
(assert
 (let ((?x432 (select mem0 (_ bv2097532 64))))
 (= (_ bv0 8) ?x432)))
(assert
 (let ((?x280 (select mem0 (_ bv2097533 64))))
 (= (_ bv0 8) ?x280)))
(assert
 (let ((?x336 (select mem0 (_ bv2097534 64))))
 (= (_ bv0 8) ?x336)))
(assert
 (let ((?x200 (select mem0 (_ bv2097535 64))))
 (= (_ bv0 8) ?x200)))
(assert
 (let ((?x206 (select mem0 (_ bv2097536 64))))
 (= (_ bv159 8) ?x206)))
(assert
 (let ((?x305 (select mem0 (_ bv2097537 64))))
 (= (_ bv18 8) ?x305)))
(assert
 (let ((?x204 (select mem0 (_ bv2097538 64))))
 (= (_ bv32 8) ?x204)))
(assert
 (let ((?x466 (select mem0 (_ bv2097539 64))))
 (= (_ bv0 8) ?x466)))
(assert
 (let ((?x319 (select mem0 (_ bv2097540 64))))
 (= (_ bv0 8) ?x319)))
(assert
 (let ((?x490 (select mem0 (_ bv2097541 64))))
 (= (_ bv0 8) ?x490)))
(assert
 (let ((?x12 (select mem0 (_ bv2097542 64))))
 (= (_ bv0 8) ?x12)))
(assert
 (let ((?x216 (select mem0 (_ bv2097543 64))))
 (= (_ bv0 8) ?x216)))
(assert
 (let ((?x20 (select mem0 (_ bv2097544 64))))
 (= (_ bv170 8) ?x20)))
(assert
 (let ((?x18 (select mem0 (_ bv2097545 64))))
 (= (_ bv18 8) ?x18)))
(assert
 (let ((?x498 (select mem0 (_ bv2097546 64))))
 (= (_ bv32 8) ?x498)))
(assert
 (let ((?x6 (select mem0 (_ bv2097547 64))))
 (= (_ bv0 8) ?x6)))
(assert
 (let ((?x313 (select mem0 (_ bv2097548 64))))
 (= (_ bv0 8) ?x313)))
(assert
 (let ((?x237 (select mem0 (_ bv2097549 64))))
 (= (_ bv0 8) ?x237)))
(assert
 (let ((?x604 (select mem0 (_ bv2097550 64))))
 (= (_ bv0 8) ?x604)))
(assert
 (let ((?x607 (select mem0 (_ bv2097551 64))))
 (= (_ bv0 8) ?x607)))
(assert
 (let (($x6009 (bvult probe_mem in_RSP)))
(let ((?x6244 (bvadd in_RSP (_ bv18446744073709486080 64))))
(let (($x6463 (bvule ?x6244 probe_mem)))
(let (($x6480 (and $x6463 $x6009)))
(let (($x6666 (not $x6480)))
(let (($x6325 (and $x6666 false)))
(let (($x6077 (or false false false false false false false false false $x6325)))
(let ((?x6577 (select mem0 (bvadd in_RDI (_ bv8 64)))))
(let (($x6607 (= ?x6577 (_ bv0 8))))
(let (($x6166 (not $x6607)))
(let (($x6113 (not $x6166)))
(let ((?x6297 (select mem0 (bvadd in_RDI (_ bv7 64)))))
(let (($x6248 (= ?x6297 (_ bv0 8))))
(let (($x6365 (not $x6248)))
(let ((?x6551 (select mem0 (bvadd in_RDI (_ bv6 64)))))
(let (($x6201 (= ?x6551 (_ bv0 8))))
(let (($x6069 (not $x6201)))
(let ((?x6675 (select mem0 (bvadd in_RDI (_ bv5 64)))))
(let (($x6736 (= ?x6675 (_ bv0 8))))
(let (($x149 (not $x6736)))
(let ((?x6336 (select mem0 (bvadd in_RDI (_ bv4 64)))))
(let (($x6008 (= ?x6336 (_ bv0 8))))
(let (($x6507 (not $x6008)))
(let ((?x6239 (select mem0 (bvadd in_RDI (_ bv3 64)))))
(let (($x231 (= ?x6239 (_ bv0 8))))
(let (($x6650 (not $x231)))
(let ((?x6118 (select mem0 (bvadd in_RDI (_ bv2 64)))))
(let (($x6143 (= ?x6118 (_ bv0 8))))
(let (($x6376 (not $x6143)))
(let ((?x6405 (select mem0 (bvadd in_RDI (_ bv1 64)))))
(let (($x6073 (= ?x6405 (_ bv0 8))))
(let (($x6624 (not $x6073)))
(let ((?x449 (select mem0 in_RDI)))
(let (($x602 (= ?x449 (_ bv0 8))))
(let (($x66 (not $x602)))
(let (($x6670 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6077)))
(let (($x6339 (or false true false false false false false false false $x6325)))
(let (($x6144 (not $x6365)))
(let (($x6703 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6040 (not $x6069)))
(let (($x6230 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6634 (not $x149)))
(let (($x6271 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6035 (not $x6507)))
(let (($x6446 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6558 (not $x6650)))
(let (($x6453 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6466 (not $x6376)))
(let (($x6485 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6624 $x6466 $x6339)))
(let (($x6320 (not $x6624)))
(let (($x6712 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x66 $x6320 $x6339)))
(let (($x596 (not $x66)))
(let (($x6387 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x596 $x6339)))
(let (($x6567 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6137 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6077)))
(let (($x6785 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6602 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6390 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6478 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6594 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6624 $x6466 $x6339)))
(let (($x6209 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x66 $x6320 $x6339)))
(let (($x6117 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x596 $x6339)))
(let (($x6199 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6525 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6018 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6077)))
(let (($x6112 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6331 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6316 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6249 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6624 $x6466 $x6339)))
(let (($x5970 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x66 $x6320 $x6339)))
(let (($x6306 (and $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x596 $x6339)))
(let (($x6596 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x5940 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x236 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6786 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6077)))
(let (($x6545 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6361 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6366 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6624 $x6466 $x6339)))
(let (($x6520 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x66 $x6320 $x6339)))
(let (($x6747 (and $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x596 $x6339)))
(let (($x6049 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6403 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6486 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6647 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6071 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6650 $x6035 $x6077)))
(let (($x6392 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6782 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6624 $x6466 $x6339)))
(let (($x6154 (and $x66 $x6624 $x6376 $x6650 $x6035 $x66 $x6320 $x6339)))
(let (($x6696 (and $x66 $x6624 $x6376 $x6650 $x6035 $x596 $x6339)))
(let (($x6625 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6645 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6561 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x5953 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6186 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6504 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6376 $x6558 $x6077)))
(let (($x6162 (and $x66 $x6624 $x6376 $x6558 $x66 $x6624 $x6466 $x6339)))
(let (($x6423 (and $x66 $x6624 $x6376 $x6558 $x66 $x6320 $x6339)))
(let (($x57 (and $x66 $x6624 $x6376 $x6558 $x596 $x6339)))
(let (($x6220 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x285 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6426 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6516 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6582 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6456 (and $x66 $x6624 $x6466 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6127 (and $x66 $x6624 $x6466 $x66 $x6624 $x6466 $x6077)))
(let (($x6381 (and $x66 $x6624 $x6466 $x66 $x6320 $x6339)))
(let (($x6193 (and $x66 $x6624 $x6466 $x596 $x6339)))
(let (($x6304 (and $x66 $x6320 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6185 (and $x66 $x6320 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6363 (and $x66 $x6320 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x6522 (and $x66 $x6320 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x5990 (and $x66 $x6320 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6352 (and $x66 $x6320 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x68 (and $x66 $x6320 $x66 $x6624 $x6466 $x6339)))
(let (($x6470 (and $x66 $x6320 $x66 $x6320 $x6077)))
(let (($x6559 (and $x66 $x6320 $x596 $x6339)))
(let (($x6572 (and $x596 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6365 $x6113 $x6339)))
(let (($x6600 (and $x596 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6069 $x6144 $x6339)))
(let (($x6027 (and $x596 $x66 $x6624 $x6376 $x6650 $x6507 $x149 $x6040 $x6339)))
(let (($x428 (and $x596 $x66 $x6624 $x6376 $x6650 $x6507 $x6634 $x6339)))
(let (($x6411 (and $x596 $x66 $x6624 $x6376 $x6650 $x6035 $x6339)))
(let (($x6539 (and $x596 $x66 $x6624 $x6376 $x6558 $x6339)))
(let (($x6442 (and $x596 $x66 $x6624 $x6466 $x6339)))
(let (($x6610 (and $x596 $x66 $x6320 $x6339)))
(let (($x6444 (and $x596 $x596 $x6077)))
(or $x6444 $x6610 $x6442 $x6539 $x6411 $x428 $x6027 $x6600 $x6572 $x6559 $x6470 $x68 $x6352 $x5990 $x6522 $x6363 $x6185 $x6304 $x6193 $x6381 $x6127 $x6456 $x6582 $x6516 $x6426 $x285 $x6220 $x57 $x6423 $x6162 $x6504 $x6186 $x5953 $x6561 $x6645 $x6625 $x6696 $x6154 $x6782 $x6392 $x6071 $x6647 $x6486 $x6403 $x6049 $x6747 $x6520 $x6366 $x6361 $x6545 $x6786 $x236 $x5940 $x6596 $x6306 $x5970 $x6249 $x6316 $x6331 $x6112 $x6018 $x6525 $x6199 $x6117 $x6209 $x6594 $x6478 $x6390 $x6602 $x6785 $x6137 $x6567 $x6387 $x6712 $x6485 $x6453 $x6446 $x6271 $x6230 $x6703 $x6670)))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
(check-sat)
