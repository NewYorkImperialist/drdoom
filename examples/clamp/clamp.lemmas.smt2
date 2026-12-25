; drdoom normalisation lemmas for the certificate of original clamp vs recovered clamp (x86_64)
; 49 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 6ee618899336134780a114797079abb6a6cc2052956e02c7eaf6f82f4175a671
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 226
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6792 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x6792)))
(check-sat)
(pop 1)
; lemma: mask of leaf 253
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6792 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x6792)))
(check-sat)
(pop 1)
; lemma: node 233 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6786 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x6786)))
(check-sat)
(pop 1)
; lemma: node 252 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6782 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x6784 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x1261 (= ?x6784 ?x6782)))
(not $x1261)))))
(check-sat)
(pop 1)
; lemma: node 262 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1290 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv13 64)) (bvadd leaf_0 (_ bv3211277 64)))))
(not $x1290)))
(check-sat)
(pop 1)
; lemma: node 348 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x1296 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x1296)))
(check-sat)
(pop 1)
; lemma: node 413 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1257 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1298 (= ?x1257 (bvneg leaf_0))))
(not $x1298))))
(check-sat)
(pop 1)
; lemma: node 521 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1257 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1298 (= ?x1257 (bvneg leaf_0))))
(not $x1298))))
(check-sat)
(pop 1)
; lemma: node 528 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1293 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x1293)))
(check-sat)
(pop 1)
; lemma: node 547 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 559 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1280 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1280)))
(check-sat)
(pop 1)
; lemma: node 591 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1275 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1275)))
(check-sat)
(pop 1)
; lemma: node 654 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
(check-sat)
(pop 1)
; lemma: node 655 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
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
 (let ((?x1352 (concat x0 x1)))
(let (($x1349 (= ?x1352 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x1349))))
(check-sat)
(pop 1)
; lemma: node 723 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1347 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x1347)))
(check-sat)
(pop 1)
; lemma: node 723 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x1318 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x1318)))
(check-sat)
(pop 1)
; lemma: node 723 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let (($x1313 (bvult ?x1320 (_ bv4294967296 64))))
(not $x1313))))
(check-sat)
(pop 1)
; lemma: node 723 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let (($x1312 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x1320) ?x1320)))
(not $x1312))))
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
 (let ((?x6719 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x6725 (bvadd (bvadd (bvadd ?x6719 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x6712 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x6727 (= ?x6712 (bvadd ?x6725 y7))))
(not $x6727))))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1355 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x1355)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x1409 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x1409)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1354 ((_ zero_extend 56) leaf_1)))
(let (($x1410 (bvult ?x1354 (_ bv256 64))))
(not $x1410))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x1413 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x1413)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x1411 ((_ zero_extend 56) leaf_2)))
(let (($x1414 (bvult ?x1411 (_ bv256 64))))
(not $x1414))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x1417 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x1417)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x1415 ((_ zero_extend 56) leaf_3)))
(let (($x1801 (bvult ?x1415 (_ bv256 64))))
(not $x1801))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x2033 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x2033)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x2031 ((_ zero_extend 56) leaf_4)))
(let (($x2034 (bvult ?x2031 (_ bv256 64))))
(not $x2034))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x2037 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x2037)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x2035 ((_ zero_extend 56) leaf_5)))
(let (($x2038 (bvult ?x2035 (_ bv256 64))))
(not $x2038))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x2041 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x2041)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x2039 ((_ zero_extend 56) leaf_6)))
(let (($x2042 (bvult ?x2039 (_ bv256 64))))
(not $x2042))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x2045 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x2045)))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x2043 ((_ zero_extend 56) leaf_7)))
(let (($x2046 (bvult ?x2043 (_ bv256 64))))
(not $x2046))))
(check-sat)
(pop 1)
; lemma: node 816 (concat, rule 1) recombine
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
 (let ((?x2055 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x2057 (bvadd (bvadd ?x2055 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x2059 (bvadd (bvadd ?x2057 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x2043 ((_ zero_extend 56) leaf_7)))
(let ((?x2068 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x2070 (bvadd (bvadd ?x2068 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x2072 (bvadd (bvadd ?x2070 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x2075 (= (bvadd (bvadd ?x2072 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x2043) (bvadd ?x2059 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x2075))))))))))
(check-sat)
(pop 1)
; lemma: node 825 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2077 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x2077)))
(check-sat)
(pop 1)
; lemma: node 831 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2080 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x2080)))
(check-sat)
(pop 1)
; lemma: node 834 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2083 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x2083)))
(check-sat)
(pop 1)
; lemma: node 853 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
(check-sat)
(pop 1)
; lemma: node 854 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2087 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x2087)))
(check-sat)
(pop 1)
; lemma: node 855 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x2088 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2088)))
(check-sat)
(pop 1)
; lemma: node 862 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x2088 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2088)))
(check-sat)
(pop 1)
; lemma: node 940 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x2085 (bvadd leaf_0 (_ bv8 64))))
(let ((?x2089 (bvadd (_ bv8 64) leaf_0)))
(let (($x2090 (= ?x2089 ?x2085)))
(not $x2090)))))
(check-sat)
(pop 1)
; lemma: node 1054 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
(check-sat)
(pop 1)
; lemma: node 1055 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x2093 (= (and (distinct ((_ zero_extend 32) leaf_0) ((_ zero_extend 32) leaf_0)) true) false)))
(not $x2093)))
(check-sat)
(pop 1)
; lemma: node 1056 (distinct)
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
 (let ((?x3667 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x3669 (bvadd (bvadd ?x3667 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x3671 (bvadd (bvadd ?x3669 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x3672 (bvadd ?x3671 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x3674 (= (and (distinct ?x3672 ?x3672) true) false)))
(not $x3674)))))))
(check-sat)
(pop 1)
; lemma: node 1058 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
(check-sat)
(pop 1)
; lemma: node 1059 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1262 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1262)))
(check-sat)
(pop 1)
