; drdoom normalisation lemmas for the certificate of original header_sum vs recovered header_sum (aarch64)
; 156 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
(set-logic ALL)
; lemma: mask of leaf 313
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x415 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x415)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 16))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 15 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (let ((?x386 (concat x0 x1)))
(let (($x385 (= ?x386 (bvadd (bvmul y0 (_ bv256 24)) y1))))
(not $x385))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 37 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x376 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x594) ?x594)))
(not $x376))))
(check-sat)
(pop 1)
; lemma: node 39 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x371 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x371)))
(check-sat)
(pop 1)
; lemma: node 45 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 45 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 45 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 45 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x376 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x594) ?x594)))
(not $x376))))
(check-sat)
(pop 1)
; lemma: node 46 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x489 (= (bvmul (_ bv16777215 24) ((_ zero_extend 16) leaf_0)) (bvneg ((_ zero_extend 16) leaf_0)))))
(not $x489)))
(check-sat)
(pop 1)
; lemma: node 47 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 47 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 47 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 47 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x376 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x594) ?x594)))
(not $x376))))
(check-sat)
(pop 1)
; lemma: node 53 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 62 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 64 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x408 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x408)))
(check-sat)
(pop 1)
; lemma: node 65 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 16))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 15 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 7 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv256 32)))
(assert
 (let ((?x572 (concat x0 x1 x2)))
(let (($x566 (= ?x572 (bvadd (bvadd (bvmul y0 (_ bv65536 32)) (bvmul y1 (_ bv256 32))) y2))))
(not $x566))))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x564 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x564)))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x559 (= (_ bv0 8) ((_ extract 7 0) (_ bv0 32)))))
(not $x559)))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x558 (bvult (_ bv0 32) (_ bv256 32))))
(not $x558)))
(check-sat)
(pop 1)
; lemma: node 69 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x538 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv65536 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv256 32))) (_ bv0 32))))
(let (($x537 (= ?x538 (bvmul (_ bv256 32) ((_ zero_extend 24) leaf_0)))))
(not $x537))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 16))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 15 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv65536 32)))
(assert
 (let ((?x520 (concat x0 x1 x2)))
(let (($x412 (= ?x520 (bvadd (bvadd (bvmul y0 (_ bv16777216 32)) (bvmul y1 (_ bv65536 32))) y2))))
(not $x412))))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x559 (= (_ bv0 8) ((_ extract 7 0) (_ bv0 32)))))
(not $x559)))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x564 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 32)))))
(not $x564)))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x325 (bvult (_ bv0 32) (_ bv65536 32))))
(not $x325)))
(check-sat)
(pop 1)
; lemma: node 74 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let (($x554 (= (bvadd (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) (bvmul ?x545 (_ bv65536 32))) (_ bv0 32)) ?x562)))
(not $x554)))))
(check-sat)
(pop 1)
; lemma: node 75 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 78 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x323 (bvmul (_ bv256 32) ?x324)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x340 (bvmul (_ bv65536 32) ?x511)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x488 (bvadd (bvadd (bvadd (bvadd (bvadd ?x425 ?x340) ?x349) ?x472) ?x323) ?x545)))
(let (($x535 (= (bvadd ?x545 ?x471 ?x349 ?x510 ?x323 ?x472 ?x340) ?x488)))
(not $x535)))))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 24))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 23 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (let ((?x436 (concat x0 x1)))
(let (($x284 (= ?x436 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x284))))
(check-sat)
(pop 1)
; lemma: node 83 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 83 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 83 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 83 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 24))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 23 0) y1)))
(assert
 (bvult y1 (_ bv16777216 32)))
