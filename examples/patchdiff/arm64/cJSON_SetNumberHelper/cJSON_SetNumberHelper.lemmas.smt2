; drdoom normalisation lemmas for the certificate of original cJSON_SetNumberHelper vs recovered cJSON_SetNumberHelper (aarch64)
; 158 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e9fdcad6b631789989fa236987f323bba0193ccbdf741d5ebd1efab86ad1211b
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 1724
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x35673 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x35673)))
(check-sat)
(pop 1)
; lemma: mask of leaf 15620
(push 1)
; benchmark generated from python API
(assert
 (let (($x46764 (= (bvand ((_ extract 31 24) (_ bv2147483647 32)) (_ bv128 8)) (_ bv0 8))))
(not $x46764)))
(check-sat)
(pop 1)
; lemma: mask of leaf 22910
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_2 () (_ BitVec 6))
(declare-fun leaf_3 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let ((?x98356 (ite (not (or (not (= leaf_3 (_ bv0 58))) (= leaf_2 (bvadd leaf_1 (_ bv20 6))))) (_ bv0 16) leaf_0)))
(let (($x116516 (= (bvand ?x98356 (_ bv65535 16)) (_ bv0 16))))
(not $x116516))))
(check-sat)
(pop 1)
; lemma: mask of leaf 25710
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 48))
(declare-fun leaf_2 () (_ BitVec 16))
(declare-fun leaf_3 () (_ BitVec 15))
(declare-fun leaf_4 () (_ BitVec 49))
(declare-fun leaf_5 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x130153 (= leaf_1 (_ bv0 48))))
(let (($x131294 (not $x130153)))
(let (($x133927 (bvule (_ bv65496 16) leaf_2)))
(let (($x135113 (and $x130153 (bvule leaf_2 (_ bv49108 16)))))
(let (($x156654 (or (not (= leaf_4 (_ bv0 49))) (bvule (_ bv32728 15) leaf_3))))
(let (($x31510 (bvule leaf_5 (_ bv18446744073709551572 64))))
(let (($x99520 (not (and $x31510 $x156654))))
(let (($x37362 (= (bvand (ite (or $x99520 (not (or $x135113 $x133927 $x131294))) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x37362))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 45441
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_2 () (_ BitVec 6))
(declare-fun leaf_3 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let ((?x98356 (ite (not (or (not (= leaf_3 (_ bv0 58))) (= leaf_2 (bvadd leaf_1 (_ bv20 6))))) (_ bv0 16) leaf_0)))
(let (($x116516 (= (bvand ?x98356 (_ bv65535 16)) (_ bv0 16))))
(not $x116516))))
(check-sat)
(pop 1)
; lemma: mask of leaf 66342
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_2 () (_ BitVec 7))
(declare-fun leaf_3 () (_ BitVec 57))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x131519 (not (= leaf_3 (_ bv0 57)))))
(let (($x59981 (not (or $x131519 (bvule (_ bv67 7) (bvadd (bvadd leaf_2 (bvneg leaf_1)) (_ bv55 7)))))))
(let (($x33756 (= (bvand (ite $x59981 (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x33756)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 69423
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x90294 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x90294)))
(check-sat)
(pop 1)
; lemma: mask of leaf 71608
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 15))
(declare-fun leaf_1 () (_ BitVec 49))
(declare-fun leaf_2 () (_ BitVec 64))
(declare-fun leaf_3 () (_ BitVec 48))
(declare-fun leaf_4 () (_ BitVec 16))
(assert
 (let (($x139604 (and (bvule leaf_2 (_ bv18446744073709551560 64)) (or (not (= leaf_1 (_ bv0 49))) (bvule (_ bv32720 15) leaf_0)))))
(let (($x66131 (or (and (= leaf_3 (_ bv0 48)) (bvule leaf_4 (_ bv49096 16))) (bvule (_ bv65488 16) leaf_4) (not (= leaf_3 (_ bv0 48))))))
(let (($x41855 (= (bvand (ite (or (not $x66131) (not $x139604)) (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x41855)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 86015
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 52))
(declare-fun leaf_1 () (_ BitVec 11))
(assert
 (let (($x71081 (and (= leaf_1 (_ bv2047 11)) (not (= leaf_0 (_ bv0 52))))))
(let ((?x158530 (ite $x71081 (_ bv1 8) (_ bv0 8))))
(let (($x38804 (= (bvand ?x158530 (_ bv254 8)) (_ bv0 8))))
(not $x38804)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 89042
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 15))
(declare-fun leaf_2 () (_ BitVec 49))
(declare-fun leaf_3 () (_ BitVec 64))
(declare-fun leaf_4 () (_ BitVec 48))
(declare-fun leaf_5 () (_ BitVec 16))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x65987 (or (not (= leaf_2 (_ bv0 49))) (bvule (_ bv32720 15) leaf_1))))
(let (($x50390 (bvule leaf_3 (_ bv18446744073709551560 64))))
(let (($x149707 (not (and $x50390 $x65987))))
(let (($x35675 (= leaf_4 (_ bv0 48))))
(let (($x90025 (not $x35675)))
(let (($x136216 (bvule (_ bv65488 16) leaf_5)))
(let (($x48143 (and $x35675 (bvule leaf_5 (_ bv49096 16)))))
(let (($x112912 (= (bvand (ite (or (not (or $x48143 $x136216 $x90025)) $x149707) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x112912))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 100606
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x17379 ((_ zero_extend 1) leaf_1)))
(let ((?x149794 (bvadd ?x17379 (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)))))
(let ((?x31294 ((_ to_fp 11 53) ?x149794)))
(let (($x60102 (= (bvand (ite (fp.lt ?x31294 (fp #b1 #b10000011110 #x0000000000000)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x60102))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 116118
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 48))
(declare-fun leaf_1 () (_ BitVec 16))
(declare-fun leaf_2 () (_ BitVec 15))
(declare-fun leaf_3 () (_ BitVec 49))
(declare-fun leaf_4 () (_ BitVec 64))
(assert
 (let (($x96342 (or (and (= leaf_0 (_ bv0 48)) (bvule leaf_1 (_ bv49108 16))) (bvule (_ bv65496 16) leaf_1) (not (= leaf_0 (_ bv0 48))))))
(let (($x135900 (and (bvule leaf_4 (_ bv18446744073709551572 64)) (or (not (= leaf_3 (_ bv0 49))) (bvule (_ bv32728 15) leaf_2)))))
(let (($x143574 (= (bvand (ite (or (not $x135900) (not $x96342)) (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x143574)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 122785
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x17379 ((_ zero_extend 1) leaf_1)))
(let ((?x149794 (bvadd ?x17379 (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)))))
(let ((?x31294 ((_ to_fp 11 53) ?x149794)))
(let (($x5223 (= (bvand (ite (fp.leq (fp #b0 #b10000011110 #x0000000000000) ?x31294) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x5223))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 158895
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_2 () (_ BitVec 7))
(declare-fun leaf_3 () (_ BitVec 57))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x131519 (not (= leaf_3 (_ bv0 57)))))
(let (($x59981 (not (or $x131519 (bvule (_ bv67 7) (bvadd (bvadd leaf_2 (bvneg leaf_1)) (_ bv55 7)))))))
(let (($x33756 (= (bvand (ite $x59981 (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x33756)))))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 63))
(declare-fun x0 () (_ BitVec 11))
(declare-fun y1 () (_ BitVec 63))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 63))
(declare-fun x2 () (_ BitVec 51))
(assert
 (= x0 ((_ extract 10 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 50 0) y2)))
(assert
 (bvult y1 (_ bv2 63)))
(assert
 (bvult y2 (_ bv2251799813685248 63)))
(assert
 (let ((?x124752 (concat x0 x1 x2)))
(let (($x19683 (= ?x124752 (bvadd (bvadd (bvmul y0 (_ bv4503599627370496 63)) (bvmul y1 (_ bv2251799813685248 63))) y2))))
(not $x19683))))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let (($x28115 (= leaf_0 ((_ extract 10 0) ((_ zero_extend 52) leaf_0)))))
(not $x28115)))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x89329 (= (_ bv1 1) ((_ extract 0 0) (_ bv1 63)))))
(not $x89329)))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x100633 (bvult (_ bv1 63) (_ bv2 63))))
(not $x100633)))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let (($x93189 (= leaf_1 ((_ extract 50 0) ((_ zero_extend 12) leaf_1)))))
(not $x93189)))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let ((?x41803 ((_ zero_extend 12) leaf_1)))
(let (($x20054 (bvult ?x41803 (_ bv2251799813685248 63))))
(not $x20054))))
(check-sat)
(pop 1)
; lemma: node 613 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 11))
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let ((?x46625 (bvadd (bvadd ((_ zero_extend 12) leaf_1) (bvmul (_ bv4503599627370496 63) ((_ zero_extend 52) leaf_0))) (_ bv2251799813685248 63))))
(let ((?x41803 ((_ zero_extend 12) leaf_1)))
(let ((?x141132 (bvadd (bvadd (bvmul ((_ zero_extend 52) leaf_0) (_ bv4503599627370496 63)) (bvmul (_ bv1 63) (_ bv2251799813685248 63))) ?x41803)))
(let (($x38024 (= ?x141132 ?x46625)))
(not $x38024))))))
(check-sat)
(pop 1)
; lemma: node 617 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 8213 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 10076 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 11337 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 11736 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 17754 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 21547 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x114408 (= (bvadd (_ bv18446744073708437559 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073708437559 64)))))
(not $x114408)))
(check-sat)
(pop 1)
; lemma: node 22441 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 23196 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: rule 1 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv16777216 32))))
(assert
 (let ((?x129891 ((_ extract 7 0) y0)))
(let (($x119244 (= ((_ extract 31 24) x0) ?x129891)))
(not $x119244))))
(check-sat)
(pop 1)
; lemma: node 25012 (extract, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x68481 (= (_ bv2147483648 32) (bvmul (_ bv128 32) (_ bv16777216 32)))))
(not $x68481)))
(check-sat)
(pop 1)
; lemma: node 25012 (extract, rule 1) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x10006 (= (_ bv128 8) ((_ extract 7 0) (_ bv128 32)))))
(not $x10006)))
(check-sat)
(pop 1)
; lemma: node 25882 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 25965 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 26392 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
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
 (let ((?x129933 (concat x0 x1)))
(let (($x19865 (= ?x129933 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x19865))))
(check-sat)
(pop 1)
; lemma: node 26625 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x56216 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x56216)))
(check-sat)
(pop 1)
; lemma: node 26625 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x36511 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x36511)))
(check-sat)
(pop 1)
; lemma: node 26625 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x127158 (bvult ?x73089 (_ bv256 32))))
(not $x127158))))
(check-sat)
(pop 1)
; lemma: node 26625 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x2027 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x73089) ?x73089)))
(not $x2027))))
(check-sat)
(pop 1)
; lemma: node 27565 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 29793 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 30903 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 32833 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x141697 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x141697)))
(check-sat)
(pop 1)
; lemma: node 33646 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 38564 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x113281 (= (bvadd (_ bv43 64) leaf_0) (bvadd leaf_0 (_ bv43 64)))))
(not $x113281)))
(check-sat)
(pop 1)
; lemma: node 41377 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38350 (= (bvadd (_ bv55 64) leaf_0) (bvadd leaf_0 (_ bv55 64)))))
(not $x38350)))
(check-sat)
(pop 1)
; lemma: node 43942 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x56216 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x56216)))
(check-sat)
(pop 1)
; lemma: node 43942 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x36511 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x36511)))
(check-sat)
(pop 1)
; lemma: node 43942 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x127158 (bvult ?x73089 (_ bv256 32))))
(not $x127158))))
(check-sat)
(pop 1)
; lemma: node 43942 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x2027 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x73089) ?x73089)))
(not $x2027))))
(check-sat)
(pop 1)
; lemma: node 46546 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x46546 ((_ extract 7 0) (_ bv2147483647 32))))
(let (($x70571 (= (_ bv255 8) ?x46546)))
(not $x70571))))
(check-sat)
(pop 1)
; lemma: node 46687 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x53894 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x53894)))
(check-sat)
(pop 1)
; lemma: node 47603 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 58811 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x20294 (bvadd leaf_0 (_ bv48 64))))
(let ((?x69951 (bvadd (_ bv48 64) leaf_0)))
(let (($x96670 (= ?x69951 ?x20294)))
(not $x96670)))))
(check-sat)
(pop 1)
; lemma: node 60199 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 64214 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x9850 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x86021 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x17679 (= ?x86021 ?x9850)))
(not $x17679)))))
(check-sat)
(pop 1)
; lemma: node 64543 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x96824 (bvadd leaf_0 (_ bv40 64))))
(let ((?x28114 (bvadd (_ bv40 64) leaf_0)))
(let (($x38680 (= ?x28114 ?x96824)))
(not $x38680)))))
(check-sat)
(pop 1)
; lemma: node 64763 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 65491 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 71135 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 75452 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x128995 (= (bvsub (bvadd leaf_0 (_ bv48 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65591 64)))))
(not $x128995)))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 32))
(declare-fun x1 () (_ BitVec 31))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 30 0) y1)))
(assert
 (bvult y1 (_ bv2147483648 32)))
