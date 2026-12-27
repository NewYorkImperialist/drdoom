; drdoom normalisation lemmas for the certificate of original str_len vs recovered str_len (x86_64)
; 129 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 796d2fc33a3c45da76976aea8ced89fc0806184915c9e9297d9d58aab0ffa522
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 52
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25102 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x25102)))
(check-sat)
(pop 1)
; lemma: mask of leaf 999
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25102 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x25102)))
(check-sat)
(pop 1)
; lemma: node 65 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x16684 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x16684)))
(check-sat)
(pop 1)
; lemma: node 192 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13386 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x13386)))
(check-sat)
(pop 1)
; lemma: node 438 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1814 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1814)))
(check-sat)
(pop 1)
; lemma: node 478 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8155 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x8155)))
(check-sat)
(pop 1)
; lemma: node 679 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15200 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x15200)))
(check-sat)
(pop 1)
; lemma: node 764 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x15813 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x12689 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x16592 (= ?x12689 ?x15813)))
(not $x16592)))))
(check-sat)
(pop 1)
; lemma: node 810 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x34220 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv28 64)) (bvadd leaf_0 (_ bv3211292 64)))))
(not $x34220)))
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
 (let ((?x31821 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x30870 (bvadd (bvadd (bvadd ?x31821 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x29108 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x13718 (= ?x29108 (bvadd ?x30870 y7))))
(not $x13718))))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x43671 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x43671)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x41817 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x41817)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x43672 ((_ zero_extend 56) leaf_1)))
(let (($x31407 (bvult ?x43672 (_ bv256 64))))
(not $x31407))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x2216 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x2216)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x31416 ((_ zero_extend 56) leaf_2)))
(let (($x19160 (bvult ?x31416 (_ bv256 64))))
(not $x19160))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x43688 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x43688)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x6193 ((_ zero_extend 56) leaf_3)))
(let (($x18260 (bvult ?x6193 (_ bv256 64))))
(not $x18260))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x24416 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x24416)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x8289 ((_ zero_extend 56) leaf_4)))
(let (($x21484 (bvult ?x8289 (_ bv256 64))))
(not $x21484))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x4181 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x4181)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x16162 ((_ zero_extend 56) leaf_5)))
(let (($x11731 (bvult ?x16162 (_ bv256 64))))
(not $x11731))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x10741 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x10741)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x3639 ((_ zero_extend 56) leaf_6)))
(let (($x15392 (bvult ?x3639 (_ bv256 64))))
(not $x15392))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x9222 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x9222)))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x32962 ((_ zero_extend 56) leaf_7)))
(let (($x25660 (bvult ?x32962 (_ bv256 64))))
(not $x25660))))
(check-sat)
(pop 1)
; lemma: node 1764 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x21283 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x30217 (bvadd (bvadd ?x21283 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x8157 (bvadd (bvadd ?x30217 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x32962 ((_ zero_extend 56) leaf_7)))
(let ((?x43725 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x43696 (bvadd (bvadd ?x43725 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x43772 (bvadd (bvadd ?x43696 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x43796 (= (bvadd (bvadd ?x43772 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x32962) (bvadd ?x8157 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))))))
(not $x43796))))))))))
(check-sat)
(pop 1)
; lemma: node 2318 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43652 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x43652)))
(check-sat)
(pop 1)
; lemma: node 2572 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1814 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1814)))
(check-sat)
(pop 1)
; lemma: node 3283 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3283 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x34983 (= $x3283 true)))
(not $x34983))))
(check-sat)
(pop 1)
; lemma: node 3698 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3698 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x43635 (= $x3698 true)))
(not $x43635))))
(check-sat)
(pop 1)
; lemma: node 3911 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x43755 (bvadd leaf_0 (_ bv8 64))))
(let ((?x43628 (bvadd (_ bv8 64) leaf_0)))
(let (($x43611 (= ?x43628 ?x43755)))
(not $x43611)))))
(check-sat)
(pop 1)
; lemma: node 4787 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43552 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x43552)))
(check-sat)
(pop 1)
; lemma: node 4881 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15200 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x15200)))
(check-sat)
(pop 1)
; lemma: node 4887 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43153 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x43153)))
(check-sat)
(pop 1)
; lemma: node 4953 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4953 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x43146 (= $x4953 false)))
(not $x43146))))
(check-sat)
(pop 1)
; lemma: node 4957 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4957 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x43131 (= $x4957 true)))
(not $x43131))))
(check-sat)
(pop 1)
; lemma: node 5275 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13386 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x13386)))
(check-sat)
(pop 1)
; lemma: node 5284 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8155 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x8155)))
(check-sat)
(pop 1)
; lemma: node 5314 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 5402 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5402 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x21922 (= $x5402 true)))
(not $x21922))))
(check-sat)
(pop 1)
; lemma: node 5594 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5594 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x28728 (= $x5594 false)))
(not $x28728))))
(check-sat)
(pop 1)
; lemma: node 6025 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6025 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x8760 (= $x6025 true)))
(not $x8760))))
(check-sat)
(pop 1)
; lemma: node 6218 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6218 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x38091 (= $x6218 true)))
(not $x38091))))
(check-sat)
(pop 1)
; lemma: node 6473 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x43755 (bvadd leaf_0 (_ bv8 64))))
(let ((?x43628 (bvadd (_ bv8 64) leaf_0)))
(let (($x43611 (= ?x43628 ?x43755)))
(not $x43611)))))
(check-sat)
(pop 1)
; lemma: node 6520 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14035 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x14035)))
(check-sat)
(pop 1)
; lemma: node 6524 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43552 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x43552)))
(check-sat)
(pop 1)
; lemma: node 6808 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6808 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x20015 (= $x6808 true)))
(not $x20015))))
(check-sat)
(pop 1)
; lemma: node 7144 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7144 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x9909 (= $x7144 true)))
(not $x9909))))
(check-sat)
(pop 1)
; lemma: node 7198 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7198 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x4259 (= $x7198 true)))
(not $x4259))))
(check-sat)
(pop 1)
; lemma: node 7230 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7230 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x9448 (= $x7230 true)))
(not $x9448))))
(check-sat)
(pop 1)
; lemma: node 7237 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x20349 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x20997 (bvadd (bvadd ?x20349 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x15154 (bvadd (bvadd ?x20997 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x4605 (bvadd ?x15154 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let (($x27233 (= (and (distinct ?x4605 ?x4605) true) false)))
(not $x27233)))))))
(check-sat)
(pop 1)
; lemma: node 7241 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7241 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x5761 (= $x7241 false)))
(not $x5761))))
(check-sat)
(pop 1)
; lemma: node 7246 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7246 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x18440 (= $x7246 true)))
(not $x18440))))
(check-sat)
(pop 1)
; lemma: node 7255 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 7281 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7281 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x20342 (= $x7281 true)))
(not $x20342))))
(check-sat)
(pop 1)
; lemma: node 7621 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7621 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x4211 (= $x7621 true)))
(not $x4211))))
(check-sat)
(pop 1)
; lemma: node 7795 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7795 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x6753 (= $x7795 true)))
(not $x6753))))
(check-sat)
(pop 1)
; lemma: node 7913 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7913 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x16436 (= $x7913 true)))
(not $x16436))))
(check-sat)
(pop 1)
; lemma: node 8032 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8032 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x31188 (= $x8032 true)))
(not $x31188))))
(check-sat)
(pop 1)
; lemma: node 8387 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8387 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x18412 (= $x8387 true)))
(not $x18412))))
(check-sat)
(pop 1)
; lemma: node 8390 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8390 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x31382 (= $x8390 true)))
(not $x31382))))
(check-sat)
(pop 1)
; lemma: node 8466 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8466 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x8488 (= $x8466 false)))
(not $x8488))))
(check-sat)
(pop 1)
; lemma: node 8470 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8470 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x12959 (= $x8470 true)))
(not $x12959))))
(check-sat)
(pop 1)
; lemma: node 8901 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8901 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x38605 (= $x8901 true)))
(not $x38605))))
(check-sat)
(pop 1)
; lemma: node 9506 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9506 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x43767 (= $x9506 false)))
(not $x43767))))
(check-sat)
(pop 1)
; lemma: node 9653 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9653 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x43385 (= $x9653 true)))
(not $x43385))))
(check-sat)
(pop 1)
; lemma: node 9687 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9687 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x43393 (= $x9687 true)))
(not $x43393))))
(check-sat)
(pop 1)
; lemma: node 9696 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9696 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x21843 (= $x9696 true)))
(not $x21843))))
(check-sat)
(pop 1)
; lemma: node 9697 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9697 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x28860 (= $x9697 true)))
(not $x28860))))
(check-sat)
(pop 1)
; lemma: node 9758 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9758 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x28856 (= $x9758 true)))
(not $x28856))))
(check-sat)
(pop 1)
; lemma: node 9766 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9766 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x43400 (= $x9766 true)))
(not $x43400))))
(check-sat)
(pop 1)
; lemma: node 9771 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9771 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x27301 (= $x9771 false)))
(not $x27301))))
(check-sat)
(pop 1)
; lemma: node 9775 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x28878 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x28878)))
(check-sat)
(pop 1)
; lemma: node 10164 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10164 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x4429 (= $x10164 true)))
(not $x4429))))
(check-sat)
(pop 1)
; lemma: node 10172 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 10855 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10855 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x21379 (= $x10855 true)))
(not $x21379))))
(check-sat)
(pop 1)
; lemma: node 10952 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10952 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x4647 (= $x10952 true)))
(not $x4647))))
(check-sat)
(pop 1)
; lemma: node 10970 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10970 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x4458 (= $x10970 true)))
(not $x4458))))
(check-sat)
(pop 1)
; lemma: node 11080 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11080 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x4740 (= $x11080 true)))
(not $x4740))))
(check-sat)
(pop 1)
; lemma: node 11566 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11566 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x39146 (= $x11566 true)))
(not $x39146))))
(check-sat)
(pop 1)
; lemma: node 11998 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11998 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x12793 (= $x11998 true)))
(not $x12793))))
(check-sat)
(pop 1)
; lemma: node 12007 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12007 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x10673 (= $x12007 true)))
(not $x10673))))
(check-sat)
(pop 1)
; lemma: node 12079 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12079 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x3929 (= $x12079 true)))
(not $x3929))))
(check-sat)
(pop 1)
; lemma: node 12088 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12088 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x27512 (= $x12088 true)))
(not $x27512))))
(check-sat)
(pop 1)
; lemma: node 12151 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12151 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x6922 (= $x12151 true)))
(not $x6922))))
(check-sat)
(pop 1)
; lemma: node 12291 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12291 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x12848 (= $x12291 true)))
(not $x12848))))
(check-sat)
(pop 1)
; lemma: node 12302 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12302 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x11593 (= $x12302 true)))
(not $x11593))))
(check-sat)
(pop 1)
; lemma: node 12308 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12308 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x14709 (= $x12308 true)))
(not $x14709))))
(check-sat)
(pop 1)
; lemma: node 12602 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12602 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x12818 (= $x12602 true)))
(not $x12818))))
(check-sat)
(pop 1)
; lemma: node 12999 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12999 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x18906 (= $x12999 true)))
(not $x18906))))
(check-sat)
(pop 1)
; lemma: node 13126 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43153 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x43153)))
(check-sat)
(pop 1)
; lemma: node 13599 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13599 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x19796 (= $x13599 true)))
(not $x19796))))
(check-sat)
(pop 1)
; lemma: node 14037 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14037 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x13333 (= $x14037 true)))
(not $x13333))))
(check-sat)
(pop 1)
; lemma: node 14149 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x28878 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x28878)))
(check-sat)
(pop 1)
; lemma: node 14297 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14297 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x8924 (= $x14297 true)))
(not $x8924))))
(check-sat)
(pop 1)
; lemma: node 14486 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14486 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x8641 (= $x14486 true)))
(not $x8641))))
(check-sat)
(pop 1)
; lemma: node 14499 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14499 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x7470 (= $x14499 false)))
(not $x7470))))
(check-sat)
(pop 1)
; lemma: node 14514 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14514 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x21601 (= $x14514 false)))
(not $x21601))))
(check-sat)
(pop 1)
; lemma: node 14541 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14541 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x9180 (= $x14541 true)))
(not $x9180))))
(check-sat)
(pop 1)
; lemma: node 14545 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14545 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x7853 (= $x14545 true)))
(not $x7853))))
(check-sat)
(pop 1)
; lemma: node 14559 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14559 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x12473 (= $x14559 true)))
(not $x12473))))
(check-sat)
(pop 1)
; lemma: node 14601 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14601 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x21600 (= $x14601 true)))
(not $x21600))))
(check-sat)
(pop 1)
; lemma: node 14660 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14660 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x5439 (= $x14660 true)))
(not $x5439))))
(check-sat)
(pop 1)
; lemma: node 14804 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14804 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x8637 (= $x14804 true)))
(not $x8637))))
(check-sat)
(pop 1)
; lemma: node 14806 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14035 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x14035)))
(check-sat)
(pop 1)
; lemma: node 14809 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14809 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x31135 (= $x14809 true)))
(not $x31135))))
(check-sat)
(pop 1)
; lemma: node 14841 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14841 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x23164 (= $x14841 true)))
(not $x23164))))
(check-sat)
(pop 1)
; lemma: node 14853 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14853 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x9211 (= $x14853 true)))
(not $x9211))))
(check-sat)
(pop 1)
; lemma: node 14894 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14894 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x6010 (= $x14894 true)))
(not $x6010))))
(check-sat)
(pop 1)
; lemma: node 14904 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14904 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x15686 (= $x14904 true)))
(not $x15686))))
(check-sat)
(pop 1)
; lemma: node 14910 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14910 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x18937 (= $x14910 true)))
(not $x18937))))
(check-sat)
(pop 1)
; lemma: node 14943 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x14943 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x19800 (= $x14943 true)))
(not $x19800))))
(check-sat)
(pop 1)
; lemma: node 15581 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 15604 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15604 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x12781 (= $x15604 true)))
(not $x12781))))
(check-sat)
(pop 1)
; lemma: node 15610 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15610 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x18931 (= $x15610 true)))
(not $x18931))))
(check-sat)
(pop 1)
; lemma: node 15612 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15612 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x18899 (= $x15612 true)))
(not $x18899))))
(check-sat)
(pop 1)
; lemma: node 15720 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 15969 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15969 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x17446 (= $x15969 true)))
(not $x17446))))
(check-sat)
(pop 1)
; lemma: node 15980 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x15980 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x5802 (= $x15980 true)))
(not $x5802))))
(check-sat)
(pop 1)
; lemma: node 16018 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16018 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x1271 (= $x16018 true)))
(not $x1271))))
(check-sat)
(pop 1)
; lemma: node 16223 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16223 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x11532 (= $x16223 true)))
(not $x11532))))
(check-sat)
(pop 1)
; lemma: node 16263 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43107 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43107)))
(check-sat)
(pop 1)
; lemma: node 16332 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16332 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x29410 (= $x16332 true)))
(not $x29410))))
(check-sat)
(pop 1)
; lemma: node 16415 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16415 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x29406 (= $x16415 true)))
(not $x29406))))
(check-sat)
(pop 1)
; lemma: node 16783 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16783 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x29409 (= $x16783 true)))
(not $x29409))))
(check-sat)
(pop 1)
; lemma: node 16844 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16844 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x29414 (= $x16844 true)))
(not $x29414))))
(check-sat)
(pop 1)
; lemma: node 16870 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x16870 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x29421 (= $x16870 false)))
(not $x29421))))
(check-sat)
(pop 1)
; lemma: node 17055 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x17055 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x29417 (= $x17055 true)))
(not $x29417))))
(check-sat)
(pop 1)
; lemma: node 17107 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x17107 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x1560 (= $x17107 true)))
(not $x1560))))
(check-sat)
(pop 1)
