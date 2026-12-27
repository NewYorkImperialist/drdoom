; drdoom normalisation lemmas for the certificate of original check_key vs recovered check_key (x86_64)
; 107 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 8cd36c1c2a182194a5b460871f7e4045e6b3209e95477c84455f2d8e8f1fa5ae
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 28457
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x114894 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x114894)))
(check-sat)
(pop 1)
; lemma: mask of leaf 78439
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x31958 (= (bvand (ite (= leaf_0 (_ bv3865803357 32)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x31958)))
(check-sat)
(pop 1)
; lemma: mask of leaf 79139
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x114894 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x114894)))
(check-sat)
(pop 1)
; lemma: mask of leaf 88875
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x65199 (= (bvand (ite (= leaf_0 (_ bv2135587861 32)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x65199)))
(check-sat)
(pop 1)
; lemma: node 622 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x66881 ((_ zero_extend 31) leaf_1)))
(let ((?x65204 (bvmul (_ bv2147483648 32) ?x66881)))
(let (($x154342 (= (bvmul (_ bv625341585 32) (bvadd ((_ zero_extend 1) leaf_0) ?x65204)) (bvadd (bvmul (_ bv625341585 32) ((_ zero_extend 1) leaf_0)) ?x65204))))
(not $x154342)))))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 64))
(declare-fun x2 () (_ BitVec 8))
(declare-fun y3 () (_ BitVec 64))
(declare-fun x3 () (_ BitVec 8))
(declare-fun y4 () (_ BitVec 64))
(declare-fun x4 () (_ BitVec 8))
(declare-fun y5 () (_ BitVec 64))
(declare-fun x5 () (_ BitVec 8))
(declare-fun y6 () (_ BitVec 64))
(declare-fun x6 () (_ BitVec 8))
(declare-fun y7 () (_ BitVec 64))
(declare-fun x7 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 7 0) y2)))
(assert
 (= x3 ((_ extract 7 0) y3)))
(assert
 (= x4 ((_ extract 7 0) y4)))
(assert
 (= x5 ((_ extract 7 0) y5)))
(assert
 (= x6 ((_ extract 7 0) y6)))
(assert
 (= x7 ((_ extract 7 0) y7)))
(assert
 (bvult y1 (_ bv256 64)))
(assert
 (bvult y2 (_ bv256 64)))
(assert
 (bvult y3 (_ bv256 64)))
(assert
 (bvult y4 (_ bv256 64)))
(assert
 (bvult y5 (_ bv256 64)))
(assert
 (bvult y6 (_ bv256 64)))
(assert
 (bvult y7 (_ bv256 64)))
