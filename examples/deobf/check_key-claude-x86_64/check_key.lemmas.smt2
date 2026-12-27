; drdoom normalisation lemmas for the certificate of original check_key vs recovered check_key (x86_64)
; 107 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 8cd36c1c2a182194a5b460871f7e4045e6b3209e95477c84455f2d8e8f1fa5ae
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 40218
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x22743 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x22743)))
(check-sat)
(pop 1)
; lemma: mask of leaf 48656
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x136957 (= (bvand (ite (= leaf_0 (_ bv2135587861 32)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x136957)))
(check-sat)
(pop 1)
; lemma: mask of leaf 55973
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x22743 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x22743)))
(check-sat)
(pop 1)
; lemma: mask of leaf 82611
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x151905 (= (bvand (ite (= leaf_0 (_ bv3865803357 32)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x151905)))
(check-sat)
(pop 1)
; lemma: node 1565 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x69867 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x69867)))
(check-sat)
(pop 1)
; lemma: node 1832 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x21545 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x21545)))
(check-sat)
(pop 1)
; lemma: node 8916 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x57527 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x57527)))
(check-sat)
(pop 1)
; lemma: node 10446 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x2309 ((_ zero_extend 31) leaf_1)))
(let ((?x32809 (bvmul (_ bv2147483648 32) ?x2309)))
(let (($x144085 (= (bvmul (_ bv625341585 32) (bvadd ?x32809 ((_ zero_extend 1) leaf_0))) (bvadd ?x32809 (bvmul (_ bv625341585 32) ((_ zero_extend 1) leaf_0))))))
(not $x144085)))))
(check-sat)
(pop 1)
; lemma: node 18623 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_16 () (_ BitVec 1))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_14 () (_ BitVec 2))
(declare-fun leaf_13 () (_ BitVec 2))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 3))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_5 () (_ BitVec 4))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x32889 (bvadd (bvmul (_ bv2 3) ((_ zero_extend 2) leaf_18)) (bvmul (_ bv4 3) ((_ zero_extend 2) leaf_17)))))
(let ((?x87040 ((_ zero_extend 2) (bvadd (bvadd ?x32889 ((_ zero_extend 2) (bvadd leaf_19 (_ bv1 1)))) (_ bv4 3)))))
(let ((?x49226 (bvadd (bvadd (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_15)) ?x87040) (bvmul (_ bv8 5) ((_ zero_extend 4) leaf_16)))))
(let ((?x108323 (bvadd (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_11)) (bvmul (_ bv3968 12) ((_ zero_extend 10) leaf_13)))))
(let ((?x138285 (bvadd (bvadd ?x108323 (bvmul (_ bv32 12) ((_ zero_extend 10) leaf_14))) ((_ zero_extend 7) (bvadd ?x49226 (_ bv16 5))))))
(let ((?x123590 ((_ zero_extend 9) (bvadd (bvadd ?x138285 (bvmul (_ bv512 12) ((_ zero_extend 10) leaf_12))) (_ bv2432 12)))))
(let ((?x135890 (bvadd (bvmul (_ bv2088960 21) ((_ zero_extend 17) leaf_9)) (bvmul (_ bv4096 21) ((_ zero_extend 20) leaf_10)))))
(let ((?x81010 (bvadd (bvadd (bvadd ?x135890 (bvmul (_ bv131072 21) ((_ zero_extend 18) leaf_8))) ?x123590) (bvmul (_ bv1048576 21) ((_ zero_extend 20) leaf_7)))))
(let ((?x159647 (bvadd (bvmul (_ bv2013265920 31) ((_ zero_extend 29) leaf_3)) (bvmul (_ bv67108864 31) ((_ zero_extend 30) leaf_4)))))
(let ((?x136343 (bvadd (bvadd ?x159647 (bvmul (_ bv536870912 31) ((_ zero_extend 30) leaf_2))) (bvmul (_ bv2143289344 31) ((_ zero_extend 27) leaf_5)))))
(let ((?x18938 (bvadd (bvadd ?x136343 ((_ zero_extend 10) (bvadd ?x81010 (_ bv1171456 21)))) (bvmul (_ bv1073741824 31) ((_ zero_extend 30) leaf_1)))))
(let ((?x29924 ((_ zero_extend 1) (bvadd (bvadd ?x18938 (bvmul (_ bv2097152 31) ((_ zero_extend 30) leaf_6))) (_ bv1539309568 31)))))
(let ((?x89900 (bvadd leaf_19 (_ bv1 1))))
(let ((?x27864 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 (bvadd (bvneg leaf_3) (_ bv3 2)) leaf_4 (bvadd (bvneg leaf_5) (_ bv15 4)) leaf_6 (bvadd leaf_7 (_ bv1 1)) leaf_8 (bvadd (bvneg leaf_9) (_ bv15 4)) leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd (bvneg leaf_13) (_ bv3 2)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x89900)))
(let (($x102081 (= ?x27864 (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ?x29924))))
(not $x102081)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 38034 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x124771 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv12 64)) (bvadd leaf_0 (_ bv3211276 64)))))
(not $x124771)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 56))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 55 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 64)))
(assert
 (let ((?x60955 (concat x0 x1)))
(let (($x129710 (= ?x60955 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x129710))))
(check-sat)
(pop 1)
; lemma: node 38048 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x46928 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x46928)))
(check-sat)
(pop 1)
; lemma: node 38048 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x32937 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x32937)))
(check-sat)
(pop 1)
; lemma: node 38048 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x148815 ((_ zero_extend 56) leaf_0)))
(let (($x123473 (bvult ?x148815 (_ bv256 64))))
(not $x123473))))
(check-sat)
(pop 1)
; lemma: node 38048 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x148815 ((_ zero_extend 56) leaf_0)))
(let (($x134022 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x148815) ?x148815)))
(not $x134022))))
(check-sat)
(pop 1)
; lemma: node 38062 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x135816 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x135816)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 2))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 2))
(declare-fun y3 () (_ BitVec 32))
(declare-fun x3 () (_ BitVec 1))
(declare-fun y4 () (_ BitVec 32))
(declare-fun x4 () (_ BitVec 4))
(declare-fun y5 () (_ BitVec 32))
(declare-fun x5 () (_ BitVec 1))
(declare-fun y6 () (_ BitVec 32))
(declare-fun x6 () (_ BitVec 1))
(declare-fun y7 () (_ BitVec 32))
(declare-fun x7 () (_ BitVec 3))
(declare-fun y8 () (_ BitVec 32))
(declare-fun x8 () (_ BitVec 4))
(declare-fun y9 () (_ BitVec 32))
(declare-fun x9 () (_ BitVec 1))
(declare-fun y10 () (_ BitVec 32))
(declare-fun x10 () (_ BitVec 1))
(declare-fun y11 () (_ BitVec 32))
(declare-fun x11 () (_ BitVec 2))
(declare-fun y12 () (_ BitVec 32))
(declare-fun x12 () (_ BitVec 2))
(declare-fun y13 () (_ BitVec 32))
(declare-fun x13 () (_ BitVec 2))
(declare-fun y14 () (_ BitVec 32))
(declare-fun x14 () (_ BitVec 1))
(declare-fun y15 () (_ BitVec 32))
(declare-fun x15 () (_ BitVec 1))
(declare-fun y16 () (_ BitVec 32))
(declare-fun x16 () (_ BitVec 1))
(declare-fun y17 () (_ BitVec 32))
(declare-fun x17 () (_ BitVec 1))
(declare-fun y18 () (_ BitVec 32))
(declare-fun x18 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 1 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (= x3 ((_ extract 0 0) y3)))
(assert
 (= x4 ((_ extract 3 0) y4)))