(assert
 (let ((?x420 (concat x0 x1)))
(let (($x275 (= ?x420 (bvadd (bvmul y0 (_ bv16777216 32)) y1))))
(not $x275))))
(check-sat)
(pop 1)
; lemma: node 85 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x559 (= (_ bv0 8) ((_ extract 7 0) (_ bv0 32)))))
(not $x559)))
(check-sat)
(pop 1)
; lemma: node 85 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x317 (bvadd ?x464 ?x469)))
(let ((?x339 ((_ zero_extend 16) leaf_1)))
(let ((?x351 ((_ zero_extend 16) leaf_5)))
(let ((?x433 ((_ zero_extend 16) leaf_3)))
(let ((?x326 (bvmul (_ bv5 24) ?x433)))
(let ((?x594 ((_ zero_extend 16) leaf_0)))
(let ((?x329 (bvmul (_ bv65536 24) ?x594)))
(let ((?x25 (bvadd (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4)) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x21 (bvadd (bvadd (bvadd (bvadd ?x25 ?x329) ?x326) ?x351) ?x339)))
(let (($x16 (= ?x21 ((_ extract 23 0) ?x317))))
(not $x16))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 85 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x317 (bvadd ?x464 ?x469)))
(let (($x15 (bvult ?x317 (_ bv16777216 32))))
(not $x15))))))))))
(check-sat)
(pop 1)
; lemma: node 85 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x317 (bvadd ?x464 ?x469)))
(let (($x610 (= (bvadd (bvmul (_ bv0 32) (_ bv16777216 32)) ?x317) ?x317)))
(not $x610))))))))))
(check-sat)
(pop 1)
; lemma: node 90 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 90 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 90 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 90 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: node 91 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 91 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 91 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 91 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: node 96 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x365 (bvmul (_ bv256 32) ?x511)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x411 (bvadd (bvadd ?x464 ?x365) ?x469)))
(let (($x512 (= (bvadd (bvadd ?x464 ?x469) ?x365) ?x411)))
(not $x512))))))))))))
(check-sat)
(pop 1)
; lemma: node 100 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 100 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 100 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 100 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: node 105 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 105 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 105 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 105 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: node 107 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x611 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x611)))
(check-sat)
(pop 1)
; lemma: node 108 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x338 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x338)))
(check-sat)
(pop 1)
; lemma: node 108 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 108 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 108 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x547 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x545) ?x545)))
(not $x547))))
(check-sat)
(pop 1)
; lemma: node 113 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 21))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 3))
(assert
 (= x0 ((_ extract 20 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 2 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv8 32)))
(assert
 (let ((?x352 (concat x0 x1 x2)))
(let (($x391 (= ?x352 (bvadd (bvadd (bvmul y0 (_ bv2048 32)) (bvmul y1 (_ bv8 32))) y2))))
(not $x391))))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x528 (= (_ bv0 21) ((_ extract 20 0) (_ bv0 32)))))
(not $x528)))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x474 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 32)))))
(not $x474)))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x473 (bvult (_ bv0 32) (_ bv8 32))))
(not $x473)))
(check-sat)
(pop 1)
; lemma: node 117 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x642 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv2048 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv8 32))) (_ bv0 32))))
(let (($x634 (= ?x642 (bvmul (_ bv8 32) ((_ zero_extend 24) leaf_0)))))
(not $x634))))
(check-sat)
(pop 1)
; lemma: node 122 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 123 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x643 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x643)))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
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
 (let ((?x759 (concat x0 x1)))
(let (($x761 (= ?x759 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x761))))
(check-sat)
(pop 1)
; lemma: node 124 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x697 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x697)))
(check-sat)
(pop 1)
; lemma: node 124 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x455 ((_ zero_extend 56) leaf_0)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x629 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x390 (bvadd (bvadd ?x629 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x366 (bvadd (bvadd (bvadd ?x390 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x455)))
(let ((?x480 ((_ extract 31 0) ?x366)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x323 (bvmul (_ bv256 32) ?x324)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x340 (bvmul (_ bv65536 32) ?x511)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x488 (bvadd (bvadd (bvadd (bvadd (bvadd ?x425 ?x340) ?x349) ?x472) ?x323) ?x545)))
(let (($x616 (= ?x488 ?x480)))
(not $x616)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 124 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x455 ((_ zero_extend 56) leaf_0)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x629 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x390 (bvadd (bvadd ?x629 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x366 (bvadd (bvadd (bvadd ?x390 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x455)))
(let (($x617 (bvult ?x366 (_ bv4294967296 64))))
(not $x617))))))))
(check-sat)
(pop 1)
; lemma: node 124 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x455 ((_ zero_extend 56) leaf_0)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x629 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x390 (bvadd (bvadd ?x629 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x366 (bvadd (bvadd (bvadd ?x390 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x455)))
(let (($x618 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x366) ?x366)))
(not $x618))))))))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 22))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 2))
(assert
 (= x0 ((_ extract 21 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv4 32)))
(assert
 (let ((?x737 (concat x0 x1 x2)))
(let (($x743 (= ?x737 (bvadd (bvadd (bvmul y0 (_ bv1024 32)) (bvmul y1 (_ bv4 32))) y2))))
(not $x743))))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x745 (= (_ bv0 22) ((_ extract 21 0) (_ bv0 32)))))
(not $x745)))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x876 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 32)))))
(not $x876)))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x884 (bvult (_ bv0 32) (_ bv4 32))))
(not $x884)))
(check-sat)
(pop 1)
; lemma: node 126 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x635 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv1024 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv4 32))) (_ bv0 32))))
(let (($x644 (= ?x635 (bvmul (_ bv4 32) ((_ zero_extend 24) leaf_0)))))
(not $x644))))
(check-sat)
(pop 1)
; lemma: node 130 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 131 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x890 (bvadd (bvadd (bvadd ?x425 ?x349) ?x324) ?x545)))
(let ((?x765 (bvadd ?x545 ?x469 ?x484 (bvneg ?x430) ?x324 (bvmul (_ bv8 32) ?x430) (bvmul (_ bv4 32) ?x484) (bvmul (_ bv2 32) ?x469))))
(let (($x730 (= ?x765 ?x890)))
(not $x730))))))))))))))
(check-sat)
(pop 1)
; lemma: node 133 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 134 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x677 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x677)))
(check-sat)
(pop 1)
; lemma: node 135 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x697 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x697)))
(check-sat)
(pop 1)
; lemma: node 135 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x626 ((_ zero_extend 56) leaf_1)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x396 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x527 (bvadd (bvadd ?x396 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x619 (bvadd (bvadd (bvadd ?x527 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x626)))
(let ((?x718 ((_ extract 31 0) ?x619)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x365 (bvmul (_ bv256 32) ?x511)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x411 (bvadd (bvadd ?x464 ?x365) ?x469)))
(let (($x715 (= ?x411 ?x718)))
(not $x715))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 135 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x626 ((_ zero_extend 56) leaf_1)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x396 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x527 (bvadd (bvadd ?x396 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x619 (bvadd (bvadd (bvadd ?x527 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x626)))
(let (($x360 (bvult ?x619 (_ bv4294967296 64))))
(not $x360))))))))
(check-sat)
(pop 1)
; lemma: node 135 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x626 ((_ zero_extend 56) leaf_1)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x396 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x527 (bvadd (bvadd ?x396 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x619 (bvadd (bvadd (bvadd ?x527 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x626)))
(let (($x747 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x619) ?x619)))
(not $x747))))))))
(check-sat)
(pop 1)
; lemma: node 136 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 138 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 139 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x886 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x886)))
(check-sat)
(pop 1)
; lemma: node 142 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x365 (bvmul (_ bv256 32) ?x511)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x562 (bvmul (_ bv65536 32) ?x545)))
(let ((?x483 (bvadd (bvmul (_ bv7 32) ((_ zero_extend 24) leaf_4)) (bvmul (_ bv3 32) ((_ zero_extend 24) leaf_2)))))
(let ((?x464 (bvadd (bvadd (bvadd ?x483 ?x562) (bvmul (_ bv5 32) ((_ zero_extend 24) leaf_3))) ?x472)))
(let ((?x411 (bvadd (bvadd ?x464 ?x365) ?x469)))
(let ((?x626 ((_ zero_extend 56) leaf_1)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x396 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_4)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x527 (bvadd (bvadd ?x396 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_0))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x619 (bvadd (bvadd (bvadd ?x527 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x626)))
(let ((?x718 ((_ extract 31 0) ?x619)))
(let (($x883 (= ?x718 ?x411)))
(not $x883))))))))))))))))))
(check-sat)
(pop 1)
; lemma: rule 8 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 23))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 32))
(declare-fun x2 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 22 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 0 0) y2)))
(assert
 (bvult y1 (_ bv256 32)))
