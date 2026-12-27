; drdoom normalisation lemmas for the certificate of original check_token vs recovered check_token (aarch64)
; 58 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 63139
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 64))
(assert
 (let ((?x133185 ((_ zero_extend 32) leaf_1)))
(let ((?x133202 (bvadd ?x133185 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x148202 (= (bvand (ite (= leaf_2 ?x133202) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x148202)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 63261
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148129 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x148129)))
(check-sat)
(pop 1)
; lemma: mask of leaf 133165
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148121 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x148121)))
(check-sat)
(pop 1)
; lemma: node 16750 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x148084 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x148122 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x148091 (= ?x148122 ?x148084)))
(not $x148091)))))
(check-sat)
(pop 1)
; lemma: node 23997 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148115 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x148115)))
(check-sat)
(pop 1)
; lemma: node 63145 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148086 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv64 64)) (bvadd leaf_0 (_ bv1114176 64)))))
(not $x148086)))
(check-sat)
(pop 1)
; lemma: node 130832 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x148232 (bvnot leaf_0)))
(let (($x148275 (= ?x148232 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x148275))))
(check-sat)
(pop 1)
; lemma: node 131063 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x148246 (bvnot leaf_0)))
(let (($x148285 (= ?x148246 (bvadd (bvneg leaf_0) (_ bv63 6)))))
(not $x148285))))
(check-sat)
(pop 1)
; lemma: node 131064 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x148232 (bvnot leaf_0)))
(let (($x148275 (= ?x148232 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x148275))))
(check-sat)
(pop 1)
; lemma: node 132592 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x148232 (bvnot leaf_0)))
(let (($x148275 (= ?x148232 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x148275))))
(check-sat)
(pop 1)
; lemma: node 132597 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132601 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_25 () (_ BitVec 4))
(declare-fun leaf_23 () (_ BitVec 3))
(declare-fun leaf_24 () (_ BitVec 2))
(declare-fun leaf_31 () (_ BitVec 2))
(declare-fun leaf_30 () (_ BitVec 2))
(declare-fun leaf_29 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_28 () (_ BitVec 1))
(declare-fun leaf_26 () (_ BitVec 3))
(declare-fun leaf_27 () (_ BitVec 2))
(declare-fun leaf_22 () (_ BitVec 1))
(declare-fun leaf_21 () (_ BitVec 1))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_20 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 4))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 3))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 4))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 2))
(declare-fun leaf_8 () (_ BitVec 1))
(assert
 (let ((?x111248 (bvadd (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_29)) (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_30)))))
