; drdoom normalisation lemmas for the certificate of original clamp vs recovered clamp (x86_64)
; 46 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 6ee618899336134780a114797079abb6a6cc2052956e02c7eaf6f82f4175a671
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 225
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1421 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1421)))
(check-sat)
(pop 1)
; lemma: node 232 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1415 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x1415)))
(check-sat)
(pop 1)
; lemma: node 307 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1191 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1189 (= ?x1191 (bvneg leaf_0))))
(not $x1189))))
(check-sat)
(pop 1)
; lemma: node 308 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x1218 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x1218)))
(check-sat)
(pop 1)
; lemma: node 507 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1191 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1189 (= ?x1191 (bvneg leaf_0))))
(not $x1189))))
(check-sat)
(pop 1)
; lemma: node 702 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1216 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x1216)))
(check-sat)
(pop 1)
; lemma: node 706 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1192 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1192)))
(check-sat)
(pop 1)
; lemma: node 710 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1211 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x1211)))
(check-sat)
(pop 1)
; lemma: node 714 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1206 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1206)))
(check-sat)
(pop 1)
; lemma: node 718 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1201 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x1201)))
(check-sat)
(pop 1)
; lemma: node 722 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1204 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x1204)))
(check-sat)
(pop 1)
; lemma: node 726 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1199 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x1199)))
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
 (let ((?x5173 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x5179 (bvadd (bvadd (bvadd ?x5173 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x5166 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x5181 (= ?x5166 (bvadd ?x5179 y7))))
(not $x5181))))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x2067 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x2067)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x2070 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x2070)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x2068 ((_ zero_extend 56) leaf_1)))
(let (($x2071 (bvult ?x2068 (_ bv256 64))))
(not $x2071))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x2074 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x2074)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x2072 ((_ zero_extend 56) leaf_2)))
(let (($x2075 (bvult ?x2072 (_ bv256 64))))
(not $x2075))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x2078 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x2078)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x2076 ((_ zero_extend 56) leaf_3)))
(let (($x2079 (bvult ?x2076 (_ bv256 64))))
(not $x2079))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x2082 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x2082)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x2080 ((_ zero_extend 56) leaf_4)))
(let (($x2083 (bvult ?x2080 (_ bv256 64))))
(not $x2083))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x2086 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x2086)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x2084 ((_ zero_extend 56) leaf_5)))
(let (($x2087 (bvult ?x2084 (_ bv256 64))))
(not $x2087))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x2090 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x2090)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x2088 ((_ zero_extend 56) leaf_6)))
(let (($x2091 (bvult ?x2088 (_ bv256 64))))
(not $x2091))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x3657 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x3657)))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x2092 ((_ zero_extend 56) leaf_7)))
(let (($x3658 (bvult ?x2092 (_ bv256 64))))
(not $x3658))))
(check-sat)
(pop 1)
; lemma: node 740 (concat, rule 0) recombine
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
 (let ((?x3667 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x3669 (bvadd (bvadd ?x3667 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x3671 (bvadd (bvadd ?x3669 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x2092 ((_ zero_extend 56) leaf_7)))
(let ((?x3680 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x3682 (bvadd (bvadd ?x3680 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x3684 (bvadd (bvadd ?x3682 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x3687 (= (bvadd (bvadd ?x3684 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x2092) (bvadd ?x3671 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x3687))))))))))
(check-sat)
(pop 1)
; lemma: node 745 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x3688 (bvadd leaf_0 (_ bv8 64))))
(let ((?x1254 (bvadd (_ bv8 64) leaf_0)))
(let (($x3689 (= ?x1254 ?x3688)))
(not $x3689)))))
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
 (let ((?x3699 (concat x0 x1)))
(let (($x3702 (= ?x3699 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x3702))))
(check-sat)
(pop 1)
; lemma: node 788 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3704 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x3704)))
(check-sat)
(pop 1)
; lemma: node 788 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x1332 (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
(not $x1332)))
(check-sat)
(pop 1)
; lemma: node 788 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x2036 ((_ zero_extend 32) leaf_0)))
(let (($x1325 (bvult ?x2036 (_ bv4294967296 64))))
(not $x1325))))
(check-sat)
(pop 1)
; lemma: node 788 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x2036 ((_ zero_extend 32) leaf_0)))
(let (($x1326 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x2036) ?x2036)))
(not $x1326))))
(check-sat)
(pop 1)
; lemma: node 862 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 863 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x1328 (= (and (distinct ((_ zero_extend 32) leaf_0) ((_ zero_extend 32) leaf_0)) true) false)))
(not $x1328)))
(check-sat)
(pop 1)
; lemma: node 864 (distinct)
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
 (let ((?x2030 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x2033 (bvadd (bvadd ?x2030 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1339 (bvadd (bvadd ?x2033 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1319 (bvadd ?x1339 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x1313 (= (and (distinct ?x1319 ?x1319) true) false)))
(not $x1313)))))))
(check-sat)
(pop 1)
; lemma: node 866 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 867 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 868 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 869 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 870 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1324 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1324)))
(check-sat)
(pop 1)
; lemma: node 871 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1295 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x1295)))
(check-sat)
(pop 1)
; lemma: node 872 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1291 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1291)))
(check-sat)
(pop 1)
; lemma: node 878 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1291 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1291)))
(check-sat)
(pop 1)
