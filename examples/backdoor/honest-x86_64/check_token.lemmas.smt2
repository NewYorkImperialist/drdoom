; drdoom normalisation lemmas for the certificate of original check_token vs recovered check_token (x86_64)
; 71 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 808
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x27996 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x27996)))
(check-sat)
(pop 1)
; lemma: mask of leaf 23132
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x27996 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x27996)))
(check-sat)
(pop 1)
; lemma: mask of leaf 35637
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 64))
(assert
 (let (($x28632 (= leaf_2 (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_1)) ((_ zero_extend 32) leaf_0)))))
(let (($x31127 (= (bvand (ite $x28632 (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x31127))))
(check-sat)
(pop 1)
; lemma: node 386 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 423 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x6963 (bvnot leaf_0)))
(let (($x42722 (= ?x6963 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x42722))))
(check-sat)
(pop 1)
; lemma: node 524 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x28422 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x28422)))
(check-sat)
(pop 1)
; lemma: node 652 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x6963 (bvnot leaf_0)))
(let (($x42722 (= ?x6963 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x42722))))
(check-sat)
(pop 1)
; lemma: node 758 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(declare-fun leaf_1 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_8 () (_ BitVec 1))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_9 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_21 () (_ BitVec 1))
(declare-fun leaf_28 () (_ BitVec 1))
(declare-fun leaf_30 () (_ BitVec 2))
(declare-fun leaf_31 () (_ BitVec 2))
(declare-fun leaf_29 () (_ BitVec 1))
(declare-fun leaf_26 () (_ BitVec 3))
(declare-fun leaf_27 () (_ BitVec 2))
(declare-fun leaf_22 () (_ BitVec 1))
(declare-fun leaf_23 () (_ BitVec 3))
(declare-fun leaf_25 () (_ BitVec 4))
(declare-fun leaf_24 () (_ BitVec 2))
(declare-fun leaf_20 () (_ BitVec 2))
(declare-fun leaf_19 () (_ BitVec 1))
(declare-fun leaf_17 () (_ BitVec 1))
(declare-fun leaf_18 () (_ BitVec 4))
(declare-fun leaf_15 () (_ BitVec 1))
(declare-fun leaf_16 () (_ BitVec 3))
(declare-fun leaf_14 () (_ BitVec 3))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 1))
(declare-fun leaf_12 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_4 () (_ BitVec 4))
(declare-fun leaf_2 () (_ BitVec 2))
(assert
 (let ((?x24262 (bvadd (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_29)) (bvneg ((_ zero_extend 3) leaf_31)))))
(let ((?x13945 ((_ zero_extend 7) (bvadd (bvadd ?x24262 (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_30))) (_ bv19 5)))))
(let ((?x32000 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_27)) (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_26)))))
(let ((?x2124 (bvadd (bvadd (bvadd ?x32000 ?x13945) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_28))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_9)))))
(let ((?x22940 (bvadd (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_24)) (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_25)))))
(let ((?x28042 (bvadd (bvadd ?x22940 (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_23))) (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_22)))))
(let ((?x21698 (bvadd (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_19)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_20)))))
(let ((?x8383 (bvadd ?x21698 ((_ zero_extend 5) (bvadd (bvadd ?x28042 ((_ zero_extend 10) (bvadd ?x2124 (_ bv2240 12)))) (_ bv2293760 22))))))
(let ((?x14266 (bvadd (bvadd ?x8383 (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_21))) (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_3)))))
(let ((?x352 (bvadd (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_18)) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_17)))))
(let ((?x2593 (bvadd (bvmul (_ bv4294967296 36) ((_ zero_extend 33) leaf_16)) (bvmul (_ bv34359738368 36) ((_ zero_extend 35) leaf_15)))))
(let ((?x2094 (bvadd ?x2593 ((_ zero_extend 4) (bvadd (bvadd ?x352 ((_ zero_extend 5) (bvadd ?x14266 (_ bv92274688 27)))) (_ bv2147483648 32))))))
(let ((?x3921 (bvadd (bvmul (_ bv549755813888 40) ((_ zero_extend 39) leaf_13)) (bvmul (_ bv68719476736 40) ((_ zero_extend 37) leaf_14)))))
(let ((?x415 (bvadd (bvmul (_ bv1099511627776 42) ((_ zero_extend 41) leaf_12)) (bvmul (_ bv2199023255552 42) ((_ zero_extend 41) leaf_11)))))
(let ((?x31503 (bvadd ?x415 ((_ zero_extend 2) (bvadd (bvadd ?x3921 ((_ zero_extend 4) (bvadd ?x2094 (_ bv34359738368 36)))) (_ bv549755813888 40))))))
(let ((?x17990 (bvadd ((_ zero_extend 2) (bvadd ?x31503 (_ bv2199023255552 42))) (bvmul (_ bv4398046511104 44) ((_ zero_extend 43) leaf_10)))))
(let ((?x11845 ((_ zero_extend 15) (bvadd (bvadd ?x17990 (bvmul (_ bv8796093022208 44) ((_ zero_extend 43) leaf_9))) (_ bv8796093022208 44)))))
(let ((?x16992 (bvadd (bvmul (_ bv18014398509481984 59) ((_ zero_extend 55) leaf_4)) (bvmul (_ bv576179277326712832 59) ((_ zero_extend 53) leaf_5)))))
(let ((?x9764 (bvadd (bvadd (bvadd ?x16992 ?x11845) (bvmul (_ bv288230376151711744 59) ((_ zero_extend 58) leaf_3))) (bvmul (_ bv17592186044416 59) ((_ zero_extend 58) leaf_8)))))
(let ((?x43047 (bvadd (bvadd ?x9764 (bvmul (_ bv140737488355328 59) ((_ zero_extend 58) leaf_6))) (bvmul (_ bv576425567931334656 59) ((_ zero_extend 57) leaf_7)))))
(let ((?x17117 (bvadd (bvmul (_ bv576460752303423488 62) ((_ zero_extend 60) leaf_2)) ((_ zero_extend 3) (bvadd ?x43047 (_ bv306068852800749568 59))))))
(let ((?x43040 ((_ zero_extend 2) (bvadd (bvadd ?x17117 (bvmul (_ bv2305843009213693952 62) ((_ zero_extend 61) leaf_1))) (_ bv2305843009213693952 62)))))
(let ((?x2710 (bvadd leaf_9 (_ bv1 1))))
(let ((?x16148 (bvadd leaf_3 (_ bv1 1))))
(let ((?x6940 (concat leaf_0 (bvadd leaf_1 (_ bv1 1)) leaf_2 ?x16148 leaf_4 (bvadd (bvneg leaf_5) (_ bv63 6)) leaf_6 (bvadd (bvneg leaf_7) (_ bv3 2)) leaf_8 ?x2710 leaf_10 (bvadd leaf_11 (_ bv1 1)) leaf_12 (bvadd leaf_13 (_ bv1 1)) leaf_14 (bvadd leaf_15 (_ bv1 1)) leaf_16 (bvadd leaf_17 (_ bv1 1)) leaf_18 ?x16148 leaf_19 (bvadd (bvneg leaf_20) (_ bv3 2)) leaf_21 (bvadd leaf_22 (_ bv1 1)) leaf_23 (bvadd (bvneg leaf_24) (_ bv3 2)) leaf_25 ?x2710 leaf_26 (bvadd (bvneg leaf_27) (_ bv3 2)) leaf_28 (bvadd leaf_29 (_ bv1 1)) leaf_30 (bvadd (bvneg leaf_31) (_ bv3 2)))))
(let (($x16352 (= ?x6940 (bvadd ?x43040 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_0))))))
(not $x16352))))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 900 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15326 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x15326)))
(check-sat)
(pop 1)
; lemma: node 1542 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 2))
(declare-fun leaf_0 () (_ BitVec 62))
(assert
 (let ((?x30210 (bvmul (_ bv4611686018427387904 64) ((_ zero_extend 62) leaf_1))))
(let (($x20804 (= (bvmul (_ bv11400714819323198485 64) (bvadd ((_ zero_extend 2) leaf_0) ?x30210)) (bvadd (bvmul (_ bv11400714819323198485 64) ((_ zero_extend 2) leaf_0)) ?x30210))))
(not $x20804))))
(check-sat)
(pop 1)
; lemma: node 2678 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 27))
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(assert
 (let ((?x35104 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_2))))
(let ((?x14825 (bvadd (bvadd (bvmul (_ bv2818572288 32) ((_ zero_extend 28) leaf_1)) ?x35104) (bvmul (_ bv2135587861 32) ((_ zero_extend 5) leaf_0)))))
(let ((?x14270 ((_ zero_extend 5) leaf_0)))
(let ((?x16779 (bvadd (bvadd (bvadd (bvmul (_ bv134217728 32) ((_ zero_extend 28) leaf_1)) ?x35104) ?x14270) (_ bv2147483648 32))))
(let (($x23818 (= (bvmul (_ bv2135587861 32) ?x16779) (bvadd ?x14825 (_ bv2147483648 32)))))
(not $x23818)))))))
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
 (let ((?x10725 (concat x0 x1)))
(let (($x10421 (= ?x10725 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x10421))))
(check-sat)
(pop 1)
; lemma: node 3007 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x37154 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x37154)))
(check-sat)
(pop 1)
; lemma: node 3007 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x5379 (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
(not $x5379)))
(check-sat)
(pop 1)
; lemma: node 3007 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x13960 ((_ zero_extend 32) leaf_1)))
(let (($x7054 (bvult ?x13960 (_ bv4294967296 64))))
(not $x7054))))
(check-sat)
(pop 1)
; lemma: node 3007 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x29644 (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) (_ bv4294967296 64)) ((_ zero_extend 32) leaf_1)) (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 32) leaf_0)) ((_ zero_extend 32) leaf_1)))))
(not $x29644)))
(check-sat)
(pop 1)
; lemma: node 5073 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 7622 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
; lemma: node 9592 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x38643 (bvnot leaf_0)))
(let (($x21405 (= ?x38643 (bvadd (bvneg leaf_0) (_ bv63 6)))))
(not $x21405))))
(check-sat)
(pop 1)
; lemma: node 10591 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x6963 (bvnot leaf_0)))
(let (($x42722 (= ?x6963 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x42722))))
(check-sat)
(pop 1)
; lemma: node 12095 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 13389 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x6963 (bvnot leaf_0)))
(let (($x42722 (= ?x6963 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x42722))))
(check-sat)
(pop 1)
; lemma: node 14256 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x24029 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x24029)))
(check-sat)
(pop 1)
; lemma: node 15601 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 16137 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 2))
(assert
 (let ((?x6963 (bvnot leaf_0)))
(let (($x42722 (= ?x6963 (bvadd (bvneg leaf_0) (_ bv3 2)))))
(not $x42722))))
(check-sat)
(pop 1)
; lemma: node 18425 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 18877 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 19648 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 21725 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
; lemma: node 23538 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x4710 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x3617 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x18456 (= ?x3617 ?x4710)))
(not $x18456)))))
(check-sat)
(pop 1)
; lemma: node 23957 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 24509 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x39600 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x39600)))
(check-sat)
(pop 1)
; lemma: node 26863 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x30420 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x30420)))
(check-sat)
(pop 1)
; lemma: node 31261 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x10828 (bvnot leaf_0)))
(let (($x11709 (= ?x10828 ?x19199)))
(not $x11709)))))
(check-sat)
(pop 1)
; lemma: node 31737 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7751 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv58 64)) (bvadd leaf_0 (_ bv3211322 64)))))
(not $x7751)))
(check-sat)
(pop 1)
; lemma: node 32660 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x33828 ((_ zero_extend 56) leaf_0)))
(let ((?x1329 (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3246 (bvadd (bvadd (bvadd ?x1329 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) ?x33828) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x16016 (bvadd (bvadd ?x3246 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x38076 (bvadd ?x16016 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let (($x3449 (= (and (distinct ?x38076 ?x38076) true) false)))
(not $x3449))))))))
(check-sat)
(pop 1)
; lemma: node 32670 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x36595 (= (and (distinct ((_ zero_extend 56) leaf_0) ((_ zero_extend 56) leaf_0)) true) false)))
(not $x36595)))
(check-sat)
(pop 1)
; lemma: node 32680 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
; lemma: node 32699 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
; lemma: node 32715 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42073 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x42073)))
(check-sat)
(pop 1)
; lemma: node 35061 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
; lemma: node 36517 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14824 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x14824)))
(check-sat)
(pop 1)
; lemma: node 38111 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 1))
(declare-fun leaf_5 () (_ BitVec 1))
(declare-fun leaf_10 () (_ BitVec 1))
(declare-fun leaf_13 () (_ BitVec 1))
(declare-fun leaf_15 () (_ BitVec 2))
(declare-fun leaf_16 () (_ BitVec 2))
(declare-fun leaf_14 () (_ BitVec 1))
(declare-fun leaf_11 () (_ BitVec 3))
(declare-fun leaf_12 () (_ BitVec 2))
(declare-fun leaf_6 () (_ BitVec 1))
(declare-fun leaf_7 () (_ BitVec 3))
(declare-fun leaf_9 () (_ BitVec 4))
(declare-fun leaf_8 () (_ BitVec 2))
(declare-fun leaf_4 () (_ BitVec 2))
(declare-fun leaf_3 () (_ BitVec 1))
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 4))
(assert
 (let ((?x25872 (bvadd (bvmul (_ bv16 5) ((_ zero_extend 4) leaf_14)) (bvneg ((_ zero_extend 3) leaf_16)))))
(let ((?x17358 ((_ zero_extend 7) (bvadd (bvadd ?x25872 (bvmul (_ bv4 5) ((_ zero_extend 3) leaf_15))) (_ bv19 5)))))
(let ((?x34083 (bvadd (bvmul (_ bv4032 12) ((_ zero_extend 10) leaf_12)) (bvmul (_ bv256 12) ((_ zero_extend 9) leaf_11)))))
(let ((?x32291 (bvadd (bvadd (bvadd ?x34083 ?x17358) (bvmul (_ bv32 12) ((_ zero_extend 11) leaf_13))) (bvmul (_ bv2048 12) ((_ zero_extend 11) leaf_10)))))
(let ((?x7315 (bvadd (bvmul (_ bv4128768 22) ((_ zero_extend 20) leaf_8)) (bvmul (_ bv4096 22) ((_ zero_extend 18) leaf_9)))))
(let ((?x17388 (bvadd (bvadd ?x7315 (bvmul (_ bv262144 22) ((_ zero_extend 19) leaf_7))) (bvmul (_ bv2097152 22) ((_ zero_extend 21) leaf_6)))))
(let ((?x16033 (bvadd (bvmul (_ bv33554432 27) ((_ zero_extend 26) leaf_3)) (bvmul (_ bv125829120 27) ((_ zero_extend 25) leaf_4)))))
(let ((?x31276 (bvadd ?x16033 ((_ zero_extend 5) (bvadd (bvadd ?x17388 ((_ zero_extend 10) (bvadd ?x32291 (_ bv2240 12)))) (_ bv2293760 22))))))
(let ((?x33275 (bvadd (bvadd ?x31276 (bvmul (_ bv4194304 27) ((_ zero_extend 26) leaf_5))) (bvmul (_ bv67108864 27) ((_ zero_extend 26) leaf_2)))))
(let ((?x20806 ((_ zero_extend 28) leaf_1)))
(let ((?x13940 (bvmul (_ bv134217728 32) ?x20806)))
(let ((?x12483 (bvadd (bvadd ?x13940 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0))) ((_ zero_extend 5) (bvadd ?x33275 (_ bv92274688 27))))))
(let ((?x19199 (bvadd leaf_0 (_ bv1 1))))
(let ((?x33648 (concat ?x19199 leaf_1 (bvadd leaf_2 (_ bv1 1)) leaf_3 (bvadd (bvneg leaf_4) (_ bv3 2)) leaf_5 (bvadd leaf_6 (_ bv1 1)) leaf_7 (bvadd (bvneg leaf_8) (_ bv3 2)) leaf_9 (bvadd leaf_10 (_ bv1 1)) leaf_11 (bvadd (bvneg leaf_12) (_ bv3 2)) leaf_13 (bvadd leaf_14 (_ bv1 1)) leaf_15 (bvadd (bvneg leaf_16) (_ bv3 2)))))
(let (($x3946 (= ?x33648 (bvadd ?x12483 (_ bv2147483648 32)))))
(not $x3946)))))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x22117 (concat x0 x1)))
(let (($x14807 (= ?x22117 (bvadd (bvmul y0 (_ bv256 64)) y1))))
(not $x14807))))
(check-sat)
(pop 1)
; lemma: node 38263 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x4617 (= (_ bv0 56) ((_ extract 55 0) (_ bv0 64)))))
(not $x4617)))
(check-sat)
(pop 1)
; lemma: node 38263 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x10437 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x10437)))
(check-sat)
(pop 1)
; lemma: node 38263 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x33828 ((_ zero_extend 56) leaf_0)))
(let (($x9494 (bvult ?x33828 (_ bv256 64))))
(not $x9494))))
(check-sat)
(pop 1)
; lemma: node 38263 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x33828 ((_ zero_extend 56) leaf_0)))
(let (($x7835 (= (bvadd (bvmul (_ bv0 64) (_ bv256 64)) ?x33828) ?x33828)))
(not $x7835))))
(check-sat)
(pop 1)
; lemma: node 39605 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7841 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x7841)))
(check-sat)
(pop 1)
; lemma: node 39730 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x725 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x725)))
(check-sat)
(pop 1)
; lemma: node 39743 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x725 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x725)))
(check-sat)
(pop 1)
; lemma: node 40212 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x31369 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x31369)))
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
 (let ((?x26599 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x18495 (bvadd (bvadd (bvadd ?x26599 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x18428 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x10257 (= ?x18428 (bvadd ?x18495 y7))))
(not $x10257))))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x10437 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x10437)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x13521 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x13521)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x33432 ((_ zero_extend 56) leaf_1)))
(let (($x30179 (bvult ?x33432 (_ bv256 64))))
(not $x30179))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x3120 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x3120)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x32538 ((_ zero_extend 56) leaf_2)))
(let (($x105 (bvult ?x32538 (_ bv256 64))))
(not $x105))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x11057 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x11057)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x17002 ((_ zero_extend 56) leaf_3)))
(let (($x10187 (bvult ?x17002 (_ bv256 64))))
(not $x10187))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x2334 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x2334)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x43624 ((_ zero_extend 56) leaf_4)))
(let (($x36019 (bvult ?x43624 (_ bv256 64))))
(not $x36019))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x809 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x809)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x35651 ((_ zero_extend 56) leaf_5)))
(let (($x29597 (bvult ?x35651 (_ bv256 64))))
(not $x29597))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x873 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x873)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x6310 ((_ zero_extend 56) leaf_6)))
(let (($x13048 (bvult ?x6310 (_ bv256 64))))
(not $x13048))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x581 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x581)))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x8654 ((_ zero_extend 56) leaf_7)))
(let (($x20513 (bvult ?x8654 (_ bv256 64))))
(not $x20513))))
(check-sat)
(pop 1)
; lemma: node 42178 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x8654 ((_ zero_extend 56) leaf_7)))
(let ((?x5619 (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x16405 (bvadd (bvadd (bvadd ?x5619 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) ?x8654) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x5859 (bvadd (bvadd ?x16405 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x44517 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x145 (bvadd (bvadd ?x44517 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x6100 (bvadd (bvadd ?x145 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x4273 (= (bvadd (bvadd ?x6100 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x8654) (bvadd ?x5859 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))))))
(not $x4273))))))))))
(check-sat)
(pop 1)
; lemma: node 44375 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6387 (bvadd leaf_0 (_ bv8 64))))
(let ((?x5925 (bvadd (_ bv8 64) leaf_0)))
(let (($x560 (= ?x5925 ?x6387)))
(not $x560)))))
(check-sat)
(pop 1)
; lemma: node 44680 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x43819 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x43819)))
(check-sat)
(pop 1)