(let ((?x111311 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_27)) (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_26)))))
(let ((?x101430 (bvadd (bvadd ?x111311 (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_28))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_9)))))
(let ((?x101431 (bvadd ?x101430 ((_ zero_extend 7) (bvadd (bvadd ?x111248 (bvneg ((_ zero_extend 3) leaf_31))) (_ bv19 5))))))
(let ((?x133205 (bvadd (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_22)) ((_ zero_extend 10) (bvadd ?x101431 (_ bv2240 12))))))
(let ((?x133147 (bvadd (bvadd ?x133205 (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_24))) (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_23)))))
(let ((?x101438 ((_ zero_extend 5) (bvadd (bvadd ?x133147 (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_25))) (_ bv2293760 22)))))
(let ((?x133190 (bvadd (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_3)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_20)))))
(let ((?x115116 (bvadd (bvadd ?x133190 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_19))) (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_21)))))
(let ((?x115108 (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_17)) (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_18)))))
(let ((?x115113 ((_ zero_extend 4) (bvadd (bvadd ?x115108 ((_ zero_extend 5) (bvadd (bvadd ?x115116 ?x101438) (_ bv92274688 27)))) (_ bv2147483648 32)))))
(let ((?x100998 (bvadd (bvmul (_ bv34359738368 36) ((_ zero_extend 35) leaf_15)) (bvmul (_ bv4294967296 36) ((_ zero_extend 33) leaf_16)))))
(let ((?x148417 (bvadd (bvmul (_ bv549755813888 40) ((_ zero_extend 39) leaf_13)) (bvmul (_ bv68719476736 40) ((_ zero_extend 37) leaf_14)))))
(let ((?x148396 ((_ zero_extend 2) (bvadd (bvadd ?x148417 ((_ zero_extend 4) (bvadd (bvadd ?x100998 ?x115113) (_ bv34359738368 36)))) (_ bv549755813888 40)))))
(let ((?x148373 (bvadd (bvmul (_ bv2199023255552 42) ((_ zero_extend 41) leaf_11)) (bvmul (_ bv1099511627776 42) ((_ zero_extend 41) leaf_12)))))
(let ((?x148297 (bvadd (bvmul (_ bv4398046511104 44) ((_ zero_extend 43) leaf_10)) (bvmul (_ bv8796093022208 44) ((_ zero_extend 43) leaf_9)))))
(let ((?x148306 ((_ zero_extend 15) (bvadd (bvadd ?x148297 ((_ zero_extend 2) (bvadd (bvadd ?x148373 ?x148396) (_ bv2199023255552 42)))) (_ bv8796093022208 44)))))
(let ((?x101459 (bvadd (bvmul (_ bv288230376151711744 59) ((_ zero_extend 58) leaf_3)) (bvmul (_ bv17592186044416 59) ((_ zero_extend 58) leaf_8)))))
(let ((?x147142 (bvadd (bvadd ?x101459 (bvmul (_ bv576425567931334656 59) ((_ zero_extend 57) leaf_7))) (bvmul (_ bv140737488355328 59) ((_ zero_extend 58) leaf_6)))))
(let ((?x101461 (bvadd (bvadd ?x147142 (bvmul (_ bv576179277326712832 59) ((_ zero_extend 53) leaf_5))) (bvmul (_ bv18014398509481984 59) ((_ zero_extend 55) leaf_4)))))
(let ((?x101462 (bvadd ((_ zero_extend 3) (bvadd (bvadd ?x101461 ?x148306) (_ bv306068852800749568 59))) (bvmul (_ bv2305843009213693952 62) ((_ zero_extend 61) leaf_1)))))
(let ((?x148260 ((_ zero_extend 2) (bvadd (bvadd ?x101462 (bvmul (_ bv576460752303423488 62) ((_ zero_extend 60) leaf_2))) (_ bv2305843009213693952 62)))))
(let ((?x133954 (bvadd leaf_9 (_ bv1 1))))
(let ((?x133823 (bvadd leaf_3 (_ bv1 1))))
(let ((?x133259 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 ?x133823 leaf_4 (bvadd (bvneg leaf_5) (_ bv63 6)) leaf_6 (bvadd (bvneg leaf_7) (_ bv3 2)) leaf_8 ?x133954 leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd leaf_13 (_ bv1 1)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x133823 leaf_19 (bvadd (bvneg leaf_20) (_ bv3 2)) leaf_21 (bvadd leaf_22 (_ bv1 1)) leaf_23 (bvadd (bvneg leaf_24) (_ bv3 2)) leaf_25 ?x133954 leaf_26 (bvadd (bvneg leaf_27) (_ bv3 2)) leaf_28 (bvadd leaf_29 (_ bv1 1)) leaf_30 (bvadd (bvneg leaf_31) (_ bv3 2)))))
(let (($x148257 (= ?x133259 (bvadd ?x148260 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_0))))))
(not $x148257))))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 132607 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132610 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132614 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x148232 (bvnot leaf_0)))
(let (($x148275 (= ?x148232 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x148275))))
(check-sat)
(pop 1)
; lemma: node 132615 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132616 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x148232 (bvnot leaf_0)))
(let (($x148275 (= ?x148232 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x148275))))
(check-sat)
(pop 1)
; lemma: node 132617 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 62))
(assert
 (let ((?x148280 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_1))))
(let (($x148277 (= (bvmul (_ bv11400714819323198485 64) (bvadd ((_ zero_extend 2) leaf_0) ?x148280)) (bvadd (bvmul (_ bv11400714819323198485 64) ((_ zero_extend 2) leaf_0)) ?x148280))))
(not $x148277))))
(check-sat)
(pop 1)
; lemma: node 132621 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132634 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132638 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132639 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
(check-sat)
(pop 1)
; lemma: node 132648 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148252 (bvnot leaf_0)))
(let (($x148256 (= ?x148252 ?x148313)))
(not $x148256)))))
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
 (let ((?x148262 (concat x0 x1)))
(let (($x101465 (= ?x148262 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x101465))))
(check-sat)
(pop 1)
; lemma: node 132695 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x147136 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x147136)))
(check-sat)
(pop 1)
; lemma: node 132695 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x133172 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x133172)))
(check-sat)
(pop 1)
; lemma: node 132695 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x24487 ((_ zero_extend 56) leaf_0)))
(let (($x24728 (bvult ?x24487 (_ bv256 64))))
(not $x24728))))
(check-sat)
(pop 1)
; lemma: node 132695 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x24487 ((_ zero_extend 56) leaf_0)))
(let (($x101478 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x24487) ?x24487)))
(not $x101478))))
(check-sat)
(pop 1)
; lemma: node 132856 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_2 () (_ BitVec 1))
(assert
 (let ((?x121605 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_2))))
