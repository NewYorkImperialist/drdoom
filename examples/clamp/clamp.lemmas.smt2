; drdoom normalisation lemmas for the certificate of original clamp vs recovered clamp (x86_64)
; 46 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
(set-logic ALL)
; lemma: mask of leaf 208
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x614 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x614)))
(check-sat)
(pop 1)
; lemma: node 216 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x617 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x617)))
(check-sat)
(pop 1)
; lemma: node 277 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x620 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x620)))
(check-sat)
(pop 1)
; lemma: node 285 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x622 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x624 (= ?x622 (bvneg leaf_0))))
(not $x624))))
(check-sat)
(pop 1)
; lemma: node 299 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x622 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x624 (= ?x622 (bvneg leaf_0))))
(not $x624))))
(check-sat)
(pop 1)
; lemma: node 300 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x625 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x625)))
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
 (let ((?x642 (concat x0 x1)))
(let (($x645 (= ?x642 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x645))))
(check-sat)
(pop 1)
; lemma: node 313 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x647 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x647)))
(check-sat)
(pop 1)
; lemma: node 313 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x674 ((_ zero_extend 32) leaf_0)))
(let ((?x675 ((_ extract 31 0) ?x674)))
(let (($x676 (= leaf_0 ?x675)))
(not $x676)))))
(check-sat)
(pop 1)
; lemma: node 313 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x674 ((_ zero_extend 32) leaf_0)))
(let (($x677 (bvult ?x674 (_ bv4294967296 64))))
(not $x677))))
(check-sat)
(pop 1)
; lemma: node 313 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x674 ((_ zero_extend 32) leaf_0)))
(let (($x679 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x674) ?x674)))
(not $x679))))
(check-sat)
(pop 1)
; lemma: node 315 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x681 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x681)))
(check-sat)
(pop 1)
; lemma: node 330 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x684 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x684)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x757 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x763 (bvadd (bvadd (bvadd ?x757 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x750 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x765 (= ?x750 (bvadd ?x763 y7))))
(not $x765))))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x886 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x886)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x889 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x889)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x887 ((_ zero_extend 56) leaf_1)))
(let (($x890 (bvult ?x887 (_ bv256 64))))
(not $x890))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x893 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x893)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x891 ((_ zero_extend 56) leaf_2)))
(let (($x894 (bvult ?x891 (_ bv256 64))))
(not $x894))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x897 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x897)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x895 ((_ zero_extend 56) leaf_3)))
(let (($x898 (bvult ?x895 (_ bv256 64))))
(not $x898))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x901 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x901)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x899 ((_ zero_extend 56) leaf_4)))
(let (($x902 (bvult ?x899 (_ bv256 64))))
(not $x902))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x905 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x905)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x903 ((_ zero_extend 56) leaf_5)))
(let (($x906 (bvult ?x903 (_ bv256 64))))
(not $x906))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x909 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x909)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x907 ((_ zero_extend 56) leaf_6)))
(let (($x910 (bvult ?x907 (_ bv256 64))))
(not $x910))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x913 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x913)))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x911 ((_ zero_extend 56) leaf_7)))
(let (($x914 (bvult ?x911 (_ bv256 64))))
(not $x914))))
(check-sat)
(pop 1)
; lemma: node 332 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x923 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x925 (bvadd (bvadd ?x923 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x927 (bvadd (bvadd ?x925 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x911 ((_ zero_extend 56) leaf_7)))
(let ((?x936 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x938 (bvadd (bvadd ?x936 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x940 (bvadd (bvadd ?x938 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x943 (= (bvadd (bvadd ?x940 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x911) (bvadd ?x927 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))))))
(not $x943))))))))))
(check-sat)
(pop 1)
; lemma: node 350 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
; lemma: node 353 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x946 (bvadd leaf_0 (_ bv8 64))))
(let ((?x945 (bvadd (_ bv8 64) leaf_0)))
(let (($x947 (= ?x945 ?x946)))
(not $x947)))))
(check-sat)
(pop 1)
; lemma: node 354 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x950 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x950)))
(check-sat)
(pop 1)
; lemma: node 418 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x953 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x953)))
(check-sat)
(pop 1)
; lemma: node 435 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
; lemma: node 441 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
; lemma: node 443 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x955 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x955)))
(check-sat)
(pop 1)
; lemma: node 447 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x958 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x958)))
(check-sat)
(pop 1)
; lemma: node 467 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x961 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x961)))
(check-sat)
(pop 1)
; lemma: node 486 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x962 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x962)))
(check-sat)
(pop 1)
; lemma: node 487 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
; lemma: node 492 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x973 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x975 (bvadd (bvadd ?x973 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x977 (bvadd (bvadd ?x975 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x978 (bvadd ?x977 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let (($x964 (= (and (distinct ?x978 ?x978) true) false)))
(not $x964)))))))
(check-sat)
(pop 1)
; lemma: node 496 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x674 ((_ zero_extend 32) leaf_0)))
(let ((?x675 ((_ extract 31 0) ?x674)))
(let (($x980 (= ?x675 leaf_0)))
(not $x980)))))
(check-sat)
(pop 1)
; lemma: node 497 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x981 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x981)))
(check-sat)
(pop 1)
; lemma: node 498 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
; lemma: node 501 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x944 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x944)))
(check-sat)
(pop 1)
