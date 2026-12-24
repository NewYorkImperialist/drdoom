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
 (let (($x857 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x857)))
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
 (let ((?x3095 (concat x0 x1)))
(let (($x6342 (= ?x3095 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x6342))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x3087 (= (_ bv0 8) ?x989)))
(not $x3087))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_0))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x243 (bvadd (bvadd ?x241 (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd ?x243 ?x250)))
(let ((?x236 ((_ zero_extend 16) leaf_5)))
(let ((?x237 ((_ zero_extend 16) leaf_4)))
(let ((?x238 (bvmul (_ bv7 24) ?x237)))
(let ((?x231 ((_ zero_extend 16) leaf_3)))
(let ((?x229 (bvmul (_ bv5 24) ?x231)))
(let ((?x225 ((_ zero_extend 16) leaf_2)))
(let ((?x227 (bvmul (_ bv3 24) ?x225)))
(let ((?x1362 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv65536 24) ((_ zero_extend 16) leaf_0))) ?x227)))
(let ((?x1368 (bvadd (bvadd (bvadd ?x1362 ?x229) ?x238) ?x236)))
(let (($x1370 (= ?x1368 ((_ extract 23 0) ?x233))))
(not $x1370))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_0))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x243 (bvadd (bvadd ?x241 (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd ?x243 ?x250)))
(let (($x1372 (bvult ?x233 (_ bv16777216 32))))
(not $x1372)))))))
(check-sat)
(pop 1)
; lemma: node 15 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_0))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x243 (bvadd (bvadd ?x241 (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x233 (bvadd ?x243 ?x250)))
(let (($x1376 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x233) ?x233)))
(not $x1376)))))))
(check-sat)
(pop 1)
; lemma: node 16 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x236 ((_ zero_extend 16) leaf_5)))
(let ((?x237 ((_ zero_extend 16) leaf_4)))
(let ((?x238 (bvmul (_ bv7 24) ?x237)))
(let ((?x231 ((_ zero_extend 16) leaf_3)))
(let ((?x229 (bvmul (_ bv5 24) ?x231)))
(let ((?x225 ((_ zero_extend 16) leaf_2)))
(let ((?x227 (bvmul (_ bv3 24) ?x225)))
(let ((?x1362 (bvadd (bvadd ((_ zero_extend 16) leaf_1) (bvmul (_ bv65536 24) ((_ zero_extend 16) leaf_0))) ?x227)))
(let ((?x1368 (bvadd (bvadd (bvadd ?x1362 ?x229) ?x238) ?x236)))
(let ((?x3062 (bvadd (bvadd (bvadd (bvadd ((_ zero_extend 16) leaf_1) ?x227) ?x229) ?x238) ?x236)))
(let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let ((?x1356 (bvmul (_ bv65536 24) ?x1354)))
(let (($x3057 (= (bvor ?x1356 ?x3062) ?x1368)))
(not $x3057)))))))))))))))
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
 (let ((?x237 ((_ zero_extend 16) leaf_4)))
(let ((?x5973 (bvadd (bvadd ((_ zero_extend 16) leaf_0) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1))) (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x225 ((_ zero_extend 16) leaf_2)))
(let ((?x1358 ((_ zero_extend 16) leaf_1)))
(let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let ((?x13160 (bvadd ?x1354 ?x1358 ?x225 (bvneg ((_ zero_extend 16) leaf_3)) ?x237 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x225) (bvmul (_ bv2 24) ?x1358))))
(let (($x9765 (= ?x13160 (bvadd (bvadd ?x5973 (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3))) ?x237))))
(not $x9765)))))))))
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
 (let ((?x9710 (concat x0 x1 x2)))
(let (($x9672 (= ?x9710 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x9672))))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9663 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x9663)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9618 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x9618)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x13155 (bvult (_ bv0 24) (_ bv2 24))))
(not $x13155)))
(check-sat)
(pop 1)
; lemma: node 22 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x12064 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x13113 (= ?x12064 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x13113))))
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
 (let ((?x13124 (concat x0 x1 x2)))
(let (($x13139 (= ?x13124 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x13139))))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3750 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x3750)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11507 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x11507)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x13149 (bvult (_ bv0 24) (_ bv4 24))))
(not $x13149)))
(check-sat)
(pop 1)
; lemma: node 26 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x5262 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x13132 (= ?x5262 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x13132))))
(check-sat)
(pop 1)
; lemma: node 31 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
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
 (let ((?x11513 (concat x0 x1 x2)))
(let (($x11517 (= ?x11513 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x11517))))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3776 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x3776)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x3777 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x3777)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11766 (bvult (_ bv0 24) (_ bv8 24))))
(not $x11766)))
(check-sat)
(pop 1)
; lemma: node 33 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x11508 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x13118 (= ?x11508 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x13118))))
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
 (let ((?x9747 (concat x0 x1)))
(let (($x9751 (= ?x9747 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x9751))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x849 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1354) ?x1354)))
(not $x849))))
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
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 40 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x849 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1354) ?x1354)))
(not $x849))))
(check-sat)
(pop 1)
; lemma: node 363 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 365 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 366 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 379 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8025 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x9761 (bvadd (bvadd ?x8025 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x5949 (bvadd (bvadd ?x9761 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x9753)))
(let (($x8019 (= (and (distinct ?x5949 ?x5949) true) false)))
(not $x8019)))))))
(check-sat)
(pop 1)
; lemma: node 380 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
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
 (let ((?x9800 (concat x0 x1 x2)))
(let (($x9759 (= ?x9800 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x9759))))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3150 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x3150)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8488 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x8488)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x6037 (bvult (_ bv0 32) (_ bv2 32))))
(not $x6037)))
(check-sat)
(pop 1)
; lemma: node 388 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9472 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x9766 (= ?x9472 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x9766))))
(check-sat)
(pop 1)
; lemma: node 413 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 415 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 457 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x251 ((_ zero_extend 24) leaf_4)))
(let ((?x9474 (bvmul (_ bv256 32) ?x251)))
(let ((?x253 ((_ zero_extend 24) leaf_3)))
(let ((?x4101 (bvmul (_ bv7 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_2)))
(let ((?x1921 (bvmul (_ bv5 32) ?x245)))
(let ((?x239 ((_ zero_extend 24) leaf_1)))
(let ((?x11987 (bvmul (_ bv3 32) ?x239)))
(let ((?x11993 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_6))) ?x11987)))
(let ((?x11989 (bvadd (bvadd (bvadd (bvadd ?x11993 ?x1921) ?x4101) ?x9474) ?x250)))
(let ((?x11986 ((_ zero_extend 24) leaf_6)))
(let ((?x9473 (bvmul (_ bv65536 32) ?x11986)))
(let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x11996 (= (bvadd ?x247 ?x11987 ?x1921 ?x4101 ?x9474 ?x250 ?x9473) ?x11989)))
(not $x11996)))))))))))))))))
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
 (let ((?x8513 (concat x0 x1)))
(let (($x12007 (= ?x8513 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x12007))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12012 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x12012)))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8025 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x9761 (bvadd (bvadd ?x8025 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x5949 (bvadd (bvadd ?x9761 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x9753)))
(let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x251 ((_ zero_extend 24) leaf_4)))
(let ((?x9474 (bvmul (_ bv256 32) ?x251)))
(let ((?x253 ((_ zero_extend 24) leaf_3)))
(let ((?x4101 (bvmul (_ bv7 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_2)))
(let ((?x1921 (bvmul (_ bv5 32) ?x245)))
(let ((?x239 ((_ zero_extend 24) leaf_1)))
(let ((?x11987 (bvmul (_ bv3 32) ?x239)))
(let ((?x11993 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_6))) ?x11987)))
(let ((?x11989 (bvadd (bvadd (bvadd (bvadd ?x11993 ?x1921) ?x4101) ?x9474) ?x250)))
(let (($x3088 (= ?x11989 ((_ extract 31 0) ?x5949))))
(not $x3088))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8025 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x9761 (bvadd (bvadd ?x8025 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x5949 (bvadd (bvadd ?x9761 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x9753)))
(let (($x3070 (bvult ?x5949 (_ bv4294967296 64))))
(not $x3070)))))))
(check-sat)
(pop 1)
; lemma: node 643 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8025 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x9761 (bvadd (bvadd ?x8025 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x5949 (bvadd (bvadd ?x9761 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x9753)))
(let (($x3839 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x5949) ?x5949)))
(not $x3839)))))))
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
 (let ((?x5793 (concat x0 x1)))
(let (($x8505 (= ?x5793 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x8505))))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 761 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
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
 (let ((?x5974 (concat x0 x1 x2)))
(let (($x6006 (= ?x5974 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x6006))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x3087 (= (_ bv0 8) ?x989)))
(not $x3087))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8000 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x8000)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x11775 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x11775)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let ((?x248 (bvmul (_ bv65536 32) ?x247)))
(let (($x13162 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x247 (_ bv65536 32))) (_ bv0 32)) ?x248)))
(not $x13162)))))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 812 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
(check-sat)
(pop 1)
; lemma: node 894 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13170 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x13170)))
(check-sat)
(pop 1)
; lemma: node 919 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 920 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 956 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13164 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x13164)))
(check-sat)
(pop 1)
; lemma: node 1024 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12063 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x12063)))
(check-sat)
(pop 1)
; lemma: node 1036 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3055 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x3055)))
(check-sat)
(pop 1)
; lemma: node 1039 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11556 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x11556)))
(check-sat)
(pop 1)
; lemma: node 1095 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x13171 (= (bvsub (bvadd leaf_0 (_ bv1 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv65540 64)))))
(not $x13171)))
(check-sat)
(pop 1)
; lemma: node 1115 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13172 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x13172)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 1139 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 1146 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 1154 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5966 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x5966)))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 1161 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x6005 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x247) ?x247)))
(not $x6005))))
(check-sat)
(pop 1)
; lemma: node 1183 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8531 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x8531)))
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
 (let ((?x13182 (concat x0 x1 x2)))
(let (($x9781 (= ?x13182 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x9781))))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x6046 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x6046)))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x8037 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x8037)))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x9783 (bvult (_ bv0 32) (_ bv4 32))))
(not $x9783)))
(check-sat)
(pop 1)
; lemma: node 1246 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6638 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x6069 (= ?x6638 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x6069))))
(check-sat)
(pop 1)
; lemma: node 1280 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 1287 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x8455 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x8455)))
(check-sat)
(pop 1)
; lemma: node 1290 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 1290 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 1290 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 1290 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x849 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1354) ?x1354)))
(not $x849))))
(check-sat)
(pop 1)
; lemma: node 1303 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x12012 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x12012)))
(check-sat)
(pop 1)
; lemma: node 1303 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8007 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x6029 (bvadd (bvadd ?x8007 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x6318 (bvadd (bvadd ?x6029 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x9753)))
(let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x11986 ((_ zero_extend 24) leaf_6)))
(let ((?x9479 (bvmul (_ bv256 32) ?x11986)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_0))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x243 (bvadd (bvadd ?x241 (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x843 (bvadd (bvadd ?x243 ?x9479) ?x250)))
(let (($x13179 (= ?x843 ((_ extract 31 0) ?x6318))))
(not $x13179)))))))))))))
(check-sat)
(pop 1)
; lemma: node 1303 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8007 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x6029 (bvadd (bvadd ?x8007 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x6318 (bvadd (bvadd ?x6029 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x9753)))
(let (($x8454 (bvult ?x6318 (_ bv4294967296 64))))
(not $x8454)))))))
(check-sat)
(pop 1)
; lemma: node 1303 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x9753 ((_ zero_extend 56) leaf_5)))
(let ((?x8007 (bvadd (bvadd ((_ zero_extend 56) leaf_1) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x6029 (bvadd (bvadd ?x8007 (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x6318 (bvadd (bvadd ?x6029 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x9753)))
(let (($x3168 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x6318) ?x6318)))
(not $x3168)))))))
(check-sat)
(pop 1)
; lemma: node 1316 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 1316 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 1316 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 1316 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x849 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1354) ?x1354)))
(not $x849))))
(check-sat)
(pop 1)
; lemma: node 1317 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 1329 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 1329 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 1329 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x13112 (bvult ?x1354 (_ bv256 24))))
(not $x13112))))
(check-sat)
(pop 1)
; lemma: node 1329 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let (($x849 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x1354) ?x1354)))
(not $x849))))
(check-sat)
(pop 1)
; lemma: node 1331 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 1334 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x250 ((_ zero_extend 24) leaf_5)))
(let ((?x11986 ((_ zero_extend 24) leaf_6)))
(let ((?x9479 (bvmul (_ bv256 32) ?x11986)))
(let ((?x241 (bvadd (bvadd ((_ zero_extend 24) leaf_1) (bvmul (_ bv65536 32) ((_ zero_extend 24) leaf_0))) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x243 (bvadd (bvadd ?x241 (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)))))
(let ((?x843 (bvadd (bvadd ?x243 ?x9479) ?x250)))
(let (($x8029 (= (bvadd (bvadd ?x243 ?x250) ?x9479) ?x843)))
(not $x8029)))))))))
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
 (let ((?x9497 (concat x0 x1)))
(let (($x8466 (= ?x9497 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x8466))))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x13115 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x13115)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x5334 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x5334)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x8472 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x8472)))
(check-sat)
(pop 1)
; lemma: node 1341 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 16) leaf_0)))
(let ((?x1356 (bvmul (_ bv65536 24) ?x1354)))
(let (($x6654 (= (bvadd (bvmul ?x1354 (_ bv65536 24)) (_ bv0 24)) ?x1356)))
(not $x6654)))))
(check-sat)
(pop 1)
; lemma: node 1428 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13167 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x13167)))
(check-sat)
(pop 1)
; lemma: node 1432 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6014 (bvadd leaf_0 (_ bv1 64))))
(let ((?x8463 (bvadd (_ bv1 64) leaf_0)))
(let (($x8464 (= ?x8463 ?x6014)))
(not $x8464)))))
(check-sat)
(pop 1)
; lemma: node 1798 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 2031 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 2036 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 2073 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 2074 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 2076 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9501 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x9501)))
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
 (let ((?x251 ((_ zero_extend 24) leaf_4)))
(let ((?x253 ((_ zero_extend 24) leaf_3)))
(let ((?x4101 (bvmul (_ bv7 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_2)))
(let ((?x1921 (bvmul (_ bv5 32) ?x245)))
(let ((?x8476 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1921)))
(let ((?x5408 (bvadd (bvadd ?x8476 ?x4101) ?x251)))
(let ((?x239 ((_ zero_extend 24) leaf_1)))
(let ((?x247 ((_ zero_extend 24) leaf_0)))
(let ((?x6094 (bvadd ?x247 ?x239 ?x245 (bvneg ?x253) ?x251 (bvmul (_ bv8 32) ?x253) (bvmul (_ bv4 32) ?x245) (bvmul (_ bv2 32) ?x239))))
(let (($x3950 (= ?x6094 ?x5408)))
(not $x3950)))))))))))))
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
 (let ((?x12961 (concat x0 x1 x2)))
(let (($x3159 (= ?x12961 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x3159))))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x9506 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x9506)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x6589 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x6589)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x6597 (bvult (_ bv0 32) (_ bv8 32))))
(not $x6597)))
(check-sat)
(pop 1)
; lemma: node 3678 (concat, rule 11) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6557 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x12994 (= ?x6557 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x12994))))
(check-sat)
(pop 1)
; lemma: node 3691 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: rule 12 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x6534 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x6534)))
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
 (let ((?x251 ((_ zero_extend 24) leaf_4)))
(let ((?x253 ((_ zero_extend 24) leaf_3)))
(let ((?x4101 (bvmul (_ bv7 32) ?x253)))
(let ((?x245 ((_ zero_extend 24) leaf_2)))
(let ((?x1921 (bvmul (_ bv5 32) ?x245)))
(let ((?x8476 (bvadd (bvadd ((_ zero_extend 24) leaf_0) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_1))) ?x1921)))
(let ((?x5408 (bvadd (bvadd ?x8476 ?x4101) ?x251)))
(let (($x6085 (bvult ?x5408 (_ bv16777216 32))))
(not $x6085))))))))))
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
 (let ((?x6237 (concat x0 x1 x2)))
(let (($x6574 (= ?x6237 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x6574))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x8000 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x8000)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3047 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x3047)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x247 ((_ zero_extend 24) leaf_0)))
(let (($x5950 (bvult ?x247 (_ bv256 32))))
(not $x5950))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let ((?x989 ((_ extract 7 0) (_ bv0 32))))
(let (($x3087 (= (_ bv0 8) ?x989)))
(not $x3087))))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x6541 (bvult (_ bv0 32) (_ bv256 32))))
(not $x6541)))
(check-sat)
(pop 1)
; lemma: node 5191 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x6510 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x13016 (= ?x6510 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x13016))))
(check-sat)
(pop 1)
; lemma: node 5204 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 5205 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 5220 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1378 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1378)))
(check-sat)
(pop 1)
