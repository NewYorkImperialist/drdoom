; drdoom normalisation lemmas for the certificate of original cJSON_SetNumberHelper vs recovered cJSON_SetNumberHelper (x86_64)
; 255 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e9fdcad6b631789989fa236987f323bba0193ccbdf741d5ebd1efab86ad1211b
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 4658
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10563 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x10563)))
(check-sat)
(pop 1)
; lemma: mask of leaf 4685
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10563 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x10563)))
(check-sat)
(pop 1)
; lemma: mask of leaf 5896
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_2 () (_ BitVec 5))
(declare-fun leaf_3 () (_ BitVec 59))
(declare-fun leaf_4 () (_ BitVec 6))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x9530 (not (= leaf_3 (_ bv0 59)))))
(let (($x5474 (not (or $x9530 (bvule (_ bv23 5) (bvadd (bvadd (bvneg leaf_2) leaf_1) (_ bv7 5)))))))
(let (($x12242 (not (= leaf_6 (_ bv0 58)))))
(let (($x5442 (not (or $x12242 (bvule (_ bv54 6) (bvadd (bvadd (bvneg leaf_5) leaf_4) (_ bv55 6)))))))
(let (($x5675 (= (bvand (ite (or $x5442 $x5474) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x5675)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 5897
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 5))
(declare-fun leaf_2 () (_ BitVec 5))
(declare-fun leaf_3 () (_ BitVec 59))
(declare-fun leaf_4 () (_ BitVec 6))
(declare-fun leaf_5 () (_ BitVec 6))
(declare-fun leaf_6 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x9530 (not (= leaf_3 (_ bv0 59)))))
(let (($x9903 (not (or $x9530 (bvule (_ bv19 5) (bvadd (bvadd (bvneg leaf_2) leaf_1) (_ bv27 5)))))))
(let (($x12242 (not (= leaf_6 (_ bv0 58)))))
(let (($x9907 (not (or $x12242 (bvule (_ bv50 6) (bvadd (bvadd (bvneg leaf_5) leaf_4) (_ bv43 6)))))))
(let (($x9911 (= (bvand (ite (or $x9907 $x9903) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x9911)))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 6245
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 22))
(declare-fun leaf_2 () (_ BitVec 42))
(declare-fun leaf_3 () (_ BitVec 21))
(declare-fun leaf_4 () (_ BitVec 43))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x9913 (bvule (_ bv2098975 22) leaf_1)))
(let (($x9914 (= leaf_2 (_ bv0 42))))
(let (($x9985 (not $x9914)))
(let (($x9916 (and (= leaf_4 (_ bv0 43)) (bvule leaf_3 (_ bv2097108 21)))))
(let (($x9922 (or $x9985 (bvule (_ bv2120637 22) leaf_1) (and $x9914 (bvule leaf_1 (_ bv2103076 22))))))
(let (($x14119 (not $x9922)))
(let (($x10571 (= (bvand (ite (or $x14119 (not (or $x9916 $x9985 $x9913))) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x10571)))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 7464
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 63))
(declare-fun leaf_2 () (_ BitVec 52))
(declare-fun leaf_3 () (_ BitVec 11))
(assert
 (let ((?x10578 ((_ zero_extend 1) leaf_1)))
(let ((?x10579 (bvadd ?x10578 (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)))))
(let ((?x10580 ((_ to_fp 11 53) ?x10579)))
(let (($x13759 (and (= leaf_3 (_ bv2047 11)) (not (= leaf_2 (_ bv0 52))))))
(let ((?x13221 (ite (or $x13759 (fp.lt ?x10580 (fp #b1 #b10000011110 #x0000000000000)) (fp.leq (fp #b0 #b10000011110 #x0000000000000) ?x10580)) (_ bv1 8) (_ bv0 8))))
(let (($x13216 (= (bvand ?x13221 (_ bv254 8)) (_ bv0 8))))
(not $x13216))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 7772
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (= (bvand leaf_1 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x13203 (= (bvand (bvor leaf_1 leaf_0) (_ bv254 8)) (_ bv0 8))))
(not $x13203)))
(check-sat)
(pop 1)
; lemma: mask of leaf 8234
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 22))
(declare-fun leaf_1 () (_ BitVec 42))
(declare-fun leaf_2 () (_ BitVec 21))
(declare-fun leaf_3 () (_ BitVec 43))
(assert
 (let (($x13193 (bvule (_ bv2120629 22) leaf_0)))
(let (($x13547 (= leaf_1 (_ bv0 42))))
(let (($x13758 (and $x13547 (bvule leaf_0 (_ bv2103064 22)))))
(let (($x13757 (not $x13547)))
(let (($x13496 (bvule (_ bv2098967 22) leaf_0)))
(let (($x13494 (= leaf_3 (_ bv0 43))))
(let (($x13498 (and $x13494 (bvule leaf_2 (_ bv2097096 21)))))
(let (($x13475 (or (not (or $x13757 $x13498 $x13496)) (not (or $x13757 $x13758 $x13193)))))
(let (($x19394 (= (bvand (ite $x13475 (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x19394)))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 8396
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (= (bvand leaf_1 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x13203 (= (bvand (bvor leaf_1 leaf_0) (_ bv254 8)) (_ bv0 8))))
(not $x13203)))
(check-sat)
(pop 1)
; lemma: mask of leaf 8499
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10914 (= (bvand (ite (fp.lt ((_ to_fp 11 53) leaf_0) (fp #b0 #b10000011101 #xfffffffc00000)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x10914)))
(check-sat)
(pop 1)
; lemma: mask of leaf 8536
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 52))
(declare-fun leaf_1 () (_ BitVec 11))
(assert
 (let (($x12474 (and (= leaf_1 (_ bv2047 11)) (not (= leaf_0 (_ bv0 52))))))
(let ((?x12463 (ite $x12474 (_ bv1 8) (_ bv0 8))))
(let (($x12394 (= (bvand ?x12463 (_ bv254 8)) (_ bv0 8))))
(not $x12394)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 8559
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x21173 (= (bvand (bvand leaf_0 (_ bv7 64)) (_ bv18446744073709551608 64)) (_ bv0 64))))
(not $x21173)))
(check-sat)
(pop 1)
; lemma: mask of leaf 9087
(push 1)
; benchmark generated from python API
(assert
 (let (($x15363 (= (bvand ((_ extract 31 24) (_ bv2147483647 32)) (_ bv128 8)) (_ bv0 8))))
(not $x15363)))
(check-sat)
(pop 1)
; lemma: mask of leaf 22089
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x12397 (= (bvand (ite (fp.lt (fp #b1 #b10000011110 #x0000000000000) ((_ to_fp 11 53) leaf_0)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x12397)))
(check-sat)
(pop 1)
; lemma: node 4665 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11262 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x11262)))
(check-sat)
(pop 1)
; lemma: node 4684 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x11279 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x11280 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x11260 (= ?x11280 ?x11279)))
(not $x11260)))))
(check-sat)
(pop 1)
; lemma: node 5226 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x11239 ((_ extract 7 0) leaf_0)))
(let ((?x11240 ((_ extract 7 0) (bvadd ((_ zero_extend 1) leaf_0) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1))))))
(let (($x11238 (= ?x11240 ?x11239)))
(not $x11238)))))
(check-sat)
(pop 1)
; lemma: node 5575 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x11248 (= (bvadd (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv4144 64)) (_ bv18446744073709551596 64)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv4124 64)))))
(not $x11248)))
(check-sat)
(pop 1)
; lemma: node 5576 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x11253 (= (bvadd (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv4144 64)) (_ bv18446744073709551603 64)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv4131 64)))))
(not $x11253)))
(check-sat)
(pop 1)
; lemma: node 6244 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x11245 (bvadd leaf_0 (_ bv3215408 64))))
(let (($x11251 (= (bvadd (_ bv0 64) ?x11245) ?x11245)))
(not $x11251))))
(check-sat)
(pop 1)
; lemma: node 6329 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11256 (= (bvadd (bvadd leaf_0 (_ bv3215408 64)) (_ bv16 64)) (bvadd leaf_0 (_ bv3215424 64)))))
(not $x11256)))
(check-sat)
(pop 1)
; lemma: node 6331 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6331 (and (distinct (_ bv2147483647 64) (_ bv2147483648 64)) true)))
(let (($x11233 (= $x6331 true)))
(not $x11233))))
(check-sat)
(pop 1)
; lemma: node 6854 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6854 (and (distinct (_ bv2147483648 64) (_ bv2147483648 64)) true)))
(let (($x11255 (= $x6854 false)))
(not $x11255))))
(check-sat)
(pop 1)
; lemma: node 6856 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x11263 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x11263)))
(check-sat)
(pop 1)
; lemma: node 6864 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x6864 (and (distinct (_ bv2147483648 64) (_ bv2147483647 64)) true)))
(let (($x11261 (= $x6864 true)))
(not $x11261))))
(check-sat)
(pop 1)
; lemma: node 7160 (distinct)
(push 1)
; benchmark generated from python API
(assert
 (let (($x7160 (and (distinct (_ bv2147483647 64) (_ bv2147483647 64)) true)))
(let (($x11281 (= $x7160 false)))
(not $x11281))))
(check-sat)
(pop 1)
; lemma: node 7203 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x11276 (bvmul (_ bv72057594037927936 64) ?x11269)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x11274 (bvmul (_ bv1099511627776 64) ?x11275)))
(let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x9144 (bvmul (_ bv16777216 64) ?x11273)))
(let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x9145 (bvmul (_ bv256 64) ?x13872)))
(let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x7357 (bvmul (_ bv4294967296 64) ?x7037)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x12654 (bvmul (_ bv65536 64) ?x6513)))
(let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let ((?x11224 (bvmul (_ bv281474976710656 64) ?x12653)))
(let ((?x6511 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x11224 ?x12654) ?x7357) ?x9145) ?x13861) ?x9144) ?x11274)))
(let ((?x7240 (bvadd ?x6511 ?x11276)))
(let (($x4741 (= (and (distinct ?x7240 ?x7240) true) false)))
(not $x4741))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 7243 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x9144 (bvmul (_ bv16777216 64) ?x11273)))
(let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x9145 (bvmul (_ bv256 64) ?x13872)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x11274 (bvmul (_ bv1099511627776 64) ?x11275)))
(let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x7357 (bvmul (_ bv4294967296 64) ?x7037)))
(let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x11276 (bvmul (_ bv72057594037927936 64) ?x11269)))
(let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let ((?x11224 (bvmul (_ bv281474976710656 64) ?x12653)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x12654 (bvmul (_ bv65536 64) ?x6513)))
(let ((?x11225 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x12654 ?x11224) ?x11276) ?x7357) ?x11274) ?x9145) ?x13861)))
(let ((?x10286 (bvadd ?x11225 ?x9144)))
(let (($x24168 (= (and (distinct ?x10286 ?x10286) true) false)))
(not $x24168))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 7417 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let ((?x11243 (bvneg leaf_1)))
(let ((?x11242 (bvadd ?x11243 leaf_0)))
(let ((?x11259 (bvadd ?x11242 (_ bv4144 64))))
(let (($x11223 (= (bvsub (bvadd leaf_0 (_ bv3215408 64)) (bvadd leaf_1 (_ bv3211264 64))) ?x11259)))
(not $x11223))))))
(check-sat)
(pop 1)
; lemma: node 7492 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x11245 (bvadd leaf_0 (_ bv3215408 64))))
(let ((?x11268 (bvadd (_ bv3215408 64) leaf_0)))
(let (($x13609 (= ?x11268 ?x11245)))
(not $x13609)))))
(check-sat)
(pop 1)
; lemma: node 7538 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6448 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv47 64)) (bvadd leaf_0 (_ bv3211311 64)))))
(not $x6448)))
(check-sat)
(pop 1)
; lemma: node 7766 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x11232 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x11232)))
(check-sat)
(pop 1)
; lemma: node 7768 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12564 ((_ zero_extend 23) leaf_0)))
(let ((?x25685 (bvneg ?x12564)))
(let (($x7366 (= (bvmul (_ bv2147483647 31) ?x12564) ?x25685)))
(not $x7366)))))
(check-sat)
(pop 1)
; lemma: node 7812 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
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
 (let ((?x24463 (concat x0 x1)))
(let (($x24464 (= ?x24463 (bvadd (bvmul y0 (_ bv2147483648 32)) y1))))
(not $x24464))))
(check-sat)
(pop 1)
; lemma: node 8055 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x26197 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x26197)))
(check-sat)
(pop 1)
; lemma: node 8055 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x25220 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x25220)))
(check-sat)
(pop 1)
; lemma: node 8055 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x25226 ((_ zero_extend 1) leaf_1)))
(let (($x5210 (bvult ?x25226 (_ bv2147483648 32))))
(not $x5210))))
(check-sat)
(pop 1)
; lemma: node 8055 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x9795 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd ((_ zero_extend 1) leaf_1) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0))))))
(not $x9795)))
(check-sat)
(pop 1)
; lemma: node 8068 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x11239 ((_ extract 7 0) leaf_0)))
(let ((?x11240 ((_ extract 7 0) (bvadd ((_ zero_extend 1) leaf_0) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1))))))
(let (($x11238 (= ?x11240 ?x11239)))
(not $x11238)))))
(check-sat)
(pop 1)
; lemma: node 8187 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 8189 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 8225 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 8230 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x9805 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x9805)))
(check-sat)
(pop 1)
; lemma: node 8237 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 22))
(declare-fun leaf_1 () (_ BitVec 42))
(declare-fun leaf_2 () (_ BitVec 21))
(declare-fun leaf_3 () (_ BitVec 43))
(declare-fun leaf_4 () (_ BitVec 5))
(declare-fun leaf_5 () (_ BitVec 5))
(declare-fun leaf_6 () (_ BitVec 59))
(declare-fun leaf_7 () (_ BitVec 6))
(declare-fun leaf_8 () (_ BitVec 6))
(declare-fun leaf_9 () (_ BitVec 58))
(declare-fun leaf_10 () (_ BitVec 59))
(declare-fun leaf_11 () (_ BitVec 58))
(assert
 (let (($x13193 (bvule (_ bv2120629 22) leaf_0)))
(let (($x13547 (= leaf_1 (_ bv0 42))))
(let (($x13758 (and $x13547 (bvule leaf_0 (_ bv2103064 22)))))
(let (($x13757 (not $x13547)))
(let (($x13496 (bvule (_ bv2098967 22) leaf_0)))
(let (($x13494 (= leaf_3 (_ bv0 43))))
(let (($x13498 (and $x13494 (bvule leaf_2 (_ bv2097096 21)))))
(let (($x13475 (or (not (or $x13757 $x13498 $x13496)) (not (or $x13757 $x13758 $x13193)))))
(let (($x14902 (not (= leaf_6 (_ bv0 59)))))
(let (($x9813 (not (or $x14902 (bvule (_ bv23 5) (bvadd (bvadd (bvneg leaf_5) leaf_4) (_ bv7 5)))))))
(let (($x9816 (not (= leaf_9 (_ bv0 58)))))
(let (($x9821 (not (or $x9816 (bvule (_ bv54 6) (bvadd (bvadd (bvneg leaf_8) leaf_7) (_ bv55 6)))))))
(let (($x19353 (not (or (and $x13494 (bvule leaf_2 (_ bv2097108 21))) $x13757 (bvule (_ bv2098975 22) leaf_0)))))
(let (($x9827 (not (or $x13757 (bvule (_ bv2120637 22) leaf_0) (and $x13547 (bvule leaf_0 (_ bv2103076 22)))))))
(let (($x19373 (not (= leaf_10 (_ bv0 59)))))
(let (($x14140 (not (or $x19373 (bvule (_ bv19 5) (bvadd (bvadd (bvneg leaf_5) leaf_4) (_ bv27 5)))))))
(let (($x9826 (not (= leaf_11 (_ bv0 58)))))
(let (($x9787 (not (or $x9826 (bvule (_ bv50 6) (bvadd (bvadd (bvneg leaf_8) leaf_7) (_ bv43 6)))))))
(let (($x9294 (or (or $x9787 $x14140) (or $x9827 $x19353) (or $x9821 $x9813) $x13475)))
(let (($x10038 (= (and (distinct $x9294 $x9294) true) false)))
(not $x10038))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8252 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14843 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x14843)))
(check-sat)
(pop 1)
; lemma: node 8253 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
(check-sat)
(pop 1)
; lemma: node 8255 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 8301 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x14847 (bvnot leaf_0)))
(let (($x9823 (= ?x14847 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x9823))))
(check-sat)
(pop 1)
; lemma: node 8335 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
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
 (let ((?x14774 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x14762 (bvadd (bvadd (bvadd ?x14774 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x14835 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x14769 (= ?x14835 (bvadd ?x14762 y7))))
(not $x14769))))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14111 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x14111)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x7377 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x7377)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let (($x7370 (bvult ?x13872 (_ bv256 64))))
(not $x7370))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6579 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6579)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let (($x7404 (bvult ?x6513 (_ bv256 64))))
(not $x7404))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7483 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7483)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let (($x6654 (bvult ?x11273 (_ bv256 64))))
(not $x6654))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7329 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7329)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let (($x7328 (bvult ?x7037 (_ bv256 64))))
(not $x7328))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x7038 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x7038)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let (($x7330 (bvult ?x11275 (_ bv256 64))))
(not $x7330))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x7376 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x7376)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let (($x6652 (bvult ?x12653 (_ bv256 64))))
(not $x6652))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x7106 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x7106)))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let (($x7096 (bvult ?x11269 (_ bv256 64))))
(not $x7096))))
(check-sat)
(pop 1)
; lemma: node 8378 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x7309 (bvmul (_ bv65536 64) ?x11275)))
(let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let ((?x7094 (bvmul (_ bv256 64) ?x12653)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x7031 (bvmul (_ bv281474976710656 64) ?x13872)))
(let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x7103 (bvmul (_ bv4294967296 64) ?x11273)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x7134 (bvmul (_ bv1099511627776 64) ?x6513)))
(let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x9701 (bvmul (_ bv72057594037927936 64) ?x13861)))
(let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x9470 (bvmul (_ bv16777216 64) ?x7037)))
(let ((?x5405 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x9470 ?x9701) ?x7134) ?x7103) ?x7031) ?x7094) ?x7309)))
(let ((?x6732 (bvadd (bvadd (bvadd (bvmul ?x13861 (_ bv72057594037927936 64)) (bvmul ?x13872 (_ bv281474976710656 64))) (bvmul ?x6513 (_ bv1099511627776 64))) (bvmul ?x11273 (_ bv4294967296 64)))))
(let ((?x6703 (bvadd (bvadd (bvadd ?x6732 (bvmul ?x7037 (_ bv16777216 64))) (bvmul ?x11275 (_ bv65536 64))) (bvmul ?x12653 (_ bv256 64)))))
(let ((?x9866 (bvadd ?x6703 ?x11269)))
(let (($x6695 (= ?x9866 (bvadd ?x5405 ?x11269))))
(not $x6695))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8512 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
(check-sat)
(pop 1)
; lemma: node 8515 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
(check-sat)
(pop 1)
; lemma: node 8544 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 8546 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: rule 2 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 32))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 1))
(declare-fun y2 () (_ BitVec 64))
(declare-fun x2 () (_ BitVec 31))
(assert
 (= x0 ((_ extract 31 0) y0)))
