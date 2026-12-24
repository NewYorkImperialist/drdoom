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
 (let (($x2732 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x2732)))
(check-sat)
(pop 1)
; lemma: node 152 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2116 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x2116)))
(check-sat)
(pop 1)
; lemma: node 193 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14201 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x14201)))
(check-sat)
(pop 1)
; lemma: node 339 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14175 (bvadd leaf_0 (_ bv8 64))))
(let ((?x10571 (bvadd (_ bv8 64) leaf_0)))
(let (($x13799 (= ?x10571 ?x14175)))
(not $x13799)))))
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
 (let ((?x6556 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x11803 (bvadd (bvadd (bvadd ?x6556 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x12909 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x6441 (= ?x12909 (bvadd ?x11803 y7))))
(not $x6441))))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x8090 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x8090)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x8331 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x8331)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x2181 ((_ zero_extend 56) leaf_1)))
(let (($x2274 (bvult ?x2181 (_ bv256 64))))
(not $x2274))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x2676 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x2676)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x14142 ((_ zero_extend 56) leaf_2)))
(let (($x4947 (bvult ?x14142 (_ bv256 64))))
(not $x4947))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x4166 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x4166)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x6568 ((_ zero_extend 56) leaf_3)))
(let (($x6183 (bvult ?x6568 (_ bv256 64))))
(not $x6183))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7450 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7450)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x3309 ((_ zero_extend 56) leaf_4)))
(let (($x13832 (bvult ?x3309 (_ bv256 64))))
(not $x13832))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x2230 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x2230)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11472 ((_ zero_extend 56) leaf_5)))
(let (($x14041 (bvult ?x11472 (_ bv256 64))))
(not $x14041))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x11774 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x11774)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x3609 ((_ zero_extend 56) leaf_6)))
(let (($x9448 (bvult ?x3609 (_ bv256 64))))
(not $x9448))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x3032 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x3032)))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11486 ((_ zero_extend 56) leaf_7)))
(let (($x7671 (bvult ?x11486 (_ bv256 64))))
(not $x7671))))
(check-sat)
(pop 1)
; lemma: node 354 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x7159 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x9133 (bvadd (bvadd ?x7159 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x5090 (bvadd (bvadd ?x9133 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x11486 ((_ zero_extend 56) leaf_7)))
(let ((?x8313 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x7208 (bvadd (bvadd ?x8313 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x2951 (bvadd (bvadd ?x7208 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x2981 (= (bvadd (bvadd ?x2951 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x11486) (bvadd ?x5090 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))))))
(not $x2981))))))))))
(check-sat)
(pop 1)
; lemma: node 893 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7242 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x7242)))
(check-sat)
(pop 1)
; lemma: node 1255 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2866 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x2866)))
(check-sat)
(pop 1)
; lemma: node 1269 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2116 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x2116)))
(check-sat)
(pop 1)
; lemma: node 1402 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7305 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x7305)))
(check-sat)
(pop 1)
; lemma: node 1468 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1468 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x8387 (= $x1468 true)))
(not $x8387))))
(check-sat)
(pop 1)
; lemma: node 1470 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 1493 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1493 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x14116 (= $x1493 true)))
(not $x14116))))
(check-sat)
(pop 1)
; lemma: node 1511 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1511 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x3520 (= $x1511 true)))
(not $x3520))))
(check-sat)
(pop 1)
; lemma: node 1536 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7305 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x7305)))
(check-sat)
(pop 1)
; lemma: node 1582 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14175 (bvadd leaf_0 (_ bv8 64))))
(let ((?x10571 (bvadd (_ bv8 64) leaf_0)))
(let (($x13799 (= ?x10571 ?x14175)))
(not $x13799)))))
(check-sat)
(pop 1)
; lemma: node 1662 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1662 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x1948 (= $x1662 true)))
(not $x1948))))
(check-sat)
(pop 1)
; lemma: node 1669 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1669 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x9551 (= $x1669 true)))
(not $x9551))))
(check-sat)
(pop 1)
; lemma: node 1673 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1673 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x11608 (= $x1673 true)))
(not $x11608))))
(check-sat)
(pop 1)
; lemma: node 1679 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1679 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x2178 (= $x1679 true)))
(not $x2178))))
(check-sat)
(pop 1)
; lemma: node 1743 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1743 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x2240 (= $x1743 true)))
(not $x2240))))
(check-sat)
(pop 1)
; lemma: node 1832 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1832 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x2177 (= $x1832 true)))
(not $x2177))))
(check-sat)
(pop 1)
; lemma: node 2220 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2220 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x1697 (= $x2220 true)))
(not $x1697))))
(check-sat)
(pop 1)
; lemma: node 2421 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2421 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x12033 (= $x2421 true)))
(not $x12033))))
(check-sat)
(pop 1)
; lemma: node 2451 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10258 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x10258)))
(check-sat)
(pop 1)
; lemma: node 2455 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2455 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x7715 (= $x2455 true)))
(not $x7715))))
(check-sat)
(pop 1)
; lemma: node 2480 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2480 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x3308 (= $x2480 false)))
(not $x3308))))
(check-sat)
(pop 1)
; lemma: node 2508 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2508 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x3986 (= $x2508 true)))
(not $x3986))))
(check-sat)
(pop 1)
; lemma: node 2546 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x2546 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x2430 (= $x2546 true)))
(not $x2430))))
(check-sat)
(pop 1)
; lemma: node 3475 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3475 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x2100 (= $x3475 true)))
(not $x2100))))
(check-sat)
(pop 1)
; lemma: node 3483 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3483 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x7444 (= $x3483 false)))
(not $x7444))))
(check-sat)
(pop 1)
; lemma: node 3485 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3485 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x10588 (= $x3485 false)))
(not $x10588))))
(check-sat)
(pop 1)
; lemma: node 3712 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10258 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x10258)))
(check-sat)
(pop 1)
; lemma: node 3725 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3725 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x3183 (= $x3725 true)))
(not $x3183))))
(check-sat)
(pop 1)
; lemma: node 3781 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3781 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x12444 (= $x3781 true)))
(not $x12444))))
(check-sat)
(pop 1)
; lemma: node 3949 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x3949 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x7432 (= $x3949 true)))
(not $x7432))))
(check-sat)
(pop 1)
; lemma: node 4232 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4232 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x7724 (= $x4232 false)))
(not $x7724))))
(check-sat)
(pop 1)
; lemma: node 4249 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4249 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x4194 (= $x4249 true)))
(not $x4194))))
(check-sat)
(pop 1)
; lemma: node 4255 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3538 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3538)))
(check-sat)
(pop 1)
; lemma: node 4266 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4266 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x7080 (= $x4266 true)))
(not $x7080))))
(check-sat)
(pop 1)
; lemma: node 4273 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4273 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x3201 (= $x4273 true)))
(not $x3201))))
(check-sat)
(pop 1)
; lemma: node 4279 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 4475 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4475 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x4012 (= $x4475 false)))
(not $x4012))))
(check-sat)
(pop 1)
; lemma: node 4812 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4812 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x8088 (= $x4812 true)))
(not $x8088))))
(check-sat)
(pop 1)
; lemma: node 4876 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13821 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x13821)))
(check-sat)
(pop 1)
; lemma: node 4955 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x4955 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x10594 (= $x4955 false)))
(not $x10594))))
(check-sat)
(pop 1)
; lemma: node 5104 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5104 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x12760 (= $x5104 true)))
(not $x12760))))
(check-sat)
(pop 1)
; lemma: node 5128 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5128 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x5627 (= $x5128 true)))
(not $x5627))))
(check-sat)
(pop 1)
; lemma: node 5210 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7076 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x7076)))
(check-sat)
(pop 1)
; lemma: node 5214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8176 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x8176)))
(check-sat)
(pop 1)
; lemma: node 5385 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5385 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x3416 (= $x5385 true)))
(not $x3416))))
(check-sat)
(pop 1)
; lemma: node 6320 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6320 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x7329 (= $x6320 true)))
(not $x7329))))
(check-sat)
(pop 1)
; lemma: node 6434 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6434 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x10768 (= $x6434 true)))
(not $x10768))))
(check-sat)
(pop 1)
; lemma: node 6499 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6499 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x2417 (= $x6499 true)))
(not $x2417))))
(check-sat)
(pop 1)
; lemma: node 6524 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6524 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x3455 (= $x6524 true)))
(not $x3455))))
(check-sat)
(pop 1)
; lemma: node 6544 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6544 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x3262 (= $x6544 true)))
(not $x3262))))
(check-sat)
(pop 1)
; lemma: node 6578 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6578 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x10276 (= $x6578 true)))
(not $x10276))))
(check-sat)
(pop 1)
; lemma: node 6658 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6658 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x9004 (= $x6658 true)))
(not $x9004))))
(check-sat)
(pop 1)
; lemma: node 6709 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7209 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x1896 (bvadd (bvadd ?x7209 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x8853 (bvadd (bvadd ?x1896 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x11714 (bvadd ?x8853 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let (($x3207 (= (and (distinct ?x11714 ?x11714) true) false)))
(not $x3207)))))))
(check-sat)
(pop 1)
; lemma: node 6720 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6720 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x10601 (= $x6720 true)))
(not $x10601))))
(check-sat)
(pop 1)
; lemma: node 6726 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x3538 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x3538)))
(check-sat)
(pop 1)
; lemma: node 6730 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x8176 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x8176)))
(check-sat)
(pop 1)
; lemma: node 6925 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6925 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x2164 (= $x6925 true)))
(not $x2164))))
(check-sat)
(pop 1)
; lemma: node 6926 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6926 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x14206 (= $x6926 true)))
(not $x14206))))
(check-sat)
(pop 1)
; lemma: node 6935 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6935 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x1642 (= $x6935 true)))
(not $x1642))))
(check-sat)
(pop 1)
; lemma: node 6941 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6941 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x13315 (= $x6941 true)))
(not $x13315))))
(check-sat)
(pop 1)
; lemma: node 7698 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7698 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x5017 (= $x7698 true)))
(not $x5017))))
(check-sat)
(pop 1)
; lemma: node 7756 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7756 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x5040 (= $x7756 true)))
(not $x5040))))
(check-sat)
(pop 1)
; lemma: node 7757 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7242 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x7242)))
(check-sat)
(pop 1)
; lemma: node 8059 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8059 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x7568 (= $x8059 true)))
(not $x7568))))
(check-sat)
(pop 1)
; lemma: node 8087 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8087 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x12835 (= $x8087 true)))
(not $x12835))))
(check-sat)
(pop 1)
; lemma: node 8330 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8330 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x6967 (= $x8330 true)))
(not $x6967))))
(check-sat)
(pop 1)
; lemma: node 8343 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8343 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x3319 (= $x8343 false)))
(not $x3319))))
(check-sat)
(pop 1)
; lemma: node 8812 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 8817 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8817 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x7395 (= $x8817 true)))
(not $x7395))))
(check-sat)
(pop 1)
; lemma: node 8820 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8820 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x7327 (= $x8820 true)))
(not $x7327))))
(check-sat)
(pop 1)
; lemma: node 8826 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8826 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x12433 (= $x8826 true)))
(not $x12433))))
(check-sat)
(pop 1)
; lemma: node 8831 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8831 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x8499 (= $x8831 true)))
(not $x8499))))
(check-sat)
(pop 1)
; lemma: node 8846 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8846 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x2783 (= $x8846 true)))
(not $x2783))))
(check-sat)
(pop 1)
; lemma: node 8860 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8860 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x2199 (= $x8860 true)))
(not $x2199))))
(check-sat)
(pop 1)
; lemma: node 8937 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 8966 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8966 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x6458 (= $x8966 true)))
(not $x6458))))
(check-sat)
(pop 1)
; lemma: node 8993 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8993 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x13763 (= $x8993 true)))
(not $x13763))))
(check-sat)
(pop 1)
; lemma: node 9006 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9006 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x6982 (= $x9006 true)))
(not $x6982))))
(check-sat)
(pop 1)
; lemma: node 9026 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 9127 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9127 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x13050 (= $x9127 true)))
(not $x13050))))
(check-sat)
(pop 1)
; lemma: node 9332 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9332 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x6450 (= $x9332 true)))
(not $x6450))))
(check-sat)
(pop 1)
; lemma: node 9367 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9367 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x3615 (= $x9367 true)))
(not $x3615))))
(check-sat)
(pop 1)
; lemma: node 9387 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9387 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x2816 (= $x9387 true)))
(not $x2816))))
(check-sat)
(pop 1)
; lemma: node 9397 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9397 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x5647 (= $x9397 true)))
(not $x5647))))
(check-sat)
(pop 1)
; lemma: node 9509 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9509 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x10894 (= $x9509 true)))
(not $x10894))))
(check-sat)
(pop 1)
; lemma: node 9671 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x9671 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x3279 (= $x9671 true)))
(not $x3279))))
(check-sat)
(pop 1)
; lemma: node 10502 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10502 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x6857 (= $x10502 true)))
(not $x6857))))
(check-sat)
(pop 1)
; lemma: node 10639 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x10639 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x9725 (= $x10639 true)))
(not $x9725))))
(check-sat)
(pop 1)
; lemma: node 10657 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7076 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x7076)))
(check-sat)
(pop 1)
; lemma: node 10837 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2866 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x2866)))
(check-sat)
(pop 1)
; lemma: node 10846 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2104 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x2104)))
(check-sat)
(pop 1)
; lemma: node 11409 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11409 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x7087 (= $x11409 true)))
(not $x7087))))
(check-sat)
(pop 1)
; lemma: node 11447 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11447 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x11673 (= $x11447 false)))
(not $x11673))))
(check-sat)
(pop 1)
; lemma: node 11466 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x11466 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x6236 (= $x11466 true)))
(not $x6236))))
(check-sat)
(pop 1)
; lemma: node 12100 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12100 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x11604 (= $x12100 true)))
(not $x11604))))
(check-sat)
(pop 1)
; lemma: node 12101 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12101 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x9649 (= $x12101 true)))
(not $x9649))))
(check-sat)
(pop 1)
; lemma: node 12580 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12580 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x11737 (= $x12580 true)))
(not $x11737))))
(check-sat)
(pop 1)
; lemma: node 12601 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12601 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x5066 (= $x12601 false)))
(not $x5066))))
(check-sat)
(pop 1)
; lemma: node 12613 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12613 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x7659 (= $x12613 true)))
(not $x7659))))
(check-sat)
(pop 1)
; lemma: node 12755 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12755 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x5904 (= $x12755 true)))
(not $x5904))))
(check-sat)
(pop 1)
; lemma: node 12840 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x12840 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x2529 (= $x12840 true)))
(not $x2529))))
(check-sat)
(pop 1)
; lemma: node 13010 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13010 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x2844 (= $x13010 true)))
(not $x2844))))
(check-sat)
(pop 1)
; lemma: node 13051 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13051 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x2972 (= $x13051 true)))
(not $x2972))))
(check-sat)
(pop 1)
; lemma: node 13079 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13079 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x4901 (= $x13079 true)))
(not $x4901))))
(check-sat)
(pop 1)
; lemma: node 13657 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x13657 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x2153 (= $x13657 true)))
(not $x2153))))
(check-sat)
(pop 1)
