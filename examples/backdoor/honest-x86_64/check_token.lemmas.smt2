; drdoom normalisation lemmas for the certificate of original check_token vs recovered check_token (x86_64)
; 71 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 21906
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13640 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x13640)))
(check-sat)
(pop 1)
; lemma: mask of leaf 23793
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 64))
(assert
 (let ((?x10726 ((_ zero_extend 32) leaf_1)))
(let ((?x14671 (bvadd ?x10726 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x10662 (= (bvand (ite (= leaf_2 ?x14671) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x10662)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 37867
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13640 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x13640)))
(check-sat)
(pop 1)
; lemma: node 6 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 40 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 4))
(declare-fun leaf_7 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 4))
(declare-fun leaf_21 () (_ BitVec 1))
(declare-fun leaf_23 () (_ BitVec 3))
(declare-fun leaf_29 () (_ BitVec 1))
(declare-fun leaf_30 () (_ BitVec 2))
(declare-fun leaf_31 () (_ BitVec 2))
(declare-fun leaf_26 () (_ BitVec 3))
(declare-fun leaf_28 () (_ BitVec 1))
(declare-fun leaf_27 () (_ BitVec 2))
(declare-fun leaf_24 () (_ BitVec 2))
(declare-fun leaf_22 () (_ BitVec 1))
(declare-fun leaf_25 () (_ BitVec 4))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_20 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 3))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x7629 (bvadd (bvneg ((_ zero_extend 3) leaf_31)) (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_30)))))
(let ((?x7210 ((_ zero_extend 7) (bvadd (bvadd ?x7629 (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_29))) (_ bv19 5)))))
(let ((?x18265 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_27)) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_28)))))
(let ((?x29051 (bvadd (bvadd ?x18265 (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_26))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_9)))))
(let ((?x12634 (bvadd (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_25)) (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_22)))))
(let ((?x6501 (bvadd (bvadd ?x12634 (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_24))) ((_ zero_extend 10) (bvadd (bvadd ?x29051 ?x7210) (_ bv2240 12))))))
(let ((?x3538 ((_ zero_extend 5) (bvadd (bvadd ?x6501 (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_23))) (_ bv2293760 22)))))
(let ((?x27082 (bvadd (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_3)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_20)))))
(let ((?x5411 (bvadd (bvadd (bvadd ?x27082 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_19))) ?x3538) (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_21)))))
(let ((?x18026 (bvadd ((_ zero_extend 5) (bvadd ?x5411 (_ bv92274688 27))) (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_18)))))
(let ((?x10348 ((_ zero_extend 4) (bvadd (bvadd ?x18026 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_17))) (_ bv2147483648 32)))))
(let ((?x18646 (bvadd (bvmul (_ bv4294967296 36) ((_ zero_extend 33) leaf_16)) (bvmul (_ bv34359738368 36) ((_ zero_extend 35) leaf_15)))))
(let ((?x10065 (bvadd (bvmul (_ bv549755813888 40) ((_ zero_extend 39) leaf_13)) (bvmul (_ bv68719476736 40) ((_ zero_extend 37) leaf_14)))))
(let ((?x10155 ((_ zero_extend 2) (bvadd (bvadd ?x10065 ((_ zero_extend 4) (bvadd (bvadd ?x18646 ?x10348) (_ bv34359738368 36)))) (_ bv549755813888 40)))))
(let ((?x8085 (bvadd (bvadd ?x10155 (bvmul (_ bv1099511627776 42) ((_ zero_extend 41) leaf_12))) (bvmul (_ bv2199023255552 42) ((_ zero_extend 41) leaf_11)))))
(let ((?x3418 (bvadd ((_ zero_extend 2) (bvadd ?x8085 (_ bv2199023255552 42))) (bvmul (_ bv4398046511104 44) ((_ zero_extend 43) leaf_10)))))
(let ((?x10041 ((_ zero_extend 15) (bvadd (bvadd ?x3418 (bvmul (_ bv8796093022208 44) ((_ zero_extend 43) leaf_9))) (_ bv8796093022208 44)))))
(let ((?x11923 (bvadd (bvadd (bvmul (_ bv288230376151711744 59) ((_ zero_extend 58) leaf_3)) ?x10041) (bvmul (_ bv576179277326712832 59) ((_ zero_extend 53) leaf_5)))))
(let ((?x35664 (bvadd (bvadd ?x11923 (bvmul (_ bv576425567931334656 59) ((_ zero_extend 57) leaf_7))) (bvmul (_ bv18014398509481984 59) ((_ zero_extend 55) leaf_4)))))
(let ((?x5517 (bvadd (bvadd ?x35664 (bvmul (_ bv17592186044416 59) ((_ zero_extend 58) leaf_8))) (bvmul (_ bv140737488355328 59) ((_ zero_extend 58) leaf_6)))))
(let ((?x481 (bvadd (bvmul (_ bv2305843009213693952 62) ((_ zero_extend 61) leaf_1)) ((_ zero_extend 3) (bvadd ?x5517 (_ bv306068852800749568 59))))))
(let ((?x23614 ((_ zero_extend 2) (bvadd (bvadd ?x481 (bvmul (_ bv576460752303423488 62) ((_ zero_extend 60) leaf_2))) (_ bv2305843009213693952 62)))))
(let ((?x24561 (bvadd leaf_9 (_ bv1 1))))
(let ((?x20357 (bvadd leaf_3 (_ bv1 1))))
(let ((?x20223 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 ?x20357 leaf_4 (bvadd (bvneg leaf_5) (_ bv63 6)) leaf_6 (bvadd (bvneg leaf_7) (_ bv3 2)) leaf_8 ?x24561 leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd leaf_13 (_ bv1 1)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x20357 leaf_19 (bvadd (bvneg leaf_20) (_ bv3 2)) leaf_21 (bvadd leaf_22 (_ bv1 1)) leaf_23 (bvadd (bvneg leaf_24) (_ bv3 2)) leaf_25 ?x24561 leaf_26 (bvadd (bvneg leaf_27) (_ bv3 2)) leaf_28 (bvadd leaf_29 (_ bv1 1)) leaf_30 (bvadd (bvneg leaf_31) (_ bv3 2)))))
(let (($x35763 (= ?x20223 (bvadd (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_0)) ?x23614))))
(not $x35763))))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 398 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 922 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 1396 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x10630 (bvnot leaf_0)))
(let (($x22322 (= ?x10630 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22322))))
(check-sat)
(pop 1)
; lemma: node 2212 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x13765 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x35860 (bvadd (bvadd ?x13765 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x8972 (bvadd (bvadd ?x35860 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x7388 (bvadd ?x8972 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let (($x7157 (= (and (distinct ?x7388 ?x7388) true) false)))
(not $x7157)))))))
(check-sat)
(pop 1)
; lemma: node 3112 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x37823 (bvnot leaf_0)))
(let (($x18093 (= ?x37823 (bvadd (bvneg leaf_0) (_ bv63 6)))))
(not $x18093))))
(check-sat)
(pop 1)
; lemma: node 3999 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
(check-sat)
(pop 1)
; lemma: node 4597 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x10630 (bvnot leaf_0)))
(let (($x22322 (= ?x10630 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22322))))
(check-sat)
(pop 1)
; lemma: node 4851 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 5053 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 62))
(declare-fun leaf_1 () (_ BitVec 2))
(assert
 (let ((?x22332 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_1))))
