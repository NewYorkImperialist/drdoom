; drdoom normalisation lemmas for the certificate of original cJSON_GetStringValue vs recovered cJSON_GetStringValue (x86_64)
; 69 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 0cec3a11b1221dfd8bc3c741625c5aa285409f5f8b660dda935ac56bd87ab698
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 63103
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x29897 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x29897)))
(check-sat)
(pop 1)
; lemma: mask of leaf 138088
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x29897 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x29897)))
(check-sat)
(pop 1)
; lemma: node 5395 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 6511 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 9784 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 9861 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x65733 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x126653 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x144900 (= ?x126653 ?x65733)))
(not $x144900)))))
(check-sat)
(pop 1)
; lemma: node 11264 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6395 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x6395)))
(check-sat)
(pop 1)
; lemma: node 11713 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x138860 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x138860)))
(check-sat)
(pop 1)
; lemma: node 18706 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9106 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x9106)))
(check-sat)
(pop 1)
; lemma: node 23130 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 27016 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 27400 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x81735 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x81735)))
(check-sat)
(pop 1)
; lemma: node 33340 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x140685 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x140685)))
(check-sat)
(pop 1)
; lemma: node 41324 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x114544 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x114544)))
(check-sat)
(pop 1)
; lemma: node 45579 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5505 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x5505)))
(check-sat)
(pop 1)
; lemma: node 48451 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x78399 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x78399)))
(check-sat)
(pop 1)
; lemma: node 55383 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x150588 (= (bvadd (_ bv24 64) leaf_0) (bvadd leaf_0 (_ bv24 64)))))
(not $x150588)))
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
 (let ((?x78579 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x110872 (bvadd (bvadd (bvadd ?x78579 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x113620 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x112830 (= ?x113620 (bvadd ?x110872 y7))))
(not $x112830))))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x58560 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x58560)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x15127 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x15127)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let (($x40428 (bvult ?x159206 (_ bv256 64))))
(not $x40428))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x85251 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x85251)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x116710 ((_ zero_extend 56) leaf_2)))
(let (($x119099 (bvult ?x116710 (_ bv256 64))))
(not $x119099))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x34325 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x34325)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let (($x142333 (bvult ?x142881 (_ bv256 64))))
(not $x142333))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x80671 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x80671)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let (($x62764 (bvult ?x88546 (_ bv256 64))))
(not $x62764))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x82434 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x82434)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x120476 ((_ zero_extend 56) leaf_5)))
(let (($x144180 (bvult ?x120476 (_ bv256 64))))
(not $x144180))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x139295 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x139295)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let (($x48162 (bvult ?x88306 (_ bv256 64))))
(not $x48162))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x11365 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x11365)))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let (($x93108 (bvult ?x148709 (_ bv256 64))))
(not $x93108))))
(check-sat)
(pop 1)
; lemma: node 58042 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x120476 ((_ zero_extend 56) leaf_5)))
(let ((?x53855 (bvmul (_ bv65536 64) ?x120476)))
(let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let ((?x110923 (bvmul (_ bv281474976710656 64) ?x159206)))
(let ((?x1237 ((_ zero_extend 56) leaf_0)))
(let ((?x89525 (bvmul (_ bv72057594037927936 64) ?x1237)))
(let ((?x116710 ((_ zero_extend 56) leaf_2)))
(let ((?x22158 (bvmul (_ bv1099511627776 64) ?x116710)))
(let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let ((?x109865 (bvmul (_ bv4294967296 64) ?x142881)))
(let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let ((?x143651 (bvmul (_ bv16777216 64) ?x88546)))
(let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let ((?x132403 (bvmul (_ bv256 64) ?x88306)))
(let ((?x34569 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x132403 ?x143651) ?x109865) ?x22158) ?x89525) ?x110923) ?x148709)))
(let ((?x57268 (bvadd (bvadd (bvadd (bvmul ?x1237 (_ bv72057594037927936 64)) (bvmul ?x159206 (_ bv281474976710656 64))) (bvmul ?x116710 (_ bv1099511627776 64))) (bvmul ?x142881 (_ bv4294967296 64)))))
(let ((?x116631 (bvadd (bvadd (bvadd ?x57268 (bvmul ?x88546 (_ bv16777216 64))) (bvmul ?x120476 (_ bv65536 64))) (bvmul ?x88306 (_ bv256 64)))))
(let ((?x150575 (bvadd ?x116631 ?x148709)))
(let (($x39519 (= ?x150575 (bvadd ?x34569 ?x53855))))
(not $x39519))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 71217 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x71217 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x66927 (= $x71217 false)))
(not $x66927))))
(check-sat)
(pop 1)
; lemma: node 76997 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x150533 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x150533)))
(check-sat)
(pop 1)
; lemma: node 78975 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x116710 ((_ zero_extend 56) leaf_2)))
(let ((?x114666 (bvmul (_ bv65536 64) ?x116710)))
(let ((?x1237 ((_ zero_extend 56) leaf_0)))
(let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let ((?x114445 (bvmul (_ bv281474976710656 64) ?x88306)))
(let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let ((?x14309 (bvmul (_ bv72057594037927936 64) ?x148709)))
(let ((?x120476 ((_ zero_extend 56) leaf_5)))
(let ((?x131676 (bvmul (_ bv1099511627776 64) ?x120476)))
(let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let ((?x65863 (bvmul (_ bv4294967296 64) ?x88546)))
(let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let ((?x87295 (bvmul (_ bv16777216 64) ?x142881)))
(let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let ((?x85055 (bvmul (_ bv256 64) ?x159206)))
(let ((?x28557 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x85055 ?x87295) ?x65863) ?x131676) ?x14309) ?x114445) ?x1237)))
(let ((?x74714 (bvadd ?x28557 ?x114666)))
(let (($x78888 (= (and (distinct ?x74714 ?x74714) true) false)))
(not $x78888))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 95310 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x72017 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x72017)))
(check-sat)
(pop 1)
; lemma: node 103183 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44367 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x44367)))
(check-sat)
(pop 1)
; lemma: node 104431 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x89556 (= (bvsub (bvadd leaf_0 (_ bv32 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65575 64)))))
(not $x89556)))
(check-sat)
(pop 1)
; lemma: node 106085 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x24907 (bvadd leaf_0 (_ bv8 64))))
(let ((?x3119 (bvadd (_ bv8 64) leaf_0)))
(let (($x44394 (= ?x3119 ?x24907)))
(not $x44394)))))
(check-sat)
(pop 1)
; lemma: node 112399 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x76874 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x76874)))
(check-sat)
(pop 1)
; lemma: node 116401 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x101094 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x101094)))
(check-sat)
(pop 1)
; lemma: node 117542 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x118807 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x118807)))
(check-sat)
(pop 1)
; lemma: node 124574 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let ((?x65863 (bvmul (_ bv4294967296 64) ?x88546)))
(let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let ((?x14309 (bvmul (_ bv72057594037927936 64) ?x148709)))
(let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let ((?x87295 (bvmul (_ bv16777216 64) ?x142881)))
(let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let ((?x85055 (bvmul (_ bv256 64) ?x159206)))
(let ((?x120476 ((_ zero_extend 56) leaf_5)))
(let ((?x131676 (bvmul (_ bv1099511627776 64) ?x120476)))
(let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let ((?x114445 (bvmul (_ bv281474976710656 64) ?x88306)))
(let ((?x40407 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) ?x114445)))
(let ((?x76139 (bvadd (bvadd (bvadd (bvadd (bvadd ?x40407 ?x131676) ?x85055) ?x87295) ?x14309) ?x65863)))
(let (($x137197 (= (and (distinct ?x76139 ?x76139) true) false)))
(not $x137197)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 126247 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9567 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x9567)))
(check-sat)
(pop 1)
; lemma: node 132696 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x89391 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x89391)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x58560 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x58560)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x15127 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x15127)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let (($x40428 (bvult ?x159206 (_ bv256 64))))
(not $x40428))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x85251 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x85251)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x116710 ((_ zero_extend 56) leaf_2)))
(let (($x119099 (bvult ?x116710 (_ bv256 64))))
(not $x119099))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x34325 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x34325)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let (($x142333 (bvult ?x142881 (_ bv256 64))))
(not $x142333))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x80671 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x80671)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let (($x62764 (bvult ?x88546 (_ bv256 64))))
(not $x62764))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x82434 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x82434)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x120476 ((_ zero_extend 56) leaf_5)))
(let (($x144180 (bvult ?x120476 (_ bv256 64))))
(not $x144180))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x139295 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x139295)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let (($x48162 (bvult ?x88306 (_ bv256 64))))
(not $x48162))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x11365 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x11365)))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let (($x93108 (bvult ?x148709 (_ bv256 64))))
(not $x93108))))
(check-sat)
(pop 1)
; lemma: node 138657 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x142881 ((_ zero_extend 56) leaf_3)))
(let ((?x109865 (bvmul (_ bv4294967296 64) ?x142881)))
(let ((?x1237 ((_ zero_extend 56) leaf_0)))
(let ((?x89525 (bvmul (_ bv72057594037927936 64) ?x1237)))
(let ((?x88546 ((_ zero_extend 56) leaf_4)))
(let ((?x143651 (bvmul (_ bv16777216 64) ?x88546)))
(let ((?x88306 ((_ zero_extend 56) leaf_6)))
(let ((?x132403 (bvmul (_ bv256 64) ?x88306)))
(let ((?x116710 ((_ zero_extend 56) leaf_2)))
(let ((?x22158 (bvmul (_ bv1099511627776 64) ?x116710)))
(let ((?x159206 ((_ zero_extend 56) leaf_1)))
(let ((?x110923 (bvmul (_ bv281474976710656 64) ?x159206)))
(let ((?x41846 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) ?x110923)))
(let ((?x148709 ((_ zero_extend 56) leaf_7)))
(let ((?x57268 (bvadd (bvadd (bvadd (bvmul ?x1237 (_ bv72057594037927936 64)) (bvmul ?x159206 (_ bv281474976710656 64))) (bvmul ?x116710 (_ bv1099511627776 64))) (bvmul ?x142881 (_ bv4294967296 64)))))
(let ((?x129565 (bvadd (bvadd ?x57268 (bvmul ?x88546 (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let ((?x150575 (bvadd (bvadd ?x129565 (bvmul ?x88306 (_ bv256 64))) ?x148709)))
(let (($x63732 (= ?x150575 (bvadd (bvadd (bvadd (bvadd (bvadd ?x41846 ?x22158) ?x132403) ?x143651) ?x89525) ?x109865))))
(not $x63732))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 143565 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x78241 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x78241)))
(check-sat)
(pop 1)
; lemma: node 144669 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10722 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv19 64)) (bvadd leaf_0 (_ bv3211283 64)))))
(not $x10722)))
(check-sat)
(pop 1)
; lemma: node 145716 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x57308 (bvadd leaf_0 (_ bv32 64))))
(let ((?x9182 (bvadd (_ bv32 64) leaf_0)))
(let (($x36711 (= ?x9182 ?x57308)))
(not $x36711)))))
(check-sat)
(pop 1)
; lemma: node 151845 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x150533 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x150533)))
(check-sat)
(pop 1)
; lemma: node 158874 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32743 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x32743)))
(check-sat)
(pop 1)
; lemma: node 159260 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80688 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x80688)))
(check-sat)
(pop 1)