(assert
 (= x5 ((_ extract 0 0) y5)))
(assert
 (= x6 ((_ extract 0 0) y6)))
(assert
 (= x7 ((_ extract 2 0) y7)))
(assert
 (= x8 ((_ extract 3 0) y8)))
(assert
 (= x9 ((_ extract 0 0) y9)))
(assert
 (= x10 ((_ extract 0 0) y10)))
(assert
 (= x11 ((_ extract 1 0) y11)))
(assert
 (= x12 ((_ extract 1 0) y12)))
(assert
 (= x13 ((_ extract 1 0) y13)))
(assert
 (= x14 ((_ extract 0 0) y14)))
(assert
 (= x15 ((_ extract 0 0) y15)))
(assert
 (= x16 ((_ extract 0 0) y16)))
(assert
 (= x17 ((_ extract 0 0) y17)))
(assert
 (= x18 ((_ extract 0 0) y18)))
(assert
 (bvult y1 (_ bv2 32)))
(assert
 (bvult y2 (_ bv4 32)))
(assert
 (bvult y3 (_ bv2 32)))
(assert
 (bvult y4 (_ bv16 32)))
(assert
 (bvult y5 (_ bv2 32)))
(assert
 (bvult y6 (_ bv2 32)))
(assert
 (bvult y7 (_ bv8 32)))
