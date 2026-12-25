; drdoom normalisation lemmas for the certificate of original header_sum vs recovered header_sum (aarch64)
; 167 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e1574ed95fa52587d03d2fd9d712f8d8a156c97d21d10e9dbd64b95232be6124
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 838
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5796 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x5796)))
(check-sat)
(pop 1)
; lemma: mask of leaf 6820
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14668 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x14668)))
(check-sat)
(pop 1)
; lemma: node 48 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5794 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x5794)))
(check-sat)
(pop 1)
; lemma: node 53 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x9760 (bvadd leaf_0 (_ bv1 64))))
(let ((?x5795 (bvadd (_ bv1 64) leaf_0)))
(let (($x9761 (= ?x5795 ?x9760)))
(not $x9761)))))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x14670 (concat x0 x1)))
(let (($x9770 (= ?x14670 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x9770))))
(check-sat)
(pop 1)
; lemma: node 65 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 65 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 65 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 65 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: node 70 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 70 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 70 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 70 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: node 77 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 77 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 77 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 77 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: node 87 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 87 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 87 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 87 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: node 152 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9792 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x9792)))
(check-sat)
(pop 1)
; lemma: node 153 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x9957 (= (bvsub (bvadd leaf_0 (_ bv1 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv65540 64)))))
(not $x9957)))
(check-sat)
(pop 1)
; lemma: node 159 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9805 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x9805)))
(check-sat)
(pop 1)
; lemma: node 182 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9965 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x9965)))
(check-sat)
(pop 1)
; lemma: node 184 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9962 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x9962)))
(check-sat)
(pop 1)
; lemma: node 214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9801 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x9801)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x16694 (concat x0 x1 x2)))
(let (($x9984 (= ?x16694 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x9984))))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11548 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x11548)))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9981 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x9981)))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9986 (bvult (_ bv0 32) (_ bv2 32))))
(not $x9986)))
(check-sat)
(pop 1)
; lemma: node 289 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5223 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x1345 (= ?x5223 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x1345))))
(check-sat)
(pop 1)
; lemma: node 296 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5199 (bvadd (bvadd ((_ zero_extend 16) leaf_0) ((_ zero_extend 16) leaf_4)) (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3)))))
(let ((?x5204 (bvadd (bvadd ?x5199 (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2))) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1)))))
(let ((?x5212 ((_ zero_extend 16) leaf_4)))
(let ((?x1376 ((_ zero_extend 16) leaf_2)))
(let ((?x1336 ((_ zero_extend 16) leaf_1)))
(let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let ((?x5227 (bvadd ?x1340 ?x1336 ?x1376 (bvneg ((_ zero_extend 16) leaf_3)) ?x5212 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x1376) (bvmul (_ bv2 24) ?x1336))))
(let (($x1333 (= ?x5227 ?x5204)))
(not $x1333))))))))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x1380 (concat x0 x1 x2)))
(let (($x5165 (= ?x1380 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x5165))))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5167 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x5167)))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11539 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x11539)))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11537 (bvult (_ bv0 24) (_ bv8 24))))
(not $x11537)))
(check-sat)
(pop 1)
; lemma: node 299 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9799 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x9785 (= ?x9799 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x9785))))
(check-sat)
(pop 1)
; lemma: node 302 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14527 (= (bvmul (_ bv16777215 24) ((_ zero_extend 16) leaf_0)) (bvneg ((_ zero_extend 16) leaf_0)))))
(not $x14527)))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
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
 (let ((?x11559 (concat x0 x1)))
(let (($x11530 (= ?x11559 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x11530))))
(check-sat)
(pop 1)
; lemma: node 306 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 306 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 306 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 306 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9996 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1340) ?x1340)))
(not $x9996))))
(check-sat)
(pop 1)
; lemma: node 307 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 310 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 316 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 322 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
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
 (let ((?x1394 (concat x0 x1)))
(let (($x11512 (= ?x1394 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x11512))))
(check-sat)
(pop 1)
; lemma: node 323 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 323 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 323 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x14937 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x14937)))
(check-sat)
(pop 1)
; lemma: node 323 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let ((?x7464 (bvmul (_ bv65536 24) ?x1340)))
(let (($x7456 (= (bvadd (bvmul ?x1340 (_ bv65536 24)) (_ bv0 24)) ?x7464)))
(not $x7456)))))
(check-sat)
(pop 1)
; lemma: node 337 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x14675 (bvmul (_ bv3 32) ?x1371)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x9859 (bvmul (_ bv5 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x9855 (bvmul (_ bv7 32) ?x9844)))
(let ((?x7441 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_4)) ?x9855) ?x9859)))
(let ((?x7447 (bvadd ?x7441 ?x14675)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x9846 (bvadd ?x6787 ?x1371 ?x9836 (bvneg ?x9844) ?x9850 (bvmul (_ bv8 32) ?x9844) (bvmul (_ bv4 32) ?x9836) (bvmul (_ bv2 32) ?x1371))))
(let (($x14677 (= ?x9846 ?x7447)))
(not $x14677))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 5 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x7446 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x7446)))
(check-sat)
(pop 1)
; lemma: node 339 (extract, rule 5) bound 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x14675 (bvmul (_ bv3 32) ?x1371)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x9859 (bvmul (_ bv5 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x9855 (bvmul (_ bv7 32) ?x9844)))
(let ((?x7441 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_4)) ?x9855) ?x9859)))
(let ((?x7447 (bvadd ?x7441 ?x14675)))
(let (($x9806 (bvult ?x7447 (_ bv16777216 32))))
(not $x9806)))))))))))
(check-sat)
(pop 1)
; lemma: node 340 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 355 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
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
 (let ((?x7459 (concat x0 x1 x2)))
(let (($x6900 (= ?x7459 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x6900))))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11511 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x11511)))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11562 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x11562)))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11564 (bvult (_ bv0 24) (_ bv4 24))))
(not $x11564)))
(check-sat)
(pop 1)
; lemma: node 356 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6762 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x6766 (= ?x6762 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x6766))))
(check-sat)
(pop 1)
; lemma: node 358 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x3700 (bvmul (_ bv3 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x3698 (bvmul (_ bv5 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x3696 (bvmul (_ bv7 32) ?x9850)))
(let ((?x3706 ((_ zero_extend 24) leaf_6)))
(let ((?x3704 (bvmul (_ bv256 32) ?x3706)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x3692 (bvadd ?x1371 ?x3694)))
(let ((?x5194 (bvadd (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3704) ?x3696) ?x3698) ?x3700) ?x3702)))
(let (($x5196 (= (bvadd (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3696) ?x3698) ?x3700) ?x3702) ?x3704) ?x5194)))
(not $x5196)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 363 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let ((?x7464 (bvmul (_ bv65536 24) ?x1340)))
(let ((?x9867 (bvadd (bvadd ((_ zero_extend 16) leaf_1) ((_ zero_extend 16) leaf_5)) (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4)))))
(let ((?x12614 (bvadd (bvadd ?x9867 (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3))) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x12625 (bvadd ?x12614 ?x7464)))
(let (($x5907 (= (bvor ?x7464 ?x12614) ?x12625)))
(not $x5907))))))))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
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
 (let ((?x12654 (concat x0 x1)))
(let (($x12657 (= ?x12654 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x12657))))
(check-sat)
(pop 1)
; lemma: node 365 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x193 ((_ extract 7 0) (_ bv0 32))))
(let (($x6779 (= (_ bv0 8) ?x193)))
(not $x6779))))
(check-sat)
(pop 1)
; lemma: node 365 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x3700 (bvmul (_ bv3 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x3698 (bvmul (_ bv5 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x3696 (bvmul (_ bv7 32) ?x9850)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x3692 (bvadd ?x1371 ?x3694)))
(let ((?x5182 (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3696) ?x3698) ?x3700) ?x3702)))
(let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let ((?x7464 (bvmul (_ bv65536 24) ?x1340)))
(let ((?x9867 (bvadd (bvadd ((_ zero_extend 16) leaf_1) ((_ zero_extend 16) leaf_5)) (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4)))))
(let ((?x12614 (bvadd (bvadd ?x9867 (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3))) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x12625 (bvadd ?x12614 ?x7464)))
(let (($x9784 (= ?x12625 ((_ extract 23 0) ?x5182))))
(not $x9784))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 365 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x3700 (bvmul (_ bv3 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x3698 (bvmul (_ bv5 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x3696 (bvmul (_ bv7 32) ?x9850)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x3692 (bvadd ?x1371 ?x3694)))
(let ((?x5182 (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3696) ?x3698) ?x3700) ?x3702)))
(let (($x9809 (bvult ?x5182 (_ bv16777216 32))))
(not $x9809)))))))))))))))
(check-sat)
(pop 1)
; lemma: node 365 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x3700 (bvmul (_ bv3 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x3698 (bvmul (_ bv5 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x3696 (bvmul (_ bv7 32) ?x9850)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x3692 (bvadd ?x1371 ?x3694)))
(let ((?x5182 (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3696) ?x3698) ?x3700) ?x3702)))
(let (($x14940 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x5182) ?x5182)))
(not $x14940)))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 8 (concat)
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
 (let ((?x9796 (concat x0 x1 x2)))
(let (($x14532 (= ?x9796 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x14532))))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x14534 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x14534)))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x14590 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x14590)))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8456 (bvult (_ bv0 24) (_ bv2 24))))
(not $x8456)))
(check-sat)
(pop 1)
; lemma: node 370 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x3763 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x3764 (= ?x3763 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x3764))))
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
 (let ((?x3772 (concat x0 x1 x2)))
(let (($x13755 (= ?x3772 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x13755))))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x15820 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x15820)))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) link 2
(push 1)
; benchmark generated from python API
(assert
 (let ((?x193 ((_ extract 7 0) (_ bv0 32))))
(let (($x6779 (= (_ bv0 8) ?x193)))
(not $x6779))))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x3781 (bvult (_ bv0 32) (_ bv256 32))))
(not $x3781)))
(check-sat)
(pop 1)
; lemma: node 391 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6827 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x13583 (= ?x6827 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x13583))))
(check-sat)
(pop 1)
; lemma: node 399 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5495 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5479 (bvadd (bvadd ?x5495 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x15841 (bvadd (bvadd ?x5479 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x5477 (= (and (distinct ?x15841 ?x15841) true) false)))
(not $x5477))))))
(check-sat)
(pop 1)
; lemma: node 403 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 419 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 419 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 419 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 419 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9996 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1340) ?x1340)))
(not $x9996))))
(check-sat)
(pop 1)
; lemma: node 425 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 425 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 425 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 425 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9996 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1340) ?x1340)))
(not $x9996))))
(check-sat)
(pop 1)
; lemma: node 432 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 432 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 432 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 432 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9996 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1340) ?x1340)))
(not $x9996))))
(check-sat)
(pop 1)
; lemma: node 435 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11508 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x11508)))
(check-sat)
(pop 1)
; lemma: node 435 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9791 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x9791)))
(check-sat)
(pop 1)
; lemma: node 435 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9983 (bvult ?x1340 (_ bv256 24))))
(not $x9983))))
(check-sat)
(pop 1)
; lemma: node 435 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1340 ((_ zero_extend 16) leaf_0)))
(let (($x9996 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1340) ?x1340)))
(not $x9996))))
(check-sat)
(pop 1)
; lemma: rule 10 (concat)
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
 (let ((?x9812 (concat x0 x1 x2)))
(let (($x2340 (= ?x9812 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x2340))))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x2412 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x2412)))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x15597 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x15597)))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x2439 (bvult (_ bv0 32) (_ bv4 32))))
(not $x2439)))
(check-sat)
(pop 1)
; lemma: node 463 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x15948 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x5431 (= ?x15948 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x5431))))
(check-sat)
(pop 1)
; lemma: rule 11 (concat)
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
 (let ((?x16016 (concat x0 x1 x2)))
(let (($x15600 (= ?x16016 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x15600))))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12572 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x12572)))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12565 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x12565)))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12566 (bvult (_ bv0 32) (_ bv8 32))))
(not $x12566)))
(check-sat)
(pop 1)
; lemma: node 479 (concat, rule 11) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2556 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x2610 (= ?x2556 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x2610))))
(check-sat)
(pop 1)
; lemma: node 540 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 544 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 584 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 586 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 608 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 610 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 628 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x15995 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x15995)))
(check-sat)
(pop 1)
; lemma: node 849 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 904 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 997 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 997 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 997 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 997 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: rule 12 (concat)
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
 (let ((?x12518 (concat x0 x1)))
(let (($x15950 (= ?x12518 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x15950))))
(check-sat)
(pop 1)
; lemma: node 1035 (concat, rule 12) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12511 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x12511)))
(check-sat)
(pop 1)
; lemma: node 1035 (concat, rule 12) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x12489 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x12468 (bvadd (bvadd ?x12489 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3845 (bvadd (bvadd ?x12468 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x3700 (bvmul (_ bv3 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x3698 (bvmul (_ bv5 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x3696 (bvmul (_ bv7 32) ?x9850)))
(let ((?x3706 ((_ zero_extend 24) leaf_6)))
(let ((?x3704 (bvmul (_ bv256 32) ?x3706)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x3692 (bvadd ?x1371 ?x3694)))
(let ((?x5194 (bvadd (bvadd (bvadd (bvadd (bvadd ?x3692 ?x3704) ?x3696) ?x3698) ?x3700) ?x3702)))
(let (($x12476 (= ?x5194 ((_ extract 31 0) ?x3845))))
(not $x12476))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 1035 (concat, rule 12) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x12489 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x12468 (bvadd (bvadd ?x12489 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3845 (bvadd (bvadd ?x12468 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x15859 (bvult ?x3845 (_ bv4294967296 64))))
(not $x15859))))))
(check-sat)
(pop 1)
; lemma: node 1035 (concat, rule 12) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x12489 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x12468 (bvadd (bvadd ?x12489 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3845 (bvadd (bvadd ?x12468 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x4403 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x3845) ?x3845)))
(not $x4403))))))
(check-sat)
(pop 1)
; lemma: node 1109 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x12462 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x12548 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x12459 (= ?x12548 ?x12462)))
(not $x12459)))))
(check-sat)
(pop 1)
; lemma: rule 13 (concat)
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
 (let ((?x15863 (concat x0 x1 x2)))
(let (($x13346 (= ?x15863 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x13346))))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x193 ((_ extract 7 0) (_ bv0 32))))
(let (($x6779 (= (_ bv0 8) ?x193)))
(not $x6779))))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x15820 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x15820)))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x13338 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x13338)))
(check-sat)
(pop 1)
; lemma: node 1123 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let ((?x3702 (bvmul (_ bv65536 32) ?x6787)))
(let (($x16114 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x6787 (_ bv65536 32))) (_ bv0 32)) ?x3702)))
(not $x16114)))))
(check-sat)
(pop 1)
; lemma: node 1193 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x3706 ((_ zero_extend 24) leaf_6)))
(let ((?x4596 (bvmul (_ bv65536 32) ?x3706)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x14675 (bvmul (_ bv3 32) ?x1371)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x9859 (bvmul (_ bv5 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x9855 (bvmul (_ bv7 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x15873 (bvmul (_ bv256 32) ?x9850)))
(let ((?x15871 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_5)) ?x15873) ?x9855)))
(let ((?x16094 (bvadd (bvadd (bvadd ?x15871 ?x9859) ?x14675) ?x4596)))
(let ((?x3694 ((_ zero_extend 24) leaf_5)))
(let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x16097 (= (bvadd ?x6787 ?x14675 ?x9859 ?x9855 ?x15873 ?x3694 ?x4596) ?x16094)))
(not $x16097)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 1202 (concat, rule 12) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12511 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x12511)))
(check-sat)
(pop 1)
; lemma: node 1202 (concat, rule 12) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5495 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5479 (bvadd (bvadd ?x5495 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x15841 (bvadd (bvadd ?x5479 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x3706 ((_ zero_extend 24) leaf_6)))
(let ((?x4596 (bvmul (_ bv65536 32) ?x3706)))
(let ((?x1371 ((_ zero_extend 24) leaf_1)))
(let ((?x14675 (bvmul (_ bv3 32) ?x1371)))
(let ((?x9836 ((_ zero_extend 24) leaf_2)))
(let ((?x9859 (bvmul (_ bv5 32) ?x9836)))
(let ((?x9844 ((_ zero_extend 24) leaf_3)))
(let ((?x9855 (bvmul (_ bv7 32) ?x9844)))
(let ((?x9850 ((_ zero_extend 24) leaf_4)))
(let ((?x15873 (bvmul (_ bv256 32) ?x9850)))
(let ((?x15871 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_5)) ?x15873) ?x9855)))
(let ((?x16094 (bvadd (bvadd (bvadd ?x15871 ?x9859) ?x14675) ?x4596)))
(let (($x15956 (= ?x16094 ((_ extract 31 0) ?x15841))))
(not $x15956))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 1202 (concat, rule 12) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5495 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5479 (bvadd (bvadd ?x5495 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x15841 (bvadd (bvadd ?x5479 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x16115 (bvult ?x15841 (_ bv4294967296 64))))
(not $x16115))))))
(check-sat)
(pop 1)
; lemma: node 1202 (concat, rule 12) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5495 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5479 (bvadd (bvadd ?x5495 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x15841 (bvadd (bvadd ?x5479 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x5433 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x15841) ?x15841)))
(not $x5433))))))
(check-sat)
(pop 1)
; lemma: node 1216 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6034 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv76 64)) (bvadd leaf_0 (_ bv1114188 64)))))
(not $x6034)))
(check-sat)
(pop 1)
; lemma: node 1228 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11544 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x11544)))
(check-sat)
(pop 1)
; lemma: node 1243 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9778 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x9778)))
(check-sat)
(pop 1)
; lemma: node 1243 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9944 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x9944)))
(check-sat)
(pop 1)
; lemma: node 1243 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9945 (bvult ?x6787 (_ bv256 32))))
(not $x9945))))
(check-sat)
(pop 1)
; lemma: node 1243 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6787 ((_ zero_extend 24) leaf_0)))
(let (($x9813 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x6787) ?x6787)))
(not $x9813))))
(check-sat)
(pop 1)
; lemma: node 1245 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4294 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x4294)))
(check-sat)
(pop 1)
; lemma: node 1358 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 1359 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 1360 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 1361 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 1362 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 1363 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14673 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14673)))
(check-sat)
(pop 1)
; lemma: node 6786 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x4411 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x4411)))
(check-sat)
(pop 1)
