; drdoom normalisation lemmas for the certificate of original cJSON_SetNumberHelper vs recovered cJSON_SetNumberHelper (x86_64)
; 255 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e9fdcad6b631789989fa236987f323bba0193ccbdf741d5ebd1efab86ad1211b
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 8762
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_2 () (_ BitVec 5))
(declare-fun leaf_3 () (_ BitVec 59))
(declare-fun leaf_4 () (_ BitVec 6))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x114703 (not (= leaf_3 (_ bv0 59)))))
(let (($x22808 (not (or $x114703 (bvule (_ bv19 5) (bvadd (bvadd leaf_2 (bvneg leaf_1)) (_ bv27 5)))))))
(let (($x22532 (not (= leaf_6 (_ bv0 58)))))
(let (($x5797 (not (or $x22532 (bvule (_ bv50 6) (bvadd (bvadd leaf_5 (bvneg leaf_4)) (_ bv43 6)))))))
(let (($x152117 (= (bvand (ite (or $x5797 $x22808) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x152117)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 44409
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 52))
(declare-fun leaf_1 () (_ BitVec 11))
(assert
 (let (($x100818 (and (= leaf_1 (_ bv2047 11)) (not (= leaf_0 (_ bv0 52))))))
(let ((?x140861 (ite $x100818 (_ bv1 8) (_ bv0 8))))
(let (($x128081 (= (bvand ?x140861 (_ bv254 8)) (_ bv0 8))))
(not $x128081)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 44670
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_2 () (_ BitVec 5))
(declare-fun leaf_3 () (_ BitVec 59))
(declare-fun leaf_4 () (_ BitVec 6))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x114703 (not (= leaf_3 (_ bv0 59)))))
(let (($x105005 (not (or $x114703 (bvule (_ bv23 5) (bvadd (bvadd leaf_2 (bvneg leaf_1)) (_ bv7 5)))))))
(let (($x22532 (not (= leaf_6 (_ bv0 58)))))
(let (($x151404 (not (or $x22532 (bvule (_ bv54 6) (bvadd (bvadd leaf_5 (bvneg leaf_4)) (_ bv55 6)))))))
(let (($x4556 (= (bvand (ite (or $x151404 $x105005) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x4556)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 48177
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 22))
(declare-fun leaf_1 () (_ BitVec 42))
(declare-fun leaf_2 () (_ BitVec 21))
(declare-fun leaf_3 () (_ BitVec 43))
(assert
 (let (($x128854 (= leaf_1 (_ bv0 42))))
(let (($x52563 (not $x128854)))
(let (($x28483 (not (or (bvule (_ bv2120629 22) leaf_0) $x52563 (and $x128854 (bvule leaf_0 (_ bv2103064 22)))))))
(let (($x149131 (bvule (_ bv2098967 22) leaf_0)))
(let (($x42487 (= leaf_3 (_ bv0 43))))
(let (($x88562 (and $x42487 (bvule leaf_2 (_ bv2097096 21)))))
(let (($x151181 (or (not (or $x88562 $x52563 $x149131)) $x28483)))
(let (($x114494 (= (bvand (ite $x151181 (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x114494))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 53157
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (= (bvand leaf_1 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x62815 (= (bvand (bvor leaf_1 leaf_0) (_ bv254 8)) (_ bv0 8))))
(not $x62815)))
(check-sat)
(pop 1)
; lemma: mask of leaf 53365
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x95681 (= (bvand (ite (fp.lt ((_ to_fp 11 53) leaf_0) (fp #b0 #b10000011101 #xfffffffc00000)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x95681)))
(check-sat)
(pop 1)
; lemma: mask of leaf 58042
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5674 (= (bvand (bvand leaf_0 (_ bv7 64)) (_ bv18446744073709551608 64)) (_ bv0 64))))
(not $x5674)))
(check-sat)
(pop 1)
; lemma: mask of leaf 63103
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x34132 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x34132)))
(check-sat)
(pop 1)
; lemma: mask of leaf 69071
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x61794 (= (bvand (ite (fp.lt (fp #b1 #b10000011110 #x0000000000000) ((_ to_fp 11 53) leaf_0)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x61794)))
(check-sat)
(pop 1)
; lemma: mask of leaf 103948
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 52))
(declare-fun leaf_3 () (_ BitVec 11))
(assert
 (let ((?x85358 ((_ to_fp 11 53) (bvadd (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x104412 (and (= leaf_3 (_ bv2047 11)) (not (= leaf_2 (_ bv0 52))))))
(let ((?x131551 (ite (or (fp.leq (fp #b0 #b10000011110 #x0000000000000) ?x85358) $x104412 (fp.lt ?x85358 (fp #b1 #b10000011110 #x0000000000000))) (_ bv1 8) (_ bv0 8))))
(let (($x134999 (= (bvand ?x131551 (_ bv254 8)) (_ bv0 8))))
(not $x134999))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 107456
(push 1)
; benchmark generated from python API
(assert
 (let (($x147043 (= (bvand ((_ extract 31 24) (_ bv2147483647 32)) (_ bv128 8)) (_ bv0 8))))
(not $x147043)))
(check-sat)
(pop 1)
; lemma: mask of leaf 132545
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (= (bvand leaf_1 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x62815 (= (bvand (bvor leaf_1 leaf_0) (_ bv254 8)) (_ bv0 8))))
(not $x62815)))
(check-sat)
(pop 1)
; lemma: mask of leaf 138088
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x34132 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x34132)))
(check-sat)
(pop 1)
; lemma: mask of leaf 150616
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 22))
(declare-fun leaf_2 () (_ BitVec 42))
(declare-fun leaf_3 () (_ BitVec 21))
(declare-fun leaf_4 () (_ BitVec 43))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x88483 (bvule (_ bv2120637 22) leaf_1)))
(let (($x17346 (= leaf_2 (_ bv0 42))))
(let (($x22505 (and $x17346 (bvule leaf_1 (_ bv2103076 22)))))
(let (($x25965 (not $x17346)))
(let (($x122947 (or $x25965 (bvule (_ bv2098975 22) leaf_1) (and (= leaf_4 (_ bv0 43)) (bvule leaf_3 (_ bv2097108 21))))))
(let (($x70352 (not $x122947)))
(let (($x51136 (= (bvand (ite (or $x70352 (not (or $x25965 $x22505 $x88483))) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x51136)))))))))
(check-sat)
(pop 1)
; lemma: node 84 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x4328 (bvnot leaf_0)))
(let (($x11799 (= ?x4328 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x11799))))
(check-sat)
(pop 1)
; lemma: node 1789 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12610 ((_ zero_extend 23) leaf_0)))
(let ((?x23736 (bvneg ?x12610)))
(let (($x23872 (= (bvmul (_ bv2147483647 31) ?x12610) ?x23736)))
(not $x23872)))))
(check-sat)
(pop 1)
; lemma: node 4611 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x26023 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x26023)))
(check-sat)
(pop 1)
; lemma: node 5242 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x28840 (bvnot leaf_0)))
(let (($x37966 (= ?x28840 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x37966))))
(check-sat)
(pop 1)
; lemma: node 7228 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x57593 ((_ extract 7 0) leaf_0)))
(let ((?x53244 ((_ extract 7 0) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x58760 (= ?x53244 ?x57593)))
(not $x58760)))))
(check-sat)
(pop 1)
; lemma: node 8260 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x28840 (bvnot leaf_0)))
(let (($x37966 (= ?x28840 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x37966))))
(check-sat)
(pop 1)
; lemma: node 9106 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x9106 ((_ extract 7 0) (_ bv2147483647 32))))
(let (($x27797 (= (_ bv255 8) ?x9106)))
(not $x27797))))
(check-sat)
(pop 1)
; lemma: node 9430 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 9861 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x70508 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x63631 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x70588 (= ?x63631 ?x70508)))
(not $x70588)))))
(check-sat)
(pop 1)
; lemma: node 9998 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x81242 (= (bvadd (_ bv18446744073706336263 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706336263 64)))))
(not $x81242)))
(check-sat)
(pop 1)
; lemma: node 11317 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x113283 (bvmul (_ bv256 64) ?x98681)))
(let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let ((?x116397 (bvmul (_ bv16777216 64) ?x113456)))
(let ((?x116808 ((_ zero_extend 56) leaf_0)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x125141 (bvmul (_ bv65536 64) ?x123385)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x139876 (bvmul (_ bv1099511627776 64) ?x125584)))
(let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let ((?x148835 (bvmul (_ bv4294967296 64) ?x146412)))
(let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x149984 (bvmul (_ bv72057594037927936 64) ?x149598)))
(let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x153282 (bvmul (_ bv281474976710656 64) ?x152912)))
(let ((?x4423 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x153282 ?x149984) ?x148835) ?x139876) ?x125141) ?x116808) ?x116397)))
(let ((?x6384 (bvadd ?x4423 ?x113283)))
(let (($x10416 (= (and (distinct ?x6384 ?x6384) true) false)))
(not $x10416))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 12392 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let (($x23956 (= (bvadd (_ bv55 6) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv55 6)))))
(not $x23956)))
(check-sat)
(pop 1)
; lemma: node 13669 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x24895 (= (bvadd (_ bv47 64) leaf_0) (bvadd leaf_0 (_ bv47 64)))))
(not $x24895)))
(check-sat)
(pop 1)
; lemma: node 13770 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32529 (= (bvadd (_ bv43 64) leaf_0) (bvadd leaf_0 (_ bv43 64)))))
(not $x32529)))
(check-sat)
(pop 1)
; lemma: node 16052 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x38970 (bvnot leaf_0)))
(let (($x47497 (= ?x38970 (bvadd leaf_0 (_ bv1 1)))))
(not $x47497))))
(check-sat)
(pop 1)
; lemma: node 17719 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 18034 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x62871 (= (bvadd (_ bv49 64) leaf_0) (bvadd leaf_0 (_ bv49 64)))))
(not $x62871)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 63))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 62 0) y1)))
(assert
 (bvult y1 (_ bv9223372036854775808 64)))
