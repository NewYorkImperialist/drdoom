; drdoom normalisation lemmas for the certificate of original str_len vs recovered str_len (x86_64)
; 126 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 796d2fc33a3c45da76976aea8ced89fc0806184915c9e9297d9d58aab0ffa522
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 59
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14009 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x14009)))
(check-sat)
(pop 1)
; lemma: node 152 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14112 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x14112)))
(check-sat)
(pop 1)
; lemma: node 193 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14072 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x14072)))
(check-sat)
(pop 1)
; lemma: node 339 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14124 (bvadd leaf_0 (_ bv8 64))))
(let ((?x4743 (bvadd (_ bv8 64) leaf_0)))
(let (($x14148 (= ?x4743 ?x14124)))
(not $x14148)))))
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
 (let ((?x6907 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x7064 (bvadd (bvadd (bvadd ?x6907 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x6507 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x7592 (= ?x6507 (bvadd ?x7064 y7))))
(not $x7592))))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x9994 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x9994)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x10883 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x10883)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13924 ((_ zero_extend 56) leaf_1)))
(let (($x7668 (bvult ?x13924 (_ bv256 64))))
(not $x7668))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x8937 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x8937)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x13951 ((_ zero_extend 56) leaf_2)))
(let (($x7415 (bvult ?x13951 (_ bv256 64))))
(not $x7415))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x12566 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x12566)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x4451 ((_ zero_extend 56) leaf_3)))
(let (($x12513 (bvult ?x4451 (_ bv256 64))))
(not $x12513))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x3729 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x3729)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x3792 ((_ zero_extend 56) leaf_4)))
(let (($x6183 (bvult ?x3792 (_ bv256 64))))
(not $x6183))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x3055 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x3055)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x5150 ((_ zero_extend 56) leaf_5)))
(let (($x5372 (bvult ?x5150 (_ bv256 64))))
(not $x5372))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x14171 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x14171)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x10743 ((_ zero_extend 56) leaf_6)))
(let (($x2152 (bvult ?x10743 (_ bv256 64))))
(not $x2152))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x11806 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x11806)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x4090 ((_ zero_extend 56) leaf_7)))
(let (($x7705 (bvult ?x4090 (_ bv256 64))))
(not $x7705))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x13957 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x9170 (bvadd (bvadd ?x13957 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x7510 (bvadd (bvadd ?x9170 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x4090 ((_ zero_extend 56) leaf_7)))
(let ((?x6681 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x12333 (bvadd (bvadd ?x6681 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x13209 (bvadd (bvadd ?x12333 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x2176 (= (bvadd (bvadd ?x13209 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x4090) (bvadd ?x7510 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x2176))))))))))
(check-sat)
(pop 1)
; lemma: node 893 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2287 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x2287)))
(check-sat)
(pop 1)
; lemma: node 1257 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4079 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x4079)))
(check-sat)
(pop 1)
; lemma: node 1271 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14112 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x14112)))
(check-sat)
(pop 1)
; lemma: node 1405 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2028 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x2028)))
(check-sat)
(pop 1)
; lemma: node 1560 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4079 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x4079)))
(check-sat)
(pop 1)
; lemma: node 1674 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2287 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x2287)))
(check-sat)
(pop 1)
; lemma: node 1695 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1695 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x7974 (= $x1695 true)))
(not $x7974))))
(check-sat)
(pop 1)
; lemma: node 1703 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1703 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x5831 (= $x1703 true)))
(not $x5831))))
(check-sat)
(pop 1)
; lemma: node 1705 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1705 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x14104 (= $x1705 true)))
(not $x14104))))
(check-sat)
(pop 1)
; lemma: node 1716 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1716 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x7730 (= $x1716 true)))
(not $x7730))))
(check-sat)
(pop 1)
; lemma: node 1784 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1784 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x2677 (= $x1784 false)))
(not $x2677))))
(check-sat)
(pop 1)
; lemma: node 1787 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1787 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x1887 (= $x1787 true)))
(not $x1887))))
(check-sat)
(pop 1)
; lemma: node 1791 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1791 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x12662 (= $x1791 true)))
(not $x12662))))
(check-sat)
(pop 1)
; lemma: node 1794 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1794 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x7458 (= $x1794 true)))
(not $x7458))))
(check-sat)
(pop 1)
; lemma: node 1849 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 1871 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1871 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x7455 (= $x1871 true)))
(not $x7455))))
(check-sat)
(pop 1)
; lemma: node 1972 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1972 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x8214 (= $x1972 true)))
(not $x8214))))
(check-sat)
(pop 1)
; lemma: node 2321 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4403 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x4403)))
(check-sat)
(pop 1)
; lemma: node 2347 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x7827 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7827)))
(check-sat)
(pop 1)
; lemma: node 2365 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2365 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x12524 (= $x2365 true)))
(not $x12524))))
(check-sat)
(pop 1)
; lemma: node 2501 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2501 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x1755 (= $x2501 true)))
(not $x1755))))
(check-sat)
(pop 1)
; lemma: node 2502 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 3453 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3453 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x7138 (= $x3453 true)))
(not $x7138))))
(check-sat)
(pop 1)
; lemma: node 3645 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3645 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x12915 (= $x3645 true)))
(not $x12915))))
(check-sat)
(pop 1)
; lemma: node 3712 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4403 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x4403)))
(check-sat)
(pop 1)
; lemma: node 3744 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3744 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x3734 (= $x3744 true)))
(not $x3734))))
(check-sat)
(pop 1)
; lemma: node 3763 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3763 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x12352 (= $x3763 true)))
(not $x12352))))
(check-sat)
(pop 1)
; lemma: node 3800 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3800 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x12329 (= $x3800 true)))
(not $x12329))))
(check-sat)
(pop 1)
; lemma: node 3824 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3824 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x11031 (= $x3824 true)))
(not $x11031))))
(check-sat)
(pop 1)
; lemma: node 3846 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3846 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x7622 (= $x3846 true)))
(not $x7622))))
(check-sat)
(pop 1)
; lemma: node 4153 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4153 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x8870 (= $x4153 false)))
(not $x8870))))
(check-sat)
(pop 1)
; lemma: node 4342 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4342 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x11714 (= $x4342 true)))
(not $x11714))))
(check-sat)
(pop 1)
; lemma: node 4353 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4353 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x7816 (= $x4353 true)))
(not $x7816))))
(check-sat)
(pop 1)
; lemma: node 4428 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4428 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x12640 (= $x4428 true)))
(not $x12640))))
(check-sat)
(pop 1)
; lemma: node 5210 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3387 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x3387)))
(check-sat)
(pop 1)
; lemma: node 5214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6443 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x6443)))
(check-sat)
(pop 1)
; lemma: node 5364 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x8270 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x12311 (bvadd (bvadd ?x8270 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x2993 (bvadd (bvadd ?x12311 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x6192 (bvadd ?x2993 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x6498 (= (and (distinct ?x6192 ?x6192) true) false)))
(not $x6498)))))))
(check-sat)
(pop 1)
; lemma: node 5458 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5458 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x14051 (= $x5458 false)))
(not $x14051))))
(check-sat)
(pop 1)
; lemma: node 5529 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5529 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x1987 (= $x5529 true)))
(not $x1987))))
(check-sat)
(pop 1)
; lemma: node 5538 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5538 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x3618 (= $x5538 true)))
(not $x3618))))
(check-sat)
(pop 1)
; lemma: node 5540 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x7827 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7827)))
(check-sat)
(pop 1)
; lemma: node 5571 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5571 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x6789 (= $x5571 true)))
(not $x6789))))
(check-sat)
(pop 1)
; lemma: node 5578 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5578 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x10728 (= $x5578 true)))
(not $x10728))))
(check-sat)
(pop 1)
; lemma: node 5584 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5584 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x12707 (= $x5584 true)))
(not $x12707))))
(check-sat)
(pop 1)
; lemma: node 5623 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2028 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x2028)))
(check-sat)
(pop 1)
; lemma: node 6394 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6394 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x4286 (= $x6394 true)))
(not $x4286))))
(check-sat)
(pop 1)
; lemma: node 6442 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6442 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x11421 (= $x6442 true)))
(not $x11421))))
(check-sat)
(pop 1)
; lemma: node 6448 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6448 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x3542 (= $x6448 true)))
(not $x3542))))
(check-sat)
(pop 1)
; lemma: node 6496 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6496 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x8190 (= $x6496 true)))
(not $x8190))))
(check-sat)
(pop 1)
; lemma: node 6497 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6497 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x7991 (= $x6497 true)))
(not $x7991))))
(check-sat)
(pop 1)
; lemma: node 6545 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6545 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x7796 (= $x6545 true)))
(not $x7796))))
(check-sat)
(pop 1)
; lemma: node 6555 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6555 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x1663 (= $x6555 false)))
(not $x1663))))
(check-sat)
(pop 1)
; lemma: node 6579 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6579 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x1892 (= $x6579 true)))
(not $x1892))))
(check-sat)
(pop 1)
; lemma: node 6586 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6586 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x4447 (= $x6586 true)))
(not $x4447))))
(check-sat)
(pop 1)
; lemma: node 6624 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6624 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x10921 (= $x6624 false)))
(not $x10921))))
(check-sat)
(pop 1)
; lemma: node 6627 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6627 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x14086 (= $x6627 true)))
(not $x14086))))
(check-sat)
(pop 1)
; lemma: node 6636 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6636 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x5719 (= $x6636 true)))
(not $x5719))))
(check-sat)
(pop 1)
; lemma: node 6751 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6751 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x14166 (= $x6751 true)))
(not $x14166))))
(check-sat)
(pop 1)
; lemma: node 6862 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6862 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x13959 (= $x6862 true)))
(not $x13959))))
(check-sat)
(pop 1)
; lemma: node 6869 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6869 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x7376 (= $x6869 true)))
(not $x7376))))
(check-sat)
(pop 1)
; lemma: node 6893 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6893 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x12892 (= $x6893 true)))
(not $x12892))))
(check-sat)
(pop 1)
; lemma: node 6897 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6897 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x11499 (= $x6897 true)))
(not $x11499))))
(check-sat)
(pop 1)
; lemma: node 6898 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6898 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x2194 (= $x6898 true)))
(not $x2194))))
(check-sat)
(pop 1)
; lemma: node 6915 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6915 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x12316 (= $x6915 false)))
(not $x12316))))
(check-sat)
(pop 1)
; lemma: node 6918 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6918 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x2121 (= $x6918 true)))
(not $x2121))))
(check-sat)
(pop 1)
; lemma: node 7007 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7007 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x12318 (= $x7007 true)))
(not $x12318))))
(check-sat)
(pop 1)
; lemma: node 7014 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7014 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x8947 (= $x7014 true)))
(not $x8947))))
(check-sat)
(pop 1)
; lemma: node 7039 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7039 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x12663 (= $x7039 true)))
(not $x12663))))
(check-sat)
(pop 1)
; lemma: node 7057 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7057 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x14180 (= $x7057 true)))
(not $x14180))))
(check-sat)
(pop 1)
; lemma: node 7063 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7063 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x9301 (= $x7063 true)))
(not $x9301))))
(check-sat)
(pop 1)
; lemma: node 7076 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7076 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x3428 (= $x7076 false)))
(not $x3428))))
(check-sat)
(pop 1)
; lemma: node 7078 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 7081 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7081 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x14122 (= $x7081 false)))
(not $x14122))))
(check-sat)
(pop 1)
; lemma: node 7089 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7089 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x14083 (= $x7089 true)))
(not $x14083))))
(check-sat)
(pop 1)
; lemma: node 7092 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7092 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x7615 (= $x7092 true)))
(not $x7615))))
(check-sat)
(pop 1)
; lemma: node 7095 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7095 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x12356 (= $x7095 true)))
(not $x12356))))
(check-sat)
(pop 1)
; lemma: node 7103 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7103 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x3834 (= $x7103 true)))
(not $x3834))))
(check-sat)
(pop 1)
; lemma: node 7107 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7107 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x7570 (= $x7107 true)))
(not $x7570))))
(check-sat)
(pop 1)
; lemma: node 7153 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14124 (bvadd leaf_0 (_ bv8 64))))
(let ((?x4743 (bvadd (_ bv8 64) leaf_0)))
(let (($x14148 (= ?x4743 ?x14124)))
(not $x14148)))))
(check-sat)
(pop 1)
; lemma: node 7436 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7436 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x12314 (= $x7436 true)))
(not $x12314))))
(check-sat)
(pop 1)
; lemma: node 7564 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7564 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x2664 (= $x7564 false)))
(not $x2664))))
(check-sat)
(pop 1)
; lemma: node 7646 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7646 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x5739 (= $x7646 true)))
(not $x5739))))
(check-sat)
(pop 1)
; lemma: node 7657 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7657 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x13721 (= $x7657 true)))
(not $x13721))))
(check-sat)
(pop 1)
; lemma: node 7710 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7710 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x5851 (= $x7710 true)))
(not $x5851))))
(check-sat)
(pop 1)
; lemma: node 7819 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7819 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x5693 (= $x7819 true)))
(not $x5693))))
(check-sat)
(pop 1)
; lemma: node 8712 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8712 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x3503 (= $x8712 true)))
(not $x3503))))
(check-sat)
(pop 1)
; lemma: node 9063 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3387 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x3387)))
(check-sat)
(pop 1)
; lemma: node 9074 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9074 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x5113 (= $x9074 true)))
(not $x5113))))
(check-sat)
(pop 1)
; lemma: node 9886 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9886 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x3962 (= $x9886 true)))
(not $x3962))))
(check-sat)
(pop 1)
; lemma: node 9906 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9906 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x3952 (= $x9906 true)))
(not $x3952))))
(check-sat)
(pop 1)
; lemma: node 9979 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7082 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x7082)))
(check-sat)
(pop 1)
; lemma: node 9997 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 10004 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 10011 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10011 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x12986 (= $x10011 true)))
(not $x12986))))
(check-sat)
(pop 1)
; lemma: node 10020 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3774 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3774)))
(check-sat)
(pop 1)
; lemma: node 10022 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10022 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x3391 (= $x10022 true)))
(not $x3391))))
(check-sat)
(pop 1)
; lemma: node 10039 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6443 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x6443)))
(check-sat)
(pop 1)
; lemma: node 10104 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10104 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x14041 (= $x10104 true)))
(not $x14041))))
(check-sat)
(pop 1)
; lemma: node 10293 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10293 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x10480 (= $x10293 true)))
(not $x10480))))
(check-sat)
(pop 1)
; lemma: node 10299 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10299 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x3944 (= $x10299 true)))
(not $x3944))))
(check-sat)
(pop 1)
; lemma: node 11121 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11121 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x12347 (= $x11121 true)))
(not $x12347))))
(check-sat)
(pop 1)
; lemma: node 12406 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12406 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x6331 (= $x12406 true)))
(not $x6331))))
(check-sat)
(pop 1)
; lemma: node 12417 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12417 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x4166 (= $x12417 true)))
(not $x4166))))
(check-sat)
(pop 1)
; lemma: node 12419 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12419 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x7731 (= $x12419 true)))
(not $x7731))))
(check-sat)
(pop 1)
; lemma: node 13266 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13266 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x10717 (= $x13266 true)))
(not $x10717))))
(check-sat)
(pop 1)