(assert
 (= x1 ((_ extract 0 0) y1)))
(assert
 (= x2 ((_ extract 30 0) y2)))
(assert
 (bvult y1 (_ bv2 64)))
(assert
 (bvult y2 (_ bv2147483648 64)))
(assert
 (let ((?x9474 (concat x0 x1 x2)))
(let (($x9967 (= ?x9474 (bvadd (bvadd (bvmul y0 (_ bv4294967296 64)) (bvmul y1 (_ bv2147483648 64))) y2))))
(not $x9967))))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x10048 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x10048)))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x6939 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x6939)))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10576 ((_ zero_extend 63) leaf_0)))
(let (($x7222 (bvult ?x10576 (_ bv2 64))))
(not $x7222))))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x14736 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
(not $x14736)))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x6510 ((_ zero_extend 33) leaf_1)))
(let (($x14733 (bvult ?x6510 (_ bv2147483648 64))))
(not $x14733))))
(check-sat)
(pop 1)
; lemma: node 8553 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x6510 ((_ zero_extend 33) leaf_1)))
(let ((?x14737 (bvadd (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) (bvmul ((_ zero_extend 63) leaf_0) (_ bv2147483648 64))) ?x6510)))
(let (($x15004 (= ?x14737 (bvadd ?x6510 (bvmul (_ bv2147483648 64) ((_ zero_extend 63) leaf_0))))))
(not $x15004)))))
(check-sat)
(pop 1)
; lemma: node 8606 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x25642 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x25642)))
(check-sat)
(pop 1)
; lemma: node 8608 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 128))
(assert
 (let (($x6521 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x6521)))
(check-sat)
(pop 1)
; lemma: node 8667 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x7466 (bvnot leaf_0)))
(let (($x7365 (= ?x7466 (bvadd leaf_0 (_ bv1 1)))))
(not $x7365))))
(check-sat)
(pop 1)
; lemma: rule 3 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 8))
(declare-fun x0 () (_ BitVec 1))
(declare-fun y1 () (_ BitVec 8))
(declare-fun x1 () (_ BitVec 7))
(assert
 (= x0 ((_ extract 0 0) y0)))
