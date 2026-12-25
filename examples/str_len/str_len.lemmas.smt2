; drdoom normalisation lemmas for the certificate of original str_len vs recovered str_len (x86_64)
; 129 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 796d2fc33a3c45da76976aea8ced89fc0806184915c9e9297d9d58aab0ffa522
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 1384
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1718 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1718)))
(check-sat)
(pop 1)
; lemma: mask of leaf 2077
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1718 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1718)))
(check-sat)
(pop 1)
; lemma: node 110 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x15913 (bvadd leaf_0 (_ bv8 64))))
(let ((?x3439 (bvadd (_ bv8 64) leaf_0)))
(let (($x14659 (= ?x3439 ?x15913)))
(not $x14659)))))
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
 (let ((?x8519 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x4586 (bvadd (bvadd (bvadd ?x8519 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x17409 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x6275 (= ?x17409 (bvadd ?x4586 y7))))
(not $x6275))))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x10581 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x10581)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x12636 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x12636)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9160 ((_ zero_extend 56) leaf_1)))
(let (($x14116 (bvult ?x9160 (_ bv256 64))))
(not $x14116))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x11463 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x11463)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x16747 ((_ zero_extend 56) leaf_2)))
(let (($x16743 (bvult ?x16747 (_ bv256 64))))
(not $x16743))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x3614 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x3614)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x10997 ((_ zero_extend 56) leaf_3)))
(let (($x9104 (bvult ?x10997 (_ bv256 64))))
(not $x9104))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x5616 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x5616)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x10067 ((_ zero_extend 56) leaf_4)))
(let (($x17397 (bvult ?x10067 (_ bv256 64))))
(not $x17397))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x12875 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x12875)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11120 ((_ zero_extend 56) leaf_5)))
(let (($x2934 (bvult ?x11120 (_ bv256 64))))
(not $x2934))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x12700 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x12700)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x4675 ((_ zero_extend 56) leaf_6)))
(let (($x8895 (bvult ?x4675 (_ bv256 64))))
(not $x8895))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x11130 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x11130)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x17265 ((_ zero_extend 56) leaf_7)))
(let (($x14246 (bvult ?x17265 (_ bv256 64))))
(not $x14246))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x5384 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x8811 (bvadd (bvadd ?x5384 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x4605 (bvadd (bvadd ?x8811 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x17265 ((_ zero_extend 56) leaf_7)))
(let ((?x6201 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x15285 (bvadd (bvadd ?x6201 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x11553 (bvadd (bvadd ?x15285 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x7373 (= (bvadd (bvadd ?x11553 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x17265) (bvadd ?x4605 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))))))
(not $x7373))))))))))
(check-sat)
(pop 1)
; lemma: node 670 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15575 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x15575)))
(check-sat)
(pop 1)
; lemma: node 1305 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1305 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x3563 (= $x1305 true)))
(not $x3563))))
(check-sat)
(pop 1)
; lemma: node 1353 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8776 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x8776)))
(check-sat)
(pop 1)
; lemma: node 1356 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x16982 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv28 64)) (bvadd leaf_0 (_ bv3211292 64)))))
(not $x16982)))
(check-sat)
(pop 1)
; lemma: node 1404 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3795 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x3795)))
(check-sat)
(pop 1)
; lemma: node 1415 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3737 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x3737)))
(check-sat)
(pop 1)
; lemma: node 2041 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10585 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x10585)))
(check-sat)
(pop 1)
; lemma: node 2080 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x3240 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x16836 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x17416 (= ?x16836 ?x3240)))
(not $x17416)))))
(check-sat)
(pop 1)
; lemma: node 2443 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2443 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x11138 (= $x2443 true)))
(not $x11138))))
(check-sat)
(pop 1)
; lemma: node 3227 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3227 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x7392 (= $x3227 true)))
(not $x7392))))
(check-sat)
(pop 1)
; lemma: node 3241 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3241 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x17377 (= $x3241 true)))
(not $x17377))))
(check-sat)
(pop 1)
; lemma: node 3278 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3278 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x11664 (= $x3278 true)))
(not $x11664))))
(check-sat)
(pop 1)
; lemma: node 3303 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3303 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x11109 (= $x3303 true)))
(not $x11109))))
(check-sat)
(pop 1)
; lemma: node 3321 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3321 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x9397 (= $x3321 false)))
(not $x9397))))
(check-sat)
(pop 1)
; lemma: node 3334 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3334 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x1425 (= $x3334 true)))
(not $x1425))))
(check-sat)
(pop 1)
; lemma: node 3355 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3355 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x14521 (= $x3355 true)))
(not $x14521))))
(check-sat)
(pop 1)
; lemma: node 3358 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3358 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x13632 (= $x3358 true)))
(not $x13632))))
(check-sat)
(pop 1)
; lemma: node 3669 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x17334 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x17334)))
(check-sat)
(pop 1)
; lemma: node 3681 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3681 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x9030 (= $x3681 true)))
(not $x9030))))
(check-sat)
(pop 1)
; lemma: node 3703 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3703 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x7404 (= $x3703 true)))
(not $x7404))))
(check-sat)
(pop 1)
; lemma: node 3713 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3713 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x15523 (= $x3713 true)))
(not $x15523))))
(check-sat)
(pop 1)
; lemma: node 3860 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3860 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x8161 (= $x3860 true)))
(not $x8161))))
(check-sat)
(pop 1)
; lemma: node 3907 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3907 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x9519 (= $x3907 false)))
(not $x9519))))
(check-sat)
(pop 1)
; lemma: node 4171 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10585 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x10585)))
(check-sat)
(pop 1)
; lemma: node 4235 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4235 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x2383 (= $x4235 false)))
(not $x2383))))
(check-sat)
(pop 1)
; lemma: node 4321 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4321 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x12696 (= $x4321 false)))
(not $x12696))))
(check-sat)
(pop 1)
; lemma: node 4341 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4341 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x17403 (= $x4341 true)))
(not $x17403))))
(check-sat)
(pop 1)
; lemma: node 4358 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4358 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x5734 (= $x4358 true)))
(not $x5734))))
(check-sat)
(pop 1)
; lemma: node 4374 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4374 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x6733 (= $x4374 true)))
(not $x6733))))
(check-sat)
(pop 1)
; lemma: node 4385 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4385 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x7411 (= $x4385 true)))
(not $x7411))))
(check-sat)
(pop 1)
; lemma: node 4415 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1573 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1573)))
(check-sat)
(pop 1)
; lemma: node 4696 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3795 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x3795)))
(check-sat)
(pop 1)
; lemma: node 4788 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4788 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x12702 (= $x4788 true)))
(not $x12702))))
(check-sat)
(pop 1)
; lemma: node 4819 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4819 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x17134 (= $x4819 true)))
(not $x17134))))
(check-sat)
(pop 1)
; lemma: node 4972 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4972 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x17372 (= $x4972 true)))
(not $x17372))))
(check-sat)
(pop 1)
; lemma: node 5201 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1573 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1573)))
(check-sat)
(pop 1)
; lemma: node 5288 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5288 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x8997 (= $x5288 true)))
(not $x8997))))
(check-sat)
(pop 1)
; lemma: node 5314 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8776 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x8776)))
(check-sat)
(pop 1)
; lemma: node 5359 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 5792 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4274 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x4274)))
(check-sat)
(pop 1)
; lemma: node 5975 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5975 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x4762 (= $x5975 true)))
(not $x4762))))
(check-sat)
(pop 1)
; lemma: node 6008 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6008 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x11275 (= $x6008 true)))
(not $x11275))))
(check-sat)
(pop 1)
; lemma: node 6047 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6047 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x16729 (= $x6047 true)))
(not $x16729))))
(check-sat)
(pop 1)
; lemma: node 6748 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6748 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x12334 (= $x6748 true)))
(not $x12334))))
(check-sat)
(pop 1)
; lemma: node 6780 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6780 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x9718 (= $x6780 true)))
(not $x9718))))
(check-sat)
(pop 1)
; lemma: node 6791 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6791 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x13937 (= $x6791 true)))
(not $x13937))))
(check-sat)
(pop 1)
; lemma: node 6820 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3737 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x3737)))
(check-sat)
(pop 1)
; lemma: node 7004 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7004 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x2883 (= $x7004 true)))
(not $x2883))))
(check-sat)
(pop 1)
; lemma: node 7148 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7148 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x3879 (= $x7148 true)))
(not $x3879))))
(check-sat)
(pop 1)
; lemma: node 7252 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5385 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x5385)))
(check-sat)
(pop 1)
; lemma: node 7310 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7310 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x4899 (= $x7310 true)))
(not $x4899))))
(check-sat)
(pop 1)
; lemma: node 7340 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7340 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x1748 (= $x7340 false)))
(not $x1748))))
(check-sat)
(pop 1)
; lemma: node 7707 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7707 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x9089 (= $x7707 true)))
(not $x9089))))
(check-sat)
(pop 1)
; lemma: node 7758 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7758 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x7409 (= $x7758 true)))
(not $x7409))))
(check-sat)
(pop 1)
; lemma: node 7795 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7795 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x17335 (= $x7795 true)))
(not $x17335))))
(check-sat)
(pop 1)
; lemma: node 7811 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7811 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x5663 (= $x7811 true)))
(not $x5663))))
(check-sat)
(pop 1)
; lemma: node 8136 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8136 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x1675 (= $x8136 true)))
(not $x1675))))
(check-sat)
(pop 1)
; lemma: node 8144 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8144 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x16816 (= $x8144 false)))
(not $x16816))))
(check-sat)
(pop 1)
; lemma: node 8391 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 8401 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 8404 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x14650 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x10986 (bvadd (bvadd ?x14650 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x16824 (bvadd (bvadd ?x10986 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x8764 (bvadd ?x16824 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let (($x4716 (= (and (distinct ?x8764 ?x8764) true) false)))
(not $x4716)))))))
(check-sat)
(pop 1)
; lemma: node 8423 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8423 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x16692 (= $x8423 true)))
(not $x16692))))
(check-sat)
(pop 1)
; lemma: node 8444 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8444 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x15652 (= $x8444 false)))
(not $x15652))))
(check-sat)
(pop 1)
; lemma: node 8460 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8460 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x6303 (= $x8460 true)))
(not $x6303))))
(check-sat)
(pop 1)
; lemma: node 9067 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9067 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x16689 (= $x9067 true)))
(not $x16689))))
(check-sat)
(pop 1)
; lemma: node 9108 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9108 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x6769 (= $x9108 true)))
(not $x6769))))
(check-sat)
(pop 1)
; lemma: node 9116 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 9119 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9119 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x10194 (= $x9119 false)))
(not $x10194))))
(check-sat)
(pop 1)
; lemma: node 9903 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9903 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x15709 (= $x9903 true)))
(not $x15709))))
(check-sat)
(pop 1)
; lemma: node 9912 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9912 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x7383 (= $x9912 true)))
(not $x7383))))
(check-sat)
(pop 1)
; lemma: node 10092 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10092 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x17325 (= $x10092 true)))
(not $x17325))))
(check-sat)
(pop 1)
; lemma: node 10163 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10163 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x15659 (= $x10163 true)))
(not $x15659))))
(check-sat)
(pop 1)
; lemma: node 10166 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10166 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x7416 (= $x10166 true)))
(not $x7416))))
(check-sat)
(pop 1)
; lemma: node 10792 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10792 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x1971 (= $x10792 true)))
(not $x1971))))
(check-sat)
(pop 1)
; lemma: node 10818 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15575 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x15575)))
(check-sat)
(pop 1)
; lemma: node 10831 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4274 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x4274)))
(check-sat)
(pop 1)
; lemma: node 10836 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10836 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x14975 (= $x10836 true)))
(not $x14975))))
(check-sat)
(pop 1)
; lemma: node 11328 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11328 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x12301 (= $x11328 true)))
(not $x12301))))
(check-sat)
(pop 1)
; lemma: node 11333 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11333 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x16521 (= $x11333 true)))
(not $x16521))))
(check-sat)
(pop 1)
; lemma: node 11410 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x15913 (bvadd leaf_0 (_ bv8 64))))
(let ((?x3439 (bvadd (_ bv8 64) leaf_0)))
(let (($x14659 (= ?x3439 ?x15913)))
(not $x14659)))))
(check-sat)
(pop 1)
; lemma: node 11685 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 11686 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11686 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x4065 (= $x11686 true)))
(not $x4065))))
(check-sat)
(pop 1)
; lemma: node 11878 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11878 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x8958 (= $x11878 true)))
(not $x8958))))
(check-sat)
(pop 1)
; lemma: node 11945 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11945 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x12336 (= $x11945 true)))
(not $x12336))))
(check-sat)
(pop 1)
; lemma: node 11972 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11972 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x1463 (= $x11972 true)))
(not $x1463))))
(check-sat)
(pop 1)
; lemma: node 12421 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12421 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x16899 (= $x12421 true)))
(not $x16899))))
(check-sat)
(pop 1)
; lemma: node 13490 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14126 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14126)))
(check-sat)
(pop 1)
; lemma: node 13508 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13508 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x6209 (= $x13508 true)))
(not $x6209))))
(check-sat)
(pop 1)
; lemma: node 13510 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13510 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x5393 (= $x13510 true)))
(not $x5393))))
(check-sat)
(pop 1)
; lemma: node 14380 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14380 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x2728 (= $x14380 true)))
(not $x2728))))
(check-sat)
(pop 1)
; lemma: node 14401 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14401 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x9467 (= $x14401 true)))
(not $x9467))))
(check-sat)
(pop 1)
; lemma: node 14405 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14405 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x3634 (= $x14405 true)))
(not $x3634))))
(check-sat)
(pop 1)
; lemma: node 14413 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14413 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x9237 (= $x14413 true)))
(not $x9237))))
(check-sat)
(pop 1)
; lemma: node 14445 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14445 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x10285 (= $x14445 true)))
(not $x10285))))
(check-sat)
(pop 1)
; lemma: node 14464 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14126 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14126)))
(check-sat)
(pop 1)
; lemma: node 14583 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1418 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1418)))
(check-sat)
(pop 1)
; lemma: node 14707 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14707 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x11393 (= $x14707 true)))
(not $x11393))))
(check-sat)
(pop 1)
; lemma: node 15614 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15614 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x8901 (= $x15614 false)))
(not $x8901))))
(check-sat)
(pop 1)
; lemma: node 15697 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15697 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x3234 (= $x15697 true)))
(not $x3234))))
(check-sat)
(pop 1)
; lemma: node 15833 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15833 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x8799 (= $x15833 true)))
(not $x8799))))
(check-sat)
(pop 1)
; lemma: node 16290 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16290 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x4154 (= $x16290 true)))
(not $x4154))))
(check-sat)
(pop 1)
; lemma: node 16350 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16350 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x3861 (= $x16350 true)))
(not $x3861))))
(check-sat)
(pop 1)
; lemma: node 16554 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16554 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x12306 (= $x16554 true)))
(not $x12306))))
(check-sat)
(pop 1)
; lemma: node 16567 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16567 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x15811 (= $x16567 true)))
(not $x15811))))
(check-sat)
(pop 1)
; lemma: node 16573 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16573 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x3266 (= $x16573 true)))
(not $x3266))))
(check-sat)
(pop 1)
; lemma: node 16826 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16826 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x13369 (= $x16826 true)))
(not $x13369))))
(check-sat)
(pop 1)
; lemma: node 16835 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16835 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x14496 (= $x16835 true)))
(not $x14496))))
(check-sat)
(pop 1)
; lemma: node 16883 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16883 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x4994 (= $x16883 true)))
(not $x4994))))
(check-sat)
(pop 1)
; lemma: node 17271 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x17271 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x8048 (= $x17271 true)))
(not $x8048))))
(check-sat)
(pop 1)
