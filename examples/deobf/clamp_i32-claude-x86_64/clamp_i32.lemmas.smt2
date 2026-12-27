; drdoom normalisation lemmas for the certificate of original clamp_i32 vs recovered clamp_i32 (x86_64)
; 133 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: fe64cfb9a39edfc29b6657bf39e04f078e5e9fceac62af57b26e1e104ff113ed
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 35076
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x156695 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x156695)))
(check-sat)
(pop 1)
; lemma: mask of leaf 67592
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 32))
(declare-fun leaf_4 () (_ BitVec 32))
(assert
 (let (($x12250 (and (not (= leaf_0 leaf_2)) (not (= leaf_1 leaf_0)))))
(let (($x123589 (not $x12250)))
(let (($x111299 (and (or $x12250 (bvsle (_ bv0 32) (bvadd (bvneg leaf_4) leaf_3))) (or (not (bvsle (_ bv0 32) (bvadd (bvneg leaf_4) leaf_3))) $x123589))))
(let (($x64073 (= (bvand (ite $x111299 (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x64073))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 117694
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(assert
 (let (($x30245 (and (not (= leaf_2 leaf_4)) (not (= leaf_3 leaf_2)))))
(let (($x136587 (not $x30245)))
(let (($x21399 (not (= leaf_1 leaf_0))))
(let (($x28332 (and $x21399 (or $x30245 (bvsle (_ bv0 32) (bvadd leaf_1 (bvneg leaf_0)))) (or $x136587 (not (bvsle (_ bv0 32) (bvadd leaf_1 (bvneg leaf_0))))))))
(let (($x62382 (= (bvand (ite $x28332 (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x62382)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 122859
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x156695 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x156695)))
(check-sat)
(pop 1)
; lemma: node 2961 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x129512 (bvadd leaf_0 (_ bv8 64))))
(let ((?x67563 (bvadd (_ bv8 64) leaf_0)))
(let (($x23686 (= ?x67563 ?x129512)))
(not $x23686)))))
(check-sat)
(pop 1)
; lemma: node 3601 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x45237 (= (bvadd (_ bv2097442 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097442 64)))))
(not $x45237)))
(check-sat)
(pop 1)
; lemma: node 5954 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 6793 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x26030 (= (bvadd (_ bv2097446 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097446 64)))))
(not $x26030)))
(check-sat)
(pop 1)
; lemma: node 7369 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x57498 (= (bvadd (_ bv2097447 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097463 64)))))
(not $x57498)))
(check-sat)
(pop 1)
; lemma: node 10618 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x32320 (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x23073 (bvadd (bvadd ?x32320 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x31992 (bvadd (bvadd (bvadd ?x23073 ?x68128) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x61760 (bvadd ?x31992 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let (($x31937 (= (and (distinct ?x61760 ?x61760) true) false)))
(not $x31937))))))))
(check-sat)
(pop 1)
; lemma: node 12434 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x149796 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x149796)))
(check-sat)
(pop 1)
; lemma: node 13450 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32662 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv13 64)) (bvadd leaf_0 (_ bv3211277 64)))))
(not $x32662)))
(check-sat)
(pop 1)
; lemma: node 15586 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x153132 (bvmul (_ bv72 64) ?x68128)))
(let ((?x90964 (bvadd ?x153132 (_ bv2097456 64))))
(let (($x1421 (= (bvadd (_ bv2097440 64) (bvadd ?x153132 (_ bv16 64))) ?x90964)))
(not $x1421))))))
(check-sat)
(pop 1)
; lemma: node 21102 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x30148 (= (bvadd (_ bv2097446 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097462 64)))))
(not $x30148)))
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
 (let ((?x24703 (concat x0 x1)))
(let (($x123218 (= ?x24703 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x123218))))
(check-sat)
(pop 1)
; lemma: node 31643 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 31643 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x37672 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x37672)))
(check-sat)
(pop 1)
; lemma: node 31643 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x70972 (bvult ?x104458 (_ bv4294967296 64))))
(not $x70972))))
(check-sat)
(pop 1)
; lemma: node 31643 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x41913 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x104458) ?x104458)))
(not $x41913))))
(check-sat)
(pop 1)
; lemma: node 32441 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x13300 (= (bvadd (_ bv2097442 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097458 64)))))
(not $x13300)))
(check-sat)
(pop 1)
; lemma: node 34346 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x105924 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x105924)))
(check-sat)
(pop 1)
; lemma: node 36589 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x50594 (= (bvadd (_ bv2097441 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097441 64)))))
(not $x50594)))
(check-sat)
(pop 1)
; lemma: node 38062 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 38062 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x37672 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x37672)))
(check-sat)
(pop 1)
; lemma: node 38062 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x70972 (bvult ?x104458 (_ bv4294967296 64))))
(not $x70972))))
(check-sat)
(pop 1)
; lemma: node 38062 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x41913 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x104458) ?x104458)))
(not $x41913))))
(check-sat)
(pop 1)
; lemma: node 38675 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x71517 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x71517)))
(check-sat)
(pop 1)
; lemma: node 39011 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x99930 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x49887 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x78828 (= ?x49887 ?x99930)))
(not $x78828)))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x33066 (concat x0 x1)))
(let (($x156876 (= ?x33066 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x156876))))
(check-sat)
(pop 1)
; lemma: node 49718 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x80467 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x80467)))
(check-sat)
(pop 1)
; lemma: node 49718 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x80377 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x80377)))
(check-sat)
(pop 1)
; lemma: node 49718 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let (($x19220 (bvult ?x160265 (_ bv256 32))))
(not $x19220))))
(check-sat)
(pop 1)
; lemma: node 49718 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let (($x2185 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x160265) ?x160265)))
(not $x2185))))
(check-sat)
(pop 1)
; lemma: node 50806 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x83834 (= (bvadd (_ bv2097445 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097461 64)))))
(not $x83834)))
(check-sat)
(pop 1)
; lemma: node 51428 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x66955 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x66955)))
(check-sat)
(pop 1)
; lemma: node 52624 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x108438 (bvmul (_ bv32 64) ?x68128)))
(let ((?x144375 (bvadd ?x108438 (_ bv2097440 64))))
(let (($x147093 (= (bvadd (_ bv2097440 64) ?x108438) ?x144375)))
(not $x147093))))))
(check-sat)
(pop 1)
; lemma: node 54553 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x116935 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x116935)))
(check-sat)
(pop 1)
; lemma: node 57363 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x43078 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43078)))
(check-sat)
(pop 1)
; lemma: node 66102 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 66602 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 73001 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 73001 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x119339 (= (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)) ((_ extract 31 0) (bvmul (_ bv4 64) ((_ zero_extend 56) leaf_0))))))
(not $x119339)))
(check-sat)
(pop 1)
; lemma: node 73001 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x111765 (bvmul (_ bv4 64) ?x68128)))
(let (($x152999 (bvult ?x111765 (_ bv4294967296 64))))
(not $x152999)))))
(check-sat)
(pop 1)
; lemma: node 73001 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x111765 (bvmul (_ bv4 64) ?x68128)))
(let (($x86499 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x111765) ?x111765)))
(not $x86499)))))
(check-sat)
(pop 1)
; lemma: node 76210 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x102052 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x102052)))
(check-sat)
(pop 1)
; lemma: node 76375 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x111350 (= (bvadd (_ bv2097447 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097447 64)))))
(not $x111350)))
(check-sat)
(pop 1)
; lemma: node 78673 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 78673 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x37672 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x37672)))
(check-sat)
(pop 1)
; lemma: node 78673 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x70972 (bvult ?x104458 (_ bv4294967296 64))))
(not $x70972))))
(check-sat)
(pop 1)
; lemma: node 78673 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x41913 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x104458) ?x104458)))
(not $x41913))))
(check-sat)
(pop 1)
; lemma: node 80339 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 80471 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x153132 (bvmul (_ bv72 64) ?x68128)))
(let ((?x112399 (bvadd ?x153132 (_ bv16 64))))
(let (($x123265 (= (bvmul (_ bv8 64) (bvadd (bvmul (_ bv9 64) ?x68128) (_ bv2 64))) ?x112399)))
(not $x123265))))))
(check-sat)
(pop 1)
; lemma: node 81148 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x104389 (= (bvadd (_ bv2097444 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097460 64)))))
(not $x104389)))
(check-sat)
(pop 1)
; lemma: node 85904 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x158989 (= (bvadd (_ bv2097443 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097443 64)))))
(not $x158989)))
(check-sat)
(pop 1)
; lemma: node 96663 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8521 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x8521)))
(check-sat)
(pop 1)
; lemma: node 98031 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x129295 (bvneg leaf_0)))
(let ((?x127056 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x31553 (= ?x127056 ?x129295)))
(not $x31553)))))
(check-sat)
(pop 1)
; lemma: node 98111 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 98111 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x37672 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x37672)))
(check-sat)
(pop 1)
; lemma: node 98111 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x70972 (bvult ?x104458 (_ bv4294967296 64))))
(not $x70972))))
(check-sat)
(pop 1)
; lemma: node 98111 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x104458 ((_ zero_extend 32) leaf_0)))
(let (($x41913 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x104458) ?x104458)))
(not $x41913))))
(check-sat)
(pop 1)
; lemma: node 100493 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x80467 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x80467)))
(check-sat)
(pop 1)
; lemma: node 100493 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x80377 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x80377)))
(check-sat)
(pop 1)
; lemma: node 100493 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let (($x19220 (bvult ?x160265 (_ bv256 32))))
(not $x19220))))
(check-sat)
(pop 1)
; lemma: node 100493 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let (($x2185 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x160265) ?x160265)))
(not $x2185))))
(check-sat)
(pop 1)
; lemma: node 105202 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x10086 (bvadd (bvadd (bvneg leaf_1) (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0))) (_ bv2162999 64))))
(let ((?x88531 (bvadd leaf_1 (_ bv18446744073709486073 64))))
(let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x153132 (bvmul (_ bv72 64) ?x68128)))
(let ((?x90964 (bvadd ?x153132 (_ bv2097456 64))))
(let (($x63605 (= (bvsub ?x90964 ?x88531) ?x10086)))
(not $x63605))))))))
(check-sat)
(pop 1)
; lemma: node 106412 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x46365 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x46365)))
(check-sat)
(pop 1)
; lemma: node 110334 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x43078 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43078)))
(check-sat)
(pop 1)
; lemma: node 114708 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x7100 (= (bvadd (_ bv2097444 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097444 64)))))
(not $x7100)))
(check-sat)
(pop 1)
; lemma: node 116640 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x64140 (= (bvadd (_ bv2097443 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097459 64)))))
(not $x64140)))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x52411 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x10290 (bvadd (bvadd (bvadd ?x52411 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x33285 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x111772 (= ?x33285 (bvadd ?x10290 y7))))
(not $x111772))))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x136259 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x136259)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x76555 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x76555)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let (($x17178 (bvult ?x32517 (_ bv256 64))))
(not $x17178))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x123654 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x123654)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let (($x64280 (bvult ?x122697 (_ bv256 64))))
(not $x64280))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128773 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128773)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let (($x157774 (bvult ?x85555 (_ bv256 64))))
(not $x157774))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x101450 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x101450)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x156912 ((_ zero_extend 56) leaf_4)))
(let (($x86935 (bvult ?x156912 (_ bv256 64))))
(not $x86935))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x58850 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x58850)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let (($x157773 (bvult ?x130707 (_ bv256 64))))
(not $x157773))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x85903 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x85903)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let (($x50435 (bvult ?x46457 (_ bv256 64))))
(not $x50435))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x130210 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x130210)))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let (($x50232 (bvult ?x156648 (_ bv256 64))))
(not $x50232))))
(check-sat)
(pop 1)
; lemma: node 121452 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x156912 ((_ zero_extend 56) leaf_4)))
(let ((?x57195 (bvmul (_ bv16777216 64) ?x156912)))
(let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let ((?x17905 (bvmul (_ bv281474976710656 64) ?x32517)))
(let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x84468 (bvmul (_ bv72057594037927936 64) ?x68128)))
(let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let ((?x154929 (bvmul (_ bv65536 64) ?x130707)))
(let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let ((?x70888 (bvmul (_ bv4294967296 64) ?x85555)))
(let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let ((?x151889 (bvmul (_ bv256 64) ?x46457)))
(let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let ((?x66560 (bvmul (_ bv1099511627776 64) ?x122697)))
(let ((?x155219 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x66560 ?x151889) ?x70888) ?x154929) ?x156648) ?x84468) ?x17905)))
(let ((?x71659 (bvadd (bvadd (bvadd (bvmul ?x68128 (_ bv72057594037927936 64)) (bvmul ?x32517 (_ bv281474976710656 64))) (bvmul ?x122697 (_ bv1099511627776 64))) (bvmul ?x85555 (_ bv4294967296 64)))))
(let ((?x80390 (bvadd (bvadd (bvadd ?x71659 (bvmul ?x156912 (_ bv16777216 64))) (bvmul ?x130707 (_ bv65536 64))) (bvmul ?x46457 (_ bv256 64)))))
(let ((?x105789 (bvadd ?x80390 ?x156648)))
(let (($x14957 (= ?x105789 (bvadd ?x155219 ?x57195))))
(not $x14957))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 122916 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 132970 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x129295 (bvneg leaf_0)))
(let ((?x127056 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x31553 (= ?x127056 ?x129295)))
(not $x31553)))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x136259 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x136259)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x76555 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x76555)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let (($x17178 (bvult ?x32517 (_ bv256 64))))
(not $x17178))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x123654 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x123654)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let (($x64280 (bvult ?x122697 (_ bv256 64))))
(not $x64280))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128773 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128773)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let (($x157774 (bvult ?x85555 (_ bv256 64))))
(not $x157774))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x101450 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x101450)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x156912 ((_ zero_extend 56) leaf_4)))
(let (($x86935 (bvult ?x156912 (_ bv256 64))))
(not $x86935))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x58850 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x58850)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let (($x157773 (bvult ?x130707 (_ bv256 64))))
(not $x157773))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x85903 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x85903)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let (($x50435 (bvult ?x46457 (_ bv256 64))))
(not $x50435))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x130210 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x130210)))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let (($x50232 (bvult ?x156648 (_ bv256 64))))
(not $x50232))))
(check-sat)
(pop 1)
; lemma: node 135722 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let ((?x151889 (bvmul (_ bv256 64) ?x46457)))
(let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let ((?x70888 (bvmul (_ bv4294967296 64) ?x85555)))
(let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let ((?x154929 (bvmul (_ bv65536 64) ?x130707)))
(let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x84468 (bvmul (_ bv72057594037927936 64) ?x68128)))
(let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let ((?x66560 (bvmul (_ bv1099511627776 64) ?x122697)))
(let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let ((?x17905 (bvmul (_ bv281474976710656 64) ?x32517)))
(let ((?x33028 (bvadd (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)) ((_ zero_extend 56) leaf_7)) ?x17905)))
(let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let ((?x71659 (bvadd (bvadd (bvadd (bvmul ?x68128 (_ bv72057594037927936 64)) (bvmul ?x32517 (_ bv281474976710656 64))) (bvmul ?x122697 (_ bv1099511627776 64))) (bvmul ?x85555 (_ bv4294967296 64)))))
(let ((?x103608 (bvadd (bvadd ?x71659 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ?x130707 (_ bv65536 64)))))
(let ((?x105789 (bvadd (bvadd ?x103608 (bvmul ?x46457 (_ bv256 64))) ?x156648)))
(let (($x80525 (= ?x105789 (bvadd (bvadd (bvadd (bvadd (bvadd ?x33028 ?x66560) ?x84468) ?x154929) ?x70888) ?x151889))))
(not $x80525))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 138756 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159721 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x159721)))
(check-sat)
(pop 1)
; lemma: node 144742 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x57939 (bvadd (bvadd (bvneg leaf_1) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (_ bv2162983 64))))
(let ((?x88531 (bvadd leaf_1 (_ bv18446744073709486073 64))))
(let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x108438 (bvmul (_ bv32 64) ?x68128)))
(let ((?x144375 (bvadd ?x108438 (_ bv2097440 64))))
(let (($x152090 (= (bvsub ?x144375 ?x88531) ?x57939)))
(not $x152090))))))))
(check-sat)
(pop 1)
; lemma: node 146629 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let ((?x152767 (bvmul (_ bv9 32) ?x160265)))
(let ((?x144355 (bvadd ?x152767 (_ bv2 32))))
(let (($x23045 (= (bvadd (_ bv2 32) ?x152767) ?x144355)))
(not $x23045))))))
(check-sat)
(pop 1)
; lemma: node 149586 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x139222 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x139222)))
(check-sat)
(pop 1)
; lemma: node 156530 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x1838 (= (bvadd (_ bv2097445 64) (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0))) (bvadd (bvmul (_ bv32 64) ((_ zero_extend 56) leaf_0)) (_ bv2097445 64)))))
(not $x1838)))
(check-sat)
(pop 1)
; lemma: node 156758 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x134184 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x134184)))
(check-sat)
(pop 1)
; lemma: node 158013 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x23862 (= (bvadd (_ bv2097441 64) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv16 64))) (bvadd (bvmul (_ bv72 64) ((_ zero_extend 56) leaf_0)) (_ bv2097457 64)))))
(not $x23862)))
(check-sat)
(pop 1)
; lemma: node 158026 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x108438 (bvmul (_ bv32 64) ?x68128)))
(let (($x17926 (= (bvmul (_ bv8 64) (bvmul (_ bv4 64) ?x68128)) ?x108438)))
(not $x17926)))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x136259 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x136259)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x76555 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x76555)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let (($x17178 (bvult ?x32517 (_ bv256 64))))
(not $x17178))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x123654 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x123654)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let (($x64280 (bvult ?x122697 (_ bv256 64))))
(not $x64280))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128773 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128773)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let (($x157774 (bvult ?x85555 (_ bv256 64))))
(not $x157774))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x101450 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x101450)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x156912 ((_ zero_extend 56) leaf_4)))
(let (($x86935 (bvult ?x156912 (_ bv256 64))))
(not $x86935))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x58850 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x58850)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let (($x157773 (bvult ?x130707 (_ bv256 64))))
(not $x157773))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x85903 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x85903)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let (($x50435 (bvult ?x46457 (_ bv256 64))))
(not $x50435))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x130210 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x130210)))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let (($x50232 (bvult ?x156648 (_ bv256 64))))
(not $x50232))))
(check-sat)
(pop 1)
; lemma: node 158592 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x46457 ((_ zero_extend 56) leaf_6)))
(let ((?x151889 (bvmul (_ bv256 64) ?x46457)))
(let ((?x85555 ((_ zero_extend 56) leaf_3)))
(let ((?x70888 (bvmul (_ bv4294967296 64) ?x85555)))
(let ((?x156648 ((_ zero_extend 56) leaf_7)))
(let ((?x130707 ((_ zero_extend 56) leaf_5)))
(let ((?x154929 (bvmul (_ bv65536 64) ?x130707)))
(let ((?x122697 ((_ zero_extend 56) leaf_2)))
(let ((?x66560 (bvmul (_ bv1099511627776 64) ?x122697)))
(let ((?x156912 ((_ zero_extend 56) leaf_4)))
(let ((?x57195 (bvmul (_ bv16777216 64) ?x156912)))
(let ((?x32517 ((_ zero_extend 56) leaf_1)))
(let ((?x17905 (bvmul (_ bv281474976710656 64) ?x32517)))
(let ((?x68128 ((_ zero_extend 56) leaf_0)))
(let ((?x84468 (bvmul (_ bv72057594037927936 64) ?x68128)))
(let ((?x57507 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x84468 ?x17905) ?x57195) ?x66560) ?x154929) ?x156648) ?x70888)))
(let ((?x71659 (bvadd (bvadd (bvadd (bvmul ?x68128 (_ bv72057594037927936 64)) (bvmul ?x32517 (_ bv281474976710656 64))) (bvmul ?x122697 (_ bv1099511627776 64))) (bvmul ?x85555 (_ bv4294967296 64)))))
(let ((?x80390 (bvadd (bvadd (bvadd ?x71659 (bvmul ?x156912 (_ bv16777216 64))) (bvmul ?x130707 (_ bv65536 64))) (bvmul ?x46457 (_ bv256 64)))))
(let ((?x105789 (bvadd ?x80390 ?x156648)))
(let (($x136395 (= ?x105789 (bvadd ?x57507 ?x151889))))
(not $x136395))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 159076 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x90844 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x90844)))
(check-sat)
(pop 1)
; lemma: node 160594 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x105617 ((_ extract 31 0) (_ bv0 64))))
(let (($x63898 (= (_ bv0 32) ?x105617)))
(not $x63898))))
(check-sat)
(pop 1)
; lemma: node 160594 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x160265 ((_ zero_extend 24) leaf_0)))
(let ((?x152767 (bvmul (_ bv9 32) ?x160265)))
(let ((?x144355 (bvadd ?x152767 (_ bv2 32))))
(let (($x152426 (= ?x144355 ((_ extract 31 0) (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))))
(not $x152426))))))
(check-sat)
(pop 1)
; lemma: node 160594 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x69414 (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))
(let (($x156746 (bvult ?x69414 (_ bv4294967296 64))))
(not $x156746))))
(check-sat)
(pop 1)
; lemma: node 160594 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x69414 (bvadd (bvmul (_ bv9 64) ((_ zero_extend 56) leaf_0)) (_ bv2 64))))
(let (($x155360 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x69414) ?x69414)))
(not $x155360))))
(check-sat)
(pop 1)