(assert
 (bvult y2 (_ bv2 32)))
(assert
 (let ((?x938 (concat x0 x1 x2)))
(let (($x941 (= ?x938 (bvadd (bvadd (bvmul y0 (_ bv512 32)) (bvmul y1 (_ bv2 32))) y2))))
(not $x941))))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x921 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 32)))))
(not $x921)))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x543 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x543)))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let (($x542 (bvult ?x545 (_ bv256 32))))
(not $x542))))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x924 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 32)))))
(not $x924)))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x918 (bvult (_ bv0 32) (_ bv2 32))))
(not $x918)))
(check-sat)
(pop 1)
; lemma: node 150 (concat, rule 8) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x639 (bvadd (bvadd (bvmul (_ bv0 32) (_ bv512 32)) (bvmul ((_ zero_extend 24) leaf_0) (_ bv2 32))) (_ bv0 32))))
(let (($x637 (= ?x639 (bvmul (_ bv2 32) ((_ zero_extend 24) leaf_0)))))
(not $x637))))
(check-sat)
(pop 1)
; lemma: rule 9 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 16))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 15 0) y1)))
(assert
 (bvult y1 (_ bv65536 24)))
(assert
 (let ((?x893 (concat x0 x1)))
(let (($x631 (= ?x893 (bvadd (bvmul y0 (_ bv65536 24)) y1))))
(not $x631))))
(check-sat)
(pop 1)
; lemma: node 151 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 151 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 151 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x881 (bvult (_ bv0 24) (_ bv65536 24))))
(not $x881)))
(check-sat)
(pop 1)
; lemma: node 151 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let ((?x329 (bvmul (_ bv65536 24) ?x594)))
(let (($x328 (= (bvadd (bvmul ?x594 (_ bv65536 24)) (_ bv0 24)) ?x329)))
(not $x328)))))
(check-sat)
(pop 1)
; lemma: node 157 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: rule 10 (extract)
(push 1)
; benchmark generated from python API
(declare-fun x0 () (_ BitVec 32))
(assert
 (bvult x0 (_ bv16777216 32)))
