; drdoom normalisation lemmas for the certificate of original add_or_magic vs recovered add_or_magic (x86_64)
; 70 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 105c798704f7be88d58a7719aad9b415a71418da470bb4eb2d0e714b5bddd9ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 41020
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x140718 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x140718)))
(check-sat)
(pop 1)
; lemma: mask of leaf 121223
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x140718 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x140718)))
(check-sat)
(pop 1)
; lemma: node 1249 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x114027 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x140502 (bvnot leaf_0)))
(let (($x13998 (= ?x140502 ?x114027)))
(not $x13998)))))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 27))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 5))
(assert
 (= x0 ((_ extract 26 0) y0)))
(assert
 (= x1 ((_ extract 4 0) y1)))
(assert
 (bvult y1 (_ bv32 32)))
(assert
 (let ((?x16352 (concat x0 x1)))
(let (($x1789 (= ?x16352 (bvadd (bvmul y0 (_ bv32 32)) y1))))
(not $x1789))))
(check-sat)
(pop 1)
; lemma: node 3954 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(assert
 (let (($x115148 (= leaf_0 ((_ extract 26 0) ((_ zero_extend 5) leaf_0)))))
(not $x115148)))
(check-sat)
(pop 1)
; lemma: node 3954 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x100983 (= (_ bv0 5) ((_ extract 4 0) (_ bv0 32)))))
(not $x100983)))
(check-sat)
(pop 1)
; lemma: node 3954 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x140632 (bvult (_ bv0 32) (_ bv32 32))))
(not $x140632)))
(check-sat)
(pop 1)
; lemma: node 3954 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(assert
 (let (($x17227 (= (bvadd (bvmul ((_ zero_extend 5) leaf_0) (_ bv32 32)) (_ bv0 32)) (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_0)))))
(not $x17227)))
(check-sat)
(pop 1)
; lemma: node 8857 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 9060 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38149 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv53 64)) (bvadd leaf_0 (_ bv3211317 64)))))
(not $x38149)))
(check-sat)
(pop 1)
; lemma: node 10722 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x26563 (bvnot leaf_0)))
(let (($x92454 (= ?x26563 (bvadd leaf_0 (_ bv1 1)))))
(not $x92454))))
(check-sat)
(pop 1)
; lemma: node 11567 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x152873 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x152873)))
(check-sat)
(pop 1)
; lemma: node 13433 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x114027 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x140502 (bvnot leaf_0)))
(let (($x13998 (= ?x140502 ?x114027)))
(not $x13998)))))
(check-sat)
(pop 1)
; lemma: node 13610 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x62241 (bvnot leaf_0)))
(let (($x83255 (= ?x62241 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x83255))))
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
 (let ((?x57044 (concat x0 x1)))
(let (($x6740 (= ?x57044 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x6740))))
(check-sat)
(pop 1)
; lemma: node 14959 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x72902 ((_ extract 31 0) (_ bv0 64))))
(let (($x73626 (= (_ bv0 32) ?x72902)))
(not $x73626))))
(check-sat)
(pop 1)
; lemma: node 14959 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x52820 (bvadd leaf_0 leaf_1)))
(let (($x36742 (= ?x52820 ((_ extract 31 0) ((_ zero_extend 32) ?x52820)))))
(not $x36742))))
(check-sat)
(pop 1)
; lemma: node 14959 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x52820 (bvadd leaf_0 leaf_1)))
(let ((?x7208 ((_ zero_extend 32) ?x52820)))
(let (($x68586 (bvult ?x7208 (_ bv4294967296 64))))
(not $x68586)))))
(check-sat)
(pop 1)
; lemma: node 14959 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x52820 (bvadd leaf_0 leaf_1)))
(let ((?x7208 ((_ zero_extend 32) ?x52820)))
(let (($x27631 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x7208) ?x7208)))
(not $x27631)))))
(check-sat)
(pop 1)
; lemma: node 15925 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_16 () (_ BitVec 4))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 5))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let ((?x60056 (bvadd (bvmul (_ bv3932160 22) ((_ zero_extend 20) leaf_8)) (bvmul (_ bv1048576 22) ((_ zero_extend 21) leaf_7)))))
(let ((?x57173 (bvadd (bvadd ?x60056 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6))) (bvmul (_ bv4161536 22) ((_ zero_extend 20) leaf_10)))))
(let ((?x117474 (bvadd (bvadd ?x57173 (bvmul (_ bv256 22) ((_ zero_extend 21) leaf_13))) (bvmul (_ bv16384 22) ((_ zero_extend 21) leaf_11)))))
(let ((?x157049 (bvadd (bvadd ?x117474 (bvmul (_ bv131072 22) ((_ zero_extend 21) leaf_9))) (bvmul (_ bv4194272 22) ((_ zero_extend 19) leaf_14)))))
(let ((?x77205 (bvadd (bvadd ?x157049 (bvmul (_ bv4193792 22) ((_ zero_extend 17) leaf_12))) (bvmul (_ bv16 22) ((_ zero_extend 21) leaf_15)))))
(let ((?x125584 (bvadd (bvmul (_ bv8388608 24) ((_ zero_extend 23) leaf_4)) (bvmul (_ bv4194304 24) ((_ zero_extend 23) leaf_5)))))
(let ((?x141820 (bvadd ?x125584 ((_ zero_extend 2) (bvadd (bvadd ?x77205 (bvneg ((_ zero_extend 18) leaf_16))) (_ bv2997999 22))))))
(let ((?x66256 (bvadd ?x141820 (_ bv8388608 24))))
(let ((?x61614 (bvadd (bvmul (_ bv16777216 32) ((_ zero_extend 31) leaf_3)) (bvmul (_ bv3221225472 32) ((_ zero_extend 30) leaf_0)))))
(let ((?x33487 (bvadd (bvadd ?x61614 ((_ zero_extend 8) ?x66256)) (bvmul (_ bv4261412864 32) ((_ zero_extend 28) leaf_2)))))
(let ((?x58388 (bvadd (bvneg leaf_16) (_ bv15 4))))
(let ((?x117218 (bvadd (bvneg leaf_14) (_ bv7 3))))
(let ((?x121244 (bvadd (bvneg leaf_12) (_ bv31 5))))
(let ((?x64796 (bvadd (bvneg leaf_10) (_ bv3 2))))
(let ((?x115838 (bvadd (bvneg leaf_8) (_ bv3 2))))
(let ((?x143446 (bvadd leaf_6 (_ bv1 1))))
(let ((?x58552 (bvadd leaf_4 (_ bv1 1))))
(let ((?x103128 (bvadd (bvneg leaf_2) (_ bv15 4))))
(let ((?x114027 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x157631 (concat ?x114027 leaf_1 ?x103128 leaf_3 ?x58552 leaf_5 ?x143446 leaf_7 ?x115838 leaf_9 ?x64796 leaf_11 ?x121244 leaf_13 ?x117218 leaf_15 ?x58388)))
(let (($x127921 (= ?x157631 (bvadd (bvadd ?x33487 (bvmul (_ bv536870912 32) ((_ zero_extend 31) leaf_1))) (_ bv3724541952 32)))))
(not $x127921)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 16186 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14141 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x14141)))
(check-sat)
(pop 1)
; lemma: node 18416 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x26563 (bvnot leaf_0)))
(let (($x92454 (= ?x26563 (bvadd leaf_0 (_ bv1 1)))))
(not $x92454))))
(check-sat)
(pop 1)
; lemma: node 20684 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x60900 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x60900)))
(check-sat)
(pop 1)
; lemma: node 26551 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x114027 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x140502 (bvnot leaf_0)))
(let (($x13998 (= ?x140502 ?x114027)))
(not $x13998)))))
(check-sat)
(pop 1)
; lemma: node 32082 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let ((?x93660 (bvnot leaf_0)))
(let (($x64558 (= ?x93660 (bvadd (bvneg leaf_0) (_ bv31 5)))))
(not $x64558))))
(check-sat)
(pop 1)
; lemma: node 35002 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 3))
(assert
 (let ((?x90217 (bvnot leaf_0)))
(let (($x9820 (= ?x90217 (bvadd (bvneg leaf_0) (_ bv7 3)))))
(not $x9820))))
(check-sat)
(pop 1)
; lemma: node 40585 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x2283 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x2283)))
(check-sat)
(pop 1)
; lemma: node 43849 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x26563 (bvnot leaf_0)))
(let (($x92454 (= ?x26563 (bvadd leaf_0 (_ bv1 1)))))
(not $x92454))))
(check-sat)
(pop 1)
; lemma: node 49182 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x137467 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x137467)))
(check-sat)
(pop 1)
; lemma: node 57151 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 57193 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x103515 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x126874 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x16883 (= ?x126874 ?x103515)))
(not $x16883)))))
(check-sat)
(pop 1)
; lemma: node 57544 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x62241 (bvnot leaf_0)))
(let (($x83255 (= ?x62241 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x83255))))
(check-sat)
(pop 1)
; lemma: node 59629 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 76203 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_16 () (_ BitVec 4))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 5))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let ((?x60056 (bvadd (bvmul (_ bv3932160 22) ((_ zero_extend 20) leaf_8)) (bvmul (_ bv1048576 22) ((_ zero_extend 21) leaf_7)))))
(let ((?x57173 (bvadd (bvadd ?x60056 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6))) (bvmul (_ bv4161536 22) ((_ zero_extend 20) leaf_10)))))
(let ((?x117474 (bvadd (bvadd ?x57173 (bvmul (_ bv256 22) ((_ zero_extend 21) leaf_13))) (bvmul (_ bv16384 22) ((_ zero_extend 21) leaf_11)))))
(let ((?x157049 (bvadd (bvadd ?x117474 (bvmul (_ bv131072 22) ((_ zero_extend 21) leaf_9))) (bvmul (_ bv4194272 22) ((_ zero_extend 19) leaf_14)))))
(let ((?x77205 (bvadd (bvadd ?x157049 (bvmul (_ bv4193792 22) ((_ zero_extend 17) leaf_12))) (bvmul (_ bv16 22) ((_ zero_extend 21) leaf_15)))))
(let ((?x125584 (bvadd (bvmul (_ bv8388608 24) ((_ zero_extend 23) leaf_4)) (bvmul (_ bv4194304 24) ((_ zero_extend 23) leaf_5)))))
(let ((?x141820 (bvadd ?x125584 ((_ zero_extend 2) (bvadd (bvadd ?x77205 (bvneg ((_ zero_extend 18) leaf_16))) (_ bv2997999 22))))))
(let ((?x66256 (bvadd ?x141820 (_ bv8388608 24))))
(let ((?x16286 (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 63) leaf_3)) (bvmul (_ bv18446744072635809792 64) ((_ zero_extend 62) leaf_0)))))
(let ((?x55341 (bvadd (bvadd ?x16286 ((_ zero_extend 40) ?x66256)) (bvmul (_ bv18446744073675997184 64) ((_ zero_extend 60) leaf_2)))))
(let ((?x58388 (bvadd (bvneg leaf_16) (_ bv15 4))))
(let ((?x117218 (bvadd (bvneg leaf_14) (_ bv7 3))))
(let ((?x121244 (bvadd (bvneg leaf_12) (_ bv31 5))))
(let ((?x64796 (bvadd (bvneg leaf_10) (_ bv3 2))))
(let ((?x115838 (bvadd (bvneg leaf_8) (_ bv3 2))))
(let ((?x143446 (bvadd leaf_6 (_ bv1 1))))
(let ((?x58552 (bvadd leaf_4 (_ bv1 1))))
(let ((?x103128 (bvadd (bvneg leaf_2) (_ bv15 4))))
(let ((?x114027 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x141762 (concat (_ bv0 32) ?x114027 leaf_1 ?x103128 leaf_3 ?x58552 leaf_5 ?x143446 leaf_7 ?x115838 leaf_9 ?x64796 leaf_11 ?x121244 leaf_13 ?x117218 leaf_15 ?x58388)))
(let (($x119604 (= ?x141762 (bvadd (bvadd ?x55341 (bvmul (_ bv536870912 64) ((_ zero_extend 63) leaf_1))) (_ bv3724541952 64)))))
(not $x119604)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 83848 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 27))
(assert
 (let (($x120084 (= (bvadd (bvneg leaf_0) (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_1))) (bvadd (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_1)) (bvneg leaf_0)))))
(not $x120084)))
(check-sat)
(pop 1)
; lemma: node 84255 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x73629 (bvadd leaf_0 (_ bv8 64))))
(let ((?x139593 (bvadd (_ bv8 64) leaf_0)))
(let (($x111263 (= ?x139593 ?x73629)))
(not $x111263)))))
(check-sat)
(pop 1)
; lemma: node 88511 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38000 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x38000)))
(check-sat)
(pop 1)
; lemma: node 88512 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x75085 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x75085)))
(check-sat)
(pop 1)
; lemma: node 88513 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x83278 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x83278)))
(check-sat)
(pop 1)
; lemma: node 96610 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x56625 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x56625)))
(check-sat)
(pop 1)
; lemma: node 103184 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x148751 (= (bvadd (_ bv3221225474 32) leaf_0) (bvadd leaf_0 (_ bv3221225474 32)))))
(not $x148751)))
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
 (let ((?x78864 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x74919 (bvadd (bvadd (bvadd ?x78864 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x83222 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x65591 (= ?x83222 (bvadd ?x74919 y7))))
(not $x65591))))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x60460 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x60460)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x68584 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x68584)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x10446 ((_ zero_extend 56) leaf_1)))
(let (($x100806 (bvult ?x10446 (_ bv256 64))))
(not $x100806))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x48819 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x48819)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x27253 ((_ zero_extend 56) leaf_2)))
(let (($x4737 (bvult ?x27253 (_ bv256 64))))
(not $x4737))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x51051 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x51051)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x98135 ((_ zero_extend 56) leaf_3)))
(let (($x1734 (bvult ?x98135 (_ bv256 64))))
(not $x1734))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x51049 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x51049)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x17771 ((_ zero_extend 56) leaf_4)))
(let (($x8126 (bvult ?x17771 (_ bv256 64))))
(not $x8126))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x6242 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x6242)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x12344 ((_ zero_extend 56) leaf_5)))
(let (($x147811 (bvult ?x12344 (_ bv256 64))))
(not $x147811))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x76485 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x76485)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x100178 ((_ zero_extend 56) leaf_6)))
(let (($x57350 (bvult ?x100178 (_ bv256 64))))
(not $x57350))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x57324 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x57324)))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x38074 ((_ zero_extend 56) leaf_7)))
(let (($x81651 (bvult ?x38074 (_ bv256 64))))
(not $x81651))))
(check-sat)
(pop 1)
; lemma: node 110497 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x38074 ((_ zero_extend 56) leaf_7)))
(let ((?x55150 (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x88881 (bvadd (bvadd ?x55150 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x35178 (bvadd (bvadd (bvadd ?x88881 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) ?x38074) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x77593 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x87871 (bvadd (bvadd ?x77593 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x84278 (bvadd (bvadd ?x87871 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x44773 (= (bvadd (bvadd ?x84278 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x38074) (bvadd ?x35178 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x44773))))))))))
(check-sat)
(pop 1)
; lemma: node 116096 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 117448 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x152873 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x152873)))
(check-sat)
(pop 1)
; lemma: node 117497 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 127799 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x157307 ((_ zero_extend 56) leaf_0)))
(let ((?x42286 (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x139618 (bvadd (bvadd ?x42286 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x14703 (bvadd (bvadd (bvadd ?x139618 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) ?x157307) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x126516 (bvadd ?x14703 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x34422 (= (and (distinct ?x126516 ?x126516) true) false)))
(not $x34422))))))))
(check-sat)
(pop 1)
; lemma: node 134531 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42806 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x42806)))
(check-sat)
(pop 1)
; lemma: node 142288 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x78002 (bvneg leaf_0)))
(let ((?x94571 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x116223 (= ?x94571 ?x78002)))
(not $x116223)))))
(check-sat)
(pop 1)
; lemma: node 143908 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x156791 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x156791)))
(check-sat)
(pop 1)
; lemma: node 157093 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x24260 (bvnot leaf_0)))
(let (($x33358 (= ?x24260 (bvadd (bvneg leaf_0) (_ bv4294967295 32)))))
(not $x33358))))
(check-sat)
(pop 1)
; lemma: node 157982 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x72902 ((_ extract 31 0) (_ bv0 64))))
(let (($x73626 (= (_ bv0 32) ?x72902)))
(not $x73626))))
(check-sat)
(pop 1)
; lemma: node 157982 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x103950 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x103950)))
(check-sat)
(pop 1)
; lemma: node 157982 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x94149 ((_ zero_extend 32) leaf_0)))
(let (($x20339 (bvult ?x94149 (_ bv4294967296 64))))
(not $x20339))))
(check-sat)
(pop 1)
; lemma: node 157982 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x94149 ((_ zero_extend 32) leaf_0)))
(let (($x114793 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x94149) ?x94149)))
(not $x114793))))
(check-sat)
(pop 1)
