; drdoom normalisation lemmas for the certificate of original header_sum vs recovered header_sum (aarch64)
; 157 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 483
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1265 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1265)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 23))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 22 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 0 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv2 32)))
(assert
 (let ((?x1270 (concat x0 x1 x2)))
(let (($x1245 (= ?x1270 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x1245))))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1323 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x1323)))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1287 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x1287)))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1328 (bvult (_ bv0 32) (_ bv2 32))))
(not $x1328)))
(check-sat)
(pop 1)
; lemma: node 56 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1236 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x1237 (= ?x1236 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x1237))))
(check-sat)
(pop 1)
; lemma: node 64 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 68 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1479 (bvmul (_ bv256 32) ?x1478)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1492 (bvadd (bvadd (bvadd ?x1489 ?x1479) ?x1477) ?x1476)))
(let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1470 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x1472 (bvadd (bvadd ?x1470 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1474 (bvadd (bvadd ?x1472 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x1475 ((_ extract 31 0) ?x1474)))
(let (($x1239 (= ?x1475 ?x1492)))
(not $x1239))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 69 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1506 (bvmul (_ bv65536 32) ?x1478)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1507 (bvmul (_ bv256 32) ?x1480)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1516 (bvadd (bvadd (bvadd ?x1513 ?x1507) ?x1477) ?x1506)))
(let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1500 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x1502 (bvadd (bvadd ?x1500 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1504 (bvadd (bvadd ?x1502 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1505 ((_ extract 31 0) ?x1504)))
(let (($x1240 (= ?x1505 ?x1516)))
(not $x1240))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 84 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1506 (bvmul (_ bv65536 32) ?x1478)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1507 (bvmul (_ bv256 32) ?x1480)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1516 (bvadd (bvadd (bvadd ?x1513 ?x1507) ?x1477) ?x1506)))
(let (($x1146 (= (and (distinct ?x1516 ?x1516) true) false)))
(not $x1146)))))))))))))))
(check-sat)
(pop 1)
; lemma: node 86 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 87 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 88 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 89 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 90 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 94 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 22))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 2))
(assert
 (= x0 ((_ extract 21 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv4 32)))
(assert
 (let ((?x1141 (concat x0 x1 x2)))
(let (($x1444 (= ?x1141 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x1444))))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1435 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x1435)))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1437 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x1437)))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1446 (bvult (_ bv0 32) (_ bv4 32))))
(not $x1446)))
(check-sat)
(pop 1)
; lemma: node 238 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1306 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x1294 (= ?x1306 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x1294))))
(check-sat)
(pop 1)
; lemma: node 252 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 268 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1264 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x1264)))
(check-sat)
(pop 1)
; lemma: node 307 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1506 (bvmul (_ bv65536 32) ?x1478)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1507 (bvmul (_ bv256 32) ?x1480)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1516 (bvadd (bvadd (bvadd ?x1513 ?x1507) ?x1477) ?x1506)))
(let ((?x1486 ((_ zero_extend 24) leaf_1)))
(let ((?x1510 (bvmul (_ bv3 32) ?x1486)))
(let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1310 (= (bvadd ?x1229 ?x1510 ?x1509 ?x1508 ?x1507 ?x1477 ?x1506) ?x1516)))
(not $x1310))))))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 24))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 23 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (let ((?x1526 (concat x0 x1)))
(let (($x1527 (= ?x1526 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x1527))))
(check-sat)
(pop 1)
; lemma: node 359 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 359 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 359 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 359 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: node 366 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 457 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 457 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 457 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 457 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 16))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 15 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv65536 32)))
(assert
 (let ((?x1243 (concat x0 x1 x2)))
(let (($x1445 (= ?x1243 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x1445))))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x496 ((_ extract 7 0) (_ bv0 32))))
(let (($x1436 (= (_ bv0 8) ?x496)))
(not $x1436))))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1447 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x1447)))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1531 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x1531)))
(check-sat)
(pop 1)
; lemma: node 506 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let (($x1550 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x1229 (_ bv65536 32))) (_ bv0 32)) ?x1476)))
(not $x1550)))))
(check-sat)
(pop 1)
; lemma: node 541 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1552 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x1552)))
(check-sat)
(pop 1)
; lemma: node 567 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1555 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x1555)))
(check-sat)
(pop 1)
; lemma: node 630 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 630 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 630 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 630 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: node 638 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1221 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x1221)))
(check-sat)
(pop 1)
; lemma: node 664 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1544 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1544)))
(check-sat)
(pop 1)
; lemma: node 698 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1227 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1227)))
(check-sat)
(pop 1)
; lemma: node 702 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1125 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x1125)))
(check-sat)
(pop 1)
; lemma: node 708 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 708 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 708 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 708 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: node 718 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1558 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x1558)))
(check-sat)
(pop 1)
; lemma: node 741 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 741 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 741 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 741 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: node 746 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1541 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x1541)))
(check-sat)
(pop 1)
; lemma: node 793 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1521 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x1521)))
(check-sat)
(pop 1)
; lemma: node 793 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 793 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 793 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1222 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x1229) ?x1229)))
(not $x1222))))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 32))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 32))
(assert
 (= x0 ((_ extract 31 0) y0)))