(assert
 (let (($x917 (= ((_ extract 31 24) x0) (_ bv0 8))))
(not $x917)))
(check-sat)
(pop 1)
; lemma: node 158 (extract, rule 10) bound 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x890 (bvadd (bvadd (bvadd ?x425 ?x349) ?x324) ?x545)))
(let (($x550 (bvult ?x890 (_ bv16777216 32))))
(not $x550)))))))))))))
(check-sat)
(pop 1)
; lemma: node 168 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x899 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x899)))
(check-sat)
(pop 1)
; lemma: node 171 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x676 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x676)))
(check-sat)
(pop 1)
; lemma: node 174 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x878 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x878)))
(check-sat)
(pop 1)
; lemma: node 181 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: node 182 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 182 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 182 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 182 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x376 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x594) ?x594)))
(not $x376))))
(check-sat)
(pop 1)
; lemma: node 185 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x323 (bvmul (_ bv256 32) ?x324)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x340 (bvmul (_ bv65536 32) ?x511)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x488 (bvadd (bvadd (bvadd (bvadd (bvadd ?x425 ?x340) ?x349) ?x472) ?x323) ?x545)))
(let ((?x455 ((_ zero_extend 56) leaf_0)))
(let ((?x592 ((_ zero_extend 56) leaf_5)))
(let ((?x629 (bvadd (bvmul (_ bv7 64) ((_ zero_extend 56) leaf_3)) (bvmul (_ bv3 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x390 (bvadd (bvadd ?x629 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv5 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x366 (bvadd (bvadd (bvadd ?x390 ?x592) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_4))) ?x455)))
(let ((?x480 ((_ extract 31 0) ?x366)))
(let (($x897 (= ?x480 ?x488)))
(not $x897)))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 186 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x545 ((_ zero_extend 24) leaf_0)))
(let ((?x324 ((_ zero_extend 24) leaf_4)))
(let ((?x323 (bvmul (_ bv256 32) ?x324)))
(let ((?x472 ((_ zero_extend 24) leaf_5)))
(let ((?x484 ((_ zero_extend 24) leaf_2)))
(let ((?x349 (bvmul (_ bv5 32) ?x484)))
(let ((?x511 ((_ zero_extend 24) leaf_6)))
(let ((?x340 (bvmul (_ bv65536 32) ?x511)))
(let ((?x469 ((_ zero_extend 24) leaf_1)))
(let ((?x471 (bvmul (_ bv3 32) ?x469)))
(let ((?x430 ((_ zero_extend 24) leaf_3)))
(let ((?x510 (bvmul (_ bv7 32) ?x430)))
(let ((?x425 (bvadd ?x510 ?x471)))
(let ((?x488 (bvadd (bvadd (bvadd (bvadd (bvadd ?x425 ?x340) ?x349) ?x472) ?x323) ?x545)))
(let (($x880 (= (and (distinct ?x488 ?x488) true) false)))
(not $x880)))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 188 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x380 (= (_ bv0 16) ((_ extract 15 0) (_ bv0 24)))))
(not $x380)))
(check-sat)
(pop 1)
; lemma: node 188 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 188 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 188 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x376 (= (bvadd (bvmul (_ bv0 24) (_ bv256 24)) ?x594) ?x594)))
(not $x376))))
(check-sat)
(pop 1)
; lemma: node 194 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x372 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x372)))
(check-sat)
(pop 1)
; lemma: rule 11 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 15))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 1))
(assert
 (= x0 ((_ extract 14 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 0 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv2 24)))
(assert
 (let ((?x907 (concat x0 x1 x2)))
(let (($x947 (= ?x907 (bvadd (bvadd (bvmul y0 (_ bv512 24)) (bvmul y1 (_ bv2 24))) y2))))
(not $x947))))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x950 (= (_ bv0 15) ((_ extract 14 0) (_ bv0 24)))))
(not $x950)))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x951 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 24)))))
(not $x951)))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x952 (bvult (_ bv0 24) (_ bv2 24))))
(not $x952)))
(check-sat)
(pop 1)
; lemma: node 259 (concat, rule 11) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x977 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv512 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv2 24))) (_ bv0 24))))
(let (($x965 (= ?x977 (bvmul (_ bv2 24) ((_ zero_extend 16) leaf_0)))))
(not $x965))))
(check-sat)
(pop 1)
; lemma: node 260 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let ((?x431 ((_ zero_extend 16) leaf_4)))
(let ((?x806 (bvadd (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_1)))))
(let ((?x837 (bvadd (bvadd (bvadd ?x806 (bvmul (_ bv5 24) ((_ zero_extend 16) leaf_2))) ?x431) ?x594)))
(let ((?x335 ((_ zero_extend 16) leaf_2)))
(let ((?x339 ((_ zero_extend 16) leaf_1)))
(let ((?x868 (bvadd ?x594 ?x339 ?x335 (bvneg ((_ zero_extend 16) leaf_3)) ?x431 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_3)) (bvmul (_ bv4 24) ?x335) (bvmul (_ bv2 24) ?x339))))
(let (($x978 (= ?x868 ?x837)))
(not $x978))))))))))
(check-sat)
(pop 1)
; lemma: node 261 (bvor)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x339 ((_ zero_extend 16) leaf_1)))
(let ((?x351 ((_ zero_extend 16) leaf_5)))
(let ((?x433 ((_ zero_extend 16) leaf_3)))
(let ((?x326 (bvmul (_ bv5 24) ?x433)))
(let ((?x594 ((_ zero_extend 16) leaf_0)))
(let ((?x329 (bvmul (_ bv65536 24) ?x594)))
(let ((?x25 (bvadd (bvmul (_ bv7 24) ((_ zero_extend 16) leaf_4)) (bvmul (_ bv3 24) ((_ zero_extend 16) leaf_2)))))
(let ((?x21 (bvadd (bvadd (bvadd (bvadd ?x25 ?x329) ?x326) ?x351) ?x339)))
(let (($x979 (= (bvor ?x329 (bvadd (bvadd (bvadd ?x25 ?x326) ?x351) ?x339)) ?x21)))
(not $x979)))))))))))
(check-sat)
(pop 1)
; lemma: rule 12 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 14))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 2))
(assert
 (= x0 ((_ extract 13 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 1 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv4 24)))
(assert
 (let ((?x851 (concat x0 x1 x2)))
(let (($x834 (= ?x851 (bvadd (bvadd (bvmul y0 (_ bv1024 24)) (bvmul y1 (_ bv4 24))) y2))))
(not $x834))))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x666 (= (_ bv0 14) ((_ extract 13 0) (_ bv0 24)))))
(not $x666)))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x845 (= (_ bv0 2) ((_ extract 1 0) (_ bv0 24)))))
(not $x845)))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x812 (bvult (_ bv0 24) (_ bv4 24))))
(not $x812)))
(check-sat)
(pop 1)
; lemma: node 263 (concat, rule 12) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x953 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv1024 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv4 24))) (_ bv0 24))))
(let (($x954 (= ?x953 (bvmul (_ bv4 24) ((_ zero_extend 16) leaf_0)))))
(not $x954))))
(check-sat)
(pop 1)
; lemma: rule 13 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 24))
(declare-fun x0 () (_ BitVec 13))
(declare-fun y1 () (_ BitVec 24))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 24))
(declare-fun x2 () (_ BitVec 3))
(assert
 (= x0 ((_ extract 12 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 2 0) y2)))
