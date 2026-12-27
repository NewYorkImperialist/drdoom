; drdoom normalisation lemmas for the certificate of original header_sum vs recovered header_sum (aarch64)
; 166 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e1574ed95fa52587d03d2fd9d712f8d8a156c97d21d10e9dbd64b95232be6124
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 679
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5184 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x5184)))
(check-sat)
(pop 1)
; lemma: mask of leaf 881
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5148 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x5148)))
(check-sat)
(pop 1)
; lemma: node 7 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 9 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 12 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x5193 (bvadd leaf_0 (_ bv1 64))))
(let ((?x5220 (bvadd (_ bv1 64) leaf_0)))
(let (($x5346 (= ?x5220 ?x5193)))
(not $x5346)))))
(check-sat)
(pop 1)
; lemma: node 15 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 16 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 17 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 54 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12274 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x12274)))
(check-sat)
(pop 1)
; lemma: node 65 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12266 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x12266)))
(check-sat)
(pop 1)
; lemma: node 136 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1872 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x14518 (bvadd (bvadd ?x1872 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x4940 (bvadd (bvadd ?x14518 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let (($x14464 (= (and (distinct ?x4940 ?x4940) true) false)))
(not $x14464))))))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x11029 (concat x0 x1 x2)))
(let (($x1890 (= ?x11029 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x1890))))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12445 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x12445)))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8451 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x8451)))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x3946 (bvult (_ bv0 32) (_ bv4 32))))
(not $x3946)))
(check-sat)
(pop 1)
; lemma: node 143 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2421 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x12993 (= ?x2421 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x12993))))
(check-sat)
(pop 1)
; lemma: node 179 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 180 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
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
 (let ((?x13190 (concat x0 x1 x2)))
(let (($x5202 (= ?x13190 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x5202))))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5229 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x5229)))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x5319 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x5319)))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x5256 (bvult (_ bv0 32) (_ bv2 32))))
(not $x5256)))
(check-sat)
(pop 1)
; lemma: node 309 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x12925 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x15529 (= ?x12925 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x15529))))
(check-sat)
(pop 1)
; lemma: node 335 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 477 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13519 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x13519)))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x14828 (concat x0 x1 x2)))
(let (($x15966 (= ?x14828 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x15966))))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x63 ((_ extract 7 0) (_ bv0 32))))
(let (($x8194 (= (_ bv0 8) ?x63)))
(not $x8194))))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x16358 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x16358)))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11275 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x11275)))
(check-sat)
(pop 1)
; lemma: node 498 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x11031 (bvmul (_ bv65536 32) ?x7988)))
(let (($x5265 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x7988 (_ bv65536 32))) (_ bv0 32)) ?x11031)))
(not $x5265)))))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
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
 (let ((?x5301 (concat x0 x1)))
(let (($x16356 (= ?x5301 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x16356))))
(check-sat)
(pop 1)
; lemma: node 522 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 522 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 522 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 522 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
(check-sat)
(pop 1)
; lemma: node 527 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 527 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 527 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 527 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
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
 (let ((?x13186 (concat x0 x1)))
(let (($x15828 (= ?x13186 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x15828))))
(check-sat)
(pop 1)
; lemma: node 578 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x15803 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x15803)))
(check-sat)
(pop 1)
; lemma: node 578 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1872 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x14518 (bvadd (bvadd ?x1872 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x4940 (bvadd (bvadd ?x14518 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x13172 ((_ zero_extend 24) leaf_4)))
(let ((?x13509 (bvmul (_ bv256 32) ?x13172)))
(let ((?x16480 ((_ zero_extend 24) leaf_1)))
(let ((?x14573 (bvmul (_ bv3 32) ?x16480)))
(let ((?x14567 ((_ zero_extend 24) leaf_3)))
(let ((?x14564 (bvmul (_ bv7 32) ?x14567)))
(let ((?x14550 ((_ zero_extend 24) leaf_2)))
(let ((?x14537 (bvmul (_ bv5 32) ?x14550)))
(let ((?x8762 ((_ zero_extend 24) leaf_6)))
(let ((?x14528 (bvmul (_ bv65536 32) ?x8762)))
(let ((?x8778 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_5)) ?x14528) ?x14537)))
(let ((?x14436 (bvadd (bvadd (bvadd ?x8778 ?x14564) ?x14573) ?x13509)))
(let (($x14432 (= ?x14436 ((_ extract 31 0) ?x4940))))
(not $x14432))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 578 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1872 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x14518 (bvadd (bvadd ?x1872 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x4940 (bvadd (bvadd ?x14518 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let (($x14417 (bvult ?x4940 (_ bv4294967296 64))))
(not $x14417))))))
(check-sat)
(pop 1)
; lemma: node 578 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1872 (bvadd (bvadd ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x14518 (bvadd (bvadd ?x1872 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x4940 (bvadd (bvadd ?x14518 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4)))))
(let (($x14401 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x4940) ?x4940)))
(not $x14401))))))
(check-sat)
(pop 1)
; lemma: node 591 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x13172 ((_ zero_extend 24) leaf_4)))
(let ((?x13509 (bvmul (_ bv256 32) ?x13172)))
(let ((?x16480 ((_ zero_extend 24) leaf_1)))
(let ((?x14573 (bvmul (_ bv3 32) ?x16480)))
(let ((?x14567 ((_ zero_extend 24) leaf_3)))
(let ((?x14564 (bvmul (_ bv7 32) ?x14567)))
(let ((?x14550 ((_ zero_extend 24) leaf_2)))
(let ((?x14537 (bvmul (_ bv5 32) ?x14550)))
(let ((?x8762 ((_ zero_extend 24) leaf_6)))
(let ((?x14528 (bvmul (_ bv65536 32) ?x8762)))
(let ((?x8778 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_5)) ?x14528) ?x14537)))
(let ((?x14436 (bvadd (bvadd (bvadd ?x8778 ?x14564) ?x14573) ?x13509)))
(let ((?x14517 ((_ zero_extend 24) leaf_5)))
(let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x14375 (= (bvadd ?x7988 ?x14573 ?x14537 ?x14564 ?x13509 ?x14517 ?x14528) ?x14436)))
(not $x14375)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 621 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 678 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14369 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x14385 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x14361 (= ?x14385 ?x14369)))
(not $x14361)))))
(check-sat)
(pop 1)
; lemma: node 687 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14332 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv76 64)) (bvadd leaf_0 (_ bv1114188 64)))))
(not $x14332)))
(check-sat)
(pop 1)
; lemma: node 738 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 740 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 744 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 758 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14313 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x14313)))
(check-sat)
(pop 1)
; lemma: node 781 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4967 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x4967)))
(check-sat)
(pop 1)
; lemma: node 811 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x15538 (= (bvsub (bvadd leaf_0 (_ bv1 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv65540 64)))))
(not $x15538)))
(check-sat)
(pop 1)
; lemma: node 870 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13208 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x13208)))
(check-sat)
(pop 1)
; lemma: node 899 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 899 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 899 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 899 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
(check-sat)
(pop 1)
; lemma: node 908 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 908 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 908 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 908 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
(check-sat)
(pop 1)
; lemma: node 935 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12208 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x12208)))
(check-sat)
(pop 1)
; lemma: node 969 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 969 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 969 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 969 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
(check-sat)
(pop 1)
; lemma: node 982 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2024 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x2024)))
(check-sat)
(pop 1)
; lemma: node 999 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x11966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x11966)))
(check-sat)
(pop 1)
; lemma: node 999 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 999 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 999 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x16479 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x7988) ?x7988)))
(not $x16479))))
(check-sat)
(pop 1)
; lemma: node 1050 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14583 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x14583)))
(check-sat)
(pop 1)
; lemma: node 1052 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 1055 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 1070 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 1115 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 1791 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6636 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6636)))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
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
 (let ((?x9792 (concat x0 x1)))
(let (($x9795 (= ?x9792 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x9795))))
(check-sat)
(pop 1)
; lemma: node 1805 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 1805 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 1805 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 1805 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x9804 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x2303) ?x2303)))
(not $x9804))))
(check-sat)
(pop 1)
; lemma: node 3372 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 3372 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3372 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3372 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x9804 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x2303) ?x2303)))
(not $x9804))))
(check-sat)
(pop 1)
; lemma: node 3378 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 3378 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3378 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3378 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x9804 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x2303) ?x2303)))
(not $x9804))))
(check-sat)
(pop 1)
; lemma: node 3379 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9809 (= (bvmul (_ bv16777215 24) ((_ zero_extend 16) leaf_0)) (bvneg ((_ zero_extend 16) leaf_0)))))
(not $x9809)))
(check-sat)
(pop 1)
; lemma: node 3381 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 3381 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3381 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3381 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x9804 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x2303) ?x2303)))
(not $x9804))))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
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
 (let ((?x9821 (concat x0 x1 x2)))
(let (($x9827 (= ?x9821 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x9827))))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9829 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x9829)))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9839 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x9839)))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9842 (bvult (_ bv0 24) (_ bv8 24))))
(not $x9842)))
(check-sat)
(pop 1)
; lemma: node 3385 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9882 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x9883 (= ?x9882 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x9883))))
(check-sat)
(pop 1)
; lemma: node 3387 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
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
 (let ((?x9902 (concat x0 x1 x2)))
(let (($x9914 (= ?x9902 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x9914))))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9918 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x9918)))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9927 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x9927)))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9930 (bvult (_ bv0 24) (_ bv4 24))))
(not $x9930)))
(check-sat)
(pop 1)
; lemma: node 3389 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9831 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x9832 (= ?x9831 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x9832))))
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
 (let ((?x9947 (concat x0 x1 x2)))
(let (($x9959 (= ?x9947 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x9959))))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9963 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x9963)))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9974 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x9974)))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9975 (bvult (_ bv0 24) (_ bv2 24))))
(not $x9975)))
(check-sat)
(pop 1)
; lemma: node 3393 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9934 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x9935 (= ?x9934 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x9935))))
(check-sat)
(pop 1)
; lemma: node 3394 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x10039 (bvadd (bvadd ((_ zero_extend 16) leaf_0) ((_ zero_extend 16) leaf_4)) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x10043 (bvadd (bvadd ?x10039 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3))) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1)))))
(let ((?x10026 ((_ zero_extend 16) leaf_4)))
(let ((?x10014 ((_ zero_extend 16) leaf_2)))
(let ((?x9850 ((_ zero_extend 16) leaf_1)))
(let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let ((?x10030 (bvadd ?x2303 ?x9850 ?x10014 (bvneg ((_ zero_extend 16) leaf_3)) ?x10026 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x10014) (bvmul (_ bv2 24) ?x9850))))
(let (($x10046 (= ?x10030 ?x10043)))
(not $x10046))))))))))
(check-sat)
(pop 1)
; lemma: node 3395 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x10014 ((_ zero_extend 16) leaf_2)))
(let ((?x10055 (bvmul (_ bv3 24) ?x10014)))
(let ((?x10026 ((_ zero_extend 16) leaf_4)))
(let ((?x10058 (bvmul (_ bv7 24) ?x10026)))
(let ((?x10018 ((_ zero_extend 16) leaf_3)))
(let ((?x10059 (bvmul (_ bv5 24) ?x10018)))
(let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let ((?x10070 (bvmul (_ bv65536 24) ?x2303)))
(let ((?x9850 ((_ zero_extend 16) leaf_1)))
(let ((?x10063 (bvadd ?x9850 ((_ zero_extend 16) leaf_5))))
(let ((?x10068 (bvadd (bvadd (bvadd (bvadd ?x10063 ?x10070) ?x10059) ?x10058) ?x10055)))
(let (($x10069 (= (bvor ?x10070 (bvadd (bvadd (bvadd ?x10063 ?x10059) ?x10058) ?x10055)) ?x10068)))
(not $x10069))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 9 (concat)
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
 (let ((?x3324 (concat x0 x1)))
(let (($x4963 (= ?x3324 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x4963))))
(check-sat)
(pop 1)
; lemma: node 3396 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x63 ((_ extract 7 0) (_ bv0 32))))
(let (($x8194 (= (_ bv0 8) ?x63)))
(not $x8194))))
(check-sat)
(pop 1)
; lemma: node 3396 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x11031 (bvmul (_ bv65536 32) ?x7988)))
(let ((?x13512 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_1) ((_ zero_extend 24) leaf_5)) ?x11031) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x5602 (bvadd (bvadd ?x13512 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x10014 ((_ zero_extend 16) leaf_2)))
(let ((?x10055 (bvmul (_ bv3 24) ?x10014)))
(let ((?x10026 ((_ zero_extend 16) leaf_4)))
(let ((?x10058 (bvmul (_ bv7 24) ?x10026)))
(let ((?x10018 ((_ zero_extend 16) leaf_3)))
(let ((?x10059 (bvmul (_ bv5 24) ?x10018)))
(let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let ((?x10070 (bvmul (_ bv65536 24) ?x2303)))
(let ((?x9850 ((_ zero_extend 16) leaf_1)))
(let ((?x10063 (bvadd ?x9850 ((_ zero_extend 16) leaf_5))))
(let ((?x10068 (bvadd (bvadd (bvadd (bvadd ?x10063 ?x10070) ?x10059) ?x10058) ?x10055)))
(let (($x13166 (= ?x10068 ((_ extract 23 0) ?x5602))))
(not $x13166))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 3396 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x11031 (bvmul (_ bv65536 32) ?x7988)))
(let ((?x13512 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_1) ((_ zero_extend 24) leaf_5)) ?x11031) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x5602 (bvadd (bvadd ?x13512 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let (($x9858 (bvult ?x5602 (_ bv16777216 32))))
(not $x9858)))))))
(check-sat)
(pop 1)
; lemma: node 3396 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x11031 (bvmul (_ bv65536 32) ?x7988)))
(let ((?x13512 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_1) ((_ zero_extend 24) leaf_5)) ?x11031) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x5602 (bvadd (bvadd ?x13512 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let (($x13400 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x5602) ?x5602)))
(not $x13400)))))))
(check-sat)
(pop 1)
; lemma: rule 10 (concat)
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
 (let ((?x9847 (concat x0 x1 x2)))
(let (($x4975 (= ?x9847 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x4975))))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x16358 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x16358)))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) link 2
(push 1)
; benchmark generated from python API
(assert
 (let ((?x63 ((_ extract 7 0) (_ bv0 32))))
(let (($x8194 (= (_ bv0 8) ?x63)))
(not $x8194))))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x4973 (bvult (_ bv0 32) (_ bv256 32))))
(not $x4973)))
(check-sat)
(pop 1)
; lemma: node 3422 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x4991 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x4992 (= ?x4991 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x4992))))
(check-sat)
(pop 1)
; lemma: rule 11 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x5000 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x5000)))
(check-sat)
(pop 1)
; lemma: node 4880 (extract, rule 11) bound 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x16480 ((_ zero_extend 24) leaf_1)))
(let ((?x14573 (bvmul (_ bv3 32) ?x16480)))
(let ((?x14567 ((_ zero_extend 24) leaf_3)))
(let ((?x14564 (bvmul (_ bv7 32) ?x14567)))
(let ((?x14550 ((_ zero_extend 24) leaf_2)))
(let ((?x14537 (bvmul (_ bv5 32) ?x14550)))
(let ((?x4970 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_4)) ?x14537) ?x14564)))
(let ((?x4983 (bvadd ?x4970 ?x14573)))
(let (($x4982 (bvult ?x4983 (_ bv16777216 32))))
(not $x4982)))))))))))
(check-sat)
(pop 1)
; lemma: node 4913 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 4917 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 4918 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: rule 12 (concat)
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
 (let ((?x9862 (concat x0 x1)))
(let (($x10057 (= ?x9862 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x10057))))
(check-sat)
(pop 1)
; lemma: node 4919 (concat, rule 12) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 4919 (concat, rule 12) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 4919 (concat, rule 12) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x10060 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x10060)))
(check-sat)
(pop 1)
; lemma: node 4919 (concat, rule 12) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let ((?x10070 (bvmul (_ bv65536 24) ?x2303)))
(let (($x5008 (= (bvadd (bvmul ?x2303 (_ bv65536 24)) (_ bv0 24)) ?x10070)))
(not $x5008)))))
(check-sat)
(pop 1)
; lemma: node 4930 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5292 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x5292)))
(check-sat)
(pop 1)
; lemma: node 4931 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9797 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x9797)))
(check-sat)
(pop 1)
; lemma: node 4931 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3913 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x3913)))
(check-sat)
(pop 1)
; lemma: node 4931 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x3914 (bvult ?x2303 (_ bv256 24))))
(not $x3914))))
(check-sat)
(pop 1)
; lemma: node 4931 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x2303 ((_ zero_extend 16) leaf_0)))
(let (($x9804 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x2303) ?x2303)))
(not $x9804))))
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
 (let ((?x5017 (concat x0 x1 x2)))
(let (($x5019 (= ?x5017 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x5019))))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5026 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x5026)))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13178 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x13178)))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let (($x9146 (bvult ?x7988 (_ bv256 32))))
(not $x9146))))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x5027 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x5027)))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x5028 (bvult (_ bv0 32) (_ bv8 32))))
(not $x5028)))
(check-sat)
(pop 1)
; lemma: node 6381 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5060 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x10022 (= ?x5060 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x10022))))
(check-sat)
(pop 1)
; lemma: node 6435 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x16480 ((_ zero_extend 24) leaf_1)))
(let ((?x14573 (bvmul (_ bv3 32) ?x16480)))
(let ((?x14567 ((_ zero_extend 24) leaf_3)))
(let ((?x14564 (bvmul (_ bv7 32) ?x14567)))
(let ((?x14550 ((_ zero_extend 24) leaf_2)))
(let ((?x14537 (bvmul (_ bv5 32) ?x14550)))
(let ((?x4970 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_0) ((_ zero_extend 24) leaf_4)) ?x14537) ?x14564)))
(let ((?x4983 (bvadd ?x4970 ?x14573)))
(let ((?x13172 ((_ zero_extend 24) leaf_4)))
(let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x5069 (bvadd ?x7988 ?x16480 ?x14550 (bvneg ?x14567) ?x13172 (bvmul (_ bv8 32) ?x14567) (bvmul (_ bv4 32) ?x14550) (bvmul (_ bv2 32) ?x16480))))
(let (($x5070 (= ?x5069 ?x4983)))
(not $x5070))))))))))))))
(check-sat)
(pop 1)
; lemma: node 6527 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x15803 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x15803)))
(check-sat)
(pop 1)
; lemma: node 6527 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9810 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x10028 (bvadd (bvadd ?x9810 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x10029 (bvadd (bvadd ?x10028 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x7988 ((_ zero_extend 24) leaf_0)))
(let ((?x11031 (bvmul (_ bv65536 32) ?x7988)))
(let ((?x13512 (bvadd (bvadd (bvadd ((_ zero_extend 24) leaf_1) ((_ zero_extend 24) leaf_5)) ?x11031) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3)))))
(let ((?x5602 (bvadd (bvadd ?x13512 (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let (($x16114 (= (bvadd ?x5602 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_6))) ((_ extract 31 0) ?x10029))))
(not $x16114))))))))))
(check-sat)
(pop 1)
; lemma: node 6527 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9810 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x10028 (bvadd (bvadd ?x9810 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x10029 (bvadd (bvadd ?x10028 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let (($x5029 (bvult ?x10029 (_ bv4294967296 64))))
(not $x5029))))))
(check-sat)
(pop 1)
; lemma: node 6527 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9810 (bvadd (bvadd ((_ zero_extend 56) leaf_1) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x10028 (bvadd (bvadd ?x9810 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x10029 (bvadd (bvadd ?x10028 (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let (($x10036 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x10029) ?x10029)))
(not $x10036))))))
(check-sat)
(pop 1)