(assert
 (let ((?x82419 (concat x0 x1)))
(let (($x96109 (= ?x82419 (bvadd (bvmul y0 (_ bv9223372036854775808 64)) y1))))
(not $x96109))))
(check-sat)
(pop 1)
; lemma: node 18443 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x149033 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x149033)))
(check-sat)
(pop 1)
; lemma: node 18443 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let (($x157808 (= leaf_1 ((_ extract 62 0) ((_ zero_extend 1) leaf_1)))))
(not $x157808)))
(check-sat)
(pop 1)
; lemma: node 18443 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x151310 ((_ zero_extend 1) leaf_1)))
(let (($x62955 (bvult ?x151310 (_ bv9223372036854775808 64))))
(not $x62955))))
(check-sat)
(pop 1)
; lemma: node 18443 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x149200 (= (bvadd (bvmul ((_ zero_extend 63) leaf_0) (_ bv9223372036854775808 64)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x149200)))
(check-sat)
(pop 1)
; lemma: node 18447 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x22313 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 64)))))
(not $x22313)))
(check-sat)
(pop 1)
; lemma: node 18447 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let (($x102650 (= leaf_0 ((_ extract 62 0) ((_ zero_extend 1) leaf_0)))))
(not $x102650)))
(check-sat)
(pop 1)
; lemma: node 18447 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x79584 ((_ zero_extend 1) leaf_0)))
(let (($x110978 (bvult ?x79584 (_ bv9223372036854775808 64))))
(not $x110978))))
(check-sat)
(pop 1)
; lemma: node 18447 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x79584 ((_ zero_extend 1) leaf_0)))
(let (($x113956 (= (bvadd (bvmul (_ bv0 64) (_ bv9223372036854775808 64)) ?x79584) ?x79584)))
(not $x113956))))
(check-sat)
(pop 1)
; lemma: node 18706 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x122763 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x122763)))
(check-sat)
(pop 1)
; lemma: node 20150 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x27319 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x27319)))
(check-sat)
(pop 1)
; lemma: node 20181 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x20227 (= (bvadd (_ bv42 64) leaf_0) (bvadd leaf_0 (_ bv42 64)))))
(not $x20227)))
(check-sat)
(pop 1)
; lemma: node 20269 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 25078 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x84145 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x84145)))
(check-sat)
(pop 1)
; lemma: node 27972 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x30256 (bvmul (_ bv63 6) leaf_0)))
(let (($x73059 (= ?x30256 (bvneg leaf_0))))
(not $x73059))))
(check-sat)
(pop 1)
; lemma: node 28778 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x79124 (= (bvsub (bvadd leaf_0 (_ bv48 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65591 64)))))
(not $x79124)))
(check-sat)
(pop 1)
; lemma: node 29055 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 29157 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x66352 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x66352)))
(check-sat)
(pop 1)
; lemma: node 29248 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let (($x33901 (= (bvadd (_ bv43 6) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv43 6)))))
(not $x33901)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 32))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 64))
(declare-fun x2 () (_ BitVec 31))
(assert
 (= x0 ((_ extract 31 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 30 0) y2)))
