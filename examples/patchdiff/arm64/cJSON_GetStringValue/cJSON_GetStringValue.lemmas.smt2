; drdoom normalisation lemmas for the certificate of original cJSON_GetStringValue vs recovered cJSON_GetStringValue (aarch64)
; 58 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: 0cec3a11b1221dfd8bc3c741625c5aa285409f5f8b660dda935ac56bd87ab698
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 1724
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x145444 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x145444)))
(check-sat)
(pop 1)
; lemma: mask of leaf 69423
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4286 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x4286)))
(check-sat)
(pop 1)
; lemma: node 5793 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 21951 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x84446 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x84446)))
(check-sat)
(pop 1)
; lemma: node 26466 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 28027 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 29387 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 29565 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 29740 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 38706 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42716 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x42716)))
(check-sat)
(pop 1)
; lemma: node 41807 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x83528 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x83528)))
(check-sat)
(pop 1)
; lemma: node 41875 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 44350 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x57220 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x57220)))
(check-sat)
(pop 1)
; lemma: node 51476 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x142315 (= (bvsub (bvadd leaf_0 (_ bv32 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65575 64)))))
(not $x142315)))
(check-sat)
(pop 1)
; lemma: node 54738 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 55065 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x26298 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv32 64)) (bvadd leaf_0 (_ bv1114144 64)))))
(not $x26298)))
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
 (let ((?x95918 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x6068 (bvadd (bvadd (bvadd ?x95918 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x142480 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x158899 (= ?x142480 (bvadd ?x6068 y7))))
(not $x158899))))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x89348 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x89348)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x4695 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x4695)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x96519 ((_ zero_extend 56) leaf_1)))
(let (($x68773 (bvult ?x96519 (_ bv256 64))))
(not $x68773))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x101450 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x101450)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x50048 ((_ zero_extend 56) leaf_2)))
(let (($x56217 (bvult ?x50048 (_ bv256 64))))
(not $x56217))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x158046 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x158046)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x128619 ((_ zero_extend 56) leaf_3)))
(let (($x88892 (bvult ?x128619 (_ bv256 64))))
(not $x88892))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x64763 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x64763)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x94035 ((_ zero_extend 56) leaf_4)))
(let (($x94029 (bvult ?x94035 (_ bv256 64))))
(not $x94029))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x84532 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x84532)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x69570 ((_ zero_extend 56) leaf_5)))
(let (($x92588 (bvult ?x69570 (_ bv256 64))))
(not $x92588))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x128803 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x128803)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x87686 ((_ zero_extend 56) leaf_6)))
(let (($x128009 (bvult ?x87686 (_ bv256 64))))
(not $x128009))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x149187 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x149187)))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x141200 ((_ zero_extend 56) leaf_7)))
(let (($x65905 (bvult ?x141200 (_ bv256 64))))
(not $x65905))))
(check-sat)
(pop 1)
; lemma: node 58450 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x141200 ((_ zero_extend 56) leaf_7)))
(let ((?x106291 (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x46973 (bvadd (bvadd ?x106291 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x62794 (bvadd (bvadd ?x46973 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x94036 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x138128 (bvadd (bvadd ?x94036 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x116792 (bvadd (bvadd ?x138128 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x93406 (= (bvadd (bvadd ?x116792 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x141200) (bvadd (bvadd ?x62794 ?x141200) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x93406))))))))))
(check-sat)
(pop 1)
; lemma: node 64214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x92252 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x6597 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x41533 (= ?x6597 ?x92252)))
(not $x41533)))))
(check-sat)
(pop 1)
; lemma: node 70479 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 73156 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x73156 (and (distinct (_ bv0 64) (_ bv0 64)) true)))
(let (($x105321 (= $x73156 false)))
(not $x105321))))
(check-sat)
(pop 1)
; lemma: node 78292 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10076 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x10076)))
(check-sat)
(pop 1)
; lemma: node 80861 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 85930 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 86242 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x97275 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x97275)))
(check-sat)
(pop 1)
; lemma: node 107629 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x120273 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x120273)))
(check-sat)
(pop 1)
; lemma: node 112738 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x130710 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x130710)))
(check-sat)
(pop 1)
; lemma: node 119308 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 119722 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x82754 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x82754)))
(check-sat)
(pop 1)
; lemma: node 119723 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x131688 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x131688)))
(check-sat)
(pop 1)
; lemma: node 122127 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 122827 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x79907 ((_ zero_extend 56) leaf_0)))
(let ((?x62603 (bvadd (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x131846 (bvadd (bvadd ?x62603 (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x66165 (bvadd (bvadd ?x131846 (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x84803 (bvadd (bvadd ?x66165 ?x79907) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x112806 (= (and (distinct ?x84803 ?x84803) true) false)))
(not $x112806))))))))
(check-sat)
(pop 1)
; lemma: node 130845 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x16945 (bvadd leaf_0 (_ bv32 64))))
(let ((?x123305 (bvadd (_ bv32 64) leaf_0)))
(let (($x53785 (= ?x123305 ?x16945)))
(not $x53785)))))
(check-sat)
(pop 1)
; lemma: node 131542 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 132515 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 134351 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10291 (= (bvadd (_ bv24 64) leaf_0) (bvadd leaf_0 (_ bv24 64)))))
(not $x10291)))
(check-sat)
(pop 1)
; lemma: node 142352 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 147371 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 148743 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 150697 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 151113 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 151172 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
; lemma: node 156717 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x136162 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x136162)))
(check-sat)
(pop 1)