(assert
 (let ((?x36933 (concat x0 x1)))
(let (($x83687 (= ?x36933 (bvadd (bvmul y0 (_ bv2147483648 32)) y1))))
(not $x83687))))
(check-sat)
(pop 1)
; lemma: node 77449 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x59469 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x59469)))
(check-sat)
(pop 1)
; lemma: node 77449 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x101870 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x101870)))
(check-sat)
(pop 1)
; lemma: node 77449 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x131611 ((_ zero_extend 1) leaf_1)))
(let (($x65140 (bvult ?x131611 (_ bv2147483648 32))))
(not $x65140))))
(check-sat)
(pop 1)
; lemma: node 77449 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x131611 ((_ zero_extend 1) leaf_1)))
(let ((?x68042 (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ?x131611)))
(let (($x12740 (= ?x68042 (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ?x131611))))
(not $x12740)))))
(check-sat)
(pop 1)
; lemma: node 77925 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: rule 4 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv65536 32))))
(assert
 (let ((?x129891 ((_ extract 7 0) y0)))
(let (($x41059 (= ((_ extract 23 16) x0) ?x129891)))
(not $x41059))))
(check-sat)
(pop 1)
; lemma: node 77992 (extract, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x38357 (= (_ bv2147483648 32) (bvmul (_ bv32768 32) (_ bv65536 32)))))
(not $x38357)))
(check-sat)
(pop 1)
; lemma: node 77992 (extract, rule 4) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x119284 (= (_ bv0 8) ((_ extract 7 0) (_ bv32768 32)))))
(not $x119284)))
(check-sat)
(pop 1)
; lemma: node 78556 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 79810 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x80599 (bvmul (_ bv127 7) leaf_0)))
(let (($x125455 (= ?x80599 (bvneg leaf_0))))
(not $x125455))))
(check-sat)
(pop 1)
; lemma: node 79923 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 80606 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x118007 (= (bvsub (bvadd leaf_0 (_ bv40 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65579 64)))))
(not $x118007)))
(check-sat)
(pop 1)
; lemma: node 81824 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 31))
(declare-fun x0 () (_ BitVec 23))
(declare-fun y1 () (_ BitVec 31))
(declare-fun x1 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 22 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (bvult y1 (_ bv256 31)))
(assert
 (let ((?x28672 (concat x0 x1)))
(let (($x91714 (= ?x28672 (bvadd (bvmul y0 (_ bv256 31)) y1))))
(not $x91714))))
(check-sat)
(pop 1)
; lemma: node 83201 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x114375 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x114375)))
(check-sat)
(pop 1)
; lemma: node 83201 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x140367 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x140367)))
(check-sat)
(pop 1)
; lemma: node 83201 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x132644 (bvult ?x4528 (_ bv256 31))))
(not $x132644))))
(check-sat)
(pop 1)
; lemma: node 83201 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x122475 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x4528) ?x4528)))
(not $x122475))))
(check-sat)
(pop 1)
; lemma: node 86242 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x156409 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x156409)))
(check-sat)
(pop 1)
; lemma: node 87686 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 88284 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x82315 (= (bvadd (_ bv50 64) leaf_0) (bvadd leaf_0 (_ bv50 64)))))
(not $x82315)))
(check-sat)
(pop 1)
; lemma: node 89173 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 92418 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x132529 (= (bvadd (_ bv53 64) leaf_0) (bvadd leaf_0 (_ bv53 64)))))
(not $x132529)))
(check-sat)
(pop 1)
; lemma: node 92588 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x133335 ((_ extract 7 0) leaf_0)))
(let ((?x132155 ((_ extract 7 0) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x74597 (= ?x132155 ?x133335)))
(not $x74597)))))
(check-sat)
(pop 1)
; lemma: node 92668 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 93945 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x126067 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x126067)))
(check-sat)
(pop 1)
; lemma: node 96295 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 96507 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 96635 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 97275 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 98216 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x56216 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x56216)))
(check-sat)
(pop 1)
; lemma: node 98216 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x36511 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x36511)))
(check-sat)
(pop 1)
; lemma: node 98216 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x127158 (bvult ?x73089 (_ bv256 32))))
(not $x127158))))
(check-sat)
(pop 1)
; lemma: node 98216 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x73089 ((_ zero_extend 24) leaf_0)))
(let (($x2027 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x73089) ?x73089)))
(not $x2027))))
(check-sat)
(pop 1)
; lemma: rule 6 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (let ((?x25179 (bvmul y0 (_ bv256 32))))
 (= x0 ?x25179)))
