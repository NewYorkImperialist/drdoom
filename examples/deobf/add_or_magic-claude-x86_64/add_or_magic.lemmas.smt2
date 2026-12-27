; drdoom normalisation lemmas for the certificate of original add_or_magic vs recovered add_or_magic (x86_64)
; 72 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 105c798704f7be88d58a7719aad9b415a71418da470bb4eb2d0e714b5bddd9ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 30948
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136558 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x136558)))
(check-sat)
(pop 1)
; lemma: mask of leaf 80546
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136558 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x136558)))
(check-sat)
(pop 1)
; lemma: node 185 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 5))
(declare-fun leaf_16 () (_ BitVec 4))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x23907 (bvadd (bvmul (_ bv4161536 22) ((_ zero_extend 20) leaf_10)) (bvmul (_ bv4194272 22) ((_ zero_extend 19) leaf_14)))))
(let ((?x23688 (bvadd (bvadd ?x23907 (bvmul (_ bv1048576 22) ((_ zero_extend 21) leaf_7))) (bvmul (_ bv131072 22) ((_ zero_extend 21) leaf_9)))))
(let ((?x23911 (bvadd (bvadd ?x23688 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6))) (bvneg ((_ zero_extend 18) leaf_16)))))
(let ((?x2976 (bvadd (bvadd ?x23911 (bvmul (_ bv4193792 22) ((_ zero_extend 17) leaf_12))) (bvmul (_ bv16384 22) ((_ zero_extend 21) leaf_11)))))
(let ((?x147509 (bvadd (bvadd ?x2976 (bvmul (_ bv3932160 22) ((_ zero_extend 20) leaf_8))) (bvmul (_ bv256 22) ((_ zero_extend 21) leaf_13)))))
(let ((?x80789 ((_ zero_extend 2) (bvadd (bvadd ?x147509 (bvmul (_ bv16 22) ((_ zero_extend 21) leaf_15))) (_ bv2997999 22)))))
(let ((?x15301 (bvadd (bvadd ?x80789 (bvmul (_ bv8388608 24) ((_ zero_extend 23) leaf_4))) (bvmul (_ bv4194304 24) ((_ zero_extend 23) leaf_5)))))
(let ((?x44047 (bvadd ?x15301 (_ bv8388608 24))))
(let ((?x21442 (bvadd (bvmul (_ bv536870912 32) ((_ zero_extend 31) leaf_1)) (bvmul (_ bv4261412864 32) ((_ zero_extend 28) leaf_2)))))
(let ((?x150918 (bvadd (bvadd ?x21442 (bvmul (_ bv3221225472 32) ((_ zero_extend 30) leaf_0))) ((_ zero_extend 8) ?x44047))))
(let ((?x100965 (bvadd (bvneg leaf_16) (_ bv15 4))))
(let ((?x159186 (bvadd (bvneg leaf_14) (_ bv7 3))))
(let ((?x144339 (bvadd (bvneg leaf_12) (_ bv31 5))))
(let ((?x136708 (bvadd (bvneg leaf_10) (_ bv3 2))))
(let ((?x48662 (bvadd (bvneg leaf_8) (_ bv3 2))))
(let ((?x123099 (bvadd leaf_6 (_ bv1 1))))
(let ((?x62031 (bvadd leaf_4 (_ bv1 1))))
(let ((?x94880 (bvadd (bvneg leaf_2) (_ bv15 4))))
(let ((?x117547 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x136361 (concat ?x117547 leaf_1 ?x94880 leaf_3 ?x62031 leaf_5 ?x123099 leaf_7 ?x48662 leaf_9 ?x136708 leaf_11 ?x144339 leaf_13 ?x159186 leaf_15 ?x100965)))
(let (($x107799 (= ?x136361 (bvadd (bvadd ?x150918 (bvmul (_ bv16777216 32) ((_ zero_extend 31) leaf_3))) (_ bv3724541952 32)))))
(not $x107799)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 212 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x152397 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x152397)))
(check-sat)
(pop 1)
; lemma: node 696 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 3))
(assert
 (let ((?x135478 (bvnot leaf_0)))
(let (($x17483 (= ?x135478 (bvadd (bvneg leaf_0) (_ bv7 3)))))
(not $x17483))))
(check-sat)
(pop 1)
; lemma: node 4431 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x40195 (bvnot leaf_0)))
(let (($x155570 (= ?x40195 (bvadd leaf_0 (_ bv1 1)))))
(not $x155570))))
(check-sat)
(pop 1)
; lemma: node 5567 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x11341 (bvnot leaf_0)))
(let (($x160238 (= ?x11341 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x160238))))
(check-sat)
(pop 1)
; lemma: node 8336 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x40195 (bvnot leaf_0)))
(let (($x155570 (= ?x40195 (bvadd leaf_0 (_ bv1 1)))))
(not $x155570))))
(check-sat)
(pop 1)
; lemma: node 8772 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let ((?x65329 (bvnot leaf_0)))
(let (($x65327 (= ?x65329 (bvadd (bvneg leaf_0) (_ bv31 5)))))
(not $x65327))))
(check-sat)
(pop 1)
; lemma: node 11503 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x117547 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x65331 (bvnot leaf_0)))
(let (($x144356 (= ?x65331 ?x117547)))
(not $x144356)))))
(check-sat)
(pop 1)
; lemma: node 15841 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x117547 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x65331 (bvnot leaf_0)))
(let (($x144356 (= ?x65331 ?x117547)))
(not $x144356)))))
(check-sat)
(pop 1)
; lemma: node 16098 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x11341 (bvnot leaf_0)))
(let (($x160238 (= ?x11341 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x160238))))
(check-sat)
(pop 1)
; lemma: node 19054 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x11298 (bvnot leaf_0)))
(let (($x32794 (= ?x11298 (bvadd (bvneg leaf_0) (_ bv4294967295 32)))))
(not $x32794))))
(check-sat)
(pop 1)
; lemma: node 20521 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x65358 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x65358)))
(check-sat)
(pop 1)
; lemma: node 36473 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x64825 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv53 64)) (bvadd leaf_0 (_ bv3211317 64)))))
(not $x64825)))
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
 (let ((?x1593 (concat x0 x1)))
(let (($x35531 (= ?x1593 (bvadd (bvmul y0 (_ bv32 32)) y1))))
(not $x35531))))
(check-sat)
(pop 1)
; lemma: node 41369 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(assert
 (let (($x159123 (= leaf_0 ((_ extract 26 0) ((_ zero_extend 5) leaf_0)))))
(not $x159123)))
(check-sat)
(pop 1)
; lemma: node 41369 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x78164 (= (_ bv0 5) ((_ extract 4 0) (_ bv0 32)))))
(not $x78164)))
(check-sat)
(pop 1)
; lemma: node 41369 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x558 (bvult (_ bv0 32) (_ bv32 32))))
(not $x558)))
(check-sat)
(pop 1)
; lemma: node 41369 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(assert
 (let (($x159327 (= (bvadd (bvmul ((_ zero_extend 5) leaf_0) (_ bv32 32)) (_ bv0 32)) (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_0)))))
(not $x159327)))
(check-sat)
(pop 1)
; lemma: node 51367 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x66659 ((_ zero_extend 56) leaf_0)))
(let ((?x43508 (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x42004 (bvadd (bvadd ?x43508 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x116094 (bvadd (bvadd ?x42004 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x151369 (bvadd (bvadd ?x116094 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) ?x66659)))
(let (($x105836 (= (and (distinct ?x151369 ?x151369) true) false)))
(not $x105836))))))))
(check-sat)
(pop 1)
; lemma: node 55973 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159042 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x159042)))
(check-sat)
(pop 1)
; lemma: node 56145 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 5))
(declare-fun leaf_16 () (_ BitVec 4))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x23907 (bvadd (bvmul (_ bv4161536 22) ((_ zero_extend 20) leaf_10)) (bvmul (_ bv4194272 22) ((_ zero_extend 19) leaf_14)))))
(let ((?x23688 (bvadd (bvadd ?x23907 (bvmul (_ bv1048576 22) ((_ zero_extend 21) leaf_7))) (bvmul (_ bv131072 22) ((_ zero_extend 21) leaf_9)))))
(let ((?x23911 (bvadd (bvadd ?x23688 (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6))) (bvneg ((_ zero_extend 18) leaf_16)))))
(let ((?x2976 (bvadd (bvadd ?x23911 (bvmul (_ bv4193792 22) ((_ zero_extend 17) leaf_12))) (bvmul (_ bv16384 22) ((_ zero_extend 21) leaf_11)))))
(let ((?x147509 (bvadd (bvadd ?x2976 (bvmul (_ bv3932160 22) ((_ zero_extend 20) leaf_8))) (bvmul (_ bv256 22) ((_ zero_extend 21) leaf_13)))))
(let ((?x80789 ((_ zero_extend 2) (bvadd (bvadd ?x147509 (bvmul (_ bv16 22) ((_ zero_extend 21) leaf_15))) (_ bv2997999 22)))))
(let ((?x15301 (bvadd (bvadd ?x80789 (bvmul (_ bv8388608 24) ((_ zero_extend 23) leaf_4))) (bvmul (_ bv4194304 24) ((_ zero_extend 23) leaf_5)))))
(let ((?x44047 (bvadd ?x15301 (_ bv8388608 24))))
(let ((?x2341 (bvadd (bvmul (_ bv536870912 64) ((_ zero_extend 63) leaf_1)) (bvmul (_ bv18446744073675997184 64) ((_ zero_extend 60) leaf_2)))))
(let ((?x123122 (bvadd (bvadd ?x2341 (bvmul (_ bv18446744072635809792 64) ((_ zero_extend 62) leaf_0))) ((_ zero_extend 40) ?x44047))))
(let ((?x100965 (bvadd (bvneg leaf_16) (_ bv15 4))))
(let ((?x159186 (bvadd (bvneg leaf_14) (_ bv7 3))))
(let ((?x144339 (bvadd (bvneg leaf_12) (_ bv31 5))))
(let ((?x136708 (bvadd (bvneg leaf_10) (_ bv3 2))))
(let ((?x48662 (bvadd (bvneg leaf_8) (_ bv3 2))))
(let ((?x123099 (bvadd leaf_6 (_ bv1 1))))
(let ((?x62031 (bvadd leaf_4 (_ bv1 1))))
(let ((?x94880 (bvadd (bvneg leaf_2) (_ bv15 4))))
(let ((?x117547 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x122908 (concat (_ bv0 32) ?x117547 leaf_1 ?x94880 leaf_3 ?x62031 leaf_5 ?x123099 leaf_7 ?x48662 leaf_9 ?x136708 leaf_11 ?x144339 leaf_13 ?x159186 leaf_15 ?x100965)))
(let (($x59398 (= ?x122908 (bvadd (bvadd ?x123122 (bvmul (_ bv16777216 64) ((_ zero_extend 63) leaf_3))) (_ bv3724541952 64)))))
(not $x59398)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 56229 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x127966 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x127966)))
(check-sat)
(pop 1)
; lemma: node 59988 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 60172 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x21106 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x21106)))
(check-sat)
(pop 1)
; lemma: node 60614 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 60616 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 60728 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x81354 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x81354)))
(check-sat)
(pop 1)
; lemma: node 60730 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 62385 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x44279 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44279)))
(check-sat)
(pop 1)
; lemma: node 62972 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 62974 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x44279 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x44279)))
(check-sat)
(pop 1)
; lemma: node 62975 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80534 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80534)))
(check-sat)
(pop 1)
; lemma: node 63609 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x71622 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x71622)))
(check-sat)
(pop 1)
; lemma: node 66913 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x40195 (bvnot leaf_0)))
(let (($x155570 (= ?x40195 (bvadd leaf_0 (_ bv1 1)))))
(not $x155570))))
(check-sat)
(pop 1)
; lemma: node 72428 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x84055 (bvmul (_ bv4294967288 32) leaf_1)))
(let ((?x40536 (bvadd ?x84055 leaf_0)))
(let (($x122912 (= (bvadd leaf_0 ?x84055) ?x40536)))
(not $x122912)))))
(check-sat)
(pop 1)
; lemma: node 81918 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x117547 (bvadd (bvneg leaf_0) (_ bv3 2))))
(let ((?x65331 (bvnot leaf_0)))
(let (($x144356 (= ?x65331 ?x117547)))
(not $x144356)))))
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
 (let ((?x138800 (concat x0 x1)))
(let (($x38422 (= ?x138800 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x38422))))
(check-sat)
(pop 1)
; lemma: node 85904 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x122388 ((_ extract 31 0) (_ bv0 64))))
(let (($x54962 (= (_ bv0 32) ?x122388)))
(not $x54962))))
(check-sat)
(pop 1)
; lemma: node 85904 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x70445 (bvadd leaf_1 leaf_0)))
(let (($x155959 (= ?x70445 ((_ extract 31 0) ((_ zero_extend 32) ?x70445)))))
(not $x155959))))
(check-sat)
(pop 1)
; lemma: node 85904 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x70445 (bvadd leaf_1 leaf_0)))
(let ((?x76149 ((_ zero_extend 32) ?x70445)))
(let (($x136445 (bvult ?x76149 (_ bv4294967296 64))))
(not $x136445)))))
(check-sat)
(pop 1)
; lemma: node 85904 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x70445 (bvadd leaf_1 leaf_0)))
(let ((?x76149 ((_ zero_extend 32) ?x70445)))
(let (($x82355 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x76149) ?x76149)))
(not $x82355)))))
(check-sat)
(pop 1)
; lemma: node 86555 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let ((?x122388 ((_ extract 31 0) (_ bv0 64))))
(let (($x54962 (= (_ bv0 32) ?x122388)))
(not $x54962))))
(check-sat)
(pop 1)
; lemma: node 86555 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x155101 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x155101)))
(check-sat)
(pop 1)
; lemma: node 86555 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x128886 ((_ zero_extend 32) leaf_0)))
(let (($x64265 (bvult ?x128886 (_ bv4294967296 64))))
(not $x64265))))
(check-sat)
(pop 1)
; lemma: node 86555 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x128886 ((_ zero_extend 32) leaf_0)))
(let (($x22826 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x128886) ?x128886)))
(not $x22826))))
(check-sat)
(pop 1)
; lemma: node 86728 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x33262 (bvadd leaf_0 (_ bv8 64))))
(let ((?x24752 (bvadd (_ bv8 64) leaf_0)))
(let (($x20127 (= ?x24752 ?x33262)))
(not $x20127)))))
(check-sat)
(pop 1)
; lemma: node 90639 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x158536 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x80938 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x137299 (= ?x80938 ?x158536)))
(not $x137299)))))
(check-sat)
(pop 1)
; lemma: node 100655 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 27))
(assert
 (let (($x122871 (= (bvadd (bvneg leaf_0) (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_1))) (bvadd (bvmul (_ bv32 32) ((_ zero_extend 5) leaf_1)) (bvneg leaf_0)))))
(not $x122871)))
(check-sat)
(pop 1)
; lemma: node 102387 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x70445 (bvadd leaf_1 leaf_0)))
(let (($x60792 (= (bvadd leaf_0 leaf_1) ?x70445)))
(not $x60792))))
(check-sat)
(pop 1)
; lemma: node 105755 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x160237 (bvneg leaf_0)))
(let ((?x144386 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x137290 (= ?x144386 ?x160237)))
(not $x137290)))))
(check-sat)
(pop 1)
; lemma: node 121487 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x22090 (= (bvadd (_ bv3221225474 32) leaf_0) (bvadd leaf_0 (_ bv3221225474 32)))))
(not $x22090)))
(check-sat)
(pop 1)
; lemma: node 122811 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x144398 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x144398)))
(check-sat)
(pop 1)
; lemma: node 132846 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x124774 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x124774)))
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
 (let ((?x50814 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x65296 (bvadd (bvadd (bvadd ?x50814 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x144289 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x89822 (= ?x144289 (bvadd ?x65296 y7))))
(not $x89822))))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x63064 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x63064)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x135161 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x135161)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x72210 ((_ zero_extend 56) leaf_1)))
(let (($x135851 (bvult ?x72210 (_ bv256 64))))
(not $x135851))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x135848 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x135848)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x54999 ((_ zero_extend 56) leaf_2)))
(let (($x59609 (bvult ?x54999 (_ bv256 64))))
(not $x59609))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x135858 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x135858)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x156680 ((_ zero_extend 56) leaf_3)))
(let (($x135852 (bvult ?x156680 (_ bv256 64))))
(not $x135852))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x158679 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x158679)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x71949 ((_ zero_extend 56) leaf_4)))
(let (($x58744 (bvult ?x71949 (_ bv256 64))))
(not $x58744))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x149044 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x149044)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x144315 ((_ zero_extend 56) leaf_5)))
(let (($x13247 (bvult ?x144315 (_ bv256 64))))
(not $x13247))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x60802 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x60802)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x65443 ((_ zero_extend 56) leaf_6)))
(let (($x58742 (bvult ?x65443 (_ bv256 64))))
(not $x58742))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x71101 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x71101)))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x76148 ((_ zero_extend 56) leaf_7)))
(let (($x26772 (bvult ?x76148 (_ bv256 64))))
(not $x26772))))
(check-sat)
(pop 1)
; lemma: node 139649 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x76148 ((_ zero_extend 56) leaf_7)))
(let ((?x115112 (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x2715 (bvadd (bvadd ?x115112 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x57397 (bvadd (bvadd ?x2715 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x76992 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x65743 (bvadd (bvadd ?x76992 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x122579 (bvadd (bvadd ?x65743 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x36110 (= (bvadd (bvadd ?x122579 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x76148) (bvadd (bvadd ?x57397 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) ?x76148))))
(not $x36110))))))))))
(check-sat)
(pop 1)