(assert
 (= x1 ((_ extract 31 0) y1)))
(assert
 (bvult y1 (_ bv4294967296 64)))
(assert
 (let ((?x1601 (concat x0 x1)))
(let (($x1604 (= ?x1601 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x1604))))
(check-sat)
(pop 1)
; lemma: node 825 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1606 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x1606)))
(check-sat)
(pop 1)
; lemma: node 825 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1500 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x1502 (bvadd (bvadd ?x1500 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1504 (bvadd (bvadd ?x1502 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1505 ((_ extract 31 0) ?x1504)))
(let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1506 (bvmul (_ bv65536 32) ?x1478)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1507 (bvmul (_ bv256 32) ?x1480)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1516 (bvadd (bvadd (bvadd ?x1513 ?x1507) ?x1477) ?x1506)))
(let (($x1449 (= ?x1516 ?x1505)))
(not $x1449))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 825 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1500 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x1502 (bvadd (bvadd ?x1500 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1504 (bvadd (bvadd ?x1502 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x1536 (bvult ?x1504 (_ bv4294967296 64))))
(not $x1536)))))))
(check-sat)
(pop 1)
; lemma: node 825 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1500 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x1502 (bvadd (bvadd ?x1500 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1504 (bvadd (bvadd ?x1502 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x1537 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x1504) ?x1504)))
(not $x1537)))))))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 16))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 15 0) y1)))
(assert
 (bvult y1 (_ bv65536 24)))
(assert
 (let ((?x1624 (concat x0 x1)))
(let (($x1627 (= ?x1624 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x1627))))
(check-sat)
(pop 1)
; lemma: node 832 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 832 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 832 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x1632 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x1632)))
(check-sat)
(pop 1)
; lemma: node 832 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let ((?x1584 (bvmul (_ bv65536 24) ?x1573)))
(let (($x1585 (= (bvadd (bvmul ?x1573 (_ bv65536 24)) (_ bv0 24)) ?x1584)))
(not $x1585)))))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 16))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 15 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (let ((?x1588 (concat x0 x1)))
(let (($x1589 (= ?x1588 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x1589))))
(check-sat)
(pop 1)
; lemma: node 844 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 844 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 844 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 844 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1628 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1573) ?x1573)))
(not $x1628))))
(check-sat)
(pop 1)
; lemma: node 846 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 846 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 846 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 846 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1628 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1573) ?x1573)))
(not $x1628))))
(check-sat)
(pop 1)
; lemma: node 848 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 848 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 848 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 848 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1628 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1573) ?x1573)))
(not $x1628))))
(check-sat)
(pop 1)
; lemma: node 852 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1479 (bvmul (_ bv256 32) ?x1478)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1492 (bvadd (bvadd (bvadd ?x1489 ?x1479) ?x1477) ?x1476)))
(let (($x1629 (= (bvadd (bvadd (bvadd ?x1489 ?x1477) ?x1476) ?x1479) ?x1492)))
(not $x1629)))))))))))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 15))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 14 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 0 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv2 24)))
(assert
 (let ((?x1607 (concat x0 x1 x2)))
(let (($x1611 (= ?x1607 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x1611))))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1636 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x1636)))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1643 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x1643)))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1644 (bvult (_ bv0 24) (_ bv2 24))))
(not $x1644)))
(check-sat)
(pop 1)
; lemma: node 858 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1662 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x1663 (= ?x1662 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x1663))))
(check-sat)
(pop 1)
; lemma: node 859 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1689 ((_ zero_extend 16) leaf_4)))
(let ((?x1696 (bvadd (bvadd ((_ zero_extend 16) leaf_0) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x1685 ((_ zero_extend 16) leaf_2)))
(let ((?x1635 ((_ zero_extend 16) leaf_1)))
(let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let ((?x1691 (bvadd ?x1573 ?x1635 ?x1685 (bvneg ((_ zero_extend 16) leaf_3)) ?x1689 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x1685) (bvmul (_ bv2 24) ?x1635))))
(let (($x1664 (= ?x1691 (bvadd (bvadd ?x1696 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3))) ?x1689))))
(not $x1664)))))))))
(check-sat)
(pop 1)
; lemma: node 860 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let ((?x1584 (bvmul (_ bv65536 24) ?x1573)))
(let ((?x1705 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3)))))
(let ((?x1707 (bvadd (bvadd ?x1705 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4))) ((_ zero_extend 16) leaf_5))))
(let ((?x1709 (bvadd ?x1707 ?x1584)))
(let (($x1666 (= (bvor ?x1584 ?x1707) ?x1709)))
(not $x1666))))))))
(check-sat)
(pop 1)
; lemma: rule 8 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 24))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 23 0) y1)))
(assert
 (bvult y1 (_ bv16777216 32)))