(let ((?x27670 (bvadd (bvadd ?x121605 (bvmul (_ bv2818572288 32) ((_ zero_extend 28) leaf_1))) (bvmul (_ bv2135587861 32) ((_ zero_extend 5) leaf_0)))))
(let ((?x121601 ((_ zero_extend 5) leaf_0)))
(let ((?x121608 (bvadd (bvadd (bvadd ?x121605 (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_1))) ?x121601) (_ bv2147483648 32))))
(let (($x42619 (= (bvmul (_ bv2135587861 32) ?x121608) (bvadd ?x27670 (_ bv2147483648 32)))))
(not $x42619)))))))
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
 (let ((?x44101 (concat x0 x1)))
(let (($x148610 (= ?x44101 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x148610))))
(check-sat)
(pop 1)
; lemma: node 132865 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x101466 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x101466)))
(check-sat)
(pop 1)
; lemma: node 132865 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x24740 (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
(not $x24740)))
(check-sat)
(pop 1)
; lemma: node 132865 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x133185 ((_ zero_extend 32) leaf_1)))
(let (($x101467 (bvult ?x133185 (_ bv4294967296 64))))
(not $x101467))))
(check-sat)
(pop 1)
; lemma: node 132865 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x133185 ((_ zero_extend 32) leaf_1)))
(let ((?x133202 (bvadd ?x133185 (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)))))
(let (($x148551 (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) (_ bv4294967296 64)) ?x133185) ?x133202)))
(not $x148551)))))
(check-sat)
(pop 1)
; lemma: node 133029 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_7 () (_ BitVec 3))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_16 () (_ BitVec 2))
(declare-fun leaf_15 () (_ BitVec 2))
(declare-fun leaf_14 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 3))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x148463 (bvadd (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_14)) (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_15)))))
(let ((?x133188 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_12)) (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_11)))))
(let ((?x133189 (bvadd (bvadd ?x133188 (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_13))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_10)))))
(let ((?x148667 (bvadd ?x133189 ((_ zero_extend 7) (bvadd (bvadd ?x148463 (bvneg ((_ zero_extend 3) leaf_16))) (_ bv19 5))))))
(let ((?x148295 (bvadd (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6)) ((_ zero_extend 10) (bvadd ?x148667 (_ bv2240 12))))))
(let ((?x148302 (bvadd (bvadd ?x148295 (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_8))) (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_7)))))
(let ((?x148080 ((_ zero_extend 5) (bvadd (bvadd ?x148302 (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_9))) (_ bv2293760 22)))))
(let ((?x90485 (bvadd (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_2)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_4)))))
(let ((?x133232 (bvadd (bvadd ?x90485 (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_3))) (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_5)))))
(let ((?x121602 ((_ zero_extend 28) leaf_1)))
(let ((?x121603 (bvmul (_ bv134217728 32) ?x121602)))
(let ((?x90493 (bvadd (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ?x121603) ((_ zero_extend 5) (bvadd (bvadd ?x133232 ?x148080) (_ bv92274688 27))))))
(let ((?x148313 (bvadd leaf_0 (_ bv1 1))))
(let ((?x148702 (concat ?x148313 leaf_1 (bvadd leaf_2 (_ bv1 1)) leaf_3 (bvadd (bvneg leaf_4) (_ bv3 2)) leaf_5 (bvadd leaf_6 (_ bv1 1)) leaf_7 (bvadd (bvneg leaf_8) (_ bv3 2)) leaf_9 (bvadd leaf_10 (_ bv1 1)) leaf_11 (bvadd (bvneg leaf_12) (_ bv3 2)) leaf_13 (bvadd leaf_14 (_ bv1 1)) leaf_15 (bvadd (bvneg leaf_16) (_ bv3 2)))))
(let (($x148708 (= ?x148702 (bvadd ?x90493 (_ bv2147483648 32)))))
(not $x148708)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 133048 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x148552 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148552)))
(check-sat)
(pop 1)
; lemma: node 133062 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133068 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133069 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133070 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133071 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133075 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133076 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133078 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133079 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133082 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133084 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133085 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133086 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133089 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133091 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133092 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133093 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133100 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133133 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133139 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133145 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148547 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x148547)))
(check-sat)
(pop 1)
; lemma: node 133151 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x148526 (= (and (distinct ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_0)) true) false)))
(not $x148526)))
(check-sat)
(pop 1)
