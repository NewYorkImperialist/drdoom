; drdoom normalisation lemmas for the certificate of original check_token vs recovered check_token (aarch64)
; 58 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 35626
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 64))
(assert
 (let ((?x148116 ((_ zero_extend 32) leaf_1)))
(let ((?x148123 (bvadd ?x148116 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x4237 (= (bvand (ite (= leaf_2 ?x148123) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x4237)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 47318
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25100 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x25100)))
(check-sat)
(pop 1)
; lemma: mask of leaf 156986
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x16745 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x16745)))
(check-sat)
(pop 1)
; lemma: node 20091 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 47130 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 47142 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2526 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x2526)))
(check-sat)
(pop 1)
; lemma: node 47143 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 47145 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 47156 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x11652 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x26326 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x34312 (= ?x26326 ?x11652)))
(not $x34312)))))
(check-sat)
(pop 1)
; lemma: node 47159 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x26146 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv64 64)) (bvadd leaf_0 (_ bv1114176 64)))))
(not $x26146)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x30319 (concat x0 x1)))
(let (($x40232 (= ?x30319 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x40232))))
(check-sat)
(pop 1)
; lemma: node 47344 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x10676 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x10676)))
(check-sat)
(pop 1)
; lemma: node 47344 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x45730 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x45730)))
(check-sat)
(pop 1)
; lemma: node 47344 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x119561 ((_ zero_extend 56) leaf_0)))
(let (($x45731 (bvult ?x119561 (_ bv256 64))))
(not $x45731))))
(check-sat)
(pop 1)
; lemma: node 47344 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x119561 ((_ zero_extend 56) leaf_0)))
(let (($x45734 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x119561) ?x119561)))
(not $x45734))))
(check-sat)
(pop 1)
; lemma: node 47359 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x45738 (= (and (distinct ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_0)) true) false)))
(not $x45738)))
(check-sat)
(pop 1)
; lemma: node 50217 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 50242 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 95628 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 154944 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 154960 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 154961 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x13233 (bvnot leaf_0)))
(let (($x36048 (= ?x13233 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x36048))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x35616 (concat x0 x1)))
(let (($x33712 (= ?x35616 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x33712))))
(check-sat)
(pop 1)
; lemma: node 156446 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x4955 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x4955)))
(check-sat)
(pop 1)
; lemma: node 156446 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x15688 (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
(not $x15688)))
(check-sat)
(pop 1)
; lemma: node 156446 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x148116 ((_ zero_extend 32) leaf_1)))
(let (($x16066 (bvult ?x148116 (_ bv4294967296 64))))
(not $x16066))))
(check-sat)
(pop 1)
; lemma: node 156446 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x148116 ((_ zero_extend 32) leaf_1)))
(let ((?x148123 (bvadd ?x148116 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x38889 (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) (_ bv4294967296 64)) ?x148116) ?x148123)))
(not $x38889)))))
(check-sat)
(pop 1)
; lemma: node 156467 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 2))
(declare-fun leaf_29 () (_ BitVec 1))
(declare-fun leaf_31 () (_ BitVec 2))
(declare-fun leaf_30 () (_ BitVec 2))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_27 () (_ BitVec 2))
(declare-fun leaf_28 () (_ BitVec 1))
(declare-fun leaf_26 () (_ BitVec 3))
(declare-fun leaf_24 () (_ BitVec 2))
(declare-fun leaf_22 () (_ BitVec 1))
(declare-fun leaf_25 () (_ BitVec 4))
(declare-fun leaf_23 () (_ BitVec 3))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_20 () (_ BitVec 2))
(declare-fun leaf_21 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 4))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 3))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 2))
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let ((?x140150 (bvadd (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_30)) (bvneg ((_ zero_extend 3) leaf_31)))))
(let ((?x140096 ((_ zero_extend 7) (bvadd (bvadd ?x140150 (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_29))) (_ bv19 5)))))
(let ((?x14571 (bvadd (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_26)) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_28)))))
(let ((?x3453 (bvadd (bvadd ?x14571 (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_27))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_9)))))
(let ((?x24576 (bvadd (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_23)) (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_25)))))
(let ((?x35532 (bvadd (bvadd ?x24576 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_22))) (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_24)))))
(let ((?x3671 ((_ zero_extend 5) (bvadd (bvadd ?x35532 ((_ zero_extend 10) (bvadd (bvadd ?x3453 ?x140096) (_ bv2240 12)))) (_ bv2293760 22)))))
(let ((?x35481 (bvadd (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_21)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_20)))))
(let ((?x22681 (bvadd (bvadd ?x35481 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_19))) (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_3)))))
(let ((?x7283 (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_17)) (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_18)))))
(let ((?x22700 ((_ zero_extend 4) (bvadd (bvadd ?x7283 ((_ zero_extend 5) (bvadd (bvadd ?x22681 ?x3671) (_ bv92274688 27)))) (_ bv2147483648 32)))))
(let ((?x16956 (bvadd (bvmul (_ bv4294967296 36) ((_ zero_extend 33) leaf_16)) (bvmul (_ bv34359738368 36) ((_ zero_extend 35) leaf_15)))))
(let ((?x6352 (bvadd (bvmul (_ bv549755813888 40) ((_ zero_extend 39) leaf_13)) (bvmul (_ bv68719476736 40) ((_ zero_extend 37) leaf_14)))))
(let ((?x139724 ((_ zero_extend 2) (bvadd (bvadd ?x6352 ((_ zero_extend 4) (bvadd (bvadd ?x16956 ?x22700) (_ bv34359738368 36)))) (_ bv549755813888 40)))))
(let ((?x35516 (bvadd (bvmul (_ bv2199023255552 42) ((_ zero_extend 41) leaf_11)) (bvmul (_ bv1099511627776 42) ((_ zero_extend 41) leaf_12)))))
(let ((?x14387 (bvadd (bvmul (_ bv8796093022208 44) ((_ zero_extend 43) leaf_9)) (bvmul (_ bv4398046511104 44) ((_ zero_extend 43) leaf_10)))))
(let ((?x4434 ((_ zero_extend 15) (bvadd (bvadd ?x14387 ((_ zero_extend 2) (bvadd (bvadd ?x35516 ?x139724) (_ bv2199023255552 42)))) (_ bv8796093022208 44)))))
(let ((?x77208 (bvadd (bvmul (_ bv18014398509481984 59) ((_ zero_extend 55) leaf_4)) (bvmul (_ bv576425567931334656 59) ((_ zero_extend 57) leaf_7)))))
(let ((?x22065 (bvadd (bvadd ?x77208 (bvmul (_ bv140737488355328 59) ((_ zero_extend 58) leaf_6))) (bvmul (_ bv576179277326712832 59) ((_ zero_extend 53) leaf_5)))))
(let ((?x87841 (bvadd (bvadd ?x22065 (bvmul (_ bv288230376151711744 59) ((_ zero_extend 58) leaf_3))) (bvmul (_ bv17592186044416 59) ((_ zero_extend 58) leaf_8)))))
(let ((?x87832 (bvadd ((_ zero_extend 3) (bvadd (bvadd ?x87841 ?x4434) (_ bv306068852800749568 59))) (bvmul (_ bv576460752303423488 62) ((_ zero_extend 60) leaf_2)))))
(let ((?x87826 ((_ zero_extend 2) (bvadd (bvadd ?x87832 (bvmul (_ bv2305843009213693952 62) ((_ zero_extend 61) leaf_1))) (_ bv2305843009213693952 62)))))
(let ((?x125237 (bvadd leaf_9 (_ bv1 1))))
(let ((?x125008 (bvadd leaf_3 (_ bv1 1))))
(let ((?x48938 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 ?x125008 leaf_4 (bvadd (bvneg leaf_5) (_ bv63 6)) leaf_6 (bvadd (bvneg leaf_7) (_ bv3 2)) leaf_8 ?x125237 leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd leaf_13 (_ bv1 1)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x125008 leaf_19 (bvadd (bvneg leaf_20) (_ bv3 2)) leaf_21 (bvadd leaf_22 (_ bv1 1)) leaf_23 (bvadd (bvneg leaf_24) (_ bv3 2)) leaf_25 ?x125237 leaf_26 (bvadd (bvneg leaf_27) (_ bv3 2)) leaf_28 (bvadd leaf_29 (_ bv1 1)) leaf_30 (bvadd (bvneg leaf_31) (_ bv3 2)))))
(let (($x87820 (= ?x48938 (bvadd ?x87826 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_0))))))
(not $x87820))))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 156468 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156484 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x13233 (bvnot leaf_0)))
(let (($x36048 (= ?x13233 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x36048))))
(check-sat)
(pop 1)
; lemma: node 156485 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 62))
(assert
 (let ((?x30796 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_1))))
(let (($x35282 (= (bvmul (_ bv11400714819323198485 64) (bvadd ((_ zero_extend 2) leaf_0) ?x30796)) (bvadd (bvmul (_ bv11400714819323198485 64) ((_ zero_extend 2) leaf_0)) ?x30796))))
(not $x35282))))
(check-sat)
(pop 1)
; lemma: node 156490 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x13233 (bvnot leaf_0)))
(let (($x36048 (= ?x13233 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x36048))))
(check-sat)
(pop 1)
; lemma: node 156497 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156500 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156502 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x13233 (bvnot leaf_0)))
(let (($x36048 (= ?x13233 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x36048))))
(check-sat)
(pop 1)
; lemma: node 156506 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156508 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156509 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156510 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156517 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x13233 (bvnot leaf_0)))
(let (($x36048 (= ?x13233 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x36048))))
(check-sat)
(pop 1)
; lemma: node 156526 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x45744 (bvnot leaf_0)))
(let (($x45747 (= ?x45744 ?x45746)))
(not $x45747)))))
(check-sat)
(pop 1)
; lemma: node 156531 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x35277 (bvnot leaf_0)))
(let (($x35102 (= ?x35277 (bvadd (bvneg leaf_0) (_ bv63 6)))))
(not $x35102))))
(check-sat)
(pop 1)
; lemma: node 156866 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_14 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 2))
(declare-fun leaf_15 () (_ BitVec 2))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 3))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_7 () (_ BitVec 3))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x14651 (bvadd (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_15)) (bvneg ((_ zero_extend 3) leaf_16)))))
(let ((?x18203 ((_ zero_extend 7) (bvadd (bvadd ?x14651 (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_14))) (_ bv19 5)))))
(let ((?x148108 (bvadd (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_11)) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_13)))))
(let ((?x148055 (bvadd (bvadd ?x148108 (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_12))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_10)))))
(let ((?x17937 (bvadd (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_7)) (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_9)))))
(let ((?x37558 (bvadd (bvadd ?x17937 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6))) (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_8)))))
(let ((?x157014 ((_ zero_extend 5) (bvadd (bvadd ?x37558 ((_ zero_extend 10) (bvadd (bvadd ?x148055 ?x18203) (_ bv2240 12)))) (_ bv2293760 22)))))
(let ((?x23332 (bvadd (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_5)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_4)))))
(let ((?x31881 (bvadd (bvadd ?x23332 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_3))) (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_2)))))
(let ((?x35613 ((_ zero_extend 28) leaf_1)))
(let ((?x32793 (bvmul (_ bv134217728 32) ?x35613)))
(let ((?x11551 (bvadd (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ?x32793) ((_ zero_extend 5) (bvadd (bvadd ?x31881 ?x157014) (_ bv92274688 27))))))
(let ((?x45746 (bvadd leaf_0 (_ bv1 1))))
(let ((?x146759 (concat ?x45746 leaf_1 (bvadd leaf_2 (_ bv1 1)) leaf_3 (bvadd (bvneg leaf_4) (_ bv3 2)) leaf_5 (bvadd leaf_6 (_ bv1 1)) leaf_7 (bvadd (bvneg leaf_8) (_ bv3 2)) leaf_9 (bvadd leaf_10 (_ bv1 1)) leaf_11 (bvadd (bvneg leaf_12) (_ bv3 2)) leaf_13 (bvadd leaf_14 (_ bv1 1)) leaf_15 (bvadd (bvneg leaf_16) (_ bv3 2)))))
(let (($x12550 (= ?x146759 (bvadd ?x11551 (_ bv2147483648 32)))))
(not $x12550)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 156872 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156875 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156878 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156879 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156896 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156897 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156898 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156899 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156902 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156910 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x32784 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32784)))
(check-sat)
(pop 1)
; lemma: node 156913 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_2 () (_ BitVec 1))
(assert
 (let ((?x36843 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_2))))
(let ((?x4952 (bvadd (bvadd ?x36843 (bvmul (_ bv2818572288 32) ((_ zero_extend 28) leaf_1))) (bvmul (_ bv2135587861 32) ((_ zero_extend 5) leaf_0)))))
(let ((?x32740 ((_ zero_extend 5) leaf_0)))
(let ((?x87817 (bvadd (bvadd (bvadd ?x36843 (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_1))) ?x32740) (_ bv2147483648 32))))
(let (($x35524 (= (bvmul (_ bv2135587861 32) ?x87817) (bvadd ?x4952 (_ bv2147483648 32)))))
(not $x35524)))))))
(check-sat)
(pop 1)
; lemma: node 156926 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156927 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156954 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
; lemma: node 156955 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44182 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44182)))
(check-sat)
(pop 1)