(assert
 (let ((?x129891 ((_ extract 7 0) y0)))
(let (($x108224 (= ((_ extract 15 8) x0) ?x129891)))
(not $x108224))))
(check-sat)
(pop 1)
; lemma: node 99856 (extract, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x153970 (= (_ bv2147483648 32) (bvmul (_ bv8388608 32) (_ bv256 32)))))
(not $x153970)))
(check-sat)
(pop 1)
; lemma: node 99856 (extract, rule 6) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x158757 (= (_ bv0 8) ((_ extract 7 0) (_ bv8388608 32)))))
(not $x158757)))
(check-sat)
(pop 1)
; lemma: node 100632 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x53894 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x53894)))
(check-sat)
(pop 1)
; lemma: node 102604 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x86700 (= (bvadd (_ bv51 64) leaf_0) (bvadd leaf_0 (_ bv51 64)))))
(not $x86700)))
(check-sat)
(pop 1)
; lemma: node 103602 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 105156 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x114375 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x114375)))
(check-sat)
(pop 1)
; lemma: node 105156 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x140367 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x140367)))
(check-sat)
(pop 1)
; lemma: node 105156 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x132644 (bvult ?x4528 (_ bv256 31))))
(not $x132644))))
(check-sat)
(pop 1)
; lemma: node 105156 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x122475 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x4528) ?x4528)))
(not $x122475))))
(check-sat)
(pop 1)
; lemma: node 106291 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 106789 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59258 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x59258)))
(check-sat)
(pop 1)
; lemma: node 106890 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let (($x31050 (= (bvadd (_ bv55 7) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv55 7)))))
(not $x31050)))
(check-sat)
(pop 1)
; lemma: node 107070 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x141697 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x141697)))
(check-sat)
(pop 1)
; lemma: node 108800 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3519 (= (bvadd (_ bv54 64) leaf_0) (bvadd leaf_0 (_ bv54 64)))))
(not $x3519)))
(check-sat)
(pop 1)
; lemma: node 112586 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x112586 ((_ extract 7 0) (_ bv2147483648 32))))
(let (($x6034 (= (_ bv0 8) ?x112586)))
(not $x6034))))
(check-sat)
(pop 1)
; lemma: node 113696 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let ((?x38337 (bvneg ?x4528)))
(let (($x84525 (= (bvmul (_ bv2147483647 31) ?x4528) ?x38337)))
(not $x84525)))))
(check-sat)
(pop 1)
; lemma: node 116202 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x118086 (= (bvadd (_ bv42 64) leaf_0) (bvadd leaf_0 (_ bv42 64)))))
(not $x118086)))
(check-sat)
(pop 1)
; lemma: node 119889 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x141697 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x141697)))
(check-sat)
(pop 1)
; lemma: node 120273 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 123448 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x152438 (= (bvadd (_ bv52 64) leaf_0) (bvadd leaf_0 (_ bv52 64)))))
(not $x152438)))
(check-sat)
(pop 1)
; lemma: node 124071 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x133335 ((_ extract 7 0) leaf_0)))
(let ((?x17525 ((_ extract 7 0) (bvadd ((_ zero_extend 1) leaf_0) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1))))))
(let (($x36460 (= ?x17525 ?x133335)))
(not $x36460)))))
(check-sat)
(pop 1)
; lemma: node 128009 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 129565 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x148786 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv60 64)) (bvadd leaf_0 (_ bv1114172 64)))))
(not $x148786)))
(check-sat)
(pop 1)
; lemma: node 129943 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let (($x21093 (= (bvadd (_ bv20 6) leaf_0) (bvadd leaf_0 (_ bv20 6)))))
(not $x21093)))
(check-sat)
(pop 1)
; lemma: node 132150 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let ((?x38337 (bvneg ?x4528)))
(let (($x84525 (= (bvmul (_ bv2147483647 31) ?x4528) ?x38337)))
(not $x84525)))))
(check-sat)
(pop 1)
; lemma: node 133244 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 134960 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x54400 (= (bvadd (_ bv41 64) leaf_0) (bvadd leaf_0 (_ bv41 64)))))
(not $x54400)))
(check-sat)
(pop 1)
; lemma: rule 7 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 63))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 62 0) y1)))
(assert
 (bvult y1 (_ bv9223372036854775808 64)))