(assert
 (= x1 ((_ extract 6 0) y1)))
(assert
 (bvult y1 (_ bv128 8)))
(assert
 (let ((?x14974 (concat x0 x1)))
(let (($x15039 (= ?x14974 (bvadd (bvmul y0 (_ bv128 8)) y1))))
(not $x15039))))
(check-sat)
(pop 1)
; lemma: node 8672 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x7082 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
(not $x7082)))
(check-sat)
(pop 1)
; lemma: node 8672 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let (($x6506 (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
(not $x6506)))
(check-sat)
(pop 1)
; lemma: node 8672 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x5480 ((_ zero_extend 1) leaf_1)))
(let (($x7415 (bvult ?x5480 (_ bv128 8))))
(not $x7415))))
(check-sat)
(pop 1)
; lemma: node 8672 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x5480 ((_ zero_extend 1) leaf_1)))
(let ((?x14814 (bvadd (bvmul ((_ zero_extend 7) leaf_0) (_ bv128 8)) ?x5480)))
(let (($x25613 (= ?x14814 (bvadd (bvmul (_ bv128 8) ((_ zero_extend 7) leaf_0)) ?x5480))))
(not $x25613)))))
(check-sat)
(pop 1)
; lemma: node 8675 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x9162 (bvnot leaf_0)))
(let (($x25641 (= ?x9162 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x25641))))
(check-sat)
(pop 1)
; lemma: node 8677 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x9162 (bvnot leaf_0)))
(let (($x25641 (= ?x9162 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x25641))))
(check-sat)
(pop 1)
; lemma: node 8688 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x14847 (bvnot leaf_0)))
(let (($x9823 (= ?x14847 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x9823))))
(check-sat)
(pop 1)
; lemma: node 8715 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x9628 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x9628)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14111 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x14111)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x7377 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x7377)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let (($x7370 (bvult ?x13872 (_ bv256 64))))
(not $x7370))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6579 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6579)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let (($x7404 (bvult ?x6513 (_ bv256 64))))
(not $x7404))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7483 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7483)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let (($x6654 (bvult ?x11273 (_ bv256 64))))
(not $x6654))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7329 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7329)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let (($x7328 (bvult ?x7037 (_ bv256 64))))
(not $x7328))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x7038 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x7038)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let (($x7330 (bvult ?x11275 (_ bv256 64))))
(not $x7330))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x7376 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x7376)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let (($x6652 (bvult ?x12653 (_ bv256 64))))
(not $x6652))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x7106 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x7106)))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let (($x7096 (bvult ?x11269 (_ bv256 64))))
(not $x7096))))
(check-sat)
(pop 1)
; lemma: node 8721 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x9470 (bvmul (_ bv16777216 64) ?x7037)))
(let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let ((?x7094 (bvmul (_ bv256 64) ?x12653)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x7134 (bvmul (_ bv1099511627776 64) ?x6513)))
(let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x7103 (bvmul (_ bv4294967296 64) ?x11273)))
(let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x9701 (bvmul (_ bv72057594037927936 64) ?x13861)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x7031 (bvmul (_ bv281474976710656 64) ?x13872)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x7309 (bvmul (_ bv65536 64) ?x11275)))
(let ((?x5389 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x7309 ?x7031) ?x9701) ?x7103) ?x7134) ?x7094) ?x11269)))
(let ((?x6732 (bvadd (bvadd (bvadd (bvmul ?x13861 (_ bv72057594037927936 64)) (bvmul ?x13872 (_ bv281474976710656 64))) (bvmul ?x6513 (_ bv1099511627776 64))) (bvmul ?x11273 (_ bv4294967296 64)))))
(let ((?x6703 (bvadd (bvadd (bvadd ?x6732 (bvmul ?x7037 (_ bv16777216 64))) (bvmul ?x11275 (_ bv65536 64))) (bvmul ?x12653 (_ bv256 64)))))
(let ((?x9866 (bvadd ?x6703 ?x11269)))
(let (($x9791 (= ?x9866 (bvadd ?x5389 ?x9470))))
(not $x9791))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 8742 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x11263 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x11263)))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x10048 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x10048)))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x6939 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x6939)))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x10576 ((_ zero_extend 63) leaf_0)))
(let (($x7222 (bvult ?x10576 (_ bv2 64))))
(not $x7222))))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x14736 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
(not $x14736)))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x6510 ((_ zero_extend 33) leaf_1)))
(let (($x14733 (bvult ?x6510 (_ bv2147483648 64))))
(not $x14733))))
(check-sat)
(pop 1)
; lemma: node 8765 (concat, rule 2) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x6510 ((_ zero_extend 33) leaf_1)))
(let ((?x14737 (bvadd (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) (bvmul ((_ zero_extend 63) leaf_0) (_ bv2147483648 64))) ?x6510)))
(let (($x15004 (= ?x14737 (bvadd ?x6510 (bvmul (_ bv2147483648 64) ((_ zero_extend 63) leaf_0))))))
(not $x15004)))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14111 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x14111)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x7377 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x7377)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let (($x7370 (bvult ?x13872 (_ bv256 64))))
(not $x7370))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6579 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6579)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let (($x7404 (bvult ?x6513 (_ bv256 64))))
(not $x7404))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7483 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7483)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let (($x6654 (bvult ?x11273 (_ bv256 64))))
(not $x6654))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7329 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7329)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let (($x7328 (bvult ?x7037 (_ bv256 64))))
(not $x7328))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x7038 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x7038)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let (($x7330 (bvult ?x11275 (_ bv256 64))))
(not $x7330))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x7376 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x7376)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let (($x6652 (bvult ?x12653 (_ bv256 64))))
(not $x6652))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x7106 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x7106)))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let (($x7096 (bvult ?x11269 (_ bv256 64))))
(not $x7096))))
(check-sat)
(pop 1)
; lemma: node 8976 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x9701 (bvmul (_ bv72057594037927936 64) ?x13861)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x7134 (bvmul (_ bv1099511627776 64) ?x6513)))
(let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x9470 (bvmul (_ bv16777216 64) ?x7037)))
(let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let ((?x7094 (bvmul (_ bv256 64) ?x12653)))
(let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x7103 (bvmul (_ bv4294967296 64) ?x11273)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x7309 (bvmul (_ bv65536 64) ?x11275)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x7031 (bvmul (_ bv281474976710656 64) ?x13872)))
(let ((?x9700 (bvadd (bvadd (bvadd (bvadd (bvadd (bvadd ?x7031 ?x7309) ?x7103) ?x7094) ?x11269) ?x9470) ?x7134)))
(let ((?x6732 (bvadd (bvadd (bvadd (bvmul ?x13861 (_ bv72057594037927936 64)) (bvmul ?x13872 (_ bv281474976710656 64))) (bvmul ?x6513 (_ bv1099511627776 64))) (bvmul ?x11273 (_ bv4294967296 64)))))
(let ((?x6703 (bvadd (bvadd (bvadd ?x6732 (bvmul ?x7037 (_ bv16777216 64))) (bvmul ?x11275 (_ bv65536 64))) (bvmul ?x12653 (_ bv256 64)))))
(let ((?x9866 (bvadd ?x6703 ?x11269)))
(let (($x6985 (= ?x9866 (bvadd ?x9700 ?x9701))))
(not $x6985))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 9005 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x9005 ((_ extract 7 0) (_ bv2147483647 32))))
(let (($x7238 (= (_ bv255 8) ?x9005)))
(not $x7238))))
(check-sat)
(pop 1)
; lemma: node 10780 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14960 (bvadd leaf_0 (_ bv40 64))))
(let ((?x7167 (bvadd (_ bv40 64) leaf_0)))
(let (($x6740 (= ?x7167 ?x14960)))
(not $x6740)))))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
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
 (let ((?x14840 (concat x0 x1)))
(let (($x14848 (= ?x14840 (bvadd (bvmul y0 (_ bv9223372036854775808 64)) y1))))
(not $x14848))))
(check-sat)
(pop 1)
; lemma: node 10820 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x6939 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x6939)))
(check-sat)
(pop 1)
; lemma: node 10820 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let (($x15018 (= leaf_1 ((_ extract 62 0) ((_ zero_extend 1) leaf_1)))))
(not $x15018)))
(check-sat)
(pop 1)
; lemma: node 10820 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x10578 ((_ zero_extend 1) leaf_1)))
(let (($x5286 (bvult ?x10578 (_ bv9223372036854775808 64))))
(not $x5286))))
(check-sat)
(pop 1)
; lemma: node 10820 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x10578 ((_ zero_extend 1) leaf_1)))
(let ((?x10579 (bvadd ?x10578 (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)))))
(let (($x9692 (= (bvadd (bvmul ((_ zero_extend 63) leaf_0) (_ bv9223372036854775808 64)) ?x10578) ?x10579)))
(not $x9692)))))
(check-sat)
(pop 1)
; lemma: node 10824 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 10827 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15033 (= (bvadd (_ bv33 64) leaf_0) (bvadd leaf_0 (_ bv33 64)))))
(not $x15033)))
(check-sat)
(pop 1)
; lemma: node 10831 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 10837 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6989 (= (bvsub (bvadd leaf_0 (_ bv40 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65579 64)))))
(not $x6989)))
(check-sat)
(pop 1)
; lemma: node 10845 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9852 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x9852)))
(check-sat)
(pop 1)
; lemma: node 10848 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 10851 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x7149 (= (bvadd (_ bv34 64) leaf_0) (bvadd leaf_0 (_ bv34 64)))))
(not $x7149)))
(check-sat)
(pop 1)
; lemma: node 10860 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9833 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x9833)))
(check-sat)
(pop 1)
; lemma: node 10867 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 10886 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x14743 (= (bvadd (_ bv18446744073706340395 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706340395 64)))))
(not $x14743)))
(check-sat)
(pop 1)
; lemma: node 12400 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14859 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x14859)))
(check-sat)
(pop 1)
; lemma: node 12466 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(declare-fun leaf_1 () (_ BitVec 6))
(assert
 (let (($x9838 (= (bvadd (_ bv43 6) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv43 6)))))
(not $x9838)))
(check-sat)
(pop 1)
; lemma: node 12472 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x14847 (bvnot leaf_0)))
(let (($x9823 (= ?x14847 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x9823))))
(check-sat)
(pop 1)
; lemma: node 12550 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14824 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x14824)))
(check-sat)
(pop 1)
; lemma: node 12553 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10049 (= (bvadd (_ bv53 64) leaf_0) (bvadd leaf_0 (_ bv53 64)))))
(not $x10049)))
(check-sat)
(pop 1)
; lemma: node 12557 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x9809 (bvneg leaf_0)))
(let ((?x10022 (bvmul (_ bv255 8) leaf_0)))
(let (($x14740 (= ?x10022 ?x9809)))
(not $x14740)))))
(check-sat)
(pop 1)
; lemma: node 12562 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6942 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x6942)))
(check-sat)
(pop 1)
; lemma: node 13247 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x9467 (= (bvadd (_ bv44 64) leaf_0) (bvadd leaf_0 (_ bv44 64)))))
(not $x9467)))
(check-sat)
(pop 1)
; lemma: node 13255 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15042 (= (bvadd (_ bv41 64) leaf_0) (bvadd leaf_0 (_ bv41 64)))))
(not $x15042)))
(check-sat)
(pop 1)
; lemma: node 13269 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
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
 (let ((?x9788 (concat x0 x1 x2)))
(let (($x6583 (= ?x9788 (bvadd (bvadd (bvmul y0 (_ bv4503599627370496 63)) (bvmul y1 (_ bv2251799813685248 63))) y2))))
(not $x6583))))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let (($x9840 (= leaf_0 ((_ extract 10 0) ((_ zero_extend 52) leaf_0)))))
(not $x9840)))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x7373 (= (_ bv1 1) ((_ extract 0 0) (_ bv1 63)))))
(not $x7373)))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x8117 (bvult (_ bv1 63) (_ bv2 63))))
(not $x8117)))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let (($x9669 (= leaf_1 ((_ extract 50 0) ((_ zero_extend 12) leaf_1)))))
(not $x9669)))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let ((?x10045 ((_ zero_extend 12) leaf_1)))
(let (($x9839 (bvult ?x10045 (_ bv2251799813685248 63))))
(not $x9839))))
(check-sat)
(pop 1)
; lemma: node 13740 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let ((?x14746 (bvadd (bvadd (bvmul (_ bv4503599627370496 63) ((_ zero_extend 52) leaf_0)) ((_ zero_extend 12) leaf_1)) (_ bv2251799813685248 63))))
(let ((?x10045 ((_ zero_extend 12) leaf_1)))
(let ((?x14742 (bvadd (bvadd (bvmul ((_ zero_extend 52) leaf_0) (_ bv4503599627370496 63)) (bvmul (_ bv1 63) (_ bv2251799813685248 63))) ?x10045)))
(let (($x14753 (= ?x14742 ?x14746)))
(not $x14753))))))
(check-sat)
(pop 1)
; lemma: node 13814 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x26197 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x26197)))
(check-sat)
(pop 1)
; lemma: node 13814 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x25220 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x25220)))
(check-sat)
(pop 1)
; lemma: node 13814 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x25226 ((_ zero_extend 1) leaf_1)))
(let (($x5210 (bvult ?x25226 (_ bv2147483648 32))))
(not $x5210))))
(check-sat)
(pop 1)
; lemma: node 13814 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x9795 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd ((_ zero_extend 1) leaf_1) (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0))))))
(not $x9795)))
(check-sat)
(pop 1)
; lemma: node 13911 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15055 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x15055)))
(check-sat)
(pop 1)
; lemma: node 14026 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x7466 (bvnot leaf_0)))
(let (($x7365 (= ?x7466 (bvadd leaf_0 (_ bv1 1)))))
(not $x7365))))
(check-sat)
(pop 1)
; lemma: node 14521 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x11263 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x11263)))
(check-sat)
(pop 1)
; lemma: node 15378 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x14741 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x14741)))
(check-sat)
(pop 1)
; lemma: node 15398 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x14744 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 64)))))
(not $x14744)))
(check-sat)
(pop 1)
; lemma: node 15398 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let (($x15024 (= leaf_0 ((_ extract 62 0) ((_ zero_extend 1) leaf_0)))))
(not $x15024)))
(check-sat)
(pop 1)
; lemma: node 15398 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x10044 ((_ zero_extend 1) leaf_0)))
(let (($x14873 (bvult ?x10044 (_ bv9223372036854775808 64))))
(not $x14873))))
(check-sat)
(pop 1)
; lemma: node 15398 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x10044 ((_ zero_extend 1) leaf_0)))
(let (($x14855 (= (bvadd (bvmul (_ bv0 64) (_ bv9223372036854775808 64)) ?x10044) ?x10044)))
(not $x14855))))
(check-sat)
(pop 1)
; lemma: node 15399 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14947 (= (bvadd (_ bv55 64) leaf_0) (bvadd leaf_0 (_ bv55 64)))))
(not $x14947)))
(check-sat)
(pop 1)
; lemma: node 16333 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14750 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x9975 (= ?x14750 (bvneg leaf_0))))
(not $x9975))))
(check-sat)
(pop 1)
; lemma: node 16587 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14842 (= (bvadd (_ bv46 64) leaf_0) (bvadd leaf_0 (_ bv46 64)))))
(not $x14842)))
(check-sat)
(pop 1)
; lemma: node 16732 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14969 (= (bvadd (_ bv45 64) leaf_0) (bvadd leaf_0 (_ bv45 64)))))
(not $x14969)))
(check-sat)
(pop 1)
; lemma: node 16864 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x9162 (bvnot leaf_0)))
(let (($x25641 (= ?x9162 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x25641))))
(check-sat)
(pop 1)
; lemma: node 19316 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14760 (= (bvadd (_ bv35 64) leaf_0) (bvadd leaf_0 (_ bv35 64)))))
(not $x14760)))
(check-sat)
(pop 1)
; lemma: node 19326 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14730 (= (bvadd (_ bv54 64) leaf_0) (bvadd leaf_0 (_ bv54 64)))))
(not $x14730)))
(check-sat)
(pop 1)
; lemma: node 19350 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6807 (= (bvadd (_ bv51 64) leaf_0) (bvadd leaf_0 (_ bv51 64)))))
(not $x6807)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x14111 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x14111)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x7377 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x7377)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let (($x7370 (bvult ?x13872 (_ bv256 64))))
(not $x7370))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x6579 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x6579)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let (($x7404 (bvult ?x6513 (_ bv256 64))))
(not $x7404))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x7483 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x7483)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let (($x6654 (bvult ?x11273 (_ bv256 64))))
(not $x6654))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x7329 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x7329)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let (($x7328 (bvult ?x7037 (_ bv256 64))))
(not $x7328))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x7038 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x7038)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let (($x7330 (bvult ?x11275 (_ bv256 64))))
(not $x7330))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x7376 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x7376)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x12653 ((_ zero_extend 56) leaf_6)))
(let (($x6652 (bvult ?x12653 (_ bv256 64))))
(not $x6652))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x7106 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x7106)))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let (($x7096 (bvult ?x11269 (_ bv256 64))))
(not $x7096))))
(check-sat)
(pop 1)
; lemma: node 19366 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x11273 ((_ zero_extend 56) leaf_3)))
(let ((?x7103 (bvmul (_ bv4294967296 64) ?x11273)))
(let ((?x7037 ((_ zero_extend 56) leaf_4)))
(let ((?x9470 (bvmul (_ bv16777216 64) ?x7037)))
(let ((?x13861 ((_ zero_extend 56) leaf_0)))
(let ((?x9701 (bvmul (_ bv72057594037927936 64) ?x13861)))
(let ((?x13872 ((_ zero_extend 56) leaf_1)))
(let ((?x7031 (bvmul (_ bv281474976710656 64) ?x13872)))
(let ((?x6513 ((_ zero_extend 56) leaf_2)))
(let ((?x7134 (bvmul (_ bv1099511627776 64) ?x6513)))
(let ((?x11275 ((_ zero_extend 56) leaf_5)))
(let ((?x7309 (bvmul (_ bv65536 64) ?x11275)))
(let ((?x23168 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) ?x7309)))
(let ((?x11269 ((_ zero_extend 56) leaf_7)))
(let ((?x6732 (bvadd (bvadd (bvadd (bvmul ?x13861 (_ bv72057594037927936 64)) (bvmul ?x13872 (_ bv281474976710656 64))) (bvmul ?x6513 (_ bv1099511627776 64))) (bvmul ?x11273 (_ bv4294967296 64)))))
(let ((?x6703 (bvadd (bvadd (bvadd ?x6732 (bvmul ?x7037 (_ bv16777216 64))) (bvmul ?x11275 (_ bv65536 64))) (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64)))))
(let ((?x9866 (bvadd ?x6703 ?x11269)))
(let (($x22835 (= ?x9866 (bvadd (bvadd (bvadd (bvadd (bvadd ?x23168 ?x7134) ?x7031) ?x9701) ?x9470) ?x7103))))
(not $x22835))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 19606 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x22824 (= (bvadd (_ bv50 64) leaf_0) (bvadd leaf_0 (_ bv50 64)))))
(not $x22824)))
(check-sat)
(pop 1)
; lemma: node 19842 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x20733 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x20733)))
(check-sat)
(pop 1)
; lemma: node 20084 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 20349 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let ((?x22840 (bvmul (_ bv63 6) leaf_0)))
(let (($x22828 (= ?x22840 (bvneg leaf_0))))
(not $x22828))))
(check-sat)
(pop 1)
; lemma: node 20507 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14018 (= (bvadd (_ bv36 64) leaf_0) (bvadd leaf_0 (_ bv36 64)))))
(not $x14018)))
(check-sat)
(pop 1)
; lemma: rule 6 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv16777216 32))))
(assert
 (let ((?x13919 ((_ extract 7 0) y0)))
(let (($x16922 (= ((_ extract 31 24) x0) ?x13919)))
(not $x16922))))
(check-sat)
(pop 1)
; lemma: node 20621 (extract, rule 6) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x23155 (= (_ bv2147483648 32) (bvmul (_ bv128 32) (_ bv16777216 32)))))
(not $x23155)))
(check-sat)
(pop 1)
; lemma: node 20621 (extract, rule 6) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x5195 (= (_ bv128 8) ((_ extract 7 0) (_ bv128 32)))))
(not $x5195)))
(check-sat)
(pop 1)
; lemma: rule 7 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv65536 32))))
(assert
 (let ((?x13919 ((_ extract 7 0) y0)))
(let (($x23188 (= ((_ extract 23 16) x0) ?x13919)))
(not $x23188))))
(check-sat)
(pop 1)
; lemma: node 20627 (extract, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x23186 (= (_ bv2147483648 32) (bvmul (_ bv32768 32) (_ bv65536 32)))))
(not $x23186)))
(check-sat)
(pop 1)
; lemma: node 20627 (extract, rule 7) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x25245 (= (_ bv0 8) ((_ extract 7 0) (_ bv32768 32)))))
(not $x25245)))
(check-sat)
(pop 1)
; lemma: node 21168 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x9162 (bvnot leaf_0)))
(let (($x25641 (= ?x9162 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x25641))))
(check-sat)
(pop 1)
; lemma: node 21174 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(declare-fun leaf_1 () (_ BitVec 5))
(assert
 (let (($x22690 (= (bvadd (_ bv7 5) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv7 5)))))
(not $x22690)))
(check-sat)
(pop 1)
; lemma: node 22010 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 22042 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x13869 (= (bvadd (_ bv42 64) leaf_0) (bvadd leaf_0 (_ bv42 64)))))
(not $x13869)))
(check-sat)
(pop 1)
; lemma: node 22045 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(assert
 (let ((?x9830 (bvmul (_ bv31 5) leaf_0)))
(let (($x9645 (= ?x9830 (bvneg leaf_0))))
(not $x9645))))
(check-sat)
(pop 1)
; lemma: node 22057 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14846 (= (bvadd (_ bv52 64) leaf_0) (bvadd leaf_0 (_ bv52 64)))))
(not $x14846)))
(check-sat)
(pop 1)
; lemma: node 22062 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x22706 (= (bvsub (bvadd leaf_0 (_ bv48 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65591 64)))))
(not $x22706)))
(check-sat)
(pop 1)
; lemma: node 22064 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x22722 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x22722)))
(check-sat)
(pop 1)
; lemma: node 22078 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x7466 (bvnot leaf_0)))
(let (($x7365 (= ?x7466 (bvadd leaf_0 (_ bv1 1)))))
(not $x7365))))
(check-sat)
(pop 1)
; lemma: node 22081 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x19405 (= (bvadd (_ bv38 64) leaf_0) (bvadd leaf_0 (_ bv38 64)))))
(not $x19405)))
(check-sat)
(pop 1)
; lemma: rule 8 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (let ((?x22697 (bvmul y0 (_ bv256 32))))
 (= x0 ?x22697)))
