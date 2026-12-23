; drdoom normalisation lemmas for the certificate of original str_len vs recovered str_len (x86_64)
; 125 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
(set-logic ALL)
; lemma: mask of leaf 589
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6710 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x6710)))
(check-sat)
(pop 1)
; lemma: node 27 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x27 (and (distinct (_ bv1 64) (_ bv4 64)) true)))
(let (($x6849 (= $x27 true)))
(not $x6849))))
(check-sat)
(pop 1)
; lemma: node 38 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6702 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x6702)))
(check-sat)
(pop 1)
; lemma: node 40 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x40 (and (distinct (_ bv1 64) (_ bv3 64)) true)))
(let (($x6142 (= $x40 true)))
(not $x6142))))
(check-sat)
(pop 1)
; lemma: node 48 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6756 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x6756)))
(check-sat)
(pop 1)
; lemma: node 51 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x51 (and (distinct (_ bv1 64) (_ bv5 64)) true)))
(let (($x6568 (= $x51 true)))
(not $x6568))))
(check-sat)
(pop 1)
; lemma: node 79 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6872 (bvadd leaf_0 (_ bv8 64))))
(let ((?x6242 (bvadd (_ bv8 64) leaf_0)))
(let (($x6129 (= ?x6242 ?x6872)))
(not $x6129)))))
(check-sat)
(pop 1)
; lemma: node 112 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x112 (and (distinct (_ bv0 64) (_ bv8 64)) true)))
(let (($x6409 (= $x112 true)))
(not $x6409))))
(check-sat)
(pop 1)
; lemma: node 129 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x129 (and (distinct (_ bv4 64) (_ bv8 64)) true)))
(let (($x6394 (= $x129 true)))
(not $x6394))))
(check-sat)
(pop 1)
; lemma: node 155 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6608 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x6608)))
(check-sat)
(pop 1)
; lemma: node 160 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6591 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x6591)))
(check-sat)
(pop 1)
; lemma: node 169 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x169 (and (distinct (_ bv0 64) (_ bv3 64)) true)))
(let (($x5962 (= $x169 true)))
(not $x5962))))
(check-sat)
(pop 1)
; lemma: node 213 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6874 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x6874)))
(check-sat)
(pop 1)
; lemma: node 217 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6591 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x6591)))
(check-sat)
(pop 1)
; lemma: node 224 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5947 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x5947)))
(check-sat)
(pop 1)
; lemma: node 227 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6936 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x6936)))
(check-sat)
(pop 1)
; lemma: node 229 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6196 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x6196)))
(check-sat)
(pop 1)
; lemma: node 264 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x264 (and (distinct (_ bv1 64) (_ bv0 64)) true)))
(let (($x6991 (= $x264 true)))
(not $x6991))))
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
 (let ((?x7411 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x6916 (bvadd (bvadd (bvadd ?x7411 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x7378 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x6294 (= ?x7378 (bvadd ?x6916 y7))))
(not $x6294))))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6198 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x6198)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x6713 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x6713)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x7128 ((_ zero_extend 56) leaf_1)))
(let (($x7356 (bvult ?x7128 (_ bv256 64))))
(not $x7356))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x7013 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x7013)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x8067 ((_ zero_extend 56) leaf_2)))
(let (($x7042 (bvult ?x8067 (_ bv256 64))))
(not $x7042))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7977 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7977)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x7755 ((_ zero_extend 56) leaf_3)))
(let (($x7516 (bvult ?x7755 (_ bv256 64))))
(not $x7516))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7644 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7644)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x6871 ((_ zero_extend 56) leaf_4)))
(let (($x8104 (bvult ?x6871 (_ bv256 64))))
(not $x8104))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x7588 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x7588)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x7668 ((_ zero_extend 56) leaf_5)))
(let (($x7357 (bvult ?x7668 (_ bv256 64))))
(not $x7357))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x7348 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x7348)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x7353 ((_ zero_extend 56) leaf_6)))
(let (($x6992 (bvult ?x7353 (_ bv256 64))))
(not $x6992))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x6362 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x6362)))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x6593 ((_ zero_extend 56) leaf_7)))
(let (($x7527 (bvult ?x6593 (_ bv256 64))))
(not $x7527))))
(check-sat)
(pop 1)
; lemma: node 265 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x7936 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x6588 (bvadd (bvadd ?x7936 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x6676 (bvadd (bvadd ?x6588 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x6593 ((_ zero_extend 56) leaf_7)))
(let ((?x7314 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x7699 (bvadd (bvadd ?x7314 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x7320 (bvadd (bvadd ?x7699 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x6214 (= (bvadd (bvadd ?x7320 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x6593) (bvadd ?x6676 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))))))
(not $x6214))))))))))
(check-sat)
(pop 1)
; lemma: node 277 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x277 (and (distinct (_ bv2 64) (_ bv8 64)) true)))
(let (($x6227 (= $x277 true)))
(not $x6227))))
(check-sat)
(pop 1)
; lemma: node 282 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x282 (and (distinct (_ bv4 64) (_ bv2 64)) true)))
(let (($x6903 (= $x282 true)))
(not $x6903))))
(check-sat)
(pop 1)
; lemma: node 398 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x398 (and (distinct (_ bv0 64) (_ bv7 64)) true)))
(let (($x7539 (= $x398 true)))
(not $x7539))))
(check-sat)
(pop 1)
; lemma: node 522 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x5947 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x5947)))
(check-sat)
(pop 1)
; lemma: node 598 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x598 (and (distinct (_ bv1 64) (_ bv1 64)) true)))
(let (($x7087 (= $x598 false)))
(not $x7087))))
(check-sat)
(pop 1)
; lemma: node 600 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x600 (and (distinct (_ bv1 64) (_ bv6 64)) true)))
(let (($x7869 (= $x600 true)))
(not $x7869))))
(check-sat)
(pop 1)
; lemma: node 944 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x944 (and (distinct (_ bv0 64) (_ bv4 64)) true)))
(let (($x7602 (= $x944 true)))
(not $x7602))))
(check-sat)
(pop 1)
; lemma: node 5929 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6608 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x6608)))
(check-sat)
(pop 1)
; lemma: node 5931 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x7233 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x7933 (bvadd (bvadd ?x7233 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x7836 (bvadd (bvadd ?x7933 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x7872 (bvadd ?x7836 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let (($x6924 (= (and (distinct ?x7872 ?x7872) true) false)))
(not $x6924)))))))
(check-sat)
(pop 1)
; lemma: node 5936 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6702 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x6702)))
(check-sat)
(pop 1)
; lemma: node 5945 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6874 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x6874)))
(check-sat)
(pop 1)
; lemma: node 5952 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5952 (and (distinct (_ bv0 64) (_ bv5 64)) true)))
(let (($x7948 (= $x5952 true)))
(not $x7948))))
(check-sat)
(pop 1)
; lemma: node 5954 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5954 (and (distinct (_ bv4 64) (_ bv1 64)) true)))
(let (($x7974 (= $x5954 true)))
(not $x7974))))
(check-sat)
(pop 1)
; lemma: node 5958 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5958 (and (distinct (_ bv2 64) (_ bv0 64)) true)))
(let (($x8059 (= $x5958 true)))
(not $x8059))))
(check-sat)
(pop 1)
; lemma: node 5994 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x5994 (and (distinct (_ bv4 64) (_ bv5 64)) true)))
(let (($x7653 (= $x5994 true)))
(not $x7653))))
(check-sat)
(pop 1)
; lemma: node 6015 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6015 (and (distinct (_ bv5 64) (_ bv1 64)) true)))
(let (($x7614 (= $x6015 true)))
(not $x7614))))
(check-sat)
(pop 1)
; lemma: node 6024 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6024 (and (distinct (_ bv3 64) (_ bv0 64)) true)))
(let (($x8053 (= $x6024 true)))
(not $x8053))))
(check-sat)
(pop 1)
; lemma: node 6041 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6041 (and (distinct (_ bv5 64) (_ bv4 64)) true)))
(let (($x7924 (= $x6041 true)))
(not $x7924))))
(check-sat)
(pop 1)
; lemma: node 6044 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6044 (and (distinct (_ bv7 64) (_ bv7 64)) true)))
(let (($x7498 (= $x6044 false)))
(not $x7498))))
(check-sat)
(pop 1)
; lemma: node 6048 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6048 (and (distinct (_ bv5 64) (_ bv5 64)) true)))
(let (($x7986 (= $x6048 false)))
(not $x7986))))
(check-sat)
(pop 1)
; lemma: node 6051 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6051 (and (distinct (_ bv7 64) (_ bv8 64)) true)))
(let (($x7485 (= $x6051 true)))
(not $x7485))))
(check-sat)
(pop 1)
; lemma: node 6053 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6053 (and (distinct (_ bv8 64) (_ bv4 64)) true)))
(let (($x7135 (= $x6053 true)))
(not $x7135))))
(check-sat)
(pop 1)
; lemma: node 6056 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6196 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x6196)))
(check-sat)
(pop 1)
; lemma: node 6072 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6072 (and (distinct (_ bv1 64) (_ bv8 64)) true)))
(let (($x7267 (= $x6072 true)))
(not $x7267))))
(check-sat)
(pop 1)
; lemma: node 6074 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6074 (and (distinct (_ bv8 64) (_ bv6 64)) true)))
(let (($x7591 (= $x6074 true)))
(not $x7591))))
(check-sat)
(pop 1)
; lemma: node 6084 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6084 (and (distinct (_ bv7 64) (_ bv1 64)) true)))
(let (($x6884 (= $x6084 true)))
(not $x6884))))
(check-sat)
(pop 1)
; lemma: node 6096 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6096 (and (distinct (_ bv5 64) (_ bv7 64)) true)))
(let (($x7221 (= $x6096 true)))
(not $x7221))))
(check-sat)
(pop 1)
; lemma: node 6109 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6109 (and (distinct (_ bv8 64) (_ bv2 64)) true)))
(let (($x7044 (= $x6109 true)))
(not $x7044))))
(check-sat)
(pop 1)
; lemma: node 6114 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6116 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6116 (and (distinct (_ bv2 64) (_ bv2 64)) true)))
(let (($x7942 (= $x6116 false)))
(not $x7942))))
(check-sat)
(pop 1)
; lemma: node 6126 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6126 (and (distinct (_ bv3 64) (_ bv5 64)) true)))
(let (($x6662 (= $x6126 true)))
(not $x6662))))
(check-sat)
(pop 1)
; lemma: node 6130 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6130 (and (distinct (_ bv6 64) (_ bv2 64)) true)))
(let (($x6857 (= $x6130 true)))
(not $x6857))))
(check-sat)
(pop 1)
; lemma: node 6140 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6140 (and (distinct (_ bv4 64) (_ bv6 64)) true)))
(let (($x6826 (= $x6140 true)))
(not $x6826))))
(check-sat)
(pop 1)
; lemma: node 6147 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6147 (and (distinct (_ bv0 64) (_ bv6 64)) true)))
(let (($x6837 (= $x6147 true)))
(not $x6837))))
(check-sat)
(pop 1)
; lemma: node 6155 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6756 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x6756)))
(check-sat)
(pop 1)
; lemma: node 6160 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6160 (and (distinct (_ bv6 64) (_ bv6 64)) true)))
(let (($x7984 (= $x6160 false)))
(not $x7984))))
(check-sat)
(pop 1)
; lemma: node 6169 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6169 (and (distinct (_ bv3 64) (_ bv4 64)) true)))
(let (($x7144 (= $x6169 true)))
(not $x7144))))
(check-sat)
(pop 1)
; lemma: node 6172 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6172 (and (distinct (_ bv1 64) (_ bv2 64)) true)))
(let (($x6793 (= $x6172 true)))
(not $x6793))))
(check-sat)
(pop 1)
; lemma: node 6174 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6174 (and (distinct (_ bv7 64) (_ bv3 64)) true)))
(let (($x7122 (= $x6174 true)))
(not $x7122))))
(check-sat)
(pop 1)
; lemma: node 6182 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6182 (and (distinct (_ bv2 64) (_ bv6 64)) true)))
(let (($x7189 (= $x6182 true)))
(not $x7189))))
(check-sat)
(pop 1)
; lemma: node 6191 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6191 (and (distinct (_ bv3 64) (_ bv3 64)) true)))
(let (($x8011 (= $x6191 false)))
(not $x8011))))
(check-sat)
(pop 1)
; lemma: node 6192 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6192 (and (distinct (_ bv3 64) (_ bv7 64)) true)))
(let (($x7690 (= $x6192 true)))
(not $x7690))))
(check-sat)
(pop 1)
; lemma: node 6204 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6205 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6205 (and (distinct (_ bv7 64) (_ bv4 64)) true)))
(let (($x6888 (= $x6205 true)))
(not $x6888))))
(check-sat)
(pop 1)
; lemma: node 6207 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6207 (and (distinct (_ bv8 64) (_ bv5 64)) true)))
(let (($x7809 (= $x6207 true)))
(not $x7809))))
(check-sat)
(pop 1)
; lemma: node 6210 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6217 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x6733 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6733)))
(check-sat)
(pop 1)
; lemma: node 6218 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6218 (and (distinct (_ bv1 64) (_ bv7 64)) true)))
(let (($x6893 (= $x6218 true)))
(not $x6893))))
(check-sat)
(pop 1)
; lemma: node 6231 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x6872 (bvadd leaf_0 (_ bv8 64))))
(let ((?x6242 (bvadd (_ bv8 64) leaf_0)))
(let (($x6129 (= ?x6242 ?x6872)))
(not $x6129)))))
(check-sat)
(pop 1)
; lemma: node 6241 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6241 (and (distinct (_ bv6 64) (_ bv4 64)) true)))
(let (($x7389 (= $x6241 true)))
(not $x7389))))
(check-sat)
(pop 1)
; lemma: node 6243 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6243 (and (distinct (_ bv2 64) (_ bv3 64)) true)))
(let (($x7066 (= $x6243 true)))
(not $x7066))))
(check-sat)
(pop 1)
; lemma: node 6247 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6247 (and (distinct (_ bv7 64) (_ bv0 64)) true)))
(let (($x6933 (= $x6247 true)))
(not $x6933))))
(check-sat)
(pop 1)
; lemma: node 6253 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6253 (and (distinct (_ bv2 64) (_ bv5 64)) true)))
(let (($x6145 (= $x6253 true)))
(not $x6145))))
(check-sat)
(pop 1)
; lemma: node 6260 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6260 (and (distinct (_ bv2 64) (_ bv1 64)) true)))
(let (($x7180 (= $x6260 true)))
(not $x7180))))
(check-sat)
(pop 1)
; lemma: node 6270 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6640 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x6640)))
(check-sat)
(pop 1)
; lemma: node 6272 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6272 (and (distinct (_ bv4 64) (_ bv7 64)) true)))
(let (($x7672 (= $x6272 true)))
(not $x7672))))
(check-sat)
(pop 1)
; lemma: node 6276 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6276 (and (distinct (_ bv6 64) (_ bv7 64)) true)))
(let (($x6984 (= $x6276 true)))
(not $x6984))))
(check-sat)
(pop 1)
; lemma: node 6282 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6282 (and (distinct (_ bv2 64) (_ bv7 64)) true)))
(let (($x7860 (= $x6282 true)))
(not $x7860))))
(check-sat)
(pop 1)
; lemma: node 6290 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6290 (and (distinct (_ bv6 64) (_ bv8 64)) true)))
(let (($x7735 (= $x6290 true)))
(not $x7735))))
(check-sat)
(pop 1)
; lemma: node 6291 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6291 (and (distinct (_ bv0 64) (_ bv2 64)) true)))
(let (($x7191 (= $x6291 true)))
(not $x7191))))
(check-sat)
(pop 1)
; lemma: node 6292 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6295 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6295 (and (distinct (_ bv8 64) (_ bv3 64)) true)))
(let (($x6796 (= $x6295 true)))
(not $x6796))))
(check-sat)
(pop 1)
; lemma: node 6312 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6312 (and (distinct (_ bv6 64) (_ bv5 64)) true)))
(let (($x6081 (= $x6312 true)))
(not $x6081))))
(check-sat)
(pop 1)
; lemma: node 6324 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6324 (and (distinct (_ bv8 64) (_ bv1 64)) true)))
(let (($x6380 (= $x6324 true)))
(not $x6380))))
(check-sat)
(pop 1)
; lemma: node 6337 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6337 (and (distinct (_ bv5 64) (_ bv3 64)) true)))
(let (($x6783 (= $x6337 true)))
(not $x6783))))
(check-sat)
(pop 1)
; lemma: node 6341 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6341 (and (distinct (_ bv5 64) (_ bv6 64)) true)))
(let (($x7753 (= $x6341 true)))
(not $x7753))))
(check-sat)
(pop 1)
; lemma: node 6343 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6343 (and (distinct (_ bv7 64) (_ bv2 64)) true)))
(let (($x7231 (= $x6343 true)))
(not $x7231))))
(check-sat)
(pop 1)
; lemma: node 6344 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6344 (and (distinct (_ bv5 64) (_ bv2 64)) true)))
(let (($x7116 (= $x6344 true)))
(not $x7116))))
(check-sat)
(pop 1)
; lemma: node 6349 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6349 (and (distinct (_ bv4 64) (_ bv3 64)) true)))
(let (($x7549 (= $x6349 true)))
(not $x7549))))
(check-sat)
(pop 1)
; lemma: node 6417 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6417 (and (distinct (_ bv6 64) (_ bv0 64)) true)))
(let (($x6298 (= $x6417 true)))
(not $x6298))))
(check-sat)
(pop 1)
; lemma: node 6441 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6441 (and (distinct (_ bv7 64) (_ bv6 64)) true)))
(let (($x8079 (= $x6441 true)))
(not $x8079))))
(check-sat)
(pop 1)
; lemma: node 6445 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6445 (and (distinct (_ bv3 64) (_ bv2 64)) true)))
(let (($x7101 (= $x6445 true)))
(not $x7101))))
(check-sat)
(pop 1)
; lemma: node 6450 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6450 (and (distinct (_ bv3 64) (_ bv1 64)) true)))
(let (($x6759 (= $x6450 true)))
(not $x6759))))
(check-sat)
(pop 1)
; lemma: node 6473 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6473 (and (distinct (_ bv3 64) (_ bv8 64)) true)))
(let (($x7759 (= $x6473 true)))
(not $x7759))))
(check-sat)
(pop 1)
; lemma: node 6479 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6479 (and (distinct (_ bv6 64) (_ bv1 64)) true)))
(let (($x7371 (= $x6479 true)))
(not $x7371))))
(check-sat)
(pop 1)
; lemma: node 6494 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6494 (and (distinct (_ bv8 64) (_ bv7 64)) true)))
(let (($x61 (= $x6494 true)))
(not $x61))))
(check-sat)
(pop 1)
; lemma: node 6508 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6508 (and (distinct (_ bv3 64) (_ bv6 64)) true)))
(let (($x6993 (= $x6508 true)))
(not $x6993))))
(check-sat)
(pop 1)
; lemma: node 6512 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6512 (and (distinct (_ bv8 64) (_ bv8 64)) true)))
(let (($x7932 (= $x6512 false)))
(not $x7932))))
(check-sat)
(pop 1)
; lemma: node 6514 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6514 (and (distinct (_ bv5 64) (_ bv8 64)) true)))
(let (($x7701 (= $x6514 true)))
(not $x7701))))
(check-sat)
(pop 1)
; lemma: node 6515 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6515 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x6025 (= $x6515 false)))
(not $x6025))))
(check-sat)
(pop 1)
; lemma: node 6519 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6519 (and (distinct (_ bv4 64) (_ bv4 64)) true)))
(let (($x7749 (= $x6519 false)))
(not $x7749))))
(check-sat)
(pop 1)
; lemma: node 6526 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6526 (and (distinct (_ bv0 64) (_ bv1 64)) true)))
(let (($x6773 (= $x6526 true)))
(not $x6773))))
(check-sat)
(pop 1)
; lemma: node 6537 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6537 (and (distinct (_ bv4 64) (_ bv0 64)) true)))
(let (($x7078 (= $x6537 true)))
(not $x7078))))
(check-sat)
(pop 1)
; lemma: node 6546 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6546 (and (distinct (_ bv8 64) (_ bv0 64)) true)))
(let (($x7149 (= $x6546 true)))
(not $x7149))))
(check-sat)
(pop 1)
; lemma: node 6553 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6556 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6556 (and (distinct (_ bv6 64) (_ bv3 64)) true)))
(let (($x7771 (= $x6556 true)))
(not $x7771))))
(check-sat)
(pop 1)
; lemma: node 6635 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6635 (and (distinct (_ bv2 64) (_ bv4 64)) true)))
(let (($x7431 (= $x6635 true)))
(not $x7431))))
(check-sat)
(pop 1)
; lemma: node 6661 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7650 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x7650)))
(check-sat)
(pop 1)
; lemma: node 6664 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6664 (and (distinct (_ bv7 64) (_ bv5 64)) true)))
(let (($x7552 (= $x6664 true)))
(not $x7552))))
(check-sat)
(pop 1)
; lemma: node 6684 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6684 (and (distinct (_ bv5 64) (_ bv0 64)) true)))
(let (($x6807 (= $x6684 true)))
(not $x6807))))
(check-sat)
(pop 1)