(assert
 (bvult y1 (_ bv256 24)))
(assert
 (bvult y2 (_ bv8 24)))
(assert
 (let ((?x869 (concat x0 x1 x2)))
(let (($x648 (= ?x869 (bvadd (bvadd (bvmul y0 (_ bv2048 24)) (bvmul y1 (_ bv8 24))) y2))))
(not $x648))))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x836 (= (_ bv0 13) ((_ extract 12 0) (_ bv0 24)))))
(not $x836)))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x399 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 16) leaf_0)))))
(not $x399)))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x594 ((_ zero_extend 16) leaf_0)))
(let (($x402 (bvult ?x594 (_ bv256 24))))
(not $x402))))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) link 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x665 (= (_ bv0 3) ((_ extract 2 0) (_ bv0 24)))))
(not $x665)))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) bound 2
(push 1)
; benchmark generated from python API
(assert
 (let (($x855 (bvult (_ bv0 24) (_ bv8 24))))
(not $x855)))
(check-sat)
(pop 1)
; lemma: node 266 (concat, rule 13) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x821 (bvadd (bvadd (bvmul (_ bv0 24) (_ bv2048 24)) (bvmul ((_ zero_extend 16) leaf_0) (_ bv8 24))) (_ bv0 24))))
(let (($x823 (= ?x821 (bvmul (_ bv8 24) ((_ zero_extend 16) leaf_0)))))
(not $x823))))
(check-sat)
(pop 1)
; lemma: node 501 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x826 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x826)))
(check-sat)
(pop 1)
