; drdoom normalisation lemmas for the certificate of original str_len vs recovered str_len (x86_64)
; 125 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 872
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9293 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x9293)))
(check-sat)
(pop 1)
; lemma: node 76 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8958 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x8958)))
(check-sat)
(pop 1)
; lemma: node 85 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9020 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x9020)))
(check-sat)
(pop 1)
; lemma: node 457 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8773 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x8773)))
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
 (let ((?x6860 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x7684 (bvadd (bvadd (bvadd ?x6860 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x7901 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x7888 (= ?x7901 (bvadd ?x7684 y7))))
(not $x7888))))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x8456 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x8456)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x7095 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x7095)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x8044 ((_ zero_extend 56) leaf_1)))
(let (($x8970 (bvult ?x8044 (_ bv256 64))))
(not $x8970))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x7617 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x7617)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x6809 ((_ zero_extend 56) leaf_2)))
(let (($x7827 (bvult ?x6809 (_ bv256 64))))
(not $x7827))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x8861 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x8861)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x6855 ((_ zero_extend 56) leaf_3)))
(let (($x7235 (bvult ?x6855 (_ bv256 64))))
(not $x7235))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x9449 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x9449)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x8779 ((_ zero_extend 56) leaf_4)))
(let (($x9062 (bvult ?x8779 (_ bv256 64))))
(not $x9062))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x6198 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x6198)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x9008 ((_ zero_extend 56) leaf_5)))
(let (($x9412 (bvult ?x9008 (_ bv256 64))))
(not $x9412))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x9153 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x9153)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x8746 ((_ zero_extend 56) leaf_6)))
(let (($x7862 (bvult ?x8746 (_ bv256 64))))
(not $x7862))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x8810 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x8810)))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x7438 ((_ zero_extend 56) leaf_7)))
(let (($x8884 (bvult ?x7438 (_ bv256 64))))
(not $x8884))))
(check-sat)
(pop 1)
; lemma: node 490 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x7538 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x9115 (bvadd (bvadd ?x7538 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x9319 (bvadd (bvadd ?x9115 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x7438 ((_ zero_extend 56) leaf_7)))
(let ((?x7939 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x8128 (bvadd (bvadd ?x7939 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x9129 (bvadd (bvadd ?x8128 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x9024 (= (bvadd (bvadd ?x9129 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x7438) (bvadd ?x9319 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))))))
(not $x9024))))))))))
(check-sat)
(pop 1)
; lemma: node 538 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9216 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x9216)))
(check-sat)
(pop 1)
; lemma: node 571 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9513 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x9513)))
(check-sat)
(pop 1)
; lemma: node 618 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8631 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x8631)))
(check-sat)
(pop 1)
; lemma: node 710 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8372 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x8372)))
(check-sat)
(pop 1)
; lemma: node 713 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8442 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x8442)))
(check-sat)
(pop 1)
; lemma: node 827 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x7938 (bvadd leaf_0 (_ bv8 64))))
(let ((?x9112 (bvadd (_ bv8 64) leaf_0)))
(let (($x9125 (= ?x9112 ?x7938)))
(not $x9125)))))
(check-sat)
(pop 1)
; lemma: node 1060 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9020 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x9020)))
(check-sat)
(pop 1)
; lemma: node 6240 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8958 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x8958)))
(check-sat)
(pop 1)
; lemma: node 6245 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6245 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x7683 (= $x6245 true)))
(not $x7683))))
(check-sat)
(pop 1)
; lemma: node 6272 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6272 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x8303 (= $x6272 true)))
(not $x8303))))
(check-sat)
(pop 1)
; lemma: node 6324 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6324 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x8676 (= $x6324 true)))
(not $x8676))))
(check-sat)
(pop 1)
; lemma: node 6334 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8372 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x8372)))
(check-sat)
(pop 1)
; lemma: node 6342 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9513 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x9513)))
(check-sat)
(pop 1)
; lemma: node 6350 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 6361 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7999 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x7999)))
(check-sat)
(pop 1)
; lemma: node 6378 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6378 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x9481 (= $x6378 true)))
(not $x9481))))
(check-sat)
(pop 1)
; lemma: node 6413 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 6452 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8442 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x8442)))
(check-sat)
(pop 1)
; lemma: node 6461 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9216 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x9216)))
(check-sat)
(pop 1)
; lemma: node 6469 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6469 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x7881 (= $x6469 true)))
(not $x7881))))
(check-sat)
(pop 1)
; lemma: node 6545 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6545 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x7037 (= $x6545 true)))
(not $x7037))))
(check-sat)
(pop 1)
; lemma: node 6621 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6621 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x8342 (= $x6621 false)))
(not $x8342))))
(check-sat)
(pop 1)
; lemma: node 6652 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6652 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x8570 (= $x6652 true)))
(not $x8570))))
(check-sat)
(pop 1)
; lemma: node 6657 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6657 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x7308 (= $x6657 false)))
(not $x7308))))
(check-sat)
(pop 1)
; lemma: node 6660 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6660 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x8014 (= $x6660 true)))
(not $x8014))))
(check-sat)
(pop 1)
; lemma: node 6661 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6661 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x7991 (= $x6661 true)))
(not $x7991))))
(check-sat)
(pop 1)
; lemma: node 6664 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6664 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x8244 (= $x6664 true)))
(not $x8244))))
(check-sat)
(pop 1)
; lemma: node 6674 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6674 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x6948 (= $x6674 true)))
(not $x6948))))
(check-sat)
(pop 1)
; lemma: node 6694 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6694 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x8516 (= $x6694 true)))
(not $x8516))))
(check-sat)
(pop 1)
; lemma: node 6710 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6710 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x7229 (= $x6710 true)))
(not $x7229))))
(check-sat)
(pop 1)
; lemma: node 6725 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6725 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x7745 (= $x6725 true)))
(not $x7745))))
(check-sat)
(pop 1)
; lemma: node 6728 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 6749 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6749 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x9150 (= $x6749 true)))
(not $x9150))))
(check-sat)
(pop 1)
; lemma: node 6785 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6785 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x9080 (= $x6785 true)))
(not $x9080))))
(check-sat)
(pop 1)
; lemma: node 6797 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6797 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x8420 (= $x6797 true)))
(not $x8420))))
(check-sat)
(pop 1)
; lemma: node 6812 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 6833 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6833 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x9526 (= $x6833 true)))
(not $x9526))))
(check-sat)
(pop 1)
; lemma: node 6853 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6853 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x8287 (= $x6853 true)))
(not $x8287))))
(check-sat)
(pop 1)
; lemma: node 6867 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 6881 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6881 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x7630 (= $x6881 false)))
(not $x7630))))
(check-sat)
(pop 1)
; lemma: node 6889 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6889 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x9152 (= $x6889 true)))
(not $x9152))))
(check-sat)
(pop 1)
; lemma: node 6896 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6896 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x7731 (= $x6896 true)))
(not $x7731))))
(check-sat)
(pop 1)
; lemma: node 6899 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6899 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x8400 (= $x6899 true)))
(not $x8400))))
(check-sat)
(pop 1)
; lemma: node 6905 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6905 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x7681 (= $x6905 true)))
(not $x7681))))
(check-sat)
(pop 1)
; lemma: node 6922 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6922 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x8492 (= $x6922 true)))
(not $x8492))))
(check-sat)
(pop 1)
; lemma: node 6927 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6927 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x7998 (= $x6927 true)))
(not $x7998))))
(check-sat)
(pop 1)
; lemma: node 6953 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6953 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x7717 (= $x6953 false)))
(not $x7717))))
(check-sat)
(pop 1)
; lemma: node 6975 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6975 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x8778 (= $x6975 true)))
(not $x8778))))
(check-sat)
(pop 1)
; lemma: node 6984 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6984 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x6323 (= $x6984 true)))
(not $x6323))))
(check-sat)
(pop 1)
; lemma: node 7009 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7009 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x8666 (= $x7009 true)))
(not $x8666))))
(check-sat)
(pop 1)
; lemma: node 7014 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7014 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x8809 (= $x7014 true)))
(not $x8809))))
(check-sat)
(pop 1)
; lemma: node 7030 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7030 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x8422 (= $x7030 true)))
(not $x8422))))
(check-sat)
(pop 1)
; lemma: node 7033 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7033 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x8012 (= $x7033 true)))
(not $x8012))))
(check-sat)
(pop 1)
; lemma: node 7056 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7056 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x7968 (= $x7056 true)))
(not $x7968))))
(check-sat)
(pop 1)
; lemma: node 7104 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 7110 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7110 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x8665 (= $x7110 true)))
(not $x8665))))
(check-sat)
(pop 1)
; lemma: node 7111 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7111 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x8277 (= $x7111 true)))
(not $x8277))))
(check-sat)
(pop 1)
; lemma: node 7119 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7119 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x9072 (= $x7119 true)))
(not $x9072))))
(check-sat)
(pop 1)
; lemma: node 7122 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x7938 (bvadd leaf_0 (_ bv8 64))))
(let ((?x9112 (bvadd (_ bv8 64) leaf_0)))
(let (($x9125 (= ?x9112 ?x7938)))
(not $x9125)))))
(check-sat)
(pop 1)
; lemma: node 7128 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7128 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x8716 (= $x7128 true)))
(not $x8716))))
(check-sat)
(pop 1)
; lemma: node 7139 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7139 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x8946 (= $x7139 false)))
(not $x8946))))
(check-sat)
(pop 1)
; lemma: node 7143 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7143 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x8677 (= $x7143 true)))
(not $x8677))))
(check-sat)
(pop 1)
; lemma: node 7164 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7164 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x9022 (= $x7164 true)))
(not $x9022))))
(check-sat)
(pop 1)
; lemma: node 7165 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8631 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x8631)))
(check-sat)
(pop 1)
; lemma: node 7169 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7169 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x8749 (= $x7169 true)))
(not $x8749))))
(check-sat)
(pop 1)
; lemma: node 7189 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7189 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x9185 (= $x7189 true)))
(not $x9185))))
(check-sat)
(pop 1)
; lemma: node 7197 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7197 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x8094 (= $x7197 true)))
(not $x8094))))
(check-sat)
(pop 1)
; lemma: node 7204 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7204 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x9032 (= $x7204 true)))
(not $x9032))))
(check-sat)
(pop 1)
; lemma: node 7205 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7205 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x8660 (= $x7205 true)))
(not $x8660))))
(check-sat)
(pop 1)
; lemma: node 7224 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7224 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x8300 (= $x7224 true)))
(not $x8300))))
(check-sat)
(pop 1)
; lemma: node 7232 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7232 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x8658 (= $x7232 false)))
(not $x8658))))
(check-sat)
(pop 1)
; lemma: node 7236 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7236 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x8462 (= $x7236 true)))
(not $x8462))))
(check-sat)
(pop 1)
; lemma: node 7247 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7247 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x8451 (= $x7247 true)))
(not $x8451))))
(check-sat)
(pop 1)
; lemma: node 7267 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7267 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x8630 (= $x7267 true)))
(not $x8630))))
(check-sat)
(pop 1)
; lemma: node 7276 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x8262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8262)))
(check-sat)
(pop 1)
; lemma: node 7284 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7284 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x9104 (= $x7284 true)))
(not $x9104))))
(check-sat)
(pop 1)
; lemma: node 7295 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7295 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x7422 (= $x7295 true)))
(not $x7422))))
(check-sat)
(pop 1)
; lemma: node 7325 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x8850 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x9105 (bvadd (bvadd ?x8850 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x7860 (bvadd (bvadd ?x9105 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x8460 (bvadd ?x7860 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let (($x8463 (= (and (distinct ?x8460 ?x8460) true) false)))
(not $x8463)))))))
(check-sat)
(pop 1)
; lemma: node 7335 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7335 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x8546 (= $x7335 true)))
(not $x8546))))
(check-sat)
(pop 1)
; lemma: node 7339 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7339 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x7742 (= $x7339 true)))
(not $x7742))))
(check-sat)
(pop 1)
; lemma: node 7340 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7340 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x8165 (= $x7340 true)))
(not $x8165))))
(check-sat)
(pop 1)
; lemma: node 7349 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7349 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x7817 (= $x7349 true)))
(not $x7817))))
(check-sat)
(pop 1)
; lemma: node 7357 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7357 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x9577 (= $x7357 true)))
(not $x9577))))
(check-sat)
(pop 1)
; lemma: node 7361 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7361 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x8969 (= $x7361 true)))
(not $x8969))))
(check-sat)
(pop 1)
; lemma: node 7371 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7371 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x8434 (= $x7371 true)))
(not $x8434))))
(check-sat)
(pop 1)
; lemma: node 7419 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7419 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x8999 (= $x7419 true)))
(not $x8999))))
(check-sat)
(pop 1)
; lemma: node 7423 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7423 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x8237 (= $x7423 false)))
(not $x8237))))
(check-sat)
(pop 1)
; lemma: node 7451 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7451 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x7873 (= $x7451 false)))
(not $x7873))))
(check-sat)
(pop 1)
; lemma: node 7461 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7461 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x8181 (= $x7461 true)))
(not $x8181))))
(check-sat)
(pop 1)
; lemma: node 7483 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7483 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x8328 (= $x7483 true)))
(not $x8328))))
(check-sat)
(pop 1)
; lemma: node 7485 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7485 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x9086 (= $x7485 true)))
(not $x9086))))
(check-sat)
(pop 1)
; lemma: node 7511 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7511 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x8735 (= $x7511 true)))
(not $x8735))))
(check-sat)
(pop 1)
; lemma: node 7526 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7526 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x8247 (= $x7526 true)))
(not $x8247))))
(check-sat)
(pop 1)
; lemma: node 7558 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7558 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x8058 (= $x7558 true)))
(not $x8058))))
(check-sat)
(pop 1)
; lemma: node 7561 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7561 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x7076 (= $x7561 true)))
(not $x7076))))
(check-sat)
(pop 1)
; lemma: node 7565 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7565 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x7826 (= $x7565 true)))
(not $x7826))))
(check-sat)
(pop 1)
; lemma: node 7587 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7587 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x6790 (= $x7587 true)))
(not $x6790))))
(check-sat)
(pop 1)
; lemma: node 7594 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7594 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x7390 (= $x7594 true)))
(not $x7390))))
(check-sat)
(pop 1)
; lemma: node 7608 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7608 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x8412 (= $x7608 true)))
(not $x8412))))
(check-sat)
(pop 1)
; lemma: node 7678 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7678 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x7242 (= $x7678 true)))
(not $x7242))))
(check-sat)
(pop 1)
; lemma: node 7738 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7738 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x8076 (= $x7738 true)))
(not $x8076))))
(check-sat)
(pop 1)
; lemma: node 7766 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7766 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x8261 (= $x7766 true)))
(not $x8261))))
(check-sat)
(pop 1)
; lemma: node 7819 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7819 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x8639 (= $x7819 true)))
(not $x8639))))
(check-sat)
(pop 1)
; lemma: node 7930 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7930 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x7133 (= $x7930 false)))
(not $x7133))))
(check-sat)
(pop 1)