(assert
 (bvult y1 (_ bv2 64)))
(assert
 (bvult y2 (_ bv2147483648 64)))
(assert
 (let ((?x18235 (concat x0 x1 x2)))
(let (($x53523 (= ?x18235 (bvadd (bvadd (bvmul y0 (_ bv4294967296 64)) (bvmul y1 (_ bv2147483648 64))) y2))))
(not $x53523))))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x24449 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x24449)))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x149033 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x149033)))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x140600 ((_ zero_extend 63) leaf_0)))
(let (($x81838 (bvult ?x140600 (_ bv2 64))))
(not $x81838))))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x139869 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
(not $x139869)))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x138453 ((_ zero_extend 33) leaf_1)))
(let (($x138845 (bvult ?x138453 (_ bv2147483648 64))))
(not $x138845))))
(check-sat)
(pop 1)
; lemma: node 29563 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x138453 ((_ zero_extend 33) leaf_1)))
(let ((?x142433 (bvadd (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) (bvmul ((_ zero_extend 63) leaf_0) (_ bv2147483648 64))) ?x138453)))
(let (($x61373 (= ?x142433 (bvadd (bvmul (_ bv2147483648 64) ((_ zero_extend 63) leaf_0)) ?x138453))))
(not $x61373)))))
(check-sat)
(pop 1)
; lemma: node 29615 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x118684 (= (bvadd (_ bv18446744073706336251 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706336251 64)))))
(not $x118684)))
(check-sat)
(pop 1)
; lemma: node 33340 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x154887 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv47 64)) (bvadd leaf_0 (_ bv3211311 64)))))
(not $x154887)))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 8))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 8))
(declare-fun x1 () (_ BitVec 7))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 6 0) y1)))
(assert
 (bvult y1 (_ bv128 8)))
