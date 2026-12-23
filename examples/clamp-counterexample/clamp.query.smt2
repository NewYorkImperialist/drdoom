; drdoom equivalence certificate (x86_64)
; A = original clamp @ 0x201190 (13 bytes), B = recovered clamp @ 0x310000 (13 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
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
 (let ((?x6188 (bvand in_RSP (_ bv15 64))))
 (= ?x6188 (_ bv8 64))))
(assert
 (bvuge in_RSP (_ bv123145302310912 64)))
(assert
 (bvult in_RSP (_ bv140737488289792 64)))
(assert
 (let (($x6349 (bvult in_RDI in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x133 (bvule ?x301 in_RDI)))
 (let (($x185 (and $x133 $x6349)))
 (not $x185))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6618 (bvult in_RDI ?x6669)))
 (let (($x6519 (bvuge in_RDI in_RSP)))
 (let (($x5994 (and $x6519 $x6618)))
 (not $x5994))))))
(assert
 (let (($x6140 (bvult in_RSI in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x47 (bvule ?x301 in_RSI)))
 (let (($x53 (and $x47 $x6140)))
 (not $x53))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6120 (bvult in_RSI ?x6669)))
 (let (($x6272 (bvuge in_RSI in_RSP)))
 (let (($x6012 (and $x6272 $x6120)))
 (not $x6012))))))
(assert
 (let (($x6711 (bvult in_RDX in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x85 (bvule ?x301 in_RDX)))
 (let (($x6512 (and $x85 $x6711)))
 (not $x6512))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6318 (bvult in_RDX ?x6669)))
 (let (($x6015 (bvuge in_RDX in_RSP)))
 (let (($x6648 (and $x6015 $x6318)))
 (not $x6648))))))
(assert
 (let (($x6401 (bvult in_RCX in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x5978 (bvule ?x301 in_RCX)))
 (let (($x64 (and $x5978 $x6401)))
 (not $x64))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6041 (bvult in_RCX ?x6669)))
 (let (($x6410 (bvuge in_RCX in_RSP)))
 (let (($x6477 (and $x6410 $x6041)))
 (not $x6477))))))
(assert
 (let (($x5967 (bvult in_R8 in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x266 (bvule ?x301 in_R8)))
 (let (($x158 (and $x266 $x5967)))
 (not $x158))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6281 (bvult in_R8 ?x6669)))
 (let (($x6443 (bvuge in_R8 in_RSP)))
 (let (($x6096 (and $x6443 $x6281)))
 (not $x6096))))))
(assert
 (let (($x6514 (bvult in_R9 in_RSP)))
 (let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x111 (bvule ?x301 in_R9)))
 (let (($x135 (and $x111 $x6514)))
 (not $x135))))))
(assert
 (let ((?x6669 (bvadd in_RSP (_ bv8 64))))
 (let (($x6032 (bvult in_R9 ?x6669)))
 (let (($x6417 (bvuge in_R9 in_RSP)))
 (let (($x36 (and $x6417 $x6032)))
 (not $x36))))))
(assert
 (= in_DF (_ bv0 8)))
(assert
 (let ((?x255 (select mem0 (_ bv2097496 64))))
 (= (_ bv94 8) ?x255)))
(assert
 (let ((?x265 (select mem0 (_ bv2097497 64))))
 (= (_ bv18 8) ?x265)))
(assert
 (let ((?x6292 (select mem0 (_ bv2097498 64))))
 (= (_ bv32 8) ?x6292)))
(assert
 (let ((?x6114 (select mem0 (_ bv2097499 64))))
 (= (_ bv0 8) ?x6114)))
(assert
 (let ((?x6210 (select mem0 (_ bv2097500 64))))
 (= (_ bv0 8) ?x6210)))
(assert
 (let ((?x590 (select mem0 (_ bv2097501 64))))
 (= (_ bv0 8) ?x590)))
(assert
 (let ((?x17 (select mem0 (_ bv2097502 64))))
 (= (_ bv0 8) ?x17)))
(assert
 (let ((?x5969 (select mem0 (_ bv2097503 64))))
 (= (_ bv0 8) ?x5969)))
(assert
 (let ((?x6322 (select mem0 (_ bv2097504 64))))
 (= (_ bv144 8) ?x6322)))
(assert
 (let ((?x6435 (select mem0 (_ bv2097505 64))))
 (= (_ bv18 8) ?x6435)))