(assert
 (let ((?x1730 (concat x0 x1)))
(let (($x1732 (= ?x1730 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x1732))))
(check-sat)
(pop 1)
; lemma: node 861 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x496 ((_ extract 7 0) (_ bv0 32))))
(let (($x1436 (= (_ bv0 8) ?x496)))
(not $x1436))))
(check-sat)
(pop 1)
; lemma: node 861 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1637 (bvadd (bvadd ?x1489 ?x1477) ?x1476)))
(let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let ((?x1584 (bvmul (_ bv65536 24) ?x1573)))
(let ((?x1705 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3)))))
(let ((?x1707 (bvadd (bvadd ?x1705 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4))) ((_ zero_extend 16) leaf_5))))
(let ((?x1709 (bvadd ?x1707 ?x1584)))
(let (($x1651 (= ?x1709 ((_ extract 23 0) ?x1637))))
(not $x1651))))))))))))))
(check-sat)
(pop 1)
; lemma: node 861 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1637 (bvadd (bvadd ?x1489 ?x1477) ?x1476)))
(let (($x1652 (bvult ?x1637 (_ bv16777216 32))))
(not $x1652)))))))))
(check-sat)
(pop 1)
; lemma: node 861 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1637 (bvadd (bvadd ?x1489 ?x1477) ?x1476)))
(let (($x1334 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x1637) ?x1637)))
(not $x1334)))))))))
(check-sat)
(pop 1)
; lemma: rule 9 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 16))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 15 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 7 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv256 32)))
(assert
 (let ((?x1538 (concat x0 x1 x2)))
(let (($x1647 (= ?x1538 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x1647))))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1447 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x1447)))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) link 2
(push 1)
; benchmark generated from python API
(assert
 (let ((?x496 ((_ extract 7 0) (_ bv0 32))))
(let (($x1436 (= (_ bv0 8) ?x496)))
(not $x1436))))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1738 (bvult (_ bv0 32) (_ bv256 32))))
(not $x1738)))
(check-sat)
(pop 1)
; lemma: node 868 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1674 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x1677 (= ?x1674 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x1677))))
(check-sat)
(pop 1)
; lemma: node 870 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 870 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 870 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 870 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1628 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1573) ?x1573)))
(not $x1628))))
(check-sat)
(pop 1)
; lemma: rule 10 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 13))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 3))
(assert
 (= x0 ((_ extract 12 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 2 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv8 24)))
(assert
 (let ((?x1650 (concat x0 x1 x2)))
(let (($x1565 (= ?x1650 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x1565))))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1740 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x1740)))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1670 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x1670)))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1683 (bvult (_ bv0 24) (_ bv8 24))))
(not $x1683)))
(check-sat)
(pop 1)
; lemma: node 874 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1752 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x1753 (= ?x1752 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x1753))))
(check-sat)
(pop 1)
; lemma: rule 11 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 14))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 2))
(assert
 (= x0 ((_ extract 13 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv4 24)))
(assert
 (let ((?x1762 (concat x0 x1 x2)))
(let (($x1768 (= ?x1762 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x1768))))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1770 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x1770)))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1775 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x1775)))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1776 (bvult (_ bv0 24) (_ bv4 24))))
(not $x1776)))
(check-sat)
(pop 1)
; lemma: node 878 (concat, rule 11) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1741 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x1742 (= ?x1741 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x1742))))
(check-sat)
(pop 1)
; lemma: node 887 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1631 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x1631)))
(check-sat)
(pop 1)
; lemma: node 887 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1575 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x1575)))
(check-sat)
(pop 1)
; lemma: node 887 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1127 (bvult ?x1573 (_ bv256 24))))
(not $x1127))))
(check-sat)
(pop 1)
; lemma: node 887 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1573 ((_ zero_extend 16) leaf_0)))
(let (($x1628 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1573) ?x1573)))
(not $x1628))))
(check-sat)
(pop 1)
; lemma: node 888 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1205 (= (bvmul (_ bv16777215 24) ((_ zero_extend 16) leaf_0)) (bvneg ((_ zero_extend 16) leaf_0)))))
(not $x1205)))
(check-sat)
(pop 1)
; lemma: node 893 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 961 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: rule 12 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x1778 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x1778)))
(check-sat)
(pop 1)
; lemma: node 982 (extract, rule 12) bound 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1675 (bvadd ?x1513 ?x1480)))
(let (($x1560 (bvult ?x1675 (_ bv16777216 32))))
(not $x1560)))))))))))
(check-sat)
(pop 1)
; lemma: node 1007 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1480 ((_ zero_extend 24) leaf_4)))
(let ((?x1482 ((_ zero_extend 24) leaf_3)))
(let ((?x1508 (bvmul (_ bv7 32) ?x1482)))
(let ((?x1484 ((_ zero_extend 24) leaf_2)))
(let ((?x1509 (bvmul (_ bv5 32) ?x1484)))
(let ((?x1512 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1509)))
(let ((?x1513 (bvadd ?x1512 ?x1508)))
(let ((?x1675 (bvadd ?x1513 ?x1480)))
(let ((?x1486 ((_ zero_extend 24) leaf_1)))
(let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1780 (bvadd ?x1229 ?x1486 ?x1484 (bvneg ?x1482) ?x1480 (bvmul (_ bv8 32) ?x1482) (bvmul (_ bv4 32) ?x1484) (bvmul (_ bv2 32) ?x1486))))
(let (($x1438 (= ?x1780 ?x1675)))
(not $x1438))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 13 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 21))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 3))
(assert
 (= x0 ((_ extract 20 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 2 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv8 32)))
(assert
 (let ((?x1784 (concat x0 x1 x2)))
(let (($x1790 (= ?x1784 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x1790))))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1792 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x1792)))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1231 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x1231)))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let (($x1232 (bvult ?x1229 (_ bv256 32))))
(not $x1232))))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1797 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x1797)))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x1798 (bvult (_ bv0 32) (_ bv8 32))))
(not $x1798)))
(check-sat)
(pop 1)
; lemma: node 1030 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1814 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x1815 (= ?x1814 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x1815))))
(check-sat)
(pop 1)
; lemma: node 1051 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1755 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x1755)))
(check-sat)
(pop 1)
; lemma: node 1054 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 1061 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1238 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1238)))
(check-sat)
(pop 1)
; lemma: node 1100 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1606 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x1606)))
(check-sat)
(pop 1)
; lemma: node 1100 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1470 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x1472 (bvadd (bvadd ?x1470 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1474 (bvadd (bvadd ?x1472 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x1475 ((_ extract 31 0) ?x1474)))
(let ((?x1229 ((_ zero_extend 24) leaf_0)))
(let ((?x1476 (bvmul (_ bv65536 32) ?x1229)))
(let ((?x1477 ((_ zero_extend 24) leaf_5)))
(let ((?x1478 ((_ zero_extend 24) leaf_6)))
(let ((?x1479 (bvmul (_ bv256 32) ?x1478)))
(let ((?x1488 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x1489 (bvadd ?x1488 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x1492 (bvadd (bvadd (bvadd ?x1489 ?x1479) ?x1477) ?x1476)))
(let (($x1748 (= ?x1492 ?x1475)))
(not $x1748))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 1100 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1470 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x1472 (bvadd (bvadd ?x1470 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1474 (bvadd (bvadd ?x1472 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x1745 (bvult ?x1474 (_ bv4294967296 64))))
(not $x1745)))))))
(check-sat)
(pop 1)
; lemma: node 1100 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1459 ((_ zero_extend 56) leaf_5)))
(let ((?x1470 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x1472 (bvadd (bvadd ?x1470 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1474 (bvadd (bvadd ?x1472 ?x1459) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x1426 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x1474) ?x1474)))
(not $x1426)))))))
(check-sat)
(pop 1)
; lemma: node 1115 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1669 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1669)))
(check-sat)
(pop 1)