(assert
 (let ((?x13919 ((_ extract 7 0) y0)))
(let (($x22725 (= ((_ extract 15 8) x0) ?x13919)))
(not $x22725))))
(check-sat)
(pop 1)
; lemma: node 22117 (extract, rule 8) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x19411 (= (_ bv2147483648 32) (bvmul (_ bv8388608 32) (_ bv256 32)))))
(not $x19411)))
(check-sat)
(pop 1)
; lemma: node 22117 (extract, rule 8) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x23159 (= (_ bv0 8) ((_ extract 7 0) (_ bv8388608 32)))))
(not $x23159)))
(check-sat)
(pop 1)
; lemma: node 22187 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23183 (= (bvadd (_ bv49 64) leaf_0) (bvadd leaf_0 (_ bv49 64)))))
(not $x23183)))
(check-sat)
(pop 1)
; lemma: node 22235 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(declare-fun leaf_1 () (_ BitVec 64))
(assert
 (let (($x22733 (= (bvadd (_ bv18446744073706340407 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv18446744073706340407 64)))))
(not $x22733)))
(check-sat)
(pop 1)
; lemma: node 22237 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 5))
(declare-fun leaf_1 () (_ BitVec 5))
(assert
 (let (($x14165 (= (bvadd (_ bv27 5) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv27 5)))))
(not $x14165)))
(check-sat)
(pop 1)
; lemma: node 22258 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x22713 (bvadd leaf_0 (_ bv48 64))))
(let ((?x18334 (bvadd (_ bv48 64) leaf_0)))
(let (($x24114 (= ?x18334 ?x22713)))
(not $x24114)))))
(check-sat)
(pop 1)
; lemma: node 23830 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x14750 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x9975 (= ?x14750 (bvneg leaf_0))))
(not $x9975))))
(check-sat)
(pop 1)
; lemma: rule 9 (concat)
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
 (let ((?x22730 (concat x0 x1)))
(let (($x22729 (= ?x22730 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x22729))))
(check-sat)
(pop 1)
; lemma: node 23874 (concat, rule 9) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x22694 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x22694)))
(check-sat)
(pop 1)
; lemma: node 23874 (concat, rule 9) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x23187 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x23187)))
(check-sat)
(pop 1)
; lemma: node 23874 (concat, rule 9) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x13728 ((_ zero_extend 24) leaf_0)))
(let (($x19407 (bvult ?x13728 (_ bv256 32))))
(not $x19407))))
(check-sat)
(pop 1)
; lemma: node 23874 (concat, rule 9) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x13728 ((_ zero_extend 24) leaf_0)))
(let (($x7375 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x13728) ?x13728)))
(not $x7375))))
(check-sat)
(pop 1)
; lemma: node 24180 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15058 (= (bvadd (_ bv18446744073706336263 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073706336263 64)))))
(not $x15058)))
(check-sat)
(pop 1)
; lemma: node 24474 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x7082 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
(not $x7082)))
(check-sat)
(pop 1)
; lemma: node 24474 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let (($x6506 (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
(not $x6506)))
(check-sat)
(pop 1)
; lemma: node 24474 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x5480 ((_ zero_extend 1) leaf_1)))
(let (($x7415 (bvult ?x5480 (_ bv128 8))))
(not $x7415))))
(check-sat)
(pop 1)
; lemma: node 24474 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let ((?x5480 ((_ zero_extend 1) leaf_1)))
(let ((?x14814 (bvadd (bvmul ((_ zero_extend 7) leaf_0) (_ bv128 8)) ?x5480)))
(let (($x20716 (= ?x14814 (bvadd ?x5480 (bvmul (_ bv128 8) ((_ zero_extend 7) leaf_0))))))
(not $x20716)))))
(check-sat)
(pop 1)
; lemma: node 25259 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x6309 (= (bvadd (_ bv39 64) leaf_0) (bvadd leaf_0 (_ bv39 64)))))
(not $x6309)))
(check-sat)
(pop 1)
; lemma: node 25273 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x25273 ((_ extract 7 0) (_ bv2147483648 32))))
(let (($x23177 (= (_ bv0 8) ?x25273)))
(not $x23177))))
(check-sat)
(pop 1)
; lemma: node 25368 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(declare-fun leaf_1 () (_ BitVec 6))
(assert
 (let (($x22714 (= (bvadd (_ bv55 6) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv55 6)))))
(not $x22714)))
(check-sat)
(pop 1)
; lemma: node 26341 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x15070 (= (bvadd (_ bv18446744073706336251 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073706336251 64)))))
(not $x15070)))
(check-sat)
(pop 1)
; lemma: rule 10 (concat)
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
 (let ((?x15079 (concat x0 x1)))
(let (($x19375 (= ?x15079 (bvadd (bvmul y0 (_ bv256 31)) y1))))
(not $x19375))))
(check-sat)
(pop 1)
; lemma: node 27167 (concat, rule 10) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x14931 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x14931)))
(check-sat)
(pop 1)
; lemma: node 27167 (concat, rule 10) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x18271 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x18271)))
(check-sat)
(pop 1)
; lemma: node 27167 (concat, rule 10) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12564 ((_ zero_extend 23) leaf_0)))
(let (($x18154 (bvult ?x12564 (_ bv256 31))))
(not $x18154))))
(check-sat)
(pop 1)
; lemma: node 27167 (concat, rule 10) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x12564 ((_ zero_extend 23) leaf_0)))
(let (($x13669 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x12564) ?x12564)))
(not $x13669))))
(check-sat)
(pop 1)
; lemma: node 27171 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x14847 (bvnot leaf_0)))
(let (($x9823 (= ?x14847 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x9823))))
(check-sat)
(pop 1)
; lemma: node 27390 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x9162 (bvnot leaf_0)))
(let (($x25641 (= ?x9162 (bvadd (bvneg leaf_0) (_ bv127 7)))))
(not $x25641))))
(check-sat)
(pop 1)
; lemma: node 27411 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x10039 (bvadd leaf_0 (_ bv8 64))))
(let ((?x20685 (bvadd (_ bv8 64) leaf_0)))
(let (($x23173 (= ?x20685 ?x10039)))
(not $x23173)))))
(check-sat)
(pop 1)
; lemma: node 27423 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23154 (= (bvadd (_ bv37 64) leaf_0) (bvadd leaf_0 (_ bv37 64)))))
(not $x23154)))
(check-sat)
(pop 1)
; lemma: node 27507 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23157 (= (bvadd (_ bv43 64) leaf_0) (bvadd leaf_0 (_ bv43 64)))))
(not $x23157)))
(check-sat)
(pop 1)
; lemma: node 27508 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x9802 (bvnot leaf_0)))
(let (($x9265 (= ?x9802 (bvadd (bvneg leaf_0) (_ bv255 8)))))
(not $x9265))))
(check-sat)
(pop 1)
; lemma: node 27526 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x23144 (= (bvnot (bvneg leaf_0)) (bvadd leaf_0 (_ bv255 8)))))
(not $x23144)))
(check-sat)
(pop 1)
; lemma: node 27741 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x23143 (= (bvadd (_ bv47 64) leaf_0) (bvadd leaf_0 (_ bv47 64)))))
(not $x23143)))
(check-sat)
(pop 1)
