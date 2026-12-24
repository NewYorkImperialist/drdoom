; drdoom normalisation lemmas for the certificate of original header_sum vs recovered header_sum (aarch64)
; 164 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e1574ed95fa52587d03d2fd9d712f8d8a156c97d21d10e9dbd64b95232be6124
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 960
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x850 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x850)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x6375 (concat x0 x1)))
(let (($x3092 (= ?x6375 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x3092))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x6343 (= (_ bv0 8) ?x989)))
(not $x6343))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x242 (bvadd ?x241 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd (bvadd ?x242 ?x252) ?x251)))
(let ((?x236 ((_ zero_extend 16) leaf_0)))
(let ((?x237 (bvmul (_ bv65536 24) ?x236)))
(let ((?x1361 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3)))))
(let ((?x1365 (bvadd (bvadd ?x1361 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4))) ((_ zero_extend 16) leaf_5))))
(let ((?x1367 (bvadd ?x1365 ?x237)))
(let (($x1369 (= ?x1367 ((_ extract 23 0) ?x233))))
(not $x1369))))))))))))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x242 (bvadd ?x241 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd (bvadd ?x242 ?x252) ?x251)))
(let (($x1371 (bvult ?x233 (_ bv16777216 32))))
(not $x1371)))))))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x242 (bvadd ?x241 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd (bvadd ?x242 ?x252) ?x251)))
(let (($x1375 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x233) ?x233)))
(not $x1375)))))))))
(check-sat)
(pop 1)
; lemma: node 16 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let ((?x237 (bvmul (_ bv65536 24) ?x236)))
(let ((?x1361 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_3)))))
(let ((?x1365 (bvadd (bvadd ?x1361 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4))) ((_ zero_extend 16) leaf_5))))
(let ((?x1367 (bvadd ?x1365 ?x237)))
(let (($x1379 (= (bvor ?x237 ?x1365) ?x1367)))
(not $x1379))))))))
(check-sat)
(pop 1)
; lemma: node 17 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x231 ((_ zero_extend 16) leaf_4)))
(let ((?x6055 (bvadd (bvadd ((_ zero_extend 16) leaf_0) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x1353 ((_ zero_extend 16) leaf_2)))
(let ((?x1357 ((_ zero_extend 16) leaf_1)))
(let ((?x236 ((_ zero_extend 16) leaf_0)))
(let ((?x8484 (bvadd ?x236 ?x1357 ?x1353 (bvneg ((_ zero_extend 16) leaf_3)) ?x231 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x1353) (bvmul (_ bv2 24) ?x1357))))
(let (($x13170 (= ?x8484 (bvadd (bvadd ?x6055 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3))) ?x231))))
(not $x13170)))))))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x5911 (concat x0 x1 x2)))
(let (($x9702 (= ?x5911 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x9702))))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5839 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x5839)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9664 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x9664)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x5794 (bvult (_ bv0 24) (_ bv2 24))))
(not $x5794)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x12719 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x12720 (= ?x12719 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x12720))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x12722 (concat x0 x1 x2)))
(let (($x12728 (= ?x12722 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x12728))))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12724 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x12724)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12729 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x12729)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12730 (bvult (_ bv0 24) (_ bv4 24))))
(not $x12730)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9632 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x9619 (= ?x9632 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x9619))))
(check-sat)
(pop 1)
; lemma: node 31 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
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
 (let ((?x13159 (concat x0 x1 x2)))
(let (($x13099 (= ?x13159 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x13099))))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9620 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x9620)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x13098 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x13098)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x13109 (bvult (_ bv0 24) (_ bv8 24))))
(not $x13109)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x12738 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x12715 (= ?x12738 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x12715))))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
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
 (let ((?x13111 (concat x0 x1)))
(let (($x5326 (= ?x13111 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x5326))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x842 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x236) ?x236)))
(not $x842))))
(check-sat)
(pop 1)
; lemma: node 39 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x841 (= (bvmul (_ bv16777215 24) ((_ zero_extend 16) leaf_0)) (bvneg ((_ zero_extend 16) leaf_0)))))
(not $x841)))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x842 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x236) ?x236)))
(not $x842))))
(check-sat)
(pop 1)
; lemma: node 363 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 365 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 366 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 379 (distinct)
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x3751 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x11504 (bvadd (bvadd ?x3751 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5507 (bvadd (bvadd ?x11504 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x9801 (= (and (distinct ?x5507 ?x5507) true) false)))
(not $x9801)))))))
(check-sat)
(pop 1)
; lemma: node 380 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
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
 (let ((?x12736 (concat x0 x1 x2)))
(let (($x9802 (= ?x12736 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x9802))))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11511 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x11511)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x3759 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x3759)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x3760 (bvult (_ bv0 32) (_ bv2 32))))
(not $x3760)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5910 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x11767 (= ?x5910 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x11767))))
(check-sat)
(pop 1)
; lemma: node 413 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 415 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 457 (bvadd)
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
 (let ((?x9743 ((_ zero_extend 24) leaf_6)))
(let ((?x11771 (bvmul (_ bv65536 32) ?x9743)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x253 ((_ zero_extend 24) leaf_4)))
(let ((?x5919 (bvmul (_ bv256 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_3)))
(let ((?x5927 (bvmul (_ bv7 32) ?x245)))
(let ((?x247 ((_ zero_extend 24) leaf_2)))
(let ((?x6155 (bvmul (_ bv5 32) ?x247)))
(let ((?x5926 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x6155)))
(let ((?x11770 (bvadd ?x5926 ?x5927)))
(let ((?x9757 (bvadd (bvadd (bvadd ?x11770 ?x5919) ?x252) ?x11771)))
(let ((?x239 ((_ zero_extend 24) leaf_1)))
(let ((?x9474 (bvmul (_ bv3 32) ?x239)))
(let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x1999 (= (bvadd ?x250 ?x9474 ?x6155 ?x5927 ?x5919 ?x252 ?x11771) ?x9757)))
(not $x1999))))))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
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
 (let ((?x4111 (concat x0 x1)))
(let (($x9770 (= ?x4111 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x9770))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x8515 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x8515)))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) link 1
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x3751 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x11504 (bvadd (bvadd ?x3751 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5507 (bvadd (bvadd ?x11504 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x9743 ((_ zero_extend 24) leaf_6)))
(let ((?x11771 (bvmul (_ bv65536 32) ?x9743)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x253 ((_ zero_extend 24) leaf_4)))
(let ((?x5919 (bvmul (_ bv256 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_3)))
(let ((?x5927 (bvmul (_ bv7 32) ?x245)))
(let ((?x247 ((_ zero_extend 24) leaf_2)))
(let ((?x6155 (bvmul (_ bv5 32) ?x247)))
(let ((?x5926 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x6155)))
(let ((?x11770 (bvadd ?x5926 ?x5927)))
(let ((?x9757 (bvadd (bvadd (bvadd ?x11770 ?x5919) ?x252) ?x11771)))
(let (($x11514 (= ?x9757 ((_ extract 31 0) ?x5507))))
(not $x11514)))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) bound 1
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x3751 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x11504 (bvadd (bvadd ?x3751 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5507 (bvadd (bvadd ?x11504 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x11515 (bvult ?x5507 (_ bv4294967296 64))))
(not $x11515)))))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) recombine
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x3751 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x11504 (bvadd (bvadd ?x3751 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x5507 (bvadd (bvadd ?x11504 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let (($x6214 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x5507) ?x5507)))
(not $x6214)))))))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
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
 (let ((?x11429 (concat x0 x1)))
(let (($x3769 (= ?x11429 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x3769))))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: rule 8 (concat)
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
 (let ((?x8489 (concat x0 x1 x2)))
(let (($x2002 (= ?x8489 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x2002))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x6343 (= (_ bv0 8) ?x989)))
(not $x6343))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11990 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x11990)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11993 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x11993)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let (($x8009 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x250 (_ bv65536 32))) (_ bv0 32)) ?x251)))
(not $x8009)))))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: node 894 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11506 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x11506)))
(check-sat)
(pop 1)
; lemma: node 919 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 920 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 956 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11996 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x11996)))
(check-sat)
(pop 1)
; lemma: node 1024 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11999 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x11999)))
(check-sat)
(pop 1)
; lemma: node 1036 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11557 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x11557)))
(check-sat)
(pop 1)
; lemma: node 1039 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5263 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x5263)))
(check-sat)
(pop 1)
; lemma: node 1095 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x8522 (= (bvsub (bvadd leaf_0 (_ bv1 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv65540 64)))))
(not $x8522)))
(check-sat)
(pop 1)
; lemma: node 1115 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8523 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x8523)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11519 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11519)))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x5951 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x250) ?x250)))
(not $x5951))))
(check-sat)
(pop 1)
; lemma: node 1183 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12012 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x12012)))
(check-sat)
(pop 1)
; lemma: rule 9 (concat)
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
 (let ((?x8004 (concat x0 x1 x2)))
(let (($x7995 (= ?x8004 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x7995))))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11776 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x11776)))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8001 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x8001)))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12907 (bvult (_ bv0 32) (_ bv4 32))))
(not $x12907)))
(check-sat)
(pop 1)
; lemma: node 1248 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9480 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x9481 (= ?x9480 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x9481))))
(check-sat)
(pop 1)
; lemma: node 1282 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 1289 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13166 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13166)))
(check-sat)
(pop 1)
; lemma: node 1292 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 1292 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 1292 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 1292 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x842 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x236) ?x236)))
(not $x842))))
(check-sat)
(pop 1)
; lemma: node 1305 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x8515 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x8515)))
(check-sat)
(pop 1)
; lemma: node 1305 (concat, rule 6) link 1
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x11997 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x11513 (bvadd (bvadd ?x11997 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x6310 (bvadd (bvadd ?x11513 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x9743 ((_ zero_extend 24) leaf_6)))
(let ((?x13165 (bvmul (_ bv256 32) ?x9743)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x242 (bvadd ?x241 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x12713 (bvadd (bvadd (bvadd ?x242 ?x13165) ?x252) ?x251)))
(let (($x9782 (= ?x12713 ((_ extract 31 0) ?x6310))))
(not $x9782)))))))))))))))
(check-sat)
(pop 1)
; lemma: node 1305 (concat, rule 6) bound 1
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x11997 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x11513 (bvadd (bvadd ?x11997 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x6310 (bvadd (bvadd ?x11513 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x9783 (bvult ?x6310 (_ bv4294967296 64))))
(not $x9783)))))))
(check-sat)
(pop 1)
; lemma: node 1305 (concat, rule 6) recombine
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
 (let ((?x13119 ((_ zero_extend 56) leaf_5)))
(let ((?x11997 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x11513 (bvadd (bvadd ?x11997 (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x6310 (bvadd (bvadd ?x11513 ?x13119) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let (($x12711 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x6310) ?x6310)))
(not $x12711)))))))
(check-sat)
(pop 1)
; lemma: node 1318 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 1318 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 1318 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 1318 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x842 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x236) ?x236)))
(not $x842))))
(check-sat)
(pop 1)
; lemma: node 1319 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 1331 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 1331 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 1331 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x5775 (bvult ?x236 (_ bv256 24))))
(not $x5775))))
(check-sat)
(pop 1)
; lemma: node 1331 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let (($x842 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x236) ?x236)))
(not $x842))))
(check-sat)
(pop 1)
; lemma: node 1333 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 1334 (bvadd)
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
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x251 (bvmul (_ bv65536 32) ?x250)))
(let ((?x252 ((_ zero_extend 24) leaf_5)))
(let ((?x9743 ((_ zero_extend 24) leaf_6)))
(let ((?x13165 (bvmul (_ bv256 32) ?x9743)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2))) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x242 (bvadd ?x241 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x12713 (bvadd (bvadd (bvadd ?x242 ?x13165) ?x252) ?x251)))
(let (($x9784 (= (bvadd (bvadd (bvadd ?x242 ?x252) ?x251) ?x13165) ?x12713)))
(not $x9784)))))))))))
(check-sat)
(pop 1)
; lemma: rule 10 (concat)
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
 (let ((?x13179 (concat x0 x1)))
(let (($x9498 (= ?x13179 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x9498))))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3840 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3840)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x13106 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x13106)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x13183 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x13183)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_0)))
(let ((?x237 (bvmul (_ bv65536 24) ?x236)))
(let (($x12064 (= (bvadd (bvmul ?x236 (_ bv65536 24)) (_ bv0 24)) ?x237)))
(not $x12064)))))
(check-sat)
(pop 1)
; lemma: node 1342 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 1429 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5982 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x5982)))
(check-sat)
(pop 1)
; lemma: node 1433 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x10846 (bvadd leaf_0 (_ bv1 64))))
(let ((?x3157 (bvadd (_ bv1 64) leaf_0)))
(let (($x9500 (= ?x3157 ?x10846)))
(not $x9500)))))
(check-sat)
(pop 1)
; lemma: node 2031 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 2036 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 2073 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 2074 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 2076 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3168 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x3168)))
(check-sat)
(pop 1)
; lemma: node 3660 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x253 ((_ zero_extend 24) leaf_4)))
(let ((?x245 ((_ zero_extend 24) leaf_3)))
(let ((?x5927 (bvmul (_ bv7 32) ?x245)))
(let ((?x247 ((_ zero_extend 24) leaf_2)))
(let ((?x6155 (bvmul (_ bv5 32) ?x247)))
(let ((?x5926 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x6155)))
(let ((?x11770 (bvadd ?x5926 ?x5927)))
(let ((?x6647 (bvadd ?x11770 ?x253)))
(let ((?x239 ((_ zero_extend 24) leaf_1)))
(let ((?x250 ((_ zero_extend 24) leaf_0)))
(let ((?x6655 (bvadd ?x250 ?x239 ?x247 (bvneg ?x245) ?x253 (bvmul (_ bv8 32) ?x245) (bvmul (_ bv4 32) ?x247) (bvmul (_ bv2 32) ?x239))))
(let (($x3164 (= ?x6655 ?x6647)))
(not $x3164))))))))))))))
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
 (let ((?x12951 (concat x0 x1 x2)))
(let (($x3951 (= ?x12951 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x3951))))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3158 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x3158)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9506 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x9506)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9507 (bvult (_ bv0 32) (_ bv8 32))))
(not $x9507)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6542 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x6559 (= ?x6542 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x6559))))
(check-sat)
(pop 1)
; lemma: node 3691 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: rule 12 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x12995 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x12995)))
(check-sat)
(pop 1)
; lemma: node 3699 (extract, rule 12) bound 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x253 ((_ zero_extend 24) leaf_4)))
(let ((?x245 ((_ zero_extend 24) leaf_3)))
(let ((?x5927 (bvmul (_ bv7 32) ?x245)))
(let ((?x247 ((_ zero_extend 24) leaf_2)))
(let ((?x6155 (bvmul (_ bv5 32) ?x247)))
(let ((?x5926 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x6155)))
(let ((?x11770 (bvadd ?x5926 ?x5927)))
(let ((?x6647 (bvadd ?x11770 ?x253)))
(let (($x3155 (bvult ?x6647 (_ bv16777216 32))))
(not $x3155)))))))))))
(check-sat)
(pop 1)
; lemma: rule 13 (concat)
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
 (let ((?x13146 (concat x0 x1 x2)))
(let (($x6574 (= ?x13146 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x6574))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11990 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x11990)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3778 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3778)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_0)))
(let (($x8506 (bvult ?x250 (_ bv256 32))))
(not $x8506))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x6343 (= (_ bv0 8) ?x989)))
(not $x6343))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x12061 (bvult (_ bv0 32) (_ bv256 32))))
(not $x12061)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5248 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x5249 (= ?x5248 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x5249))))
(check-sat)
(pop 1)
; lemma: node 5204 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 5205 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
; lemma: node 5220 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1377 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1377)))
(check-sat)
(pop 1)
