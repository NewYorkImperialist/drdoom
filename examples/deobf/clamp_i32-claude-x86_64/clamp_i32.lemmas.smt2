; drdoom normalisation lemmas for the certificate of original clamp_i32 vs recovered clamp_i32 (x86_64)
; 134 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: fe64cfb9a39edfc29b6657bf39e04f078e5e9fceac62af57b26e1e104ff113ed
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 9439
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(assert
 (let (($x127600 (and (not (= leaf_2 leaf_4)) (not (= leaf_3 leaf_2)))))
(let (($x35748 (not $x127600)))
(let (($x59801 (not (= leaf_0 leaf_1))))
(let (($x114127 (and $x59801 (or (bvsle (_ bv0 32) (bvadd (bvneg leaf_1) leaf_0)) $x127600) (or $x35748 (not (bvsle (_ bv0 32) (bvadd (bvneg leaf_1) leaf_0)))))))
(let (($x88174 (= (bvand (ite $x114127 (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x88174)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 66050
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x158283 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x158283)))
(check-sat)
(pop 1)
; lemma: mask of leaf 108394
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x158283 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x158283)))
(check-sat)
(pop 1)
; lemma: mask of leaf 145723
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 32))
(declare-fun leaf_4 () (_ BitVec 32))
(assert
 (let (($x17276 (and (not (= leaf_0 leaf_2)) (not (= leaf_1 leaf_0)))))
(let (($x49794 (not $x17276)))
(let (($x88898 (and (or $x17276 (bvsle (_ bv0 32) (bvadd (bvneg leaf_4) leaf_3))) (or (not (bvsle (_ bv0 32) (bvadd (bvneg leaf_4) leaf_3))) $x49794))))
(let (($x52 (= (bvand (ite $x88898 (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x52))))))
(check-sat)
(pop 1)
; lemma: node 1971 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x39563 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv13 64)) (bvadd leaf_0 (_ bv3211277 64)))))
(not $x39563)))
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
 (let ((?x5874 (concat x0 x1)))
(let (($x138464 (= ?x5874 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x138464))))
(check-sat)
(pop 1)
; lemma: node 2922 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 2922 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x19257 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x19257)))
(check-sat)
(pop 1)
; lemma: node 2922 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x3695 (bvult ?x30708 (_ bv4294967296 64))))
(not $x3695))))
(check-sat)
(pop 1)
; lemma: node 2922 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x61000 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x30708) ?x30708)))
(not $x61000))))
(check-sat)
(pop 1)
; lemma: node 6492 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3273 (= (bvadd (_ bv2097443 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097443 64)))))
(not $x3273)))
(check-sat)
(pop 1)
; lemma: node 9095 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
; lemma: node 11317 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x113713 (= (bvadd (_ bv2097444 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097460 64)))))
(not $x113713)))
(check-sat)
(pop 1)
; lemma: node 12692 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x70431 (= (bvadd (_ bv2097441 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097457 64)))))
(not $x70431)))
(check-sat)
(pop 1)
; lemma: node 16534 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x134118 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x134118)))
(check-sat)
(pop 1)
; lemma: node 16953 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x127799 (= (bvadd (_ bv2097446 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097462 64)))))
(not $x127799)))
(check-sat)
(pop 1)
; lemma: node 17469 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x102578 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x102578)))
(check-sat)
(pop 1)
; lemma: node 19921 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x31024 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x31024)))
(check-sat)
(pop 1)
; lemma: node 22467 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x124741 (= (bvadd (_ bv2097447 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097463 64)))))
(not $x124741)))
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
 (let ((?x7235 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x123757 (bvadd (bvadd (bvadd ?x7235 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x99368 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x111073 (= ?x99368 (bvadd ?x123757 y7))))
(not $x111073))))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x151136 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x151136)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x72817 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x72817)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let (($x92919 (bvult ?x64834 (_ bv256 64))))
(not $x92919))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x44226 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x44226)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let (($x128985 (bvult ?x127617 (_ bv256 64))))
(not $x128985))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x105462 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x105462)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let (($x119407 (bvult ?x56744 (_ bv256 64))))
(not $x119407))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x134457 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x134457)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let (($x62258 (bvult ?x22654 (_ bv256 64))))
(not $x62258))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x92620 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x92620)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let (($x112437 (bvult ?x130901 (_ bv256 64))))
(not $x112437))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x45042 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x45042)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let (($x139148 (bvult ?x58906 (_ bv256 64))))
(not $x139148))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x63626 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x63626)))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let (($x143423 (bvult ?x145834 (_ bv256 64))))
(not $x143423))))
(check-sat)
(pop 1)
; lemma: node 24775 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let ((?x136268 (bvmul (_ bv4294967296 64) ?x56744)))
(let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let ((?x4538 (bvmul (_ bv281474976710656 64) ?x64834)))
(let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let ((?x151945 (bvmul (_ bv256 64) ?x58906)))
(let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let ((?x123269 (bvmul (_ bv1099511627776 64) ?x127617)))
(let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let ((?x133893 (bvmul (_ bv16777216 64) ?x22654)))
(let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let ((?x69393 (bvmul (_ bv65536 64) ?x130901)))
(let ((?x17329 (bvadd (bvadd (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)) ((_ zero_extend 56) leaf_7)) ?x69393)))
(let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let ((?x150684 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ?x64834 (_ bv281474976710656 64))) (bvmul ?x127617 (_ bv1099511627776 64)))))
(let ((?x45694 (bvadd (bvadd (bvadd ?x150684 (bvmul ?x56744 (_ bv4294967296 64))) (bvmul ?x22654 (_ bv16777216 64))) (bvmul ?x130901 (_ bv65536 64)))))
(let ((?x128325 (bvadd (bvadd ?x45694 (bvmul ?x58906 (_ bv256 64))) ?x145834)))
(let (($x53515 (= ?x128325 (bvadd (bvadd (bvadd (bvadd (bvadd ?x17329 ?x133893) ?x123269) ?x151945) ?x4538) ?x136268))))
(not $x53515))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x151136 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x151136)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x72817 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x72817)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let (($x92919 (bvult ?x64834 (_ bv256 64))))
(not $x92919))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x44226 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x44226)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let (($x128985 (bvult ?x127617 (_ bv256 64))))
(not $x128985))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x105462 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x105462)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let (($x119407 (bvult ?x56744 (_ bv256 64))))
(not $x119407))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x134457 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x134457)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let (($x62258 (bvult ?x22654 (_ bv256 64))))
(not $x62258))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x92620 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x92620)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let (($x112437 (bvult ?x130901 (_ bv256 64))))
(not $x112437))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x45042 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x45042)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let (($x139148 (bvult ?x58906 (_ bv256 64))))
(not $x139148))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x63626 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x63626)))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let (($x143423 (bvult ?x145834 (_ bv256 64))))
(not $x143423))))
(check-sat)
(pop 1)
; lemma: node 28153 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let ((?x4538 (bvmul (_ bv281474976710656 64) ?x64834)))
(let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let ((?x151945 (bvmul (_ bv256 64) ?x58906)))
(let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let ((?x136268 (bvmul (_ bv4294967296 64) ?x56744)))
(let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let ((?x133893 (bvmul (_ bv16777216 64) ?x22654)))
(let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let ((?x69393 (bvmul (_ bv65536 64) ?x130901)))
(let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let ((?x123269 (bvmul (_ bv1099511627776 64) ?x127617)))
(let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x12536 (bvmul (_ bv72057594037927936 64) ?x98929)))
(let ((?x20348 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x12536 ?x123269) ?x145834) ?x69393) ?x133893) ?x136268) ?x151945)))
(let ((?x38714 (bvadd (bvadd (bvadd (bvmul ?x98929 (_ bv72057594037927936 64)) (bvmul ?x64834 (_ bv281474976710656 64))) (bvmul ?x127617 (_ bv1099511627776 64))) (bvmul ?x56744 (_ bv4294967296 64)))))
(let ((?x65222 (bvadd (bvadd (bvadd ?x38714 (bvmul ?x22654 (_ bv16777216 64))) (bvmul ?x130901 (_ bv65536 64))) (bvmul ?x58906 (_ bv256 64)))))
(let ((?x128325 (bvadd ?x65222 ?x145834)))
(let (($x69450 (= ?x128325 (bvadd ?x20348 ?x4538))))
(not $x69450))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 29240 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 29240 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x723 (= (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)) ((_ extract 31 0) (bvmul (_ bv4 64) ((_ zero_extend 56) leaf_0))))))
(not $x723)))
(check-sat)
(pop 1)
; lemma: node 29240 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x132728 (bvmul (_ bv4 64) ?x98929)))
(let (($x66067 (bvult ?x132728 (_ bv4294967296 64))))
(not $x66067)))))
(check-sat)
(pop 1)
; lemma: node 29240 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x132728 (bvmul (_ bv4 64) ?x98929)))
(let (($x29995 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x132728) ?x132728)))
(not $x29995)))))
(check-sat)
(pop 1)
; lemma: node 31806 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x19803 (bvmul (_ bv72 64) ?x98929)))
(let ((?x113827 (bvadd ?x19803 (_ bv16 64))))
(let (($x64910 (= (bvmul (_ bv8 64) (bvadd (bvmul (_ bv9 64) ?x98929) (_ bv2 64))) ?x113827)))
(not $x64910))))))
(check-sat)
(pop 1)
; lemma: node 33171 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6912 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x6912)))
(check-sat)
(pop 1)
; lemma: node 37091 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x102578 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x102578)))
(check-sat)
(pop 1)
; lemma: node 37574 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59081 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x59081)))
(check-sat)
(pop 1)
; lemma: node 44591 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x21274 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x21274)))
(check-sat)
(pop 1)
; lemma: node 45076 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x64645 (bvmul (_ bv32 64) ?x98929)))
(let ((?x130426 (bvadd ?x64645 (_ bv2097440 64))))
(let (($x57867 (= (bvadd (_ bv2097440 64) ?x64645) ?x130426)))
(not $x57867))))))
(check-sat)
(pop 1)
; lemma: node 45777 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x15708 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x152976 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x70907 (= ?x152976 ?x15708)))
(not $x70907)))))
(check-sat)
(pop 1)
; lemma: node 45819 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x49978 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x112926 (= ?x49978 (bvneg leaf_0))))
(not $x112926))))
(check-sat)
(pop 1)
; lemma: node 52817 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x79723 (bvadd leaf_0 (_ bv8 64))))
(let ((?x38866 (bvadd (_ bv8 64) leaf_0)))
(let (($x43517 (= ?x38866 ?x79723)))
(not $x43517)))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x129693 (concat x0 x1)))
(let (($x110280 (= ?x129693 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x110280))))
(check-sat)
(pop 1)
; lemma: node 54570 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x57756 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x57756)))
(check-sat)
(pop 1)
; lemma: node 54570 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x27471 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x27471)))
(check-sat)
(pop 1)
; lemma: node 54570 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let (($x18836 (bvult ?x47497 (_ bv256 32))))
(not $x18836))))
(check-sat)
(pop 1)
; lemma: node 54570 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let (($x140752 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x47497) ?x47497)))
(not $x140752))))
(check-sat)
(pop 1)
; lemma: node 55300 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x49978 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x112926 (= ?x49978 (bvneg leaf_0))))
(not $x112926))))
(check-sat)
(pop 1)
; lemma: node 57636 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x121869 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x121869)))
(check-sat)
(pop 1)
; lemma: node 60900 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
; lemma: node 64784 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x21901 (bvneg leaf_1)))
(let ((?x110859 (bvadd ?x21901 leaf_0)))
(let (($x36602 (= (bvadd leaf_0 ?x21901) ?x110859)))
(not $x36602)))))
(check-sat)
(pop 1)
; lemma: node 69563 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x64645 (bvmul (_ bv32 64) ?x98929)))
(let (($x66923 (= (bvmul (_ bv8 64) (bvmul (_ bv4 64) ?x98929)) ?x64645)))
(not $x66923)))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x151136 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x151136)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x72817 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x72817)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let (($x92919 (bvult ?x64834 (_ bv256 64))))
(not $x92919))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x44226 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x44226)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let (($x128985 (bvult ?x127617 (_ bv256 64))))
(not $x128985))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x105462 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x105462)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let (($x119407 (bvult ?x56744 (_ bv256 64))))
(not $x119407))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x134457 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x134457)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let (($x62258 (bvult ?x22654 (_ bv256 64))))
(not $x62258))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x92620 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x92620)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let (($x112437 (bvult ?x130901 (_ bv256 64))))
(not $x112437))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x45042 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x45042)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let (($x139148 (bvult ?x58906 (_ bv256 64))))
(not $x139148))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x63626 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x63626)))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let (($x143423 (bvult ?x145834 (_ bv256 64))))
(not $x143423))))
(check-sat)
(pop 1)
; lemma: node 73511 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x145834 ((_ zero_extend 56) leaf_7)))
(let ((?x64834 ((_ zero_extend 56) leaf_1)))
(let ((?x4538 (bvmul (_ bv281474976710656 64) ?x64834)))
(let ((?x130901 ((_ zero_extend 56) leaf_5)))
(let ((?x69393 (bvmul (_ bv65536 64) ?x130901)))
(let ((?x127617 ((_ zero_extend 56) leaf_2)))
(let ((?x123269 (bvmul (_ bv1099511627776 64) ?x127617)))
(let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x12536 (bvmul (_ bv72057594037927936 64) ?x98929)))
(let ((?x22654 ((_ zero_extend 56) leaf_4)))
(let ((?x133893 (bvmul (_ bv16777216 64) ?x22654)))
(let ((?x56744 ((_ zero_extend 56) leaf_3)))
(let ((?x136268 (bvmul (_ bv4294967296 64) ?x56744)))
(let ((?x58906 ((_ zero_extend 56) leaf_6)))
(let ((?x151945 (bvmul (_ bv256 64) ?x58906)))
(let ((?x6150 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x151945 ?x136268) ?x133893) ?x12536) ?x123269) ?x69393) ?x4538)))
(let ((?x38714 (bvadd (bvadd (bvadd (bvmul ?x98929 (_ bv72057594037927936 64)) (bvmul ?x64834 (_ bv281474976710656 64))) (bvmul ?x127617 (_ bv1099511627776 64))) (bvmul ?x56744 (_ bv4294967296 64)))))
(let ((?x65222 (bvadd (bvadd (bvadd ?x38714 (bvmul ?x22654 (_ bv16777216 64))) (bvmul ?x130901 (_ bv65536 64))) (bvmul ?x58906 (_ bv256 64)))))
(let ((?x128325 (bvadd ?x65222 ?x145834)))
(let (($x111000 (= ?x128325 (bvadd ?x6150 ?x145834))))
(not $x111000))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 73873 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x134271 (= (bvadd (_ bv2097444 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097444 64)))))
(not $x134271)))
(check-sat)
(pop 1)
; lemma: node 77738 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x84134 (= (bvadd (_ bv2097441 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097441 64)))))
(not $x84134)))
(check-sat)
(pop 1)
; lemma: node 79069 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x20539 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x20539)))
(check-sat)
(pop 1)
; lemma: node 80313 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x20920 (bvadd (bvadd (bvneg leaf_1) (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0))) (_ bv2162999 64))))
(let ((?x56481 (bvadd leaf_1 (_ bv18446744073709486073 64))))
(let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x19803 (bvmul (_ bv72 64) ?x98929)))
(let ((?x2403 (bvadd ?x19803 (_ bv2097456 64))))
(let (($x23804 (= (bvsub ?x2403 ?x56481) ?x20920)))
(not $x23804))))))))
(check-sat)
(pop 1)
; lemma: node 80457 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x57756 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x57756)))
(check-sat)
(pop 1)
; lemma: node 80457 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x27471 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x27471)))
(check-sat)
(pop 1)
; lemma: node 80457 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let (($x18836 (bvult ?x47497 (_ bv256 32))))
(not $x18836))))
(check-sat)
(pop 1)
; lemma: node 80457 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let (($x140752 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x47497) ?x47497)))
(not $x140752))))
(check-sat)
(pop 1)
; lemma: node 81330 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x148666 (= (bvadd (_ bv2097446 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097446 64)))))
(not $x148666)))
(check-sat)
(pop 1)
; lemma: node 82113 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
; lemma: node 86167 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x90024 (= (bvadd (_ bv2097447 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097447 64)))))
(not $x90024)))
(check-sat)
(pop 1)
; lemma: node 98679 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x74445 (bvadd (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x11259 (bvadd (bvadd ?x74445 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x61884 (bvadd (bvadd ?x11259 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x17367 (bvadd (bvadd ?x61884 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) ?x98929)))
(let (($x44603 (= (and (distinct ?x17367 ?x17367) true) false)))
(not $x44603))))))))
(check-sat)
(pop 1)
; lemma: node 100590 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x15185 (bvadd (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (bvneg leaf_1)) (_ bv2162983 64))))
(let ((?x56481 (bvadd leaf_1 (_ bv18446744073709486073 64))))
(let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x64645 (bvmul (_ bv32 64) ?x98929)))
(let ((?x130426 (bvadd ?x64645 (_ bv2097440 64))))
(let (($x45593 (= (bvsub ?x130426 ?x56481) ?x15185)))
(not $x45593))))))))
(check-sat)
(pop 1)
; lemma: node 103646 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x24197 (= (bvadd (_ bv2097445 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097461 64)))))
(not $x24197)))
(check-sat)
(pop 1)
; lemma: node 108927 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x80770 (= (bvadd (_ bv2097445 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097445 64)))))
(not $x80770)))
(check-sat)
(pop 1)
; lemma: node 110025 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 110025 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x19257 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x19257)))
(check-sat)
(pop 1)
; lemma: node 110025 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x3695 (bvult ?x30708 (_ bv4294967296 64))))
(not $x3695))))
(check-sat)
(pop 1)
; lemma: node 110025 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x61000 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x30708) ?x30708)))
(not $x61000))))
(check-sat)
(pop 1)
; lemma: node 115792 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
; lemma: node 115812 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
; lemma: node 115876 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x127717 (= (bvadd (_ bv2097442 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097458 64)))))
(not $x127717)))
(check-sat)
(pop 1)
; lemma: node 121479 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x129537 (= (bvadd (_ bv2097443 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097459 64)))))
(not $x129537)))
(check-sat)
(pop 1)
; lemma: node 122377 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x67585 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x67585)))
(check-sat)
(pop 1)
; lemma: node 123034 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98929 ((_ zero_extend 56) leaf_0)))
(let ((?x19803 (bvmul (_ bv72 64) ?x98929)))
(let ((?x2403 (bvadd ?x19803 (_ bv2097456 64))))
(let (($x56562 (= (bvadd (_ bv2097440 64) (bvadd ?x19803 (_ bv16 64))) ?x2403)))
(not $x56562))))))
(check-sat)
(pop 1)
; lemma: node 123366 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x21901 (bvneg leaf_1)))
(let ((?x110859 (bvadd ?x21901 leaf_0)))
(let (($x36602 (= (bvadd leaf_0 ?x21901) ?x110859)))
(not $x36602)))))
(check-sat)
(pop 1)
; lemma: node 123466 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x104867 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x104867)))
(check-sat)
(pop 1)
; lemma: node 125823 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 125823 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x19257 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x19257)))
(check-sat)
(pop 1)
; lemma: node 125823 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x3695 (bvult ?x30708 (_ bv4294967296 64))))
(not $x3695))))
(check-sat)
(pop 1)
; lemma: node 125823 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x61000 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x30708) ?x30708)))
(not $x61000))))
(check-sat)
(pop 1)
; lemma: node 129773 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 129773 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let ((?x77205 (bvmul (_ bv9 32) ?x47497)))
(let ((?x158293 (bvadd ?x77205 (_ bv2 32))))
(let (($x47661 (= ?x158293 ((_ extract 31 0) (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))))
(not $x47661))))))
(check-sat)
(pop 1)
; lemma: node 129773 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x153557 (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))
(let (($x45441 (bvult ?x153557 (_ bv4294967296 64))))
(not $x45441))))
(check-sat)
(pop 1)
; lemma: node 129773 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x153557 (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))
(let (($x113034 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x153557) ?x153557)))
(not $x113034))))
(check-sat)
(pop 1)
; lemma: node 131510 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x158313 (= (bvadd (_ bv2097442 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097442 64)))))
(not $x158313)))
(check-sat)
(pop 1)
; lemma: node 134542 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x155420 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x155420)))
(check-sat)
(pop 1)
; lemma: node 156968 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x47497 ((_ zero_extend 24) leaf_0)))
(let ((?x77205 (bvmul (_ bv9 32) ?x47497)))
(let ((?x158293 (bvadd ?x77205 (_ bv2 32))))
(let (($x145684 (= (bvadd (_ bv2 32) ?x77205) ?x158293)))
(not $x145684))))))
(check-sat)
(pop 1)
; lemma: node 157958 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x14710 ((_ extract 31 0) (_ bv0 64))))
(let (($x78233 (= (_ bv0 32) ?x14710)))
(not $x78233))))
(check-sat)
(pop 1)
; lemma: node 157958 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x19257 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x19257)))
(check-sat)
(pop 1)
; lemma: node 157958 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x3695 (bvult ?x30708 (_ bv4294967296 64))))
(not $x3695))))
(check-sat)
(pop 1)
; lemma: node 157958 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x30708 ((_ zero_extend 32) leaf_0)))
(let (($x61000 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x30708) ?x30708)))
(not $x61000))))
(check-sat)
(pop 1)
; lemma: node 158257 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143679 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x143679)))
(check-sat)
(pop 1)
