; drdoom normalisation lemmas for the certificate of original cJSON_GetStringValue vs recovered cJSON_GetStringValue (aarch64)
; 58 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 0cec3a11b1221dfd8bc3c741625c5aa285409f5f8b660dda935ac56bd87ab698
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 9982
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x121087 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x121087)))
(check-sat)
(pop 1)
; lemma: mask of leaf 16885
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x120536 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x120536)))
(check-sat)
(pop 1)
; lemma: node 461 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13754 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x13754)))
(check-sat)
(pop 1)
; lemma: node 509 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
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
 (let ((?x2851 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x1743 (bvadd (bvadd (bvadd ?x2851 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x133980 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x133966 (= ?x133980 (bvadd ?x1743 y7))))
(not $x133966))))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x38326 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x38326)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x114808 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x114808)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x121094 ((_ zero_extend 56) leaf_1)))
(let (($x121102 (bvult ?x121094 (_ bv256 64))))
(not $x121102))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x121101 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x121101)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x121099 ((_ zero_extend 56) leaf_2)))
(let (($x115561 (bvult ?x121099 (_ bv256 64))))
(not $x115561))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x114774 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x114774)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x121098 ((_ zero_extend 56) leaf_3)))
(let (($x134016 (bvult ?x121098 (_ bv256 64))))
(not $x134016))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x121 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x121)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x2614 ((_ zero_extend 56) leaf_4)))
(let (($x119 (bvult ?x2614 (_ bv256 64))))
(not $x119))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x134013 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x134013)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x134014 ((_ zero_extend 56) leaf_5)))
(let (($x2440 (bvult ?x134014 (_ bv256 64))))
(not $x2440))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x134010 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x134010)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x134012 ((_ zero_extend 56) leaf_6)))
(let (($x4516 (bvult ?x134012 (_ bv256 64))))
(not $x4516))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x134008 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x134008)))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x134009 ((_ zero_extend 56) leaf_7)))
(let (($x464 (bvult ?x134009 (_ bv256 64))))
(not $x464))))
(check-sat)
(pop 1)
; lemma: node 897 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x134009 ((_ zero_extend 56) leaf_7)))
(let ((?x4643 (bvadd (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x260 (bvadd (bvadd ?x4643 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x134002 (bvadd (bvadd (bvadd ?x260 ?x134009) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x4569 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x3528 (bvadd (bvadd ?x4569 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x3094 (bvadd (bvadd ?x3528 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x133993 (= (bvadd (bvadd ?x3094 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x134009) (bvadd ?x134002 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x133993))))))))))
(check-sat)
(pop 1)
; lemma: node 1011 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 1354 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x1354 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x87057 (= $x1354 false)))
(not $x87057))))
(check-sat)
(pop 1)
; lemma: node 1644 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x121096 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x121096)))
(check-sat)
(pop 1)
; lemma: node 2326 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15470 (= (bvsub (bvadd leaf_0 (_ bv32 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65575 64)))))
(not $x15470)))
(check-sat)
(pop 1)
; lemma: node 2344 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 2470 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 3770 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 3947 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 3989 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 4636 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 11212 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6667 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x6667)))
(check-sat)
(pop 1)
; lemma: node 11218 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87321 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x87321)))
(check-sat)
(pop 1)
; lemma: node 11450 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x28712 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x28712)))
(check-sat)
(pop 1)
; lemma: node 12365 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x17709 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x16941 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x40714 (= ?x16941 ?x17709)))
(not $x40714)))))
(check-sat)
(pop 1)
; lemma: node 40333 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 115490 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x17688 (= (bvadd (_ bv24 64) leaf_0) (bvadd leaf_0 (_ bv24 64)))))
(not $x17688)))
(check-sat)
(pop 1)
; lemma: node 115618 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 121121 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x10821 (bvadd leaf_0 (_ bv32 64))))
(let ((?x87393 (bvadd (_ bv32 64) leaf_0)))
(let (($x24724 (= ?x87393 ?x10821)))
(not $x24724)))))
(check-sat)
(pop 1)
; lemma: node 121169 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x17062 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x17062)))
(check-sat)
(pop 1)
; lemma: node 121189 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x16939 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x16939)))
(check-sat)
(pop 1)
; lemma: node 125828 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133647 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133658 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133685 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x7726 ((_ zero_extend 56) leaf_0)))
(let ((?x17602 (bvadd (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x17661 (bvadd (bvadd ?x17602 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x30282 (bvadd (bvadd (bvadd ?x17661 ?x7726) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x30271 (bvadd ?x30282 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x25034 (= (and (distinct ?x30271 ?x30271) true) false)))
(not $x25034))))))))
(check-sat)
(pop 1)
; lemma: node 133689 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133690 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133695 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133712 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x34344 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x34344)))
(check-sat)
(pop 1)
; lemma: node 133717 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133720 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133775 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133776 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133777 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133778 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x87399 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x87399)))
(check-sat)
(pop 1)
; lemma: node 133831 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x30318 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x30318)))
(check-sat)
(pop 1)
; lemma: node 134081 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x30320 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv32 64)) (bvadd leaf_0 (_ bv1114144 64)))))
(not $x30320)))
(check-sat)
(pop 1)
; lemma: node 134087 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x30218 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x30218)))
(check-sat)
(pop 1)