(let (($x17406 (= (bvmul (_ bv11400714819323198485 64) (bvadd ?x22332 ((_ zero_extend 2) leaf_0))) (bvadd ?x22332 (bvmul (_ bv11400714819323198485 64) ((_ zero_extend 2) leaf_0))))))
(not $x17406))))
(check-sat)
(pop 1)
; lemma: node 5102 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x26966 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x26966)))
(check-sat)
(pop 1)
; lemma: node 5158 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8931 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x8931)))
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
 (let ((?x8545 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x3310 (bvadd (bvadd (bvadd ?x8545 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x6806 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x22162 (= ?x6806 (bvadd ?x3310 y7))))
(not $x22162))))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1199 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x1199)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x18822 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x18822)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13250 ((_ zero_extend 56) leaf_1)))
(let (($x18809 (bvult ?x13250 (_ bv256 64))))
(not $x18809))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x22687 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x22687)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x9989 ((_ zero_extend 56) leaf_2)))
(let (($x8483 (bvult ?x9989 (_ bv256 64))))
(not $x8483))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x22776 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x22776)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x36233 ((_ zero_extend 56) leaf_3)))
(let (($x2776 (bvult ?x36233 (_ bv256 64))))
(not $x2776))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x10986 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x10986)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x10264 ((_ zero_extend 56) leaf_4)))
(let (($x23831 (bvult ?x10264 (_ bv256 64))))
(not $x23831))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x21259 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x21259)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x8746 ((_ zero_extend 56) leaf_5)))
(let (($x106 (bvult ?x8746 (_ bv256 64))))
(not $x106))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x16931 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x16931)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x10244 ((_ zero_extend 56) leaf_6)))
(let (($x22731 (bvult ?x10244 (_ bv256 64))))
(not $x22731))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x93 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x93)))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x16972 ((_ zero_extend 56) leaf_7)))
(let (($x5121 (bvult ?x16972 (_ bv256 64))))
(not $x5121))))
(check-sat)
(pop 1)
; lemma: node 6197 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x12450 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x1902 (bvadd (bvadd ?x12450 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x15874 (bvadd (bvadd ?x1902 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x16972 ((_ zero_extend 56) leaf_7)))
(let ((?x24452 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x5774 (bvadd (bvadd ?x24452 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x20239 (bvadd (bvadd ?x5774 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x553 (= (bvadd (bvadd ?x20239 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x16972) (bvadd ?x15874 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))))))
(not $x553))))))))))
(check-sat)
(pop 1)
; lemma: node 6424 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 3))
(declare-fun leaf_14 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 2))
(declare-fun leaf_16 () (_ BitVec 2))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 3))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 1))
(assert
 (let ((?x36590 ((_ zero_extend 28) leaf_1)))
(let ((?x35669 (bvmul (_ bv134217728 32) ?x36590)))
(let ((?x23669 (bvadd (bvneg ((_ zero_extend 3) leaf_16)) (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_15)))))
(let ((?x1264 ((_ zero_extend 7) (bvadd (bvadd ?x23669 (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_14))) (_ bv19 5)))))
(let ((?x25934 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_12)) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_13)))))
(let ((?x35627 (bvadd (bvadd ?x25934 (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_11))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_10)))))
(let ((?x23680 (bvadd (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_9)) (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6)))))
(let ((?x8949 (bvadd (bvadd ?x23680 (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_8))) ((_ zero_extend 10) (bvadd (bvadd ?x35627 ?x1264) (_ bv2240 12))))))
(let ((?x29180 ((_ zero_extend 5) (bvadd (bvadd ?x8949 (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_7))) (_ bv2293760 22)))))
(let ((?x18159 (bvadd (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_2)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_4)))))
(let ((?x6249 (bvadd (bvadd (bvadd ?x18159 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_3))) ?x29180) (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_5)))))
(let ((?x1426 (bvadd (bvadd ((_ zero_extend 5) (bvadd ?x6249 (_ bv92274688 27))) ?x35669) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)))))
(let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x6408 (concat ?x10659 leaf_1 (bvadd leaf_2 (_ bv1 1)) leaf_3 (bvadd (bvneg leaf_4) (_ bv3 2)) leaf_5 (bvadd leaf_6 (_ bv1 1)) leaf_7 (bvadd (bvneg leaf_8) (_ bv3 2)) leaf_9 (bvadd leaf_10 (_ bv1 1)) leaf_11 (bvadd (bvneg leaf_12) (_ bv3 2)) leaf_13 (bvadd leaf_14 (_ bv1 1)) leaf_15 (bvadd (bvneg leaf_16) (_ bv3 2)))))
(let (($x35709 (= ?x6408 (bvadd ?x1426 (_ bv2147483648 32)))))
(not $x35709)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8139 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
(check-sat)
(pop 1)
; lemma: node 8229 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x892 (bvadd leaf_0 (_ bv8 64))))
(let ((?x5142 (bvadd (_ bv8 64) leaf_0)))
(let (($x12812 (= ?x5142 ?x892)))
(not $x12812)))))
(check-sat)
(pop 1)
; lemma: node 9622 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 9970 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x36652 (= (and (distinct ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_0)) true) false)))
(not $x36652)))
(check-sat)
(pop 1)
; lemma: node 10214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23695 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x23695)))
(check-sat)
(pop 1)
; lemma: node 10299 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 11334 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x10630 (bvnot leaf_0)))
(let (($x22322 (= ?x10630 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22322))))
(check-sat)
(pop 1)
; lemma: node 11359 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x23696 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x23696)))
(check-sat)
(pop 1)
; lemma: node 12960 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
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
 (let ((?x10209 (concat x0 x1)))
(let (($x8898 (= ?x10209 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x8898))))
(check-sat)
(pop 1)
; lemma: node 13554 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x18171 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x18171)))
(check-sat)
(pop 1)
; lemma: node 13554 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x1199 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x1199)))
(check-sat)
(pop 1)
; lemma: node 13554 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x11526 ((_ zero_extend 56) leaf_0)))
(let (($x12835 (bvult ?x11526 (_ bv256 64))))
(not $x12835))))
(check-sat)
(pop 1)
; lemma: node 13554 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x11526 ((_ zero_extend 56) leaf_0)))
(let (($x729 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x11526) ?x11526)))
(not $x729))))
(check-sat)
(pop 1)
; lemma: node 13984 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_0 () (_ BitVec 27))
(assert
 (let ((?x11868 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_2))))