(assert
 (let ((?x166 (select mem0 (_ bv2097506 64))))
 (= (_ bv32 8) ?x166)))
(assert
 (let ((?x5926 (select mem0 (_ bv2097507 64))))
 (= (_ bv0 8) ?x5926)))
(assert
 (let ((?x6302 (select mem0 (_ bv2097508 64))))
 (= (_ bv0 8) ?x6302)))
(assert
 (let ((?x5957 (select mem0 (_ bv2097509 64))))
 (= (_ bv0 8) ?x5957)))
(assert
 (let ((?x6291 (select mem0 (_ bv2097510 64))))
 (= (_ bv0 8) ?x6291)))
(assert
 (let ((?x5929 (select mem0 (_ bv2097511 64))))
 (= (_ bv0 8) ?x5929)))
(assert
 (let ((?x6026 (select mem0 (_ bv2097512 64))))
 (= (_ bv106 8) ?x6026)))
(assert
 (let ((?x6124 (select mem0 (_ bv2097513 64))))
 (= (_ bv18 8) ?x6124)))
(assert
 (let ((?x5983 (select mem0 (_ bv2097514 64))))
 (= (_ bv32 8) ?x5983)))
(assert
 (let ((?x944 (select mem0 (_ bv2097515 64))))
 (= (_ bv0 8) ?x944)))
(assert
 (let ((?x6056 (select mem0 (_ bv2097516 64))))
 (= (_ bv0 8) ?x6056)))
(assert
 (let ((?x6039 (select mem0 (_ bv2097517 64))))
 (= (_ bv0 8) ?x6039)))
(assert
 (let ((?x106 (select mem0 (_ bv2097518 64))))
 (= (_ bv0 8) ?x106)))
(assert
 (let ((?x5999 (select mem0 (_ bv2097519 64))))
 (= (_ bv0 8) ?x5999)))
(assert
 (let ((?x6148 (select mem0 (_ bv2097520 64))))
 (= (_ bv122 8) ?x6148)))
(assert
 (let ((?x6155 (select mem0 (_ bv2097521 64))))
 (= (_ bv18 8) ?x6155)))
(assert
 (let ((?x6014 (select mem0 (_ bv2097522 64))))
 (= (_ bv32 8) ?x6014)))
(assert
 (let ((?x5935 (select mem0 (_ bv2097523 64))))
 (= (_ bv0 8) ?x5935)))
(assert
 (let ((?x6229 (select mem0 (_ bv2097524 64))))
 (= (_ bv0 8) ?x6229)))
(assert
 (let ((?x6264 (select mem0 (_ bv2097525 64))))
 (= (_ bv0 8) ?x6264)))
(assert
 (let ((?x320 (select mem0 (_ bv2097526 64))))
 (= (_ bv0 8) ?x320)))
(assert
 (let ((?x254 (select mem0 (_ bv2097527 64))))
 (= (_ bv0 8) ?x254)))
(assert
 (let ((?x609 (select mem0 (_ bv2097528 64))))
 (= (_ bv103 8) ?x609)))
(assert
 (let ((?x40 (select mem0 (_ bv2097529 64))))
 (= (_ bv18 8) ?x40)))
(assert
 (let ((?x27 (select mem0 (_ bv2097530 64))))
 (= (_ bv32 8) ?x27)))
(assert
 (let ((?x51 (select mem0 (_ bv2097531 64))))
 (= (_ bv0 8) ?x51)))
(assert
 (let ((?x600 (select mem0 (_ bv2097532 64))))
 (= (_ bv0 8) ?x600)))
(assert
 (let ((?x6218 (select mem0 (_ bv2097533 64))))
 (= (_ bv0 8) ?x6218)))
(assert
 (let ((?x6072 (select mem0 (_ bv2097534 64))))
 (= (_ bv0 8) ?x6072)))
(assert
 (let ((?x5958 (select mem0 (_ bv2097535 64))))
 (= (_ bv0 8) ?x5958)))
(assert
 (let ((?x6260 (select mem0 (_ bv2097536 64))))
 (= (_ bv159 8) ?x6260)))
(assert
 (let ((?x6165 (select mem0 (_ bv2097537 64))))
 (= (_ bv18 8) ?x6165)))
(assert
 (let ((?x6076 (select mem0 (_ bv2097538 64))))
 (= (_ bv32 8) ?x6076)))
(assert
 (let ((?x73 (select mem0 (_ bv2097539 64))))
 (= (_ bv0 8) ?x73)))