(assert
 (let ((?x36550 (concat x0 x1)))
(let (($x101211 (= ?x36550 (bvadd (bvmul y0 (_ bv9223372036854775808 64)) y1))))
(not $x101211))))
(check-sat)
(pop 1)
; lemma: node 136352 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x68089 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x68089)))
(check-sat)
(pop 1)
; lemma: node 136352 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let (($x124203 (= leaf_1 ((_ extract 62 0) ((_ zero_extend 1) leaf_1)))))
(not $x124203)))
(check-sat)
(pop 1)
; lemma: node 136352 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x17379 ((_ zero_extend 1) leaf_1)))
(let (($x74703 (bvult ?x17379 (_ bv9223372036854775808 64))))
(not $x74703))))
(check-sat)
(pop 1)
; lemma: node 136352 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x17379 ((_ zero_extend 1) leaf_1)))
(let ((?x149794 (bvadd ?x17379 (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)))))
(let (($x20459 (= (bvadd (bvmul ((_ zero_extend 63) leaf_0) (_ bv9223372036854775808 64)) ?x17379) ?x149794)))
(not $x20459)))))
(check-sat)
(pop 1)
; lemma: node 136889 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x104686 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x113773 (= ?x104686 (bvneg leaf_0))))
(not $x113773))))
(check-sat)
(pop 1)
; lemma: node 138100 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x59469 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x59469)))
(check-sat)
(pop 1)
; lemma: node 138100 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x101870 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x101870)))
(check-sat)
(pop 1)
; lemma: node 138100 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x131611 ((_ zero_extend 1) leaf_1)))
(let (($x65140 (bvult ?x131611 (_ bv2147483648 32))))
(not $x65140))))
(check-sat)
(pop 1)
; lemma: node 138100 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x131611 ((_ zero_extend 1) leaf_1)))
(let ((?x68042 (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ?x131611)))
(let (($x131416 (= ?x68042 (bvadd ?x131611 (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0))))))
(not $x131416)))))
(check-sat)
(pop 1)
; lemma: node 141200 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 128))
(assert
 (let (($x14124 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x14124)))
(check-sat)
(pop 1)
; lemma: node 142577 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 143130 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let ((?x38337 (bvneg ?x4528)))
(let (($x84525 (= (bvmul (_ bv2147483647 31) ?x4528) ?x38337)))
(not $x84525)))))
(check-sat)
(pop 1)
; lemma: node 143632 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49610 (= (bvadd (_ bv18446744073708437547 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073708437547 64)))))
(not $x49610)))
(check-sat)
(pop 1)
; lemma: node 146189 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 149187 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 149340 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 149428 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 151792 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x114375 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x114375)))
(check-sat)
(pop 1)
; lemma: node 151792 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x140367 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x140367)))
(check-sat)
(pop 1)
; lemma: node 151792 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x132644 (bvult ?x4528 (_ bv256 31))))
(not $x132644))))
(check-sat)
(pop 1)
; lemma: node 151792 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x4528 ((_ zero_extend 23) leaf_0)))
(let (($x122475 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x4528) ?x4528)))
(not $x122475))))
(check-sat)
(pop 1)
; lemma: node 152193 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x92256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x92256)))
(check-sat)
(pop 1)
; lemma: node 152978 (concat, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x145257 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 64)))))
(not $x145257)))
(check-sat)
(pop 1)
; lemma: node 152978 (concat, rule 7) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let (($x46262 (= leaf_0 ((_ extract 62 0) ((_ zero_extend 1) leaf_0)))))
(not $x46262)))
(check-sat)
(pop 1)
; lemma: node 152978 (concat, rule 7) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x21774 ((_ zero_extend 1) leaf_0)))
(let (($x156679 (bvult ?x21774 (_ bv9223372036854775808 64))))
(not $x156679))))
(check-sat)
(pop 1)
; lemma: node 152978 (concat, rule 7) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x21774 ((_ zero_extend 1) leaf_0)))
(let (($x131948 (= (bvadd (bvmul (_ bv0 64) (_ bv9223372036854775808 64)) ?x21774) ?x21774)))
(not $x131948))))
(check-sat)
(pop 1)
; lemma: node 153354 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x53894 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x53894)))
(check-sat)
(pop 1)
; lemma: node 153562 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
; lemma: node 156321 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x78732 (bvnot leaf_0)))
(let (($x88361 (= ?x78732 (bvadd leaf_0 (_ bv1 1)))))
(not $x88361))))
(check-sat)
(pop 1)
; lemma: node 157218 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x60929 (= (bvadd (_ bv49 64) leaf_0) (bvadd leaf_0 (_ bv49 64)))))
(not $x60929)))
(check-sat)
(pop 1)
; lemma: node 158046 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x79856 (bvnot leaf_0)))
(let (($x120302 (= ?x79856 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x120302))))
(check-sat)
(pop 1)
