; drdoom normalisation lemmas for the certificate of original cJSON_GetStringValue vs recovered cJSON_GetStringValue (x86_64)
; 69 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 0cec3a11b1221dfd8bc3c741625c5aa285409f5f8b660dda935ac56bd87ab698
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 4658
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12811 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x12811)))
(check-sat)
(pop 1)
; lemma: mask of leaf 4685
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12811 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x12811)))
(check-sat)
(pop 1)
; lemma: node 20 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x13786 (bvadd leaf_0 (_ bv8 64))))
(let ((?x13789 (bvadd (_ bv8 64) leaf_0)))
(let (($x13782 (= ?x13789 ?x13786)))
(not $x13782)))))
(check-sat)
(pop 1)
; lemma: node 4665 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13781 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x13781)))
(check-sat)
(pop 1)
; lemma: node 4684 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x12722 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x12721 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x12718 (= ?x12721 ?x12722)))
(not $x12718)))))
(check-sat)
(pop 1)
; lemma: node 5603 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4707 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv19 64)) (bvadd leaf_0 (_ bv3211283 64)))))
(not $x4707)))
(check-sat)
(pop 1)
; lemma: node 6112 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let ((?x14030 (bvmul (_ bv4294967296 64) ?x14160)))
(let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let ((?x13997 (bvmul (_ bv72057594037927936 64) ?x14155)))
(let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let ((?x14006 (bvmul (_ bv65536 64) ?x14002)))
(let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let ((?x13948 (bvmul (_ bv256 64) ?x13936)))
(let ((?x14120 ((_ zero_extend 56) leaf_0)))
(let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let ((?x13905 (bvmul (_ bv281474976710656 64) ?x13990)))
(let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let ((?x5403 (bvmul (_ bv1099511627776 64) ?x13933)))
(let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let ((?x5639 (bvmul (_ bv16777216 64) ?x14020)))
(let ((?x13930 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x5639 ?x5403) ?x13905) ?x14120) ?x13948) ?x14006) ?x13997)))
(let ((?x5642 (bvadd ?x13930 ?x14030)))
(let (($x13914 (= (and (distinct ?x5642 ?x5642) true) false)))
(not $x13914))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 6116 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 6127 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 6161 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 6357 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14062 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x14062)))
(check-sat)
(pop 1)
; lemma: node 6371 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13942 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x13942)))
(check-sat)
(pop 1)
; lemma: node 6572 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14141 (bvadd leaf_0 (_ bv32 64))))
(let ((?x13884 (bvadd (_ bv32 64) leaf_0)))
(let (($x14138 (= ?x13884 ?x14141)))
(not $x14138)))))
(check-sat)
(pop 1)
; lemma: node 6847 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14064 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14064)))
(check-sat)
(pop 1)
; lemma: node 6884 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10426 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x10426)))
(check-sat)
(pop 1)
; lemma: node 6897 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10432 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x10432)))
(check-sat)
(pop 1)
; lemma: node 6907 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10448 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x10448)))
(check-sat)
(pop 1)
; lemma: node 6917 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10450 (= (bvadd (_ bv24 64) leaf_0) (bvadd leaf_0 (_ bv24 64)))))
(not $x10450)))
(check-sat)
(pop 1)
; lemma: node 6982 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10462 (= (bvsub (bvadd leaf_0 (_ bv32 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65575 64)))))
(not $x10462)))
(check-sat)
(pop 1)
; lemma: node 7193 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10464 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x10464)))
(check-sat)
(pop 1)
; lemma: node 7355 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10470 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x10470)))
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
 (let ((?x5272 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x10134 (bvadd (bvadd (bvadd ?x5272 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x6184 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x13601 (= ?x6184 (bvadd ?x10134 y7))))
(not $x13601))))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6460 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x6460)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x6468 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x6468)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let (($x7564 (bvult ?x13936 (_ bv256 64))))
(not $x7564))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6141 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6141)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let (($x6162 (bvult ?x14002 (_ bv256 64))))
(not $x6162))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7562 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7562)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let (($x7824 (bvult ?x14020 (_ bv256 64))))
(not $x7824))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x6354 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x6354)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let (($x6391 (bvult ?x14160 (_ bv256 64))))
(not $x6391))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x5734 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x5734)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let (($x7826 (bvult ?x13933 (_ bv256 64))))
(not $x7826))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x6395 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x6395)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let (($x6397 (bvult ?x13990 (_ bv256 64))))
(not $x6397))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x6389 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x6389)))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let (($x5884 (bvult ?x14155 (_ bv256 64))))
(not $x5884))))
(check-sat)
(pop 1)
; lemma: node 7417 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let ((?x5885 (bvmul (_ bv4294967296 64) ?x14020)))
(let ((?x14120 ((_ zero_extend 56) leaf_0)))
(let ((?x6399 (bvmul (_ bv72057594037927936 64) ?x14120)))
(let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let ((?x6401 (bvmul (_ bv65536 64) ?x13933)))
(let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let ((?x15267 (bvmul (_ bv256 64) ?x13990)))
(let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let ((?x15266 (bvmul (_ bv281474976710656 64) ?x13936)))
(let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let ((?x15260 (bvmul (_ bv1099511627776 64) ?x14002)))
(let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let ((?x15257 (bvmul (_ bv16777216 64) ?x14160)))
(let ((?x15264 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x15257 ?x15260) ?x15266) ?x14155) ?x15267) ?x6401) ?x6399)))
(let ((?x10537 (bvadd (bvadd (bvadd (bvmul ?x14120 (_ bv72057594037927936 64)) (bvmul ?x13936 (_ bv281474976710656 64))) (bvmul ?x14002 (_ bv1099511627776 64))) (bvmul ?x14020 (_ bv4294967296 64)))))
(let ((?x7178 (bvadd (bvadd (bvadd ?x10537 (bvmul ?x14160 (_ bv16777216 64))) (bvmul ?x13933 (_ bv65536 64))) (bvmul ?x13990 (_ bv256 64)))))
(let ((?x9336 (bvadd ?x7178 ?x14155)))
(let (($x9335 (= ?x9336 (bvadd ?x15264 ?x5885))))
(not $x9335))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 7422 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9183 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x9183)))
(check-sat)
(pop 1)
; lemma: node 7491 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9503 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x9503)))
(check-sat)
(pop 1)
; lemma: node 7538 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12572 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x12572)))
(check-sat)
(pop 1)
; lemma: node 7541 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6055 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x6055)))
(check-sat)
(pop 1)
; lemma: node 8133 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6056 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x6056)))
(check-sat)
(pop 1)
; lemma: node 8214 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6057 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x6057)))
(check-sat)
(pop 1)
; lemma: node 8278 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5960 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x5960)))
(check-sat)
(pop 1)
; lemma: node 8478 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6063 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x6063)))
(check-sat)
(pop 1)
; lemma: node 8497 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 8552 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6460 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x6460)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x6468 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x6468)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let (($x7564 (bvult ?x13936 (_ bv256 64))))
(not $x7564))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6141 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6141)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let (($x6162 (bvult ?x14002 (_ bv256 64))))
(not $x6162))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7562 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7562)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let (($x7824 (bvult ?x14020 (_ bv256 64))))
(not $x7824))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x6354 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x6354)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let (($x6391 (bvult ?x14160 (_ bv256 64))))
(not $x6391))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x5734 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x5734)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let (($x7826 (bvult ?x13933 (_ bv256 64))))
(not $x7826))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x6395 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x6395)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let (($x6397 (bvult ?x13990 (_ bv256 64))))
(not $x6397))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x6389 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x6389)))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let (($x5884 (bvult ?x14155 (_ bv256 64))))
(not $x5884))))
(check-sat)
(pop 1)
; lemma: node 8559 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let ((?x14120 ((_ zero_extend 56) leaf_0)))
(let ((?x6399 (bvmul (_ bv72057594037927936 64) ?x14120)))
(let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let ((?x15266 (bvmul (_ bv281474976710656 64) ?x13936)))
(let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let ((?x15260 (bvmul (_ bv1099511627776 64) ?x14002)))
(let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let ((?x5885 (bvmul (_ bv4294967296 64) ?x14020)))
(let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let ((?x15257 (bvmul (_ bv16777216 64) ?x14160)))
(let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let ((?x6401 (bvmul (_ bv65536 64) ?x13933)))
(let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let ((?x15267 (bvmul (_ bv256 64) ?x13990)))
(let ((?x12669 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x15267 ?x6401) ?x15257) ?x5885) ?x15260) ?x15266) ?x6399)))
(let ((?x10537 (bvadd (bvadd (bvadd (bvmul ?x14120 (_ bv72057594037927936 64)) (bvmul ?x13936 (_ bv281474976710656 64))) (bvmul ?x14002 (_ bv1099511627776 64))) (bvmul ?x14020 (_ bv4294967296 64)))))
(let ((?x7178 (bvadd (bvadd (bvadd ?x10537 (bvmul ?x14160 (_ bv16777216 64))) (bvmul ?x13933 (_ bv65536 64))) (bvmul ?x13990 (_ bv256 64)))))
(let ((?x9336 (bvadd ?x7178 ?x14155)))
(let (($x12599 (= ?x9336 (bvadd ?x12669 ?x14155))))
(not $x12599))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8590 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x8590 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x5992 (= $x8590 false)))
(not $x5992))))
(check-sat)
(pop 1)
; lemma: node 8662 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13902 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x13902)))
(check-sat)
(pop 1)
; lemma: node 8665 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x14120 ((_ zero_extend 56) leaf_0)))
(let ((?x14155 ((_ zero_extend 56) leaf_7)))
(let ((?x13997 (bvmul (_ bv72057594037927936 64) ?x14155)))
(let ((?x13990 ((_ zero_extend 56) leaf_6)))
(let ((?x13905 (bvmul (_ bv281474976710656 64) ?x13990)))
(let ((?x13933 ((_ zero_extend 56) leaf_5)))
(let ((?x5403 (bvmul (_ bv1099511627776 64) ?x13933)))
(let ((?x14160 ((_ zero_extend 56) leaf_4)))
(let ((?x14030 (bvmul (_ bv4294967296 64) ?x14160)))
(let ((?x14020 ((_ zero_extend 56) leaf_3)))
(let ((?x5639 (bvmul (_ bv16777216 64) ?x14020)))
(let ((?x14002 ((_ zero_extend 56) leaf_2)))
(let ((?x14006 (bvmul (_ bv65536 64) ?x14002)))
(let ((?x13936 ((_ zero_extend 56) leaf_1)))
(let ((?x13948 (bvmul (_ bv256 64) ?x13936)))
(let ((?x26241 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x13948 ?x14006) ?x5639) ?x14030) ?x5403) ?x13905) ?x13997)))
(let ((?x26243 (bvadd ?x26241 ?x14120)))
(let (($x9522 (= (and (distinct ?x26243 ?x26243) true) false)))
(not $x9522))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8767 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14064 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14064)))
(check-sat)
(pop 1)
; lemma: node 8770 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9526 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x9526)))
(check-sat)
(pop 1)