(assert
 (let ((?x6461 (select mem0 (_ bv2097540 64))))
 (= (_ bv0 8) ?x6461)))
(assert
 (let ((?x6550 (select mem0 (_ bv2097541 64))))
 (= (_ bv0 8) ?x6550)))
(assert
 (let ((?x6440 (select mem0 (_ bv2097542 64))))
 (= (_ bv0 8) ?x6440)))
(assert
 (let ((?x6465 (select mem0 (_ bv2097543 64))))
 (= (_ bv0 8) ?x6465)))
(assert
 (let ((?x5950 (select mem0 (_ bv2097544 64))))
 (= (_ bv170 8) ?x5950)))
(assert
 (let ((?x6156 (select mem0 (_ bv2097545 64))))
 (= (_ bv18 8) ?x6156)))
(assert
 (let ((?x6451 (select mem0 (_ bv2097546 64))))
 (= (_ bv32 8) ?x6451)))
(assert
 (let ((?x5965 (select mem0 (_ bv2097547 64))))
 (= (_ bv0 8) ?x5965)))
(assert
 (let ((?x6047 (select mem0 (_ bv2097548 64))))
 (= (_ bv0 8) ?x6047)))
(assert
 (let ((?x6385 (select mem0 (_ bv2097549 64))))
 (= (_ bv0 8) ?x6385)))
(assert
 (let ((?x6378 (select mem0 (_ bv2097550 64))))
 (= (_ bv0 8) ?x6378)))
(assert
 (let ((?x6141 (select mem0 (_ bv2097551 64))))
 (= (_ bv0 8) ?x6141)))
(assert
 (let (($x6062 (bvult probe_mem in_RSP)))
(let ((?x301 (bvadd in_RSP (_ bv18446744073709486080 64))))
(let (($x37 (bvule ?x301 probe_mem)))
(let (($x30 (and $x37 $x6062)))
(let (($x6532 (not $x30)))
(let (($x6074 (and $x6532 false)))
(let ((?x6275 ((_ extract 31 0) in_RDI)))
(let ((?x6556 ((_ extract 31 0) in_RDX)))
(let ((?x5996 ((_ extract 31 31) in_RDI)))
(let ((?x159 (bvadd ?x6275 (bvneg ?x6556))))
(let ((?x6658 ((_ extract 31 31) ?x159)))
(let (($x62 (= ?x6658 ?x5996)))
(let (($x6494 (not $x62)))
(let ((?x6343 ((_ extract 31 31) in_RDX)))
(let (($x6043 (= ?x5996 ?x6343)))
(let (($x6528 (not $x6043)))
(let (($x151 (and $x6528 $x6494)))
(let (($x296 (not $x151)))
(let (($x269 (bvsle (_ bv0 32) ?x159)))
(let (($x60 (not $x269)))
(let (($x608 (or $x60 $x296)))
(let (($x157 (or $x269 $x151)))
(let (($x601 (and $x157 $x608)))
(let ((?x6407 (ite $x601 ?x6556 ?x6275)))
(let ((?x287 ((_ extract 31 0) in_RSI)))
(let (($x91 (= ?x6275 ?x287)))
(let ((?x292 (bvadd (bvneg ?x287) ?x6275)))
(let (($x5959 (bvsle (_ bv0 32) ?x292)))
(let (($x147 (not $x5959)))
(let ((?x6326 ((_ extract 31 31) ?x292)))
(let (($x188 (= ?x6326 ?x5996)))
(let (($x136 (not $x188)))
(let ((?x458 ((_ extract 31 31) in_RSI)))
(let (($x6207 (= ?x5996 ?x458)))
(let (($x6328 (not $x6207)))
(let (($x259 (and $x6328 $x136)))
(let (($x96 (not $x259)))
(let (($x260 (or $x96 $x147)))
(let (($x44 (or $x5959 $x259)))
(let (($x453 (and $x44 $x260)))
(let (($x6109 (not $x453)))
(let (($x6241 (or $x6109 $x91)))
(let ((?x6616 (ite $x6241 ?x287 ?x6407)))
(let ((?x46 (ite $x453 ?x6407 ?x287)))
(let (($x607 (and (distinct ?x46 ?x6616) true)))
(let (($x304 (or false $x607 false false false false false false false $x6074)))
(and $x304))))))))))))))))))))))))))))))))))))))))))))))))
(check-sat)