(assert
 (let ((?x117938 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x57150 (bvadd (bvadd (bvadd ?x117938 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x66880 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x92065 (= ?x66880 (bvadd ?x57150 y7))))
(not $x92065))))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x83365 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x83365)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x31712 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x31712)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x88764 ((_ zero_extend 56) leaf_1)))
(let (($x110887 (bvult ?x88764 (_ bv256 64))))
(not $x110887))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x34753 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x34753)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x98297 ((_ zero_extend 56) leaf_2)))
(let (($x119448 (bvult ?x98297 (_ bv256 64))))
(not $x119448))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x139234 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x139234)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x5905 ((_ zero_extend 56) leaf_3)))
(let (($x61315 (bvult ?x5905 (_ bv256 64))))
(not $x61315))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x139758 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x139758)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x143954 ((_ zero_extend 56) leaf_4)))
(let (($x44140 (bvult ?x143954 (_ bv256 64))))
(not $x44140))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x102317 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x102317)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x132231 ((_ zero_extend 56) leaf_5)))
(let (($x36780 (bvult ?x132231 (_ bv256 64))))
(not $x36780))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x150303 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x150303)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x128072 ((_ zero_extend 56) leaf_6)))
(let (($x40602 (bvult ?x128072 (_ bv256 64))))
(not $x40602))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x36047 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x36047)))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x82894 ((_ zero_extend 56) leaf_7)))
(let (($x56712 (bvult ?x82894 (_ bv256 64))))
(not $x56712))))
(check-sat)
(pop 1)
; lemma: node 4269 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x155785 (bvadd (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)) ((_ zero_extend 56) leaf_7)) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x105607 (bvadd (bvadd ?x155785 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x92111 (bvadd (bvadd ?x105607 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x82894 ((_ zero_extend 56) leaf_7)))
(let ((?x41880 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x143448 (bvadd (bvadd ?x41880 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x88548 (bvadd (bvadd ?x143448 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x87870 (= (bvadd (bvadd ?x88548 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x82894) (bvadd ?x92111 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))))))
(not $x87870))))))))))
(check-sat)
(pop 1)
; lemma: node 7469 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x157631 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x157631)))
(check-sat)
(pop 1)
; lemma: node 15394 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
; lemma: node 16217 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_8 () (_ BitVec 4))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 4))
(assert
 (let ((?x74668 ((_ zero_extend 31) leaf_5)))
(let ((?x43284 (bvmul (_ bv1598623744 32) ?x74668)))
(let ((?x955 ((_ zero_extend 31) leaf_3)))
(let ((?x36875 (bvmul (_ bv2831061536 32) ?x955)))
(let ((?x66881 ((_ zero_extend 31) leaf_1)))
(let ((?x36142 (bvmul (_ bv1250683170 32) ?x66881)))
(let ((?x44545 ((_ zero_extend 31) leaf_2)))
(let ((?x90251 (bvmul (_ bv707765384 32) ?x44545)))
(let ((?x66452 ((_ zero_extend 30) leaf_4)))
(let ((?x108722 (bvmul (_ bv1173655808 32) ?x66452)))
(let ((?x33901 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_12))))
(let ((?x3495 ((_ zero_extend 30) leaf_9)))
(let ((?x62952 (bvmul (_ bv268435456 32) ?x3495)))
(let ((?x145852 ((_ zero_extend 31) leaf_7)))
(let ((?x77007 (bvmul (_ bv2451570688 32) ?x145852)))
(let ((?x3135 ((_ zero_extend 1) leaf_11)))
(let ((?x97841 (bvmul (_ bv625341585 32) ?x3135)))
(let ((?x30671 (bvmul (_ bv3669625711 32) leaf_0)))
(let ((?x52034 (bvmul (_ bv2147483648 32) ((_ zero_extend 30) leaf_10))))
(let ((?x20901 (bvadd (bvadd (bvmul (_ bv2099527680 32) ((_ zero_extend 28) leaf_6)) ?x52034) (bvmul (_ bv1216348160 32) ((_ zero_extend 28) leaf_8)))))
(let ((?x58700 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x20901 ?x30671) ?x97841) ?x77007) ?x62952) ?x33901) ?x108722)))
(let ((?x120467 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x20901 ?x77007) ?x62952) ?x108722) ?x90251) ?x36142) ?x36875)))
(let (($x68794 (= (bvadd (_ bv312452053 32) ?x30671 (bvadd ?x120467 ?x43284) (bvadd ?x97841 ?x33901)) (bvadd (bvadd (bvadd (bvadd (bvadd ?x58700 ?x90251) ?x36142) ?x36875) ?x43284) (_ bv312452053 32)))))
(not $x68794)))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 17961 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x150934 (bvadd leaf_0 (_ bv8 64))))
(let ((?x43857 (bvadd (_ bv8 64) leaf_0)))
(let (($x133097 (= ?x43857 ?x150934)))
(not $x133097)))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 56))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 55 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 64)))
(assert
 (let ((?x9454 (concat x0 x1)))
(let (($x26761 (= ?x9454 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x26761))))
(check-sat)
(pop 1)
; lemma: node 19058 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x55344 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x55344)))
(check-sat)
(pop 1)
; lemma: node 19058 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x83365 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x83365)))
(check-sat)
(pop 1)
; lemma: node 19058 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x44408 ((_ zero_extend 56) leaf_0)))
(let (($x1454 (bvult ?x44408 (_ bv256 64))))
(not $x1454))))
(check-sat)
(pop 1)
; lemma: node 19058 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x44408 ((_ zero_extend 56) leaf_0)))
(let (($x145427 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x44408) ?x44408)))
(not $x145427))))
(check-sat)
(pop 1)
; lemma: node 19810 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 20684 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x68655 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x68655)))
(check-sat)
(pop 1)
; lemma: node 24469 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 24952 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
; lemma: node 30894 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 33278 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x126501 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x126501)))
(check-sat)
(pop 1)
; lemma: node 38815 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
; lemma: node 42534 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x55344 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x55344)))
(check-sat)
(pop 1)
; lemma: node 42534 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x83365 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x83365)))
(check-sat)
(pop 1)
; lemma: node 42534 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x44408 ((_ zero_extend 56) leaf_0)))
(let (($x1454 (bvult ?x44408 (_ bv256 64))))
(not $x1454))))
(check-sat)
(pop 1)
; lemma: node 42534 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x44408 ((_ zero_extend 56) leaf_0)))
(let (($x145427 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x44408) ?x44408)))
(not $x145427))))
(check-sat)
(pop 1)
; lemma: node 42823 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x58408 (bvnot leaf_0)))
(let (($x41776 (= ?x58408 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x41776))))
(check-sat)
(pop 1)
; lemma: node 45344 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x141232 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x141232)))
(check-sat)
(pop 1)
; lemma: node 47127 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 56023 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38127 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x38127)))
(check-sat)
(pop 1)
; lemma: node 56806 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 62072 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x120741 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv12 64)) (bvadd leaf_0 (_ bv3211276 64)))))
(not $x120741)))
(check-sat)
(pop 1)
; lemma: node 80611 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x149423 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x63360 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x14983 (= ?x63360 ?x149423)))
(not $x14983)))))
(check-sat)
(pop 1)
; lemma: node 84037 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x120128 (bvnot leaf_0)))
(let (($x42817 (= ?x120128 (bvadd leaf_0 (_ bv1 1)))))
(not $x42817))))
(check-sat)
(pop 1)
; lemma: node 84778 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x127106 (bvnot leaf_0)))
(let (($x22263 (= ?x127106 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22263))))
(check-sat)
(pop 1)
; lemma: node 85742 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_8 () (_ BitVec 4))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 4))
(assert
 (let ((?x74668 ((_ zero_extend 31) leaf_5)))
(let ((?x18611 (bvmul (_ bv4096 32) ?x74668)))
(let ((?x955 ((_ zero_extend 31) leaf_3)))
(let ((?x43329 (bvmul (_ bv32 32) ?x955)))
(let ((?x66881 ((_ zero_extend 31) leaf_1)))
(let ((?x64854 (bvmul (_ bv2 32) ?x66881)))
(let ((?x44545 ((_ zero_extend 31) leaf_2)))
(let ((?x153731 (bvmul (_ bv8 32) ?x44545)))
(let ((?x66452 ((_ zero_extend 30) leaf_4)))
(let ((?x57405 (bvmul (_ bv256 32) ?x66452)))
(let ((?x33901 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_12))))
(let ((?x3495 ((_ zero_extend 30) leaf_9)))
(let ((?x62952 (bvmul (_ bv268435456 32) ?x3495)))
(let ((?x145852 ((_ zero_extend 31) leaf_7)))
(let ((?x840 (bvmul (_ bv2097152 32) ?x145852)))
(let ((?x3135 ((_ zero_extend 1) leaf_11)))
(let ((?x135441 (bvneg leaf_0)))
(let ((?x52034 (bvmul (_ bv2147483648 32) ((_ zero_extend 30) leaf_10))))
(let ((?x5057 (bvadd (bvadd (bvmul (_ bv16384 32) ((_ zero_extend 28) leaf_6)) ?x52034) (bvmul (_ bv8388608 32) ((_ zero_extend 28) leaf_8)))))
(let ((?x118513 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x5057 ?x135441) ?x3135) ?x840) ?x62952) ?x33901) ?x57405)))
(let ((?x55487 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x5057 ?x840) ?x62952) ?x57405) ?x153731) ?x64854) ?x43329)))
(let (($x57477 (= (bvadd (_ bv3768388061 32) ?x135441 (bvadd ?x55487 ?x18611) (bvadd ?x3135 ?x33901)) (bvadd (bvadd (bvadd (bvadd (bvadd ?x118513 ?x153731) ?x64854) ?x43329) ?x18611) (_ bv3768388061 32)))))
(not $x57477))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 85897 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x135441 (bvneg leaf_0)))
(let ((?x63078 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x62241 (= ?x63078 ?x135441)))
(not $x62241)))))
(check-sat)
(pop 1)
; lemma: node 85969 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11086 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x11086)))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 2))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 2))
(declare-fun y3 () (_ BitVec 32))
(declare-fun x3 () (_ BitVec 1))
(declare-fun y4 () (_ BitVec 32))
(declare-fun x4 () (_ BitVec 4))
(declare-fun y5 () (_ BitVec 32))
(declare-fun x5 () (_ BitVec 1))
(declare-fun y6 () (_ BitVec 32))
(declare-fun x6 () (_ BitVec 1))
(declare-fun y7 () (_ BitVec 32))
(declare-fun x7 () (_ BitVec 3))
(declare-fun y8 () (_ BitVec 32))
(declare-fun x8 () (_ BitVec 4))
(declare-fun y9 () (_ BitVec 32))
(declare-fun x9 () (_ BitVec 1))
(declare-fun y10 () (_ BitVec 32))
(declare-fun x10 () (_ BitVec 1))
(declare-fun y11 () (_ BitVec 32))
(declare-fun x11 () (_ BitVec 2))
(declare-fun y12 () (_ BitVec 32))
(declare-fun x12 () (_ BitVec 2))
(declare-fun y13 () (_ BitVec 32))
(declare-fun x13 () (_ BitVec 2))
(declare-fun y14 () (_ BitVec 32))
(declare-fun x14 () (_ BitVec 1))
(declare-fun y15 () (_ BitVec 32))
(declare-fun x15 () (_ BitVec 1))
(declare-fun y16 () (_ BitVec 32))
(declare-fun x16 () (_ BitVec 1))
(declare-fun y17 () (_ BitVec 32))
(declare-fun x17 () (_ BitVec 1))
(declare-fun y18 () (_ BitVec 32))
(declare-fun x18 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 1 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (= x3 ((_ extract 0 0) y3)))
(assert
 (= x4 ((_ extract 3 0) y4)))