(assert
 (let ((?x131156 (concat x0 x1)))
(let (($x141143 (= ?x131156 (bvadd (bvmul y0 (_ bv128 8)) y1))))
(not $x141143))))
(check-sat)
(pop 1)
; lemma: node 33586 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x48313 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
(not $x48313)))
(check-sat)
(pop 1)
; lemma: node 33586 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let (($x16550 (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
(not $x16550)))
(check-sat)
(pop 1)
; lemma: node 33586 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x138431 ((_ zero_extend 1) leaf_1)))
(let (($x115992 (bvult ?x138431 (_ bv128 8))))
(not $x115992))))
(check-sat)
(pop 1)
; lemma: node 33586 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x138431 ((_ zero_extend 1) leaf_1)))
(let ((?x128685 (bvadd (bvmul ((_ zero_extend 7) leaf_0) (_ bv128 8)) ?x138431)))
(let (($x121287 (= ?x128685 (bvadd (bvmul (_ bv128 8) ((_ zero_extend 7) leaf_0)) ?x138431))))
(not $x121287)))))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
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
 (let ((?x59447 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x108762 (bvadd (bvadd (bvadd ?x59447 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x54496 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x78348 (= ?x54496 (bvadd ?x108762 y7))))
(not $x78348))))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x25063 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x25063)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x91557 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x91557)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let (($x92480 (bvult ?x98681 (_ bv256 64))))
(not $x92480))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x86322 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x86322)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let (($x142806 (bvult ?x123385 (_ bv256 64))))
(not $x142806))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128537 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128537)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let (($x26625 (bvult ?x113456 (_ bv256 64))))
(not $x26625))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x31921 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x31921)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let (($x61433 (bvult ?x146412 (_ bv256 64))))
(not $x61433))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x87483 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x87483)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let (($x136889 (bvult ?x125584 (_ bv256 64))))
(not $x136889))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x94091 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x94091)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let (($x75452 (bvult ?x152912 (_ bv256 64))))
(not $x75452))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x62267 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x62267)))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let (($x66865 (bvult ?x149598 (_ bv256 64))))
(not $x66865))))
(check-sat)
(pop 1)
; lemma: node 34569 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x50975 (bvmul (_ bv256 64) ?x152912)))
(let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let ((?x79812 (bvmul (_ bv16777216 64) ?x146412)))
(let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x92547 (bvmul (_ bv65536 64) ?x125584)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x112169 (bvmul (_ bv1099511627776 64) ?x123385)))
(let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let ((?x67582 (bvmul (_ bv4294967296 64) ?x113456)))
(let ((?x116808 ((_ zero_extend 56) leaf_0)))
(let ((?x13295 (bvmul (_ bv72057594037927936 64) ?x116808)))
(let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x105111 (bvmul (_ bv281474976710656 64) ?x98681)))
(let ((?x150517 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x105111 ?x13295) ?x67582) ?x112169) ?x92547) ?x149598) ?x79812)))
(let ((?x1766 (bvadd (bvadd (bvadd (bvmul ?x116808 (_ bv72057594037927936 64)) (bvmul ?x98681 (_ bv281474976710656 64))) (bvmul ?x123385 (_ bv1099511627776 64))) (bvmul ?x113456 (_ bv4294967296 64)))))
(let ((?x89504 (bvadd (bvadd (bvadd ?x1766 (bvmul ?x146412 (_ bv16777216 64))) (bvmul ?x125584 (_ bv65536 64))) (bvmul ?x152912 (_ bv256 64)))))
(let ((?x101753 (bvadd ?x89504 ?x149598)))
(let (($x150847 (= ?x101753 (bvadd ?x150517 ?x50975))))
(not $x150847))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 39560 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 22))
(declare-fun leaf_1 () (_ BitVec 42))
(declare-fun leaf_2 () (_ BitVec 21))
(declare-fun leaf_3 () (_ BitVec 43))
(declare-fun leaf_4 () (_ BitVec 5))
(declare-fun leaf_5 () (_ BitVec 5))
(declare-fun leaf_6 () (_ BitVec 59))
(declare-fun leaf_7 () (_ BitVec 6))
(declare-fun leaf_8 () (_ BitVec 6))
(declare-fun leaf_9 () (_ BitVec 58))
(declare-fun leaf_10 () (_ BitVec 59))
(declare-fun leaf_11 () (_ BitVec 58))
(assert
 (let (($x128854 (= leaf_1 (_ bv0 42))))
(let (($x52563 (not $x128854)))
(let (($x28483 (not (or (bvule (_ bv2120629 22) leaf_0) $x52563 (and $x128854 (bvule leaf_0 (_ bv2103064 22)))))))
(let (($x149131 (bvule (_ bv2098967 22) leaf_0)))
(let (($x42487 (= leaf_3 (_ bv0 43))))
(let (($x88562 (and $x42487 (bvule leaf_2 (_ bv2097096 21)))))
(let (($x151181 (or (not (or $x88562 $x52563 $x149131)) $x28483)))
(let (($x32001 (not (= leaf_6 (_ bv0 59)))))
(let (($x23196 (not (or $x32001 (bvule (_ bv23 5) (bvadd (bvadd leaf_5 (bvneg leaf_4)) (_ bv7 5)))))))
(let (($x107231 (not (= leaf_9 (_ bv0 58)))))
(let (($x116827 (not (or $x107231 (bvule (_ bv54 6) (bvadd (bvadd leaf_8 (bvneg leaf_7)) (_ bv55 6)))))))
(let (($x133269 (not (or $x52563 (and $x128854 (bvule leaf_0 (_ bv2103076 22))) (bvule (_ bv2120637 22) leaf_0)))))
(let (($x15580 (not (or $x52563 (bvule (_ bv2098975 22) leaf_0) (and $x42487 (bvule leaf_2 (_ bv2097108 21)))))))
(let (($x8170 (not (= leaf_10 (_ bv0 59)))))
(let (($x102402 (not (or $x8170 (bvule (_ bv19 5) (bvadd (bvadd leaf_5 (bvneg leaf_4)) (_ bv27 5)))))))
(let (($x127211 (not (= leaf_11 (_ bv0 58)))))
(let (($x35583 (not (or $x127211 (bvule (_ bv50 6) (bvadd (bvadd leaf_8 (bvneg leaf_7)) (_ bv43 6)))))))
(let (($x3198 (or (or $x35583 $x102402) (or $x15580 $x133269) (or $x116827 $x23196) $x151181)))
(let (($x18638 (= (and (distinct $x3198 $x3198) true) false)))
(not $x18638)))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 39653 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x35472 (= (bvadd (_ bv44 64) leaf_0) (bvadd leaf_0 (_ bv44 64)))))
(not $x35472)))
(check-sat)
(pop 1)
; lemma: node 40411 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x119137 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x119137)))
(check-sat)
(pop 1)
; lemma: node 41686 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x101487 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x101487)))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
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
 (let ((?x23825 (concat x0 x1)))
(let (($x140450 (= ?x23825 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x140450))))
(check-sat)
(pop 1)
; lemma: node 43773 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x145332 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x145332)))
(check-sat)
(pop 1)
; lemma: node 43773 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x44273 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x44273)))
(check-sat)
(pop 1)
; lemma: node 43773 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98399 ((_ zero_extend 24) leaf_0)))
(let (($x96809 (bvult ?x98399 (_ bv256 32))))
(not $x96809))))
(check-sat)
(pop 1)
; lemma: node 43773 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x98399 ((_ zero_extend 24) leaf_0)))
(let (($x70643 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x98399) ?x98399)))
(not $x70643))))
(check-sat)
(pop 1)
; lemma: node 45366 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let (($x102887 (= (bvadd (_ bv27 5) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv27 5)))))
(not $x102887)))
(check-sat)
(pop 1)
; lemma: node 48391 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x35789 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x35789)))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 63))
(declare-fun x0 () (_ BitVec 11))
(declare-fun y1 () (_ BitVec 63))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 63))
(declare-fun x2 () (_ BitVec 51))
(assert
 (= x0 ((_ extract 10 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 50 0) y2)))
(assert
 (bvult y1 (_ bv2 63)))
(assert
 (bvult y2 (_ bv2251799813685248 63)))
(assert
 (let ((?x108534 (concat x0 x1 x2)))
(let (($x87771 (= ?x108534 (bvadd (bvadd (bvmul y0 (_ bv4503599627370496 63)) (bvmul y1 (_ bv2251799813685248 63))) y2))))
(not $x87771))))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let (($x129456 (= leaf_0 ((_ extract 10 0) ((_ zero_extend 52) leaf_0)))))
(not $x129456)))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x131183 (= (_ bv1 1) ((_ extract 0 0) (_ bv1 63)))))
(not $x131183)))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x79628 (bvult (_ bv1 63) (_ bv2 63))))
(not $x79628)))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let (($x141825 (= leaf_1 ((_ extract 50 0) ((_ zero_extend 12) leaf_1)))))
(not $x141825)))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let ((?x30209 ((_ zero_extend 12) leaf_1)))
(let (($x137627 (bvult ?x30209 (_ bv2251799813685248 63))))
(not $x137627))))
(check-sat)
(pop 1)
; lemma: node 52045 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let ((?x137362 (bvadd (bvadd (bvmul (_ bv4503599627370496 63) ((_ zero_extend 52) leaf_0)) ((_ zero_extend 12) leaf_1)) (_ bv2251799813685248 63))))
(let ((?x30209 ((_ zero_extend 12) leaf_1)))
(let ((?x141760 (bvadd (bvadd (bvmul ((_ zero_extend 52) leaf_0) (_ bv4503599627370496 63)) (bvmul (_ bv1 63) (_ bv2251799813685248 63))) ?x30209)))
(let (($x145826 (= ?x141760 ?x137362)))
(not $x145826))))))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 31))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 30 0) y1)))
(assert
 (bvult y1 (_ bv2147483648 32)))