(let ((?x36609 (bvadd (bvmul (_ bv2135587861 32) ((_ zero_extend 5) leaf_0)) (bvmul (_ bv2818572288 32) ((_ zero_extend 28) leaf_1)))))
(let ((?x37523 (bvadd (bvadd ((_ zero_extend 5) leaf_0) (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_1))) ?x11868)))
(let (($x36613 (= (bvmul (_ bv2135587861 32) (bvadd ?x37523 (_ bv2147483648 32))) (bvadd (bvadd ?x36609 ?x11868) (_ bv2147483648 32)))))
(not $x36613))))))
(check-sat)
(pop 1)
; lemma: node 14453 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x10630 (bvnot leaf_0)))
(let (($x22322 (= ?x10630 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22322))))
(check-sat)
(pop 1)
; lemma: node 16437 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x23696 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x23696)))
(check-sat)
(pop 1)
; lemma: node 16571 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14904 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv58 64)) (bvadd leaf_0 (_ bv3211322 64)))))
(not $x14904)))
(check-sat)
(pop 1)
; lemma: node 16631 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4033 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x4033)))
(check-sat)
(pop 1)
; lemma: node 16656 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x17925 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x17925)))
(check-sat)
(pop 1)
; lemma: node 16661 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
(check-sat)
(pop 1)
; lemma: node 18395 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 18462 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: node 20571 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x10630 (bvnot leaf_0)))
(let (($x22322 (= ?x10630 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x22322))))
(check-sat)
(pop 1)
; lemma: node 21209 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10659 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10650 (bvnot leaf_0)))
(let (($x10654 (= ?x10650 ?x10659)))
(not $x10654)))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x15887 (concat x0 x1)))
(let (($x1756 (= ?x15887 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x1756))))
(check-sat)
(pop 1)
; lemma: node 21687 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x6248 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x6248)))
(check-sat)
(pop 1)
; lemma: node 21687 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x21190 (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
(not $x21190)))
(check-sat)
(pop 1)
; lemma: node 21687 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x10726 ((_ zero_extend 32) leaf_1)))
(let (($x16255 (bvult ?x10726 (_ bv4294967296 64))))
(not $x16255))))
(check-sat)
(pop 1)
; lemma: node 21687 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x10726 ((_ zero_extend 32) leaf_1)))
(let ((?x14671 (bvadd ?x10726 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x35475 (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) (_ bv4294967296 64)) ?x10726) ?x14671)))
(not $x35475)))))
(check-sat)
(pop 1)
; lemma: node 23587 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
(check-sat)
(pop 1)
; lemma: node 30178 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10658 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x10658)))
(check-sat)
(pop 1)
; lemma: node 30212 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10886 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x10886)))
(check-sat)
(pop 1)
; lemma: node 35716 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12831 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x12831)))
(check-sat)
(pop 1)
; lemma: node 35747 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x625 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x625)))
(check-sat)
(pop 1)
; lemma: node 36045 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10842 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x10842)))
(check-sat)
(pop 1)
; lemma: node 37498 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x36614 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x17201 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x11292 (= ?x17201 ?x36614)))
(not $x11292)))))
(check-sat)
(pop 1)
