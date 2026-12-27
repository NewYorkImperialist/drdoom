; drdoom normalisation lemmas for the certificate of original add32 vs recovered add32 (x86_64)
; 52 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e5d8845962c41aa6b41c798e9230fa7a427c92e527c6f5d3006c4322f5b3fb18
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 33592
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x105730 (= (bvand (bvand leaf_0 (_ bv7 64)) (_ bv18446744073709551608 64)) (_ bv0 64))))
(not $x105730)))
(check-sat)
(pop 1)
; lemma: mask of leaf 150603
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x130015 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x130015)))
(check-sat)
(pop 1)
; lemma: node 3607 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x53352 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x53352)))
(check-sat)
(pop 1)
; lemma: node 7147 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 8043 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 32))
(assert
 (let ((?x130203 (bvmul (_ bv216172782113783808 58) ((_ zero_extend 57) leaf_0))))
(let ((?x123366 (bvmul (_ bv13194139533312 44) ((_ zero_extend 43) leaf_0))))
(let ((?x114508 (bvmul (_ bv12884901888 34) ((_ zero_extend 33) leaf_0))))
(let ((?x150934 (bvmul (_ bv51539607552 36) ((_ zero_extend 35) leaf_0))))
(let ((?x155785 (bvadd ?x150934 ((_ zero_extend 2) (bvadd ?x114508 ((_ zero_extend 2) (bvadd leaf_2 leaf_1)))))))
(let ((?x113506 (bvmul (_ bv206158430208 38) ((_ zero_extend 37) leaf_0))))
(let ((?x7997 (bvmul (_ bv824633720832 40) ((_ zero_extend 39) leaf_0))))
(let ((?x114688 (bvmul (_ bv3298534883328 42) ((_ zero_extend 41) leaf_0))))
(let ((?x52034 (bvadd ?x114688 ((_ zero_extend 2) (bvadd ?x7997 ((_ zero_extend 2) (bvadd ?x113506 ((_ zero_extend 2) ?x155785))))))))
(let ((?x128528 (bvmul (_ bv52776558133248 46) ((_ zero_extend 45) leaf_0))))
(let ((?x139763 (bvmul (_ bv211106232532992 48) ((_ zero_extend 47) leaf_0))))
(let ((?x157267 (bvadd ?x139763 ((_ zero_extend 2) (bvadd ?x128528 ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x52034) ?x123366)))))))
(let ((?x104419 (bvmul (_ bv844424930131968 50) ((_ zero_extend 49) leaf_0))))
(let ((?x114119 (bvmul (_ bv3377699720527872 52) ((_ zero_extend 51) leaf_0))))
(let ((?x119636 (bvmul (_ bv13510798882111488 54) ((_ zero_extend 53) leaf_0))))
(let ((?x65738 (bvadd ?x119636 ((_ zero_extend 2) (bvadd ?x114119 ((_ zero_extend 2) (bvadd ?x104419 ((_ zero_extend 2) ?x157267))))))))
(let ((?x127167 (bvmul (_ bv54043195528445952 56) ((_ zero_extend 55) leaf_0))))
(let ((?x28722 (bvmul (_ bv864691128455135232 60) ((_ zero_extend 59) leaf_0))))
(let ((?x140471 (bvadd ?x28722 ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ?x127167 ((_ zero_extend 2) ?x65738))) ?x130203)))))
(let ((?x128076 (bvmul (_ bv3458764513820540928 62) ((_ zero_extend 61) leaf_0))))
(let ((?x91342 (bvmul (_ bv13835058055282163712 64) ((_ zero_extend 63) leaf_0))))
(let ((?x110752 (bvadd leaf_2 leaf_1)))
(let ((?x116522 (concat leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 ?x110752)))
(let (($x131705 (= ?x116522 (bvadd ?x91342 ((_ zero_extend 2) (bvadd ?x128076 ((_ zero_extend 2) ?x140471)))))))
(not $x131705))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 11964 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x84190 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x84190)))
(check-sat)
(pop 1)
; lemma: node 13931 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x4999 (bvadd leaf_0 (_ bv8 64))))
(let ((?x104478 (bvadd (_ bv8 64) leaf_0)))
(let (($x145715 (= ?x104478 ?x4999)))
(not $x145715)))))
(check-sat)
(pop 1)
; lemma: node 25229 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 33834 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x93799 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x93799)))
(check-sat)
(pop 1)
; lemma: node 38883 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 46279 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x143930 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv6 64)) (bvadd leaf_0 (_ bv3211270 64)))))
(not $x143930)))
(check-sat)
(pop 1)
; lemma: node 48997 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x76485 (= (bvnot (bvadd (bvmul (_ bv4294967294 32) leaf_0) (_ bv4294967294 32))) (bvadd (bvmul (_ bv2 32) leaf_0) (_ bv1 32)))))
(not $x76485)))
(check-sat)
(pop 1)
; lemma: node 50198 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x56466 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x8193 (bvnot leaf_0)))
(let (($x135793 (= ?x8193 ?x56466)))
(not $x135793)))))
(check-sat)
(pop 1)
; lemma: node 57636 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x57760 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x57760)))
(check-sat)
(pop 1)
; lemma: node 65205 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x74753 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x74753)))
(check-sat)
(pop 1)
; lemma: node 68841 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x34316 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x109063 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x11806 (= ?x109063 ?x34316)))
(not $x11806)))))
(check-sat)
(pop 1)
; lemma: node 69020 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x92278 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92278)))
(check-sat)
(pop 1)
; lemma: node 69041 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x56466 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x8193 (bvnot leaf_0)))
(let (($x135793 (= ?x8193 ?x56466)))
(not $x135793)))))
(check-sat)
(pop 1)
; lemma: node 80471 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 80740 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x24620 (bvmul (_ bv4294967294 32) leaf_0)))
(let ((?x66570 (bvadd ?x24620 (_ bv4294967294 32))))
(let (($x56540 (= (bvmul (_ bv2 32) (bvadd (bvneg leaf_0) (_ bv4294967295 32))) ?x66570)))
(not $x56540)))))
(check-sat)
(pop 1)
; lemma: node 82987 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x113594 (= (bvadd leaf_0 leaf_1) (bvadd leaf_1 leaf_0))))
(not $x113594)))
(check-sat)
(pop 1)
; lemma: node 83079 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x115858 ((_ zero_extend 56) leaf_0)))
(let ((?x111152 (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x84364 (bvadd (bvadd ?x111152 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x7778 (bvadd (bvadd ?x84364 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x44184 (bvadd (bvadd ?x7778 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) ?x115858)))
(let (($x93373 (= (and (distinct ?x44184 ?x44184) true) false)))
(not $x93373))))))))
(check-sat)
(pop 1)
; lemma: node 90016 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23763 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x23763)))
(check-sat)
(pop 1)
; lemma: node 93945 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x56466 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x8193 (bvnot leaf_0)))
(let (($x135793 (= ?x8193 ?x56466)))
(not $x135793)))))
(check-sat)
(pop 1)
; lemma: node 97987 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x56466 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x8193 (bvnot leaf_0)))
(let (($x135793 (= ?x8193 ?x56466)))
(not $x135793)))))
(check-sat)
(pop 1)
; lemma: node 100180 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x56466 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x8193 (bvnot leaf_0)))
(let (($x135793 (= ?x8193 ?x56466)))
(not $x135793)))))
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
 (let ((?x144470 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x76167 (bvadd (bvadd (bvadd ?x144470 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x121941 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x135740 (= ?x121941 (bvadd ?x76167 y7))))
(not $x135740))))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x115864 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x115864)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x74384 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x74384)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x58444 ((_ zero_extend 56) leaf_1)))
(let (($x86965 (bvult ?x58444 (_ bv256 64))))
(not $x86965))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x17218 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x17218)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x100974 ((_ zero_extend 56) leaf_2)))
(let (($x58895 (bvult ?x100974 (_ bv256 64))))
(not $x58895))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x127527 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x127527)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x39749 ((_ zero_extend 56) leaf_3)))
(let (($x1072 (bvult ?x39749 (_ bv256 64))))
(not $x1072))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x151318 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x151318)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x37753 ((_ zero_extend 56) leaf_4)))
(let (($x99779 (bvult ?x37753 (_ bv256 64))))
(not $x99779))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x74939 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x74939)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x110816 ((_ zero_extend 56) leaf_5)))
(let (($x33699 (bvult ?x110816 (_ bv256 64))))
(not $x33699))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x155817 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x155817)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x150351 ((_ zero_extend 56) leaf_6)))
(let (($x95679 (bvult ?x150351 (_ bv256 64))))
(not $x95679))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x3842 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x3842)))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x31950 ((_ zero_extend 56) leaf_7)))
(let (($x30843 (bvult ?x31950 (_ bv256 64))))
(not $x30843))))
(check-sat)
(pop 1)
; lemma: node 101564 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x31950 ((_ zero_extend 56) leaf_7)))
(let ((?x100601 (bvadd (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x117417 (bvadd (bvadd ?x100601 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x42810 (bvadd (bvadd ?x117417 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x16835 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x60859 (bvadd (bvadd ?x16835 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x121456 (bvadd (bvadd ?x60859 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x31087 (= (bvadd (bvadd ?x121456 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x31950) (bvadd (bvadd ?x42810 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) ?x31950))))
(not $x31087))))))))))
(check-sat)
(pop 1)
; lemma: node 105646 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 109863 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x80821 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x80821)))
(check-sat)
(pop 1)
; lemma: node 112411 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x91342 (bvmul (_ bv13835058055282163712 64) ((_ zero_extend 63) leaf_0))))
(let ((?x130203 (bvmul (_ bv216172782113783808 58) ((_ zero_extend 57) leaf_0))))
(let ((?x119636 (bvmul (_ bv13510798882111488 54) ((_ zero_extend 53) leaf_0))))
(let ((?x114119 (bvmul (_ bv3377699720527872 52) ((_ zero_extend 51) leaf_0))))
(let ((?x114688 (bvmul (_ bv3298534883328 42) ((_ zero_extend 41) leaf_0))))
(let ((?x114508 (bvmul (_ bv12884901888 34) ((_ zero_extend 33) leaf_0))))
(let ((?x41892 (bvadd ?x114508 ((_ zero_extend 2) (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_1) leaf_2) (_ bv4294967294 32))))))
(let ((?x150934 (bvmul (_ bv51539607552 36) ((_ zero_extend 35) leaf_0))))
(let ((?x113506 (bvmul (_ bv206158430208 38) ((_ zero_extend 37) leaf_0))))
(let ((?x7997 (bvmul (_ bv824633720832 40) ((_ zero_extend 39) leaf_0))))
(let ((?x36987 (bvadd ?x7997 ((_ zero_extend 2) (bvadd ?x113506 ((_ zero_extend 2) (bvadd ?x150934 ((_ zero_extend 2) ?x41892))))))))
(let ((?x123366 (bvmul (_ bv13194139533312 44) ((_ zero_extend 43) leaf_0))))
(let ((?x128528 (bvmul (_ bv52776558133248 46) ((_ zero_extend 45) leaf_0))))
(let ((?x19835 (bvadd ?x128528 ((_ zero_extend 2) (bvadd ?x123366 ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x36987) ?x114688)))))))
(let ((?x139763 (bvmul (_ bv211106232532992 48) ((_ zero_extend 47) leaf_0))))
(let ((?x104419 (bvmul (_ bv844424930131968 50) ((_ zero_extend 49) leaf_0))))
(let ((?x123387 (bvadd ((_ zero_extend 2) (bvadd ?x104419 ((_ zero_extend 2) (bvadd ?x139763 ((_ zero_extend 2) ?x19835))))) ?x114119)))
(let ((?x127167 (bvmul (_ bv54043195528445952 56) ((_ zero_extend 55) leaf_0))))
(let ((?x85627 (bvadd ((_ zero_extend 2) (bvadd ?x127167 ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x123387) ?x119636)))) ?x130203)))
(let ((?x28722 (bvmul (_ bv864691128455135232 60) ((_ zero_extend 59) leaf_0))))
(let ((?x128076 (bvmul (_ bv3458764513820540928 62) ((_ zero_extend 61) leaf_0))))
(let ((?x85024 (bvadd ((_ zero_extend 2) (bvadd ?x128076 ((_ zero_extend 2) (bvadd ?x28722 ((_ zero_extend 2) ?x85627))))) ?x91342)))
(let ((?x67326 (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_1) leaf_2) (_ bv4294967294 32))))
(let ((?x150692 (concat leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 ?x67326)))
(let (($x108944 (= ?x150692 ?x85024)))
(not $x108944)))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 113591 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x24620 (bvmul (_ bv4294967294 32) leaf_0)))
(let ((?x66570 (bvadd ?x24620 (_ bv4294967294 32))))
(let (($x56540 (= (bvmul (_ bv2 32) (bvadd (bvneg leaf_0) (_ bv4294967295 32))) ?x66570)))
(not $x56540)))))
(check-sat)
(pop 1)
; lemma: node 114554 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x49715 (= (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_0) (_ bv4294967294 32)) leaf_1) (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_0) leaf_1) (_ bv4294967294 32)))))
(not $x49715)))
(check-sat)
(pop 1)
; lemma: node 119440 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x75665 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x75665)))
(check-sat)
(pop 1)
; lemma: node 140232 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x99852 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x99852)))
(check-sat)
(pop 1)
; lemma: node 148855 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x92278 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92278)))
(check-sat)
(pop 1)
; lemma: node 152900 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x100799 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x100799)))
(check-sat)
(pop 1)