(assert
 (= x5 ((_ extract 0 0) y5)))
(assert
 (= x6 ((_ extract 0 0) y6)))
(assert
 (= x7 ((_ extract 2 0) y7)))
(assert
 (= x8 ((_ extract 3 0) y8)))
(assert
 (= x9 ((_ extract 0 0) y9)))
(assert
 (= x10 ((_ extract 0 0) y10)))
(assert
 (= x11 ((_ extract 1 0) y11)))
(assert
 (= x12 ((_ extract 1 0) y12)))
(assert
 (= x13 ((_ extract 1 0) y13)))
(assert
 (= x14 ((_ extract 0 0) y14)))
(assert
 (= x15 ((_ extract 0 0) y15)))
(assert
 (= x16 ((_ extract 0 0) y16)))
(assert
 (= x17 ((_ extract 0 0) y17)))
(assert
 (= x18 ((_ extract 0 0) y18)))
(assert
 (bvult y1 (_ bv2 32)))
(assert
 (bvult y2 (_ bv4 32)))
(assert
 (bvult y3 (_ bv2 32)))
(assert
 (bvult y4 (_ bv16 32)))
(assert
 (bvult y5 (_ bv2 32)))
(assert
 (bvult y6 (_ bv2 32)))
(assert
 (bvult y7 (_ bv8 32)))