(assert
 (let ((?x154932 (concat x0 x1)))
(let (($x151389 (= ?x154932 (bvadd (bvmul y0 (_ bv2147483648 32)) y1))))
(not $x151389))))
(check-sat)
(pop 1)
; lemma: node 53184 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x28561 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x28561)))
(check-sat)
(pop 1)
; lemma: node 53184 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x25418 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x25418)))
(check-sat)
(pop 1)
; lemma: node 53184 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x62641 ((_ zero_extend 1) leaf_1)))
(let (($x14530 (bvult ?x62641 (_ bv2147483648 32))))
(not $x14530))))
(check-sat)
(pop 1)
; lemma: node 53184 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x23763 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x23763)))
(check-sat)
(pop 1)
; lemma: node 53891 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x140101 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x99541 (= ?x140101 (bvneg leaf_0))))
(not $x99541))))
(check-sat)
(pop 1)
; lemma: node 54852 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let (($x59840 (= (bvadd (_ bv7 5) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv7 5)))))
(not $x59840)))
(check-sat)
(pop 1)
; lemma: node 55478 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x6681 (= (bvadd (_ bv18446744073706340395 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706340395 64)))))
(not $x6681)))
(check-sat)
(pop 1)
; lemma: node 56184 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x4328 (bvnot leaf_0)))
(let (($x11799 (= ?x4328 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x11799))))
(check-sat)
(pop 1)
; lemma: node 56596 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9760 (= (bvadd (_ bv45 64) leaf_0) (bvadd leaf_0 (_ bv45 64)))))
(not $x9760)))
(check-sat)
(pop 1)
; lemma: node 57244 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x153336 (= (bvadd (_ bv50 64) leaf_0) (bvadd leaf_0 (_ bv50 64)))))
(not $x153336)))
(check-sat)
(pop 1)
; lemma: node 57822 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x149984 (bvmul (_ bv72057594037927936 64) ?x149598)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x125141 (bvmul (_ bv65536 64) ?x123385)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x139876 (bvmul (_ bv1099511627776 64) ?x125584)))
(let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let ((?x148835 (bvmul (_ bv4294967296 64) ?x146412)))
(let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x113283 (bvmul (_ bv256 64) ?x98681)))
(let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x153282 (bvmul (_ bv281474976710656 64) ?x152912)))
(let ((?x34753 (bvadd (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)) ((_ zero_extend 56) leaf_0)) ?x153282)))
(let ((?x77185 (bvadd (bvadd (bvadd (bvadd (bvadd ?x34753 ?x113283) ?x148835) ?x139876) ?x125141) ?x149984)))
(let (($x16754 (= (and (distinct ?x77185 ?x77185) true) false)))
(not $x16754)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 59113 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x59113 (and (distinct (_ bv2147483647 64) (_ bv2147483647 64)) true)))
(let (($x118183 (= $x59113 false)))
(not $x118183))))
(check-sat)
(pop 1)
; lemma: node 59578 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x28079 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x28079)))
(check-sat)
(pop 1)
; lemma: node 60124 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x102187 (= (bvadd (_ bv46 64) leaf_0) (bvadd leaf_0 (_ bv46 64)))))
(not $x102187)))
(check-sat)
(pop 1)
; lemma: node 62334 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x25063 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x25063)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x91557 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x91557)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let (($x92480 (bvult ?x98681 (_ bv256 64))))
(not $x92480))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x86322 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x86322)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let (($x142806 (bvult ?x123385 (_ bv256 64))))
(not $x142806))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128537 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128537)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let (($x26625 (bvult ?x113456 (_ bv256 64))))
(not $x26625))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x31921 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x31921)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let (($x61433 (bvult ?x146412 (_ bv256 64))))
(not $x61433))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x87483 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x87483)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let (($x136889 (bvult ?x125584 (_ bv256 64))))
(not $x136889))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x94091 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x94091)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let (($x75452 (bvult ?x152912 (_ bv256 64))))
(not $x75452))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x62267 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x62267)))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let (($x66865 (bvult ?x149598 (_ bv256 64))))
(not $x66865))))
(check-sat)
(pop 1)
; lemma: node 63458 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x116808 ((_ zero_extend 56) leaf_0)))
(let ((?x13295 (bvmul (_ bv72057594037927936 64) ?x116808)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x112169 (bvmul (_ bv1099511627776 64) ?x123385)))
(let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let ((?x79812 (bvmul (_ bv16777216 64) ?x146412)))
(let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let ((?x67582 (bvmul (_ bv4294967296 64) ?x113456)))
(let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x105111 (bvmul (_ bv281474976710656 64) ?x98681)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x92547 (bvmul (_ bv65536 64) ?x125584)))
(let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x50975 (bvmul (_ bv256 64) ?x152912)))
(let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x65818 (bvadd ?x149598 ?x50975)))
(let ((?x148403 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x65818 ?x92547) ?x105111) ?x67582) ?x79812) ?x112169) ?x13295)))
(let ((?x1766 (bvadd (bvadd (bvadd (bvmul ?x116808 (_ bv72057594037927936 64)) (bvmul ?x98681 (_ bv281474976710656 64))) (bvmul ?x123385 (_ bv1099511627776 64))) (bvmul ?x113456 (_ bv4294967296 64)))))
(let ((?x89504 (bvadd (bvadd (bvadd ?x1766 (bvmul ?x146412 (_ bv16777216 64))) (bvmul ?x125584 (_ bv65536 64))) (bvmul ?x152912 (_ bv256 64)))))
(let ((?x101753 (bvadd ?x89504 ?x149598)))
(let (($x73821 (= ?x101753 ?x148403)))
(not $x73821)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 65986 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38538 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x38538)))
(check-sat)
(pop 1)
; lemma: node 66474 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 68523 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x95345 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x95345)))
(check-sat)
(pop 1)
; lemma: node 69818 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 70558 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: rule 7 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv16777216 32))))
(assert
 (let ((?x112586 ((_ extract 7 0) y0)))
(let (($x31058 (= ((_ extract 31 24) x0) ?x112586)))
(not $x31058))))
(check-sat)
(pop 1)
; lemma: node 76731 (extract, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x64196 (= (_ bv2147483648 32) (bvmul (_ bv128 32) (_ bv16777216 32)))))
(not $x64196)))
(check-sat)
(pop 1)
; lemma: node 76731 (extract, rule 7) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x152241 (= (_ bv128 8) ((_ extract 7 0) (_ bv128 32)))))
(not $x152241)))
(check-sat)
(pop 1)
; lemma: node 77812 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x28840 (bvnot leaf_0)))
(let (($x37966 (= ?x28840 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x37966))))
(check-sat)
(pop 1)
; lemma: node 78726 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x58909 (bvadd leaf_0 (_ bv40 64))))
(let ((?x82860 (bvadd (_ bv40 64) leaf_0)))
(let (($x81810 (= ?x82860 ?x58909)))
(not $x81810)))))
(check-sat)
(pop 1)
; lemma: node 79673 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x139378 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x139378)))
(check-sat)
(pop 1)
; lemma: node 80453 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x55271 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x55271)))
(check-sat)
(pop 1)
; lemma: node 80786 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x16509 (= (bvadd (bvadd leaf_0 (_ bv3215408 64)) (_ bv16 64)) (bvadd leaf_0 (_ bv3215424 64)))))
(not $x16509)))
(check-sat)
(pop 1)
; lemma: node 81312 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 81512 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x79772 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x79772)))
(check-sat)
(pop 1)
; lemma: node 83232 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x38970 (bvnot leaf_0)))
(let (($x47497 (= ?x38970 (bvadd leaf_0 (_ bv1 1)))))
(not $x47497))))
(check-sat)
(pop 1)
; lemma: node 85609 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x28561 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x28561)))
(check-sat)
(pop 1)
; lemma: node 85609 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x25418 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x25418)))
(check-sat)
(pop 1)
; lemma: node 85609 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x62641 ((_ zero_extend 1) leaf_1)))
(let (($x14530 (bvult ?x62641 (_ bv2147483648 32))))
(not $x14530))))
(check-sat)
(pop 1)
; lemma: node 85609 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x23763 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x23763)))
(check-sat)
(pop 1)
; lemma: node 87594 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x31057 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x31057)))
(check-sat)
(pop 1)
; lemma: node 87829 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x129812 (bvadd leaf_0 (_ bv48 64))))
(let ((?x41973 (bvadd (_ bv48 64) leaf_0)))
(let (($x141507 (= ?x41973 ?x129812)))
(not $x141507)))))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x24449 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x24449)))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x149033 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x149033)))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x140600 ((_ zero_extend 63) leaf_0)))
(let (($x81838 (bvult ?x140600 (_ bv2 64))))
(not $x81838))))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x139869 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
(not $x139869)))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x138453 ((_ zero_extend 33) leaf_1)))
(let (($x138845 (bvult ?x138453 (_ bv2147483648 64))))
(not $x138845))))
(check-sat)
(pop 1)
; lemma: node 88903 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x138453 ((_ zero_extend 33) leaf_1)))
(let ((?x142433 (bvadd (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) (bvmul ((_ zero_extend 63) leaf_0) (_ bv2147483648 64))) ?x138453)))
(let (($x61373 (= ?x142433 (bvadd (bvmul (_ bv2147483648 64) ((_ zero_extend 63) leaf_0)) ?x138453))))
(not $x61373)))))
(check-sat)
(pop 1)
; lemma: node 89635 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x33760 (= (bvadd (_ bv41 64) leaf_0) (bvadd leaf_0 (_ bv41 64)))))
(not $x33760)))
(check-sat)
(pop 1)
; lemma: node 89650 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 92034 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x40604 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x40604)))
(check-sat)
(pop 1)
; lemma: node 92586 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x140101 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x99541 (= ?x140101 (bvneg leaf_0))))
(not $x99541))))
(check-sat)
(pop 1)
; lemma: node 93175 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x66352 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x66352)))
(check-sat)
(pop 1)
; lemma: node 93656 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x4328 (bvnot leaf_0)))
(let (($x11799 (= ?x4328 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x11799))))
(check-sat)
(pop 1)
; lemma: rule 8 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 31))
(declare-fun x0 () (_ BitVec 23))
(declare-fun y1 () (_ BitVec 31))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 22 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 31)))
(assert
 (let ((?x69245 (concat x0 x1)))
(let (($x145163 (= ?x69245 (bvadd (bvmul y0 (_ bv256 31)) y1))))
(not $x145163))))
(check-sat)
(pop 1)
; lemma: node 93760 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x47873 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x47873)))
(check-sat)
(pop 1)
; lemma: node 93760 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x39287 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x39287)))
(check-sat)
(pop 1)
; lemma: node 93760 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12610 ((_ zero_extend 23) leaf_0)))
(let (($x33025 (bvult ?x12610 (_ bv256 31))))
(not $x33025))))
(check-sat)
(pop 1)
; lemma: node 93760 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12610 ((_ zero_extend 23) leaf_0)))
(let (($x128436 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x12610) ?x12610)))
(not $x128436))))
(check-sat)
(pop 1)
; lemma: node 95206 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x102142 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x102142)))
(check-sat)
(pop 1)
; lemma: node 97651 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x38970 (bvnot leaf_0)))
(let (($x47497 (= ?x38970 (bvadd leaf_0 (_ bv1 1)))))
(not $x47497))))
(check-sat)
(pop 1)
; lemma: node 97853 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x25063 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x25063)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x91557 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x91557)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let (($x92480 (bvult ?x98681 (_ bv256 64))))
(not $x92480))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x86322 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x86322)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let (($x142806 (bvult ?x123385 (_ bv256 64))))
(not $x142806))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128537 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128537)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let (($x26625 (bvult ?x113456 (_ bv256 64))))
(not $x26625))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x31921 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x31921)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let (($x61433 (bvult ?x146412 (_ bv256 64))))
(not $x61433))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x87483 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x87483)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let (($x136889 (bvult ?x125584 (_ bv256 64))))
(not $x136889))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x94091 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x94091)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let (($x75452 (bvult ?x152912 (_ bv256 64))))
(not $x75452))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x62267 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x62267)))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let (($x66865 (bvult ?x149598 (_ bv256 64))))
(not $x66865))))
(check-sat)
(pop 1)
; lemma: node 100036 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let ((?x79812 (bvmul (_ bv16777216 64) ?x146412)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x92547 (bvmul (_ bv65536 64) ?x125584)))
(let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let ((?x67582 (bvmul (_ bv4294967296 64) ?x113456)))
(let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x105111 (bvmul (_ bv281474976710656 64) ?x98681)))
(let ((?x116808 ((_ zero_extend 56) leaf_0)))
(let ((?x13295 (bvmul (_ bv72057594037927936 64) ?x116808)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x112169 (bvmul (_ bv1099511627776 64) ?x123385)))
(let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x50975 (bvmul (_ bv256 64) ?x152912)))
(let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x65818 (bvadd ?x149598 ?x50975)))
(let ((?x36663 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x65818 ?x112169) ?x13295) ?x105111) ?x67582) ?x92547) ?x79812)))
(let ((?x1766 (bvadd (bvadd (bvadd (bvmul ?x116808 (_ bv72057594037927936 64)) (bvmul ?x98681 (_ bv281474976710656 64))) (bvmul ?x123385 (_ bv1099511627776 64))) (bvmul ?x113456 (_ bv4294967296 64)))))
(let ((?x89504 (bvadd (bvadd (bvadd ?x1766 (bvmul ?x146412 (_ bv16777216 64))) (bvmul ?x125584 (_ bv65536 64))) (bvmul ?x152912 (_ bv256 64)))))
(let ((?x101753 (bvadd ?x89504 ?x149598)))
(let (($x56377 (= ?x101753 ?x36663)))
(not $x56377)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 101117 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x101117 (and (distinct (_ bv2147483648 64) (_ bv2147483647 64)) true)))
(let (($x30497 (= $x101117 true)))
(not $x30497))))
(check-sat)
(pop 1)
; lemma: node 101289 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59339 (= (bvadd (_ bv53 64) leaf_0) (bvadd leaf_0 (_ bv53 64)))))
(not $x59339)))
(check-sat)
(pop 1)
; lemma: node 102997 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x50813 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x50813)))
(check-sat)
(pop 1)
; lemma: node 103499 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x44324 (= (bvadd (_ bv51 64) leaf_0) (bvadd leaf_0 (_ bv51 64)))))
(not $x44324)))
(check-sat)
(pop 1)
; lemma: node 104417 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 108895 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let ((?x156717 (bvmul (_ bv31 5) leaf_0)))
(let (($x138935 (= ?x156717 (bvneg leaf_0))))
(not $x138935))))
(check-sat)
(pop 1)
; lemma: node 110895 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136352 (= (bvadd (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv4144 64)) (_ bv18446744073709551603 64)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv4131 64)))))
(not $x136352)))
(check-sat)
(pop 1)
; lemma: node 111299 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x41377 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x41377)))
(check-sat)
(pop 1)
; lemma: node 112719 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 114474 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x102129 (= (bvadd (_ bv52 64) leaf_0) (bvadd leaf_0 (_ bv52 64)))))
(not $x102129)))
(check-sat)
(pop 1)
; lemma: node 114574 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 115008 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x48313 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
(not $x48313)))
(check-sat)
(pop 1)
; lemma: node 115008 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let (($x16550 (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
(not $x16550)))
(check-sat)
(pop 1)
; lemma: node 115008 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x138431 ((_ zero_extend 1) leaf_1)))
(let (($x115992 (bvult ?x138431 (_ bv128 8))))
(not $x115992))))
(check-sat)
(pop 1)
; lemma: node 115008 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x138431 ((_ zero_extend 1) leaf_1)))
(let ((?x128685 (bvadd (bvmul ((_ zero_extend 7) leaf_0) (_ bv128 8)) ?x138431)))
(let (($x53035 (= ?x128685 (bvadd ?x138431 (bvmul (_ bv128 8) ((_ zero_extend 7) leaf_0))))))
(not $x53035)))))
(check-sat)
(pop 1)
; lemma: node 115077 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x28840 (bvnot leaf_0)))
(let (($x37966 (= ?x28840 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x37966))))
(check-sat)
(pop 1)
; lemma: node 117355 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x29068 (bvadd leaf_0 (_ bv3215408 64))))
(let ((?x143130 (bvadd (_ bv3215408 64) leaf_0)))
(let (($x81352 (= ?x143130 ?x29068)))
(not $x81352)))))
(check-sat)
(pop 1)
; lemma: node 119171 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x95640 (= (bvadd (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv4144 64)) (_ bv18446744073709551596 64)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv4124 64)))))
(not $x95640)))
(check-sat)
(pop 1)
; lemma: node 120087 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x25063 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x25063)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x91557 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x91557)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let (($x92480 (bvult ?x98681 (_ bv256 64))))
(not $x92480))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x86322 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x86322)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let (($x142806 (bvult ?x123385 (_ bv256 64))))
(not $x142806))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x128537 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x128537)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let (($x26625 (bvult ?x113456 (_ bv256 64))))
(not $x26625))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x31921 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x31921)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x146412 ((_ zero_extend 56) leaf_4)))
(let (($x61433 (bvult ?x146412 (_ bv256 64))))
(not $x61433))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x87483 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x87483)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let (($x136889 (bvult ?x125584 (_ bv256 64))))
(not $x136889))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x94091 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x94091)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let (($x75452 (bvult ?x152912 (_ bv256 64))))
(not $x75452))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x62267 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x62267)))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let (($x66865 (bvult ?x149598 (_ bv256 64))))
(not $x66865))))
(check-sat)
(pop 1)
; lemma: node 120563 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x116808 ((_ zero_extend 56) leaf_0)))
(let ((?x13295 (bvmul (_ bv72057594037927936 64) ?x116808)))
(let ((?x125584 ((_ zero_extend 56) leaf_5)))
(let ((?x92547 (bvmul (_ bv65536 64) ?x125584)))
(let ((?x123385 ((_ zero_extend 56) leaf_2)))
(let ((?x112169 (bvmul (_ bv1099511627776 64) ?x123385)))
(let ((?x113456 ((_ zero_extend 56) leaf_3)))
(let ((?x67582 (bvmul (_ bv4294967296 64) ?x113456)))
(let ((?x152912 ((_ zero_extend 56) leaf_6)))
(let ((?x50975 (bvmul (_ bv256 64) ?x152912)))
(let ((?x98681 ((_ zero_extend 56) leaf_1)))
(let ((?x105111 (bvmul (_ bv281474976710656 64) ?x98681)))
(let ((?x124071 (bvadd (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)) ((_ zero_extend 56) leaf_7)) ?x105111)))
(let ((?x149598 ((_ zero_extend 56) leaf_7)))
(let ((?x1766 (bvadd (bvadd (bvadd (bvmul ?x116808 (_ bv72057594037927936 64)) (bvmul ?x98681 (_ bv281474976710656 64))) (bvmul ?x123385 (_ bv1099511627776 64))) (bvmul ?x113456 (_ bv4294967296 64)))))
(let ((?x79728 (bvadd (bvadd ?x1766 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ?x125584 (_ bv65536 64)))))
(let ((?x101753 (bvadd (bvadd ?x79728 (bvmul ?x152912 (_ bv256 64))) ?x149598)))
(let (($x96507 (= ?x101753 (bvadd (bvadd (bvadd (bvadd (bvadd ?x124071 ?x50975) ?x67582) ?x112169) ?x92547) ?x13295))))
(not $x96507))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 120653 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59076 (= (bvadd (_ bv55 64) leaf_0) (bvadd leaf_0 (_ bv55 64)))))
(not $x59076)))
(check-sat)
(pop 1)
; lemma: node 122907 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x4328 (bvnot leaf_0)))
(let (($x11799 (= ?x4328 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x11799))))
(check-sat)
(pop 1)
; lemma: node 122971 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 128))
(assert
 (let (($x144565 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x144565)))
(check-sat)
(pop 1)
; lemma: node 123337 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x106779 (bvadd leaf_0 (_ bv8 64))))
(let ((?x155923 (bvadd (_ bv8 64) leaf_0)))
(let (($x117382 (= ?x155923 ?x106779)))
(not $x117382)))))
(check-sat)
(pop 1)
; lemma: node 123388 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x29068 (bvadd leaf_0 (_ bv3215408 64))))
(let (($x50462 (= (bvadd (_ bv0 64) ?x29068) ?x29068)))
(not $x50462))))
(check-sat)
(pop 1)
; lemma: node 126786 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x75398 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x75398)))
(check-sat)
(pop 1)
; lemma: rule 9 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv65536 32))))
(assert
 (let ((?x112586 ((_ extract 7 0) y0)))
(let (($x22587 (= ((_ extract 23 16) x0) ?x112586)))
(not $x22587))))
(check-sat)
(pop 1)
; lemma: node 131212 (extract, rule 9) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x32328 (= (_ bv2147483648 32) (bvmul (_ bv32768 32) (_ bv65536 32)))))
(not $x32328)))
(check-sat)
(pop 1)
; lemma: node 131212 (extract, rule 9) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x3938 (= (_ bv0 8) ((_ extract 7 0) (_ bv32768 32)))))
(not $x3938)))
(check-sat)
(pop 1)
; lemma: node 134133 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x75071 (= (bvadd (_ bv18446744073706340407 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706340407 64)))))
(not $x75071)))
(check-sat)
(pop 1)
; lemma: node 137198 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x145606 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x145606)))
(check-sat)
(pop 1)
; lemma: node 138393 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 138465 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
; lemma: node 138657 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x73820 (bvneg leaf_1)))
(let ((?x31888 (bvadd leaf_0 ?x73820)))
(let ((?x81356 (bvadd ?x31888 (_ bv4144 64))))
(let (($x133972 (= (bvsub (bvadd leaf_0 (_ bv3215408 64)) (bvadd leaf_1 (_ bv3211264 64))) ?x81356)))
(not $x133972))))))
(check-sat)
(pop 1)
; lemma: node 139897 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x149773 (= (bvadd (_ bv54 64) leaf_0) (bvadd leaf_0 (_ bv54 64)))))
(not $x149773)))
(check-sat)
(pop 1)
; lemma: node 140691 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 141184 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x4328 (bvnot leaf_0)))
(let (($x11799 (= ?x4328 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x11799))))
(check-sat)
(pop 1)
; lemma: node 142490 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x131521 (= (bvsub (bvadd leaf_0 (_ bv40 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65579 64)))))
(not $x131521)))
(check-sat)
(pop 1)
; lemma: node 143602 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x18667 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x18667)))
(check-sat)
(pop 1)
; lemma: node 146339 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x146339 (and (distinct (_ bv2147483648 64) (_ bv2147483648 64)) true)))
(let (($x141505 (= $x146339 false)))
(not $x141505))))
(check-sat)
(pop 1)
; lemma: node 150402 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x6823 (= (bvnot (bvneg leaf_0)) (bvadd leaf_0 (_ bv255 8)))))
(not $x6823)))
(check-sat)
(pop 1)
; lemma: node 152870 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x57593 ((_ extract 7 0) leaf_0)))
(let ((?x53244 ((_ extract 7 0) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x58760 (= ?x53244 ?x57593)))
(not $x58760)))))
(check-sat)
(pop 1)
; lemma: node 154322 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49246 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x49246)))
(check-sat)
(pop 1)
; lemma: node 154983 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x154983 ((_ extract 7 0) (_ bv2147483648 32))))
(let (($x58192 (= (_ bv0 8) ?x154983)))
(not $x58192))))
(check-sat)
(pop 1)
; lemma: node 155924 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x155924 (and (distinct (_ bv2147483647 64) (_ bv2147483648 64)) true)))
(let (($x120333 (= $x155924 true)))
(not $x120333))))
(check-sat)
(pop 1)
; lemma: node 157437 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x66352 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x66352)))
(check-sat)
(pop 1)
; lemma: node 157908 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x66184 (bvneg leaf_0)))
(let ((?x125745 (bvmul (_ bv255 8) leaf_0)))
(let (($x149983 (= ?x125745 ?x66184)))
(not $x149983)))))
(check-sat)
(pop 1)
; lemma: rule 10 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (let ((?x48121 (bvmul y0 (_ bv256 32))))
 (= x0 ?x48121)))
(assert
 (let ((?x112586 ((_ extract 7 0) y0)))
(let (($x143187 (= ((_ extract 15 8) x0) ?x112586)))
(not $x143187))))
(check-sat)
(pop 1)
; lemma: node 158844 (extract, rule 10) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x10215 (= (_ bv2147483648 32) (bvmul (_ bv8388608 32) (_ bv256 32)))))
(not $x10215)))
(check-sat)
(pop 1)
; lemma: node 158844 (extract, rule 10) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x55930 (= (_ bv0 8) ((_ extract 7 0) (_ bv8388608 32)))))
(not $x55930)))
(check-sat)
(pop 1)
; lemma: node 158915 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x64413 (bvnot leaf_0)))
(let (($x69137 (= ?x64413 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x69137))))
(check-sat)
(pop 1)
