; drdoom normalisation lemmas for the certificate of original clamp vs recovered clamp (x86_64)
; 49 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 6ee618899336134780a114797079abb6a6cc2052956e02c7eaf6f82f4175a671
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 48
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1061 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1061)))
(check-sat)
(pop 1)
; lemma: mask of leaf 76
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1061 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1061)))
(check-sat)
(pop 1)
; lemma: node 55 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1053 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x1053)))
(check-sat)
(pop 1)
; lemma: node 75 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x1047 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x1050 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x1048 (= ?x1050 ?x1047)))
(not $x1048)))))
(check-sat)
(pop 1)
; lemma: node 85 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1029 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv13 64)) (bvadd leaf_0 (_ bv3211277 64)))))
(not $x1029)))
(check-sat)
(pop 1)
; lemma: node 171 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x1035 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x1035)))
(check-sat)
(pop 1)
; lemma: node 236 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1045 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1037 (= ?x1045 (bvneg leaf_0))))
(not $x1037))))
(check-sat)
(pop 1)
; lemma: node 344 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1045 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1037 (= ?x1045 (bvneg leaf_0))))
(not $x1037))))
(check-sat)
(pop 1)
; lemma: node 351 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1032 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x1032)))
(check-sat)
(pop 1)
; lemma: node 370 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6378 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x6378)))
(check-sat)
(pop 1)
; lemma: node 382 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6381 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x6381)))
(check-sat)
(pop 1)
; lemma: node 414 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6384 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x6384)))
(check-sat)
(pop 1)
; lemma: node 477 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
; lemma: node 478 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x6399 (concat x0 x1)))
(let (($x6402 (= ?x6399 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x6402))))
(check-sat)
(pop 1)
; lemma: node 546 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x6404 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x6404)))
(check-sat)
(pop 1)
; lemma: node 546 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x6433 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x6433)))
(check-sat)
(pop 1)
; lemma: node 546 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x6431 ((_ zero_extend 32) leaf_0)))
(let (($x6434 (bvult ?x6431 (_ bv4294967296 64))))
(not $x6434))))
(check-sat)
(pop 1)
; lemma: node 546 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x6431 ((_ zero_extend 32) leaf_0)))
(let (($x6436 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x6431) ?x6431)))
(not $x6436))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x1056 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x1071 (bvadd (bvadd (bvadd ?x1056 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x4933 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x1073 (= ?x4933 (bvadd ?x1071 y7))))
(not $x1073))))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3372 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x3372)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x3375 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x3375)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x3373 ((_ zero_extend 56) leaf_1)))
(let (($x3376 (bvult ?x3373 (_ bv256 64))))
(not $x3376))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x3379 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x3379)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x3377 ((_ zero_extend 56) leaf_2)))
(let (($x3380 (bvult ?x3377 (_ bv256 64))))
(not $x3380))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x3383 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x3383)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x3381 ((_ zero_extend 56) leaf_3)))
(let (($x3384 (bvult ?x3381 (_ bv256 64))))
(not $x3384))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x3387 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x3387)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x3385 ((_ zero_extend 56) leaf_4)))
(let (($x3388 (bvult ?x3385 (_ bv256 64))))
(not $x3388))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x3391 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x3391)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x3389 ((_ zero_extend 56) leaf_5)))
(let (($x3392 (bvult ?x3389 (_ bv256 64))))
(not $x3392))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x3395 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x3395)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x3393 ((_ zero_extend 56) leaf_6)))
(let (($x3396 (bvult ?x3393 (_ bv256 64))))
(not $x3396))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x3399 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x3399)))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x3397 ((_ zero_extend 56) leaf_7)))
(let (($x3400 (bvult ?x3397 (_ bv256 64))))
(not $x3400))))
(check-sat)
(pop 1)
; lemma: node 639 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x3409 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x3411 (bvadd (bvadd ?x3409 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3413 (bvadd (bvadd ?x3411 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x3397 ((_ zero_extend 56) leaf_7)))
(let ((?x3422 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x3424 (bvadd (bvadd ?x3422 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x3426 (bvadd (bvadd ?x3424 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x3429 (= (bvadd (bvadd ?x3426 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x3397) (bvadd ?x3413 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x3429))))))))))
(check-sat)
(pop 1)
; lemma: node 648 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3431 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x3431)))
(check-sat)
(pop 1)
; lemma: node 654 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3434 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x3434)))
(check-sat)
(pop 1)
; lemma: node 657 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6533 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x6533)))
(check-sat)
(pop 1)
; lemma: node 676 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
; lemma: node 677 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6525 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x6525)))
(check-sat)
(pop 1)
; lemma: node 678 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6523 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6523)))
(check-sat)
(pop 1)
; lemma: node 685 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6523 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6523)))
(check-sat)
(pop 1)
; lemma: node 763 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6529 (bvadd leaf_0 (_ bv8 64))))
(let ((?x6521 (bvadd (_ bv8 64) leaf_0)))
(let (($x6519 (= ?x6521 ?x6529)))
(not $x6519)))))
(check-sat)
(pop 1)
; lemma: node 877 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
; lemma: node 878 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x6513 (= (and (distinct ((_ zero_extend 32) leaf_0) ((_ zero_extend 32) leaf_0)) true) false)))
(not $x6513)))
(check-sat)
(pop 1)
; lemma: node 879 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6495 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x6491 (bvadd (bvadd ?x6495 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x6487 (bvadd (bvadd ?x6491 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x6485 (bvadd ?x6487 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x6481 (= (and (distinct ?x6485 ?x6485) true) false)))
(not $x6481)))))))
(check-sat)
(pop 1)
; lemma: node 881 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
; lemma: node 882 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6386 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6386)))
(check-sat)
(pop 1)