(assert
 (bvult y8 (_ bv16 32)))
(assert
 (bvult y9 (_ bv2 32)))
(assert
 (bvult y10 (_ bv2 32)))
(assert
 (bvult y11 (_ bv4 32)))
(assert
 (bvult y12 (_ bv4 32)))
(assert
 (bvult y13 (_ bv4 32)))
(assert
 (bvult y14 (_ bv2 32)))
(assert
 (bvult y15 (_ bv2 32)))
(assert
 (bvult y16 (_ bv2 32)))
(assert
 (bvult y17 (_ bv2 32)))
(assert
 (bvult y18 (_ bv2 32)))
(assert
 (let ((?x120737 (bvadd (bvadd (bvadd (bvmul y0 (_ bv1073741824 32)) (bvmul y1 (_ bv536870912 32))) (bvmul y2 (_ bv134217728 32))) (bvmul y3 (_ bv67108864 32)))))
(let ((?x138000 (bvadd (bvadd (bvadd ?x120737 (bvmul y4 (_ bv4194304 32))) (bvmul y5 (_ bv2097152 32))) (bvmul y6 (_ bv1048576 32)))))
(let ((?x140063 (bvadd (bvadd (bvadd ?x138000 (bvmul y7 (_ bv131072 32))) (bvmul y8 (_ bv8192 32))) (bvmul y9 (_ bv4096 32)))))
(let ((?x158773 (bvadd (bvadd (bvadd ?x140063 (bvmul y10 (_ bv2048 32))) (bvmul y11 (_ bv512 32))) (bvmul y12 (_ bv128 32)))))
(let ((?x57284 (bvadd (bvadd (bvadd ?x158773 (bvmul y13 (_ bv32 32))) (bvmul y14 (_ bv16 32))) (bvmul y15 (_ bv8 32)))))
(let ((?x78580 (bvadd (bvadd (bvadd ?x57284 (bvmul y16 (_ bv4 32))) (bvmul y17 (_ bv2 32))) y18)))
(let ((?x35816 (concat x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18)))
(let (($x127289 (= ?x35816 ?x78580)))
(not $x127289))))))))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let (($x51102 (= leaf_0 ((_ extract 1 0) ((_ zero_extend 30) leaf_0)))))
(not $x51102)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(assert
 (let (($x120741 (= leaf_1 ((_ extract 1 0) ((_ zero_extend 30) leaf_1)))))
(not $x120741)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(assert
 (let ((?x63784 ((_ zero_extend 30) leaf_1)))
(let (($x9571 (bvult ?x63784 (_ bv4 32))))
(not $x9571))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 4))
(assert
 (let (($x42817 (= leaf_2 ((_ extract 3 0) ((_ zero_extend 28) leaf_2)))))
(not $x42817)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 4))
(assert
 (let ((?x11142 ((_ zero_extend 28) leaf_2)))
(let (($x57629 (bvult ?x11142 (_ bv16 32))))
(not $x57629))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let (($x59894 (= leaf_3 ((_ extract 0 0) ((_ zero_extend 31) leaf_3)))))
(not $x59894)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(assert
 (let ((?x108052 ((_ zero_extend 31) leaf_3)))
(let (($x64992 (bvult ?x108052 (_ bv2 32))))
(not $x64992))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(assert
 (let (($x43563 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x43563)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(assert
 (let (($x70386 (bvult (_ bv0 32) (_ bv8 32))))
(not $x70386)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 8
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let (($x84873 (= leaf_4 ((_ extract 3 0) ((_ zero_extend 28) leaf_4)))))
(not $x84873)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 8
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 4))
(assert
 (let ((?x66847 ((_ zero_extend 28) leaf_4)))
(let (($x75746 (bvult ?x66847 (_ bv16 32))))
(not $x75746))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 9
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 9
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 10
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(assert
 (let (($x28329 (= leaf_5 ((_ extract 0 0) ((_ zero_extend 31) leaf_5)))))
(not $x28329)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 10
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 1))
(assert
 (let ((?x99516 ((_ zero_extend 31) leaf_5)))
(let (($x156882 (bvult ?x99516 (_ bv2 32))))
(not $x156882))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 11
(push 1)
; benchmark generated from python API
(assert
 (let (($x32875 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x32875)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 11
(push 1)
; benchmark generated from python API
(assert
 (let (($x50949 (bvult (_ bv0 32) (_ bv4 32))))
(not $x50949)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 12
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 2))
(assert
 (let (($x59756 (= leaf_6 ((_ extract 1 0) ((_ zero_extend 30) leaf_6)))))
(not $x59756)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 12
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 2))
(assert
 (let ((?x158472 ((_ zero_extend 30) leaf_6)))
(let (($x149309 (bvult ?x158472 (_ bv4 32))))
(not $x149309))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 13
(push 1)
; benchmark generated from python API
(assert
 (let (($x32875 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x32875)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 13
(push 1)
; benchmark generated from python API
(assert
 (let (($x50949 (bvult (_ bv0 32) (_ bv4 32))))
(not $x50949)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 14
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(assert
 (let (($x89698 (= leaf_7 ((_ extract 0 0) ((_ zero_extend 31) leaf_7)))))
(not $x89698)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 14
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(assert
 (let ((?x150805 ((_ zero_extend 31) leaf_7)))
(let (($x101443 (bvult ?x150805 (_ bv2 32))))
(not $x101443))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 15
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 15
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 16
(push 1)
; benchmark generated from python API
(declare-fun leaf_8 () (_ BitVec 1))
(assert
 (let (($x57555 (= leaf_8 ((_ extract 0 0) ((_ zero_extend 31) leaf_8)))))
(not $x57555)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 16
(push 1)
; benchmark generated from python API
(declare-fun leaf_8 () (_ BitVec 1))
(assert
 (let ((?x138198 ((_ zero_extend 31) leaf_8)))
(let (($x147949 (bvult ?x138198 (_ bv2 32))))
(not $x147949))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 17
(push 1)
; benchmark generated from python API
(assert
 (let ((?x102115 ((_ extract 0 0) (_ bv0 32))))
(let (($x10427 (= (_ bv0 1) ?x102115)))
(not $x10427))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 17
(push 1)
; benchmark generated from python API
(assert
 (let (($x72125 (bvult (_ bv0 32) (_ bv2 32))))
(not $x72125)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) link 18
(push 1)
; benchmark generated from python API
(declare-fun leaf_9 () (_ BitVec 1))
(assert
 (let (($x73628 (= leaf_9 ((_ extract 0 0) ((_ zero_extend 31) leaf_9)))))
(not $x73628)))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) bound 18
(push 1)
; benchmark generated from python API
(declare-fun leaf_9 () (_ BitVec 1))
(assert
 (let ((?x53509 ((_ zero_extend 31) leaf_9)))
(let (($x12765 (bvult ?x53509 (_ bv2 32))))
(not $x12765))))
(check-sat)
(pop 1)
; lemma: node 38380 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_6 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 4))
(declare-fun leaf_4 () (_ BitVec 4))
(declare-fun leaf_1 () (_ BitVec 2))
(declare-fun leaf_9 () (_ BitVec 1))
(assert
 (let ((?x67323 (bvadd (bvadd ((_ zero_extend 31) leaf_9) (bvmul (_ bv134217728 32) ((_ zero_extend 30) leaf_1))) (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_4)))))
(let ((?x111879 (bvadd (bvadd ?x67323 (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_2))) (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_8)))))
(let ((?x8208 (bvadd (bvadd ?x111879 (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_5))) (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_6)))))
(let ((?x44110 (bvadd (bvadd ?x8208 (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_7))) (bvmul (_ bv1073741824 32) ((_ zero_extend 30) leaf_0)))))
(let ((?x53509 ((_ zero_extend 31) leaf_9)))
(let ((?x38819 (bvadd (bvadd (bvmul ((_ zero_extend 30) leaf_0) (_ bv1073741824 32)) (bvmul (_ bv0 32) (_ bv536870912 32))) (bvmul ((_ zero_extend 30) leaf_1) (_ bv134217728 32)))))
(let ((?x16629 (bvadd (bvadd ?x38819 (bvmul (_ bv0 32) (_ bv67108864 32))) (bvmul ((_ zero_extend 28) leaf_2) (_ bv4194304 32)))))
(let ((?x157704 (bvadd (bvadd ?x16629 (bvmul (_ bv0 32) (_ bv2097152 32))) (bvmul ((_ zero_extend 31) leaf_3) (_ bv1048576 32)))))
(let ((?x2691 (bvadd (bvadd ?x157704 (bvmul (_ bv0 32) (_ bv131072 32))) (bvmul ((_ zero_extend 28) leaf_4) (_ bv8192 32)))))
(let ((?x34127 (bvadd (bvadd ?x2691 (bvmul (_ bv0 32) (_ bv4096 32))) (bvmul ((_ zero_extend 31) leaf_5) (_ bv2048 32)))))
(let ((?x96471 (bvadd (bvadd ?x34127 (bvmul (_ bv0 32) (_ bv512 32))) (bvmul ((_ zero_extend 30) leaf_6) (_ bv128 32)))))
(let ((?x130929 (bvadd (bvadd ?x96471 (bvmul (_ bv0 32) (_ bv32 32))) (bvmul ((_ zero_extend 31) leaf_7) (_ bv16 32)))))
(let ((?x56309 (bvadd (bvadd ?x130929 (bvmul (_ bv0 32) (_ bv8 32))) (bvmul ((_ zero_extend 31) leaf_8) (_ bv4 32)))))
(let (($x50475 (= (bvadd (bvadd ?x56309 (bvmul (_ bv0 32) (_ bv2 32))) ?x53509) (bvadd ?x44110 (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_3))))))
(not $x50475))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 40207 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x125219 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x125219)))
(check-sat)
(pop 1)
; lemma: node 42972 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6617 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x6617)))
(check-sat)
(pop 1)
; lemma: node 44765 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x139044 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x139044)))
(check-sat)
(pop 1)
; lemma: node 45227 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x148815 ((_ zero_extend 56) leaf_0)))
(let ((?x67520 (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x88152 (bvadd (bvadd ?x67520 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x3055 (bvadd (bvadd (bvadd ?x88152 ?x148815) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x88523 (bvadd ?x3055 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let (($x108007 (= (and (distinct ?x88523 ?x88523) true) false)))
(not $x108007))))))))
(check-sat)
(pop 1)
; lemma: node 52264 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 31))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 4))
(declare-fun leaf_6 () (_ BitVec 4))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x150805 ((_ zero_extend 31) leaf_7)))
(let ((?x38687 (bvmul (_ bv2097152 32) ?x150805)))
(let ((?x32231 ((_ zero_extend 1) leaf_11)))
(let ((?x69272 (bvmul (_ bv2147483648 32) ((_ zero_extend 30) leaf_10))))
(let ((?x33267 (bvneg leaf_0)))
(let ((?x5769 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_12))))
(let ((?x24803 ((_ zero_extend 30) leaf_9)))
(let ((?x51071 (bvmul (_ bv268435456 32) ?x24803)))
(let ((?x81020 (bvadd (bvadd (bvmul (_ bv2 32) ((_ zero_extend 31) leaf_1)) ?x51071) (bvmul (_ bv16384 32) ((_ zero_extend 28) leaf_6)))))
(let ((?x67821 (bvadd (bvadd ?x81020 (bvmul (_ bv8388608 32) ((_ zero_extend 28) leaf_8))) (bvmul (_ bv8 32) ((_ zero_extend 31) leaf_2)))))
(let ((?x111670 (bvadd (bvadd ?x67821 (bvmul (_ bv4096 32) ((_ zero_extend 31) leaf_5))) (bvmul (_ bv256 32) ((_ zero_extend 30) leaf_4)))))
(let ((?x8508 (bvadd ?x111670 (bvmul (_ bv32 32) ((_ zero_extend 31) leaf_3)))))
(let ((?x140391 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x8508 ?x5769) ?x33267) ?x69272) ?x32231) ?x38687) (_ bv3768388061 32))))
(let (($x108432 (= (bvadd (_ bv3768388061 32) ?x33267 (bvadd (bvadd ?x8508 ?x69272) ?x38687) (bvadd ?x5769 ?x32231)) ?x140391)))
(not $x108432))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 60976 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
; lemma: node 62989 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 62990 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x90603 (bvnot leaf_0)))
(let (($x9008 (= ?x90603 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x9008))))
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
 (let ((?x14219 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x129095 (bvadd (bvadd (bvadd ?x14219 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x129109 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x79177 (= ?x129109 (bvadd ?x129095 y7))))
(not $x79177))))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x32937 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x32937)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x144457 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x144457)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x82650 ((_ zero_extend 56) leaf_1)))
(let (($x59813 (bvult ?x82650 (_ bv256 64))))
(not $x59813))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x87949 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x87949)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x102342 ((_ zero_extend 56) leaf_2)))
(let (($x78892 (bvult ?x102342 (_ bv256 64))))
(not $x78892))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x78891 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x78891)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x66514 ((_ zero_extend 56) leaf_3)))
(let (($x113444 (bvult ?x66514 (_ bv256 64))))
(not $x113444))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x159674 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x159674)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x5957 ((_ zero_extend 56) leaf_4)))
(let (($x70693 (bvult ?x5957 (_ bv256 64))))
(not $x70693))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x148228 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x148228)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x151912 ((_ zero_extend 56) leaf_5)))
(let (($x81422 (bvult ?x151912 (_ bv256 64))))
(not $x81422))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x5182 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x5182)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x156583 ((_ zero_extend 56) leaf_6)))
(let (($x120560 (bvult ?x156583 (_ bv256 64))))
(not $x120560))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x92683 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x92683)))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x52420 ((_ zero_extend 56) leaf_7)))
(let (($x155675 (bvult ?x52420 (_ bv256 64))))
(not $x155675))))
(check-sat)
(pop 1)
; lemma: node 66550 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x52420 ((_ zero_extend 56) leaf_7)))
(let ((?x107022 (bvadd (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x41530 (bvadd (bvadd ?x107022 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x79369 (bvadd (bvadd (bvadd ?x41530 ?x52420) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x54343 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x13598 (bvadd (bvadd ?x54343 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x111848 (bvadd (bvadd ?x13598 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x139966 (= (bvadd (bvadd ?x111848 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x52420) (bvadd ?x79369 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))))))
(not $x139966))))))))))
(check-sat)
(pop 1)
; lemma: node 67498 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
; lemma: node 69427 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x46928 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x46928)))
(check-sat)
(pop 1)
; lemma: node 69427 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x32937 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x32937)))
(check-sat)
(pop 1)
; lemma: node 69427 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x148815 ((_ zero_extend 56) leaf_0)))
(let (($x123473 (bvult ?x148815 (_ bv256 64))))
(not $x123473))))
(check-sat)
(pop 1)
; lemma: node 69427 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x148815 ((_ zero_extend 56) leaf_0)))
(let (($x134022 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x148815) ?x148815)))
(not $x134022))))
(check-sat)
(pop 1)
; lemma: node 69981 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
; lemma: node 70977 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 82539 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x9039 (bvnot leaf_0)))
(let (($x135877 (= ?x9039 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x135877))))
(check-sat)
(pop 1)
; lemma: node 84927 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 84980 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x33267 (bvneg leaf_0)))
(let ((?x76548 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x7032 (= ?x76548 ?x33267)))
(not $x7032)))))
(check-sat)
(pop 1)
; lemma: node 88600 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 4))
(assert
 (let ((?x90603 (bvnot leaf_0)))
(let (($x9008 (= ?x90603 (bvadd (bvneg leaf_0) (_ bv15 4)))))
(not $x9008))))
(check-sat)
(pop 1)
; lemma: node 90099 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x57595 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x57595)))
(check-sat)
(pop 1)
; lemma: node 101893 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x123416 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x123416)))
(check-sat)
(pop 1)
; lemma: node 112290 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x151573 (bvadd leaf_0 (_ bv8 64))))
(let ((?x108597 (bvadd (_ bv8 64) leaf_0)))
(let (($x105798 (= ?x108597 ?x151573)))
(not $x105798)))))
(check-sat)
(pop 1)
; lemma: node 116705 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15354 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x15354)))
(check-sat)
(pop 1)
; lemma: node 122579 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 4))
(declare-fun leaf_5 () (_ BitVec 4))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x24803 ((_ zero_extend 30) leaf_9)))
(let ((?x149673 (bvmul (_ bv2147483648 32) ?x24803)))
(let ((?x62300 ((_ zero_extend 30) leaf_8)))
(let ((?x57324 (bvmul (_ bv268435456 32) ?x62300)))
(let ((?x144476 (bvadd (bvadd (bvmul (_ bv1250683170 32) ((_ zero_extend 31) leaf_0)) ?x57324) (bvmul (_ bv2099527680 32) ((_ zero_extend 28) leaf_5)))))
(let ((?x57811 (bvadd (bvadd ?x144476 (bvmul (_ bv1216348160 32) ((_ zero_extend 28) leaf_7))) (bvmul (_ bv707765384 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x101283 (bvadd (bvadd ?x57811 (bvmul (_ bv1598623744 32) ((_ zero_extend 31) leaf_4))) (bvmul (_ bv1173655808 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x27095 (bvadd (bvadd (bvadd ?x101283 (bvmul (_ bv2831061536 32) ((_ zero_extend 31) leaf_2))) ?x149673) (bvmul (_ bv2451570688 32) ((_ zero_extend 31) leaf_6)))))
(let ((?x78137 (bvadd (bvadd ((_ zero_extend 31) leaf_0) (bvmul (_ bv134217728 32) ?x62300)) (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_5)))))
(let ((?x51275 (bvadd (bvadd ?x78137 (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_7))) (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x158369 (bvadd (bvadd ?x51275 (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_4))) (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x35443 (bvadd (bvadd ?x158369 (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv1073741824 32) ?x24803))))
(let ((?x889 (bvadd ?x35443 (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_6)))))
(let (($x9298 (= (bvmul (_ bv1250683170 32) ?x889) ?x27095)))
(not $x9298))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 132850 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x85655 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x122765 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x55075 (= ?x122765 ?x85655)))
(not $x55075)))))
(check-sat)
(pop 1)
; lemma: node 133158 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 137945 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
; lemma: node 140294 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x9039 (bvnot leaf_0)))
(let (($x135877 (= ?x9039 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x135877))))
(check-sat)
(pop 1)
; lemma: node 148236 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 151893 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
; lemma: node 152822 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 2))
(declare-fun leaf_4 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 4))
(declare-fun leaf_5 () (_ BitVec 4))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x24803 ((_ zero_extend 30) leaf_9)))
(let ((?x149673 (bvmul (_ bv2147483648 32) ?x24803)))
(let ((?x62300 ((_ zero_extend 30) leaf_8)))
(let ((?x57324 (bvmul (_ bv268435456 32) ?x62300)))
(let ((?x6356 (bvadd (bvadd (bvmul (_ bv2 32) ((_ zero_extend 31) leaf_0)) ?x57324) (bvmul (_ bv16384 32) ((_ zero_extend 28) leaf_5)))))
(let ((?x58967 (bvadd (bvadd ?x6356 (bvmul (_ bv8388608 32) ((_ zero_extend 28) leaf_7))) (bvmul (_ bv8 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x157014 (bvadd (bvadd ?x58967 (bvmul (_ bv4096 32) ((_ zero_extend 31) leaf_4))) (bvmul (_ bv256 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x3937 (bvadd (bvadd (bvadd ?x157014 (bvmul (_ bv32 32) ((_ zero_extend 31) leaf_2))) ?x149673) (bvmul (_ bv2097152 32) ((_ zero_extend 31) leaf_6)))))
(let ((?x78137 (bvadd (bvadd ((_ zero_extend 31) leaf_0) (bvmul (_ bv134217728 32) ?x62300)) (bvmul (_ bv8192 32) ((_ zero_extend 28) leaf_5)))))
(let ((?x51275 (bvadd (bvadd ?x78137 (bvmul (_ bv4194304 32) ((_ zero_extend 28) leaf_7))) (bvmul (_ bv4 32) ((_ zero_extend 31) leaf_1)))))
(let ((?x158369 (bvadd (bvadd ?x51275 (bvmul (_ bv2048 32) ((_ zero_extend 31) leaf_4))) (bvmul (_ bv128 32) ((_ zero_extend 30) leaf_3)))))
(let ((?x35443 (bvadd (bvadd ?x158369 (bvmul (_ bv16 32) ((_ zero_extend 31) leaf_2))) (bvmul (_ bv1073741824 32) ?x24803))))
(let ((?x889 (bvadd ?x35443 (bvmul (_ bv1048576 32) ((_ zero_extend 31) leaf_6)))))
(let (($x68007 (= (bvmul (_ bv2 32) ?x889) ?x3937)))
(not $x68007))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 152946 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x57384 (bvnot leaf_0)))
(let (($x90023 (= ?x57384 (bvadd leaf_0 (_ bv1 1)))))
(not $x90023))))
(check-sat)
(pop 1)
; lemma: node 159074 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x57527 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x57527)))
(check-sat)
(pop 1)
; lemma: node 160033 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 31))
(declare-fun leaf_10 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 4))
(declare-fun leaf_6 () (_ BitVec 4))
(declare-fun leaf_9 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x150805 ((_ zero_extend 31) leaf_7)))
(let ((?x138252 (bvmul (_ bv2451570688 32) ?x150805)))
(let ((?x32231 ((_ zero_extend 1) leaf_11)))
(let ((?x69874 (bvmul (_ bv625341585 32) ?x32231)))
(let ((?x69272 (bvmul (_ bv2147483648 32) ((_ zero_extend 30) leaf_10))))
(let ((?x112505 (bvmul (_ bv3669625711 32) leaf_0)))
(let ((?x5769 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_12))))
(let ((?x24803 ((_ zero_extend 30) leaf_9)))
(let ((?x51071 (bvmul (_ bv268435456 32) ?x24803)))
(let ((?x9840 (bvadd (bvadd (bvmul (_ bv1250683170 32) ((_ zero_extend 31) leaf_1)) ?x51071) (bvmul (_ bv2099527680 32) ((_ zero_extend 28) leaf_6)))))
(let ((?x59051 (bvadd (bvadd ?x9840 (bvmul (_ bv1216348160 32) ((_ zero_extend 28) leaf_8))) (bvmul (_ bv707765384 32) ((_ zero_extend 31) leaf_2)))))
(let ((?x10294 (bvadd (bvadd ?x59051 (bvmul (_ bv1598623744 32) ((_ zero_extend 31) leaf_5))) (bvmul (_ bv1173655808 32) ((_ zero_extend 30) leaf_4)))))
(let ((?x121121 (bvadd ?x10294 (bvmul (_ bv2831061536 32) ((_ zero_extend 31) leaf_3)))))
(let ((?x18492 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x121121 ?x5769) ?x112505) ?x69272) ?x69874) ?x138252) (_ bv312452053 32))))
(let (($x49701 (= (bvadd (_ bv312452053 32) ?x112505 (bvadd (bvadd ?x121121 ?x69272) ?x138252) (bvadd ?x5769 ?x69874)) ?x18492)))
(not $x49701)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 160635 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43360 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43360)))
(check-sat)
(pop 1)