(assert
 (bvult y8 (_ bv16 32)))
(assert
 (bvult y9 (_ bv2 32)))
(assert
 (bvult y10 (_ bv2 32)))
(assert
 (bvult y11 (_ bv4 32)))
(assert
 (bvult y12 (_ bv4 32)))
(assert
 (bvult y13 (_ bv4 32)))
(assert
 (bvult y14 (_ bv2 32)))
(assert
 (bvult y15 (_ bv2 32)))
(assert
 (bvult y16 (_ bv2 32)))
(assert
 (bvult y17 (_ bv2 32)))
(assert
 (bvult y18 (_ bv2 32)))
(assert
 (let ((?x83029 (bvadd (bvadd (bvadd (bvmul y0 (_ bv1073741824 32)) (bvmul y1 (_ bv536870912 32))) (bvmul y2 (_ bv134217728 32))) (bvmul y3 (_ bv67108864 32)))))
(let ((?x40791 (bvadd (bvadd (bvadd ?x83029 (bvmul y4 (_ bv4194304 32))) (bvmul y5 (_ bv2097152 32))) (bvmul y6 (_ bv1048576 32)))))
(let ((?x57616 (bvadd (bvadd (bvadd ?x40791 (bvmul y7 (_ bv131072 32))) (bvmul y8 (_ bv8192 32))) (bvmul y9 (_ bv4096 32)))))
(let ((?x50186 (bvadd (bvadd (bvadd ?x57616 (bvmul y10 (_ bv2048 32))) (bvmul y11 (_ bv512 32))) (bvmul y12 (_ bv128 32)))))
(let ((?x65827 (bvadd (bvadd (bvadd ?x50186 (bvmul y13 (_ bv32 32))) (bvmul y14 (_ bv16 32))) (bvmul y15 (_ bv8 32)))))
(let ((?x134054 (bvadd (bvadd (bvadd ?x65827 (bvmul y16 (_ bv4 32))) (bvmul y17 (_ bv2 32))) y18)))
(let ((?x24181 (concat x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18)))
(let (($x127712 (= ?x24181 ?x134054)))
(not $x127712))))))))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let (($x149412 (= leaf_0 ((_ extract 1 0) ((_ zero_extend 30) leaf_0)))))
(not $x149412)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(assert
 (let (($x154710 (= leaf_1 ((_ extract 1 0) ((_ zero_extend 30) leaf_1)))))
(not $x154710)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(assert
 (let ((?x85456 ((_ zero_extend 30) leaf_1)))
(let (($x84483 (bvult ?x85456 (_ bv4 32))))
(not $x84483))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 4))
(assert
 (let (($x29331 (= leaf_2 ((_ extract 3 0) ((_ zero_extend 28) leaf_2)))))
(not $x29331)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 4))
(assert
 (let ((?x48872 ((_ zero_extend 28) leaf_2)))
(let (($x154346 (bvult ?x48872 (_ bv16 32))))
(not $x154346))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let (($x64413 (= leaf_3 ((_ extract 0 0) ((_ zero_extend 31) leaf_3)))))
(not $x64413)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let ((?x955 ((_ zero_extend 31) leaf_3)))
(let (($x10593 (bvult ?x955 (_ bv2 32))))
(not $x10593))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(assert
 (let (($x42606 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x42606)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(assert
 (let (($x138476 (bvult (_ bv0 32) (_ bv8 32))))
(not $x138476)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 8
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let (($x123169 (= leaf_4 ((_ extract 3 0) ((_ zero_extend 28) leaf_4)))))
(not $x123169)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 8
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let ((?x118656 ((_ zero_extend 28) leaf_4)))
(let (($x8692 (bvult ?x118656 (_ bv16 32))))
(not $x8692))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 9
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 9
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 10
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(assert
 (let (($x127797 (= leaf_5 ((_ extract 0 0) ((_ zero_extend 31) leaf_5)))))
(not $x127797)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 10
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(assert
 (let ((?x74668 ((_ zero_extend 31) leaf_5)))
(let (($x106240 (bvult ?x74668 (_ bv2 32))))
(not $x106240))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 11
(push 1)
; benchmark generated from python API
(assert
 (let (($x114124 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x114124)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 11
(push 1)
; benchmark generated from python API
(assert
 (let (($x45923 (bvult (_ bv0 32) (_ bv4 32))))
(not $x45923)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 12
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 2))
(assert
 (let (($x72517 (= leaf_6 ((_ extract 1 0) ((_ zero_extend 30) leaf_6)))))
(not $x72517)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 12
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 2))
(assert
 (let ((?x126134 ((_ zero_extend 30) leaf_6)))
(let (($x51620 (bvult ?x126134 (_ bv4 32))))
(not $x51620))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 13
(push 1)
; benchmark generated from python API
(assert
 (let (($x114124 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x114124)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 13
(push 1)
; benchmark generated from python API
(assert
 (let (($x45923 (bvult (_ bv0 32) (_ bv4 32))))
(not $x45923)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 14
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(assert
 (let (($x83017 (= leaf_7 ((_ extract 0 0) ((_ zero_extend 31) leaf_7)))))
(not $x83017)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 14
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(assert
 (let ((?x145852 ((_ zero_extend 31) leaf_7)))
(let (($x37145 (bvult ?x145852 (_ bv2 32))))
(not $x37145))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 15
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 15
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 16
(push 1)
; benchmark generated from python API
(declare-fun leaf_8 () (_ BitVec 1))
(assert
 (let (($x84312 (= leaf_8 ((_ extract 0 0) ((_ zero_extend 31) leaf_8)))))
(not $x84312)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 16
(push 1)
; benchmark generated from python API
(declare-fun leaf_8 () (_ BitVec 1))
(assert
 (let ((?x7595 ((_ zero_extend 31) leaf_8)))
(let (($x16157 (bvult ?x7595 (_ bv2 32))))
(not $x16157))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 17
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25244 ((_ extract 0 0) (_ bv0 32))))
(let (($x134860 (= (_ bv0 1) ?x25244)))
(not $x134860))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 17
(push 1)
; benchmark generated from python API
(assert
 (let (($x70803 (bvult (_ bv0 32) (_ bv2 32))))
(not $x70803)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) link 18
(push 1)
; benchmark generated from python API
(declare-fun leaf_9 () (_ BitVec 1))
(assert
 (let (($x36953 (= leaf_9 ((_ extract 0 0) ((_ zero_extend 31) leaf_9)))))
(not $x36953)))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) bound 18
(push 1)
; benchmark generated from python API
(declare-fun leaf_9 () (_ BitVec 1))
(assert
 (let ((?x21580 ((_ zero_extend 31) leaf_9)))
(let (($x5662 (bvult ?x21580 (_ bv2 32))))
(not $x5662))))
(check-sat)
(pop 1)
; lemma: node 86222 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 1))
(declare-fun leaf_6 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let ((?x21580 ((_ zero_extend 31) leaf_9)))
(let ((?x131138 (bvadd (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_4)) (bvmul (_ bv1073741824 32) ((_ zero_extend 30) leaf_0)))))
(let ((?x35050 (bvadd (bvadd ?x131138 (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_2))) (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_3)))))
(let ((?x62617 (bvadd (bvadd ?x35050 (bvmul (_ bv134217728 32) ((_ zero_extend 30) leaf_1))) (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_6)))))
(let ((?x42186 (bvadd (bvadd (bvadd ?x62617 (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_8))) ?x21580) (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_7)))))
(let ((?x37250 (bvadd (bvadd (bvmul ((_ zero_extend 30) leaf_0) (_ bv1073741824 32)) (bvmul (_ bv0 32) (_ bv536870912 32))) (bvmul ((_ zero_extend 30) leaf_1) (_ bv134217728 32)))))
(let ((?x36234 (bvadd (bvadd ?x37250 (bvmul (_ bv0 32) (_ bv67108864 32))) (bvmul ((_ zero_extend 28) leaf_2) (_ bv4194304 32)))))
(let ((?x133178 (bvadd (bvadd ?x36234 (bvmul (_ bv0 32) (_ bv2097152 32))) (bvmul ((_ zero_extend 31) leaf_3) (_ bv1048576 32)))))
(let ((?x56817 (bvadd (bvadd ?x133178 (bvmul (_ bv0 32) (_ bv131072 32))) (bvmul ((_ zero_extend 28) leaf_4) (_ bv8192 32)))))
(let ((?x97440 (bvadd (bvadd ?x56817 (bvmul (_ bv0 32) (_ bv4096 32))) (bvmul ((_ zero_extend 31) leaf_5) (_ bv2048 32)))))
(let ((?x80247 (bvadd (bvadd ?x97440 (bvmul (_ bv0 32) (_ bv512 32))) (bvmul ((_ zero_extend 30) leaf_6) (_ bv128 32)))))
(let ((?x127210 (bvadd (bvadd ?x80247 (bvmul (_ bv0 32) (_ bv32 32))) (bvmul ((_ zero_extend 31) leaf_7) (_ bv16 32)))))
(let ((?x29153 (bvadd (bvadd ?x127210 (bvmul (_ bv0 32) (_ bv8 32))) (bvmul ((_ zero_extend 31) leaf_8) (_ bv4 32)))))
(let (($x41050 (= (bvadd (bvadd ?x29153 (bvmul (_ bv0 32) (_ bv2 32))) ?x21580) (bvadd ?x42186 (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_5))))))
(not $x41050))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 107591 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x127106 (bvnot leaf_0)))
(let (($x22263 (= ?x127106 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22263))))
(check-sat)
(pop 1)
; lemma: node 114980 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 3))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_14 () (_ BitVec 2))
(declare-fun leaf_13 () (_ BitVec 2))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 1))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 1))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 4))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x77583 (bvadd ((_ zero_extend 2) (bvadd leaf_19 (_ bv1 1))) (bvmul (_ bv2 3) ((_ zero_extend 2) leaf_18)))))
(let ((?x16352 ((_ zero_extend 2) (bvadd (bvadd ?x77583 (bvmul (_ bv4 3) ((_ zero_extend 2) leaf_17))) (_ bv4 3)))))
(let ((?x86170 (bvadd (bvadd ?x16352 (bvmul (_ bv8 5) ((_ zero_extend 4) leaf_16))) (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_15)))))
(let ((?x104859 (bvadd ((_ zero_extend 7) (bvadd ?x86170 (_ bv16 5))) (bvmul (_ bv3968 12) ((_ zero_extend 10) leaf_13)))))
(let ((?x154904 (bvadd (bvadd ?x104859 (bvmul (_ bv32 12) ((_ zero_extend 10) leaf_14))) (bvmul (_ bv512 12) ((_ zero_extend 10) leaf_12)))))
(let ((?x30452 ((_ zero_extend 9) (bvadd (bvadd ?x154904 (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_11))) (_ bv2432 12)))))
(let ((?x129694 (bvadd (bvmul (_ bv2088960 21) ((_ zero_extend 17) leaf_9)) (bvmul (_ bv4096 21) ((_ zero_extend 20) leaf_10)))))
(let ((?x16177 (bvadd (bvadd (bvadd ?x129694 ?x30452) (bvmul (_ bv1048576 21) ((_ zero_extend 20) leaf_7))) (bvmul (_ bv131072 21) ((_ zero_extend 18) leaf_8)))))
(let ((?x149138 (bvadd (bvmul (_ bv1073741824 31) ((_ zero_extend 30) leaf_1)) (bvmul (_ bv2143289344 31) ((_ zero_extend 27) leaf_5)))))
(let ((?x123669 (bvadd (bvadd ?x149138 (bvmul (_ bv2013265920 31) ((_ zero_extend 29) leaf_3))) (bvmul (_ bv67108864 31) ((_ zero_extend 30) leaf_4)))))
(let ((?x17498 (bvadd (bvadd ?x123669 (bvmul (_ bv536870912 31) ((_ zero_extend 30) leaf_2))) (bvmul (_ bv2097152 31) ((_ zero_extend 30) leaf_6)))))
(let ((?x28769 (bvadd ((_ zero_extend 1) (bvadd (bvadd ?x17498 ((_ zero_extend 10) (bvadd ?x16177 (_ bv1171456 21)))) (_ bv1539309568 31))) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)))))
(let ((?x67126 (bvadd leaf_19 (_ bv1 1))))
(let ((?x99066 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 (bvadd (bvneg leaf_3) (_ bv3 2)) leaf_4 (bvadd (bvneg leaf_5) (_ bv15 4)) leaf_6 (bvadd leaf_7 (_ bv1 1)) leaf_8 (bvadd (bvneg leaf_9) (_ bv15 4)) leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd (bvneg leaf_13) (_ bv3 2)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x67126)))
(let (($x138237 (= ?x99066 ?x28769)))
(not $x138237)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 120282 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
; lemma: node 123175 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x157631 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x157631)))
(check-sat)
(pop 1)
; lemma: node 126516 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 4))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 4))
(assert
 (let ((?x29563 ((_ zero_extend 30) leaf_8)))
(let ((?x50502 (bvmul (_ bv268435456 32) ?x29563)))
(let ((?x3495 ((_ zero_extend 30) leaf_9)))
(let ((?x54484 (bvmul (_ bv2147483648 32) ?x3495)))
(let ((?x150984 (bvadd (bvadd (bvmul (_ bv16384 32) ((_ zero_extend 28) leaf_5)) ?x54484) (bvmul (_ bv8388608 32) ((_ zero_extend 28) leaf_7)))))
(let ((?x71852 (bvadd (bvadd (bvadd ?x150984 (bvmul (_ bv2097152 32) ((_ zero_extend 31) leaf_6))) ?x50502) (bvmul (_ bv256 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x101121 (bvadd (bvadd ?x71852 (bvmul (_ bv8 32) ((_ zero_extend 31) leaf_1))) (bvmul (_ bv2 32) ((_ zero_extend 31) leaf_0)))))
(let ((?x141829 (bvadd (bvadd ?x101121 (bvmul (_ bv32 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv4096 32) ((_ zero_extend 31) leaf_4)))))
(let ((?x76764 ((_ zero_extend 31) leaf_0)))
(let ((?x37996 (bvadd (bvadd (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_5)) (bvmul (_ bv1073741824 32) ?x3495)) (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_7)))))
(let ((?x38565 (bvadd (bvadd ?x37996 (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_6))) (bvmul (_ bv134217728 32) ?x29563))))
(let ((?x151746 (bvadd (bvadd ?x38565 (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_3))) (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x57446 (bvadd (bvadd (bvadd ?x151746 ?x76764) (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_4)))))
(let (($x145928 (= (bvmul (_ bv2 32) ?x57446) ?x141829)))
(not $x145928))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 129773 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x30319 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x30319)))
(check-sat)
(pop 1)
; lemma: node 130386 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x17423 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x17423)))
(check-sat)
(pop 1)
; lemma: node 138438 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 4))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 4))
(assert
 (let ((?x29563 ((_ zero_extend 30) leaf_8)))
(let ((?x50502 (bvmul (_ bv268435456 32) ?x29563)))
(let ((?x3495 ((_ zero_extend 30) leaf_9)))
(let ((?x54484 (bvmul (_ bv2147483648 32) ?x3495)))
(let ((?x112679 (bvadd (bvadd (bvmul (_ bv2099527680 32) ((_ zero_extend 28) leaf_5)) ?x54484) (bvmul (_ bv1216348160 32) ((_ zero_extend 28) leaf_7)))))
(let ((?x96234 (bvadd (bvadd (bvadd ?x112679 (bvmul (_ bv2451570688 32) ((_ zero_extend 31) leaf_6))) ?x50502) (bvmul (_ bv1173655808 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x116708 (bvadd (bvadd ?x96234 (bvmul (_ bv707765384 32) ((_ zero_extend 31) leaf_1))) (bvmul (_ bv1250683170 32) ((_ zero_extend 31) leaf_0)))))
(let ((?x49978 (bvadd (bvadd ?x116708 (bvmul (_ bv2831061536 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv1598623744 32) ((_ zero_extend 31) leaf_4)))))
(let ((?x76764 ((_ zero_extend 31) leaf_0)))
(let ((?x37996 (bvadd (bvadd (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_5)) (bvmul (_ bv1073741824 32) ?x3495)) (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_7)))))
(let ((?x38565 (bvadd (bvadd ?x37996 (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_6))) (bvmul (_ bv134217728 32) ?x29563))))
(let ((?x151746 (bvadd (bvadd ?x38565 (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_3))) (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x57446 (bvadd (bvadd (bvadd ?x151746 ?x76764) (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_4)))))
(let (($x58133 (= (bvmul (_ bv1250683170 32) ?x57446) ?x49978)))
(not $x58133))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 141274 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x98824 (bvadd (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)) ((_ zero_extend 56) leaf_0)) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x26955 (bvadd (bvadd ?x98824 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x107814 (bvadd (bvadd ?x26955 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x78243 (bvadd ?x107814 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let (($x46595 (= (and (distinct ?x78243 ?x78243) true) false)))
(not $x46595)))))))
(check-sat)
(pop 1)
; lemma: node 141785 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
; lemma: node 149034 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38333 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x38333)))
(check-sat)
(pop 1)
; lemma: node 151846 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x58408 (bvnot leaf_0)))
(let (($x41776 (= ?x58408 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x41776))))
(check-sat)
(pop 1)
; lemma: node 152746 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x24587 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x24587)))
(check-sat)
(pop 1)
; lemma: node 157078 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4490 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4490)))
(check-sat)
(pop 1)
