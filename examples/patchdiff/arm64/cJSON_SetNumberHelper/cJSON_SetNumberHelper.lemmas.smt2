; drdoom normalisation lemmas for the certificate of original cJSON_SetNumberHelper vs recovered cJSON_SetNumberHelper (aarch64)
; 158 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e9fdcad6b631789989fa236987f323bba0193ccbdf741d5ebd1efab86ad1211b
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 2032
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 52))
(declare-fun leaf_1 () (_ BitVec 11))
(assert
 (let (($x65840 (and (= leaf_1 (_ bv2047 11)) (not (= leaf_0 (_ bv0 52))))))
(let ((?x37261 (ite $x65840 (_ bv1 8) (_ bv0 8))))
(let (($x75755 (= (bvand ?x37261 (_ bv254 8)) (_ bv0 8))))
(not $x75755)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 4310
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_2 () (_ BitVec 6))
(declare-fun leaf_3 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let ((?x46424 (ite (not (or (not (= leaf_3 (_ bv0 58))) (= leaf_2 (bvadd leaf_1 (_ bv20 6))))) (_ bv0 16) leaf_0)))
(let (($x42838 (= (bvand ?x46424 (_ bv65535 16)) (_ bv0 16))))
(not $x42838))))
(check-sat)
(pop 1)
; lemma: mask of leaf 4330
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
 (let (($x52511 (or (not (= leaf_2 (_ bv0 49))) (bvule (_ bv32720 15) leaf_1))))
(let (($x4957 (bvule leaf_3 (_ bv18446744073709551560 64))))
(let (($x9696 (not (and $x4957 $x52511))))
(let (($x77721 (= leaf_4 (_ bv0 48))))
(let (($x5604 (not $x77721)))
(let (($x76372 (bvule (_ bv65488 16) leaf_5)))
(let (($x6428 (and $x77721 (bvule leaf_5 (_ bv49096 16)))))
(let (($x36580 (= (bvand (ite (or (not (or $x6428 $x76372 $x5604)) $x9696) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x36580))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 8324
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_2 () (_ BitVec 7))
(declare-fun leaf_3 () (_ BitVec 57))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x79717 (not (= leaf_3 (_ bv0 57)))))
(let (($x13427 (not (or $x79717 (bvule (_ bv67 7) (bvadd (bvadd (bvneg leaf_2) leaf_1) (_ bv55 7)))))))
(let (($x4871 (= (bvand (ite $x13427 (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x4871)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 9982
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x63963 (= (bvand (bvand leaf_0 (_ bv3 64)) (_ bv18446744073709551612 64)) (_ bv0 64))))
(not $x63963)))
(check-sat)
(pop 1)
; lemma: mask of leaf 16714
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x99340 ((_ to_fp 11 53) (bvadd (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x66753 (= (bvand (ite (fp.leq (fp #b0 #b10000011110 #x0000000000000) ?x99340) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x66753))))
(check-sat)
(pop 1)
; lemma: mask of leaf 16885
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x42853 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x42853)))
(check-sat)
(pop 1)
; lemma: mask of leaf 17573
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 7))
(declare-fun leaf_2 () (_ BitVec 7))
(declare-fun leaf_3 () (_ BitVec 57))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x79717 (not (= leaf_3 (_ bv0 57)))))
(let (($x13427 (not (or $x79717 (bvule (_ bv67 7) (bvadd (bvadd (bvneg leaf_2) leaf_1) (_ bv55 7)))))))
(let (($x4871 (= (bvand (ite $x13427 (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x4871)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 17632
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 16))
(declare-fun leaf_2 () (_ BitVec 48))
(declare-fun leaf_3 () (_ BitVec 15))
(declare-fun leaf_4 () (_ BitVec 49))
(declare-fun leaf_5 () (_ BitVec 64))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let (($x61146 (bvule (_ bv65496 16) leaf_1)))
(let (($x61152 (= leaf_2 (_ bv0 48))))
(let (($x3978 (not $x61152)))
(let (($x7154 (and $x61152 (bvule leaf_1 (_ bv49108 16)))))
(let (($x46417 (or (not (= leaf_4 (_ bv0 49))) (bvule (_ bv32728 15) leaf_3))))
(let (($x47083 (bvule leaf_5 (_ bv18446744073709551572 64))))
(let (($x50610 (not (and $x47083 $x46417))))
(let (($x4063 (= (bvand (ite (or $x50610 (not (or $x7154 $x3978 $x61146))) (_ bv0 16) leaf_0) (_ bv65535 16)) (_ bv0 16))))
(not $x4063))))))))))
(check-sat)
(pop 1)
; lemma: mask of leaf 25034
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 15))
(declare-fun leaf_1 () (_ BitVec 49))
(declare-fun leaf_2 () (_ BitVec 64))
(declare-fun leaf_3 () (_ BitVec 48))
(declare-fun leaf_4 () (_ BitVec 16))
(assert
 (let (($x5719 (and (bvule leaf_2 (_ bv18446744073709551560 64)) (or (not (= leaf_1 (_ bv0 49))) (bvule (_ bv32720 15) leaf_0)))))
(let (($x75764 (or (and (= leaf_3 (_ bv0 48)) (bvule leaf_4 (_ bv49096 16))) (bvule (_ bv65488 16) leaf_4) (not (= leaf_3 (_ bv0 48))))))
(let (($x3080 (= (bvand (ite (or (not $x75764) (not $x5719)) (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x3080)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 30303
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 48))
(declare-fun leaf_2 () (_ BitVec 15))
(declare-fun leaf_3 () (_ BitVec 49))
(declare-fun leaf_4 () (_ BitVec 64))
(assert
 (let (($x16911 (or (and (= leaf_1 (_ bv0 48)) (bvule leaf_0 (_ bv49108 16))) (not (= leaf_1 (_ bv0 48))) (bvule (_ bv65496 16) leaf_0))))
(let (($x10549 (and (bvule leaf_4 (_ bv18446744073709551572 64)) (or (not (= leaf_3 (_ bv0 49))) (bvule (_ bv32728 15) leaf_2)))))
(let (($x3833 (= (bvand (ite (or (not $x10549) (not $x16911)) (_ bv0 16) (_ bv0 16)) (_ bv65535 16)) (_ bv0 16))))
(not $x3833)))))
(check-sat)
(pop 1)
; lemma: mask of leaf 49394
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x99340 ((_ to_fp 11 53) (bvadd (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x3173 (= (bvand (ite (fp.lt ?x99340 (fp #b1 #b10000011110 #x0000000000000)) (_ bv1 8) (_ bv0 8)) (_ bv254 8)) (_ bv0 8))))
(not $x3173))))
(check-sat)
(pop 1)
; lemma: mask of leaf 70567
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 16))
(declare-fun leaf_1 () (_ BitVec 6))
(declare-fun leaf_2 () (_ BitVec 6))
(declare-fun leaf_3 () (_ BitVec 58))
(assert
 (= (bvand leaf_0 (_ bv65535 16)) (_ bv0 16)))
(assert
 (let ((?x46424 (ite (not (or (not (= leaf_3 (_ bv0 58))) (= leaf_2 (bvadd leaf_1 (_ bv20 6))))) (_ bv0 16) leaf_0)))
(let (($x42838 (= (bvand ?x46424 (_ bv65535 16)) (_ bv0 16))))
(not $x42838))))
(check-sat)
(pop 1)
; lemma: mask of leaf 133750
(push 1)
; benchmark generated from python API
(assert
 (let (($x6532 (= (bvand ((_ extract 31 24) (_ bv2147483647 32)) (_ bv128 8)) (_ bv0 8))))
(not $x6532)))
(check-sat)
(pop 1)
; lemma: rule 0 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (let ((?x4246 (bvmul y0 (_ bv256 32))))
 (= x0 ?x4246)))
(assert
 (let ((?x3301 ((_ extract 7 0) y0)))
(let (($x61184 (= ((_ extract 15 8) x0) ?x3301)))
(not $x61184))))
(check-sat)
(pop 1)
; lemma: node 69 (extract, rule 0) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x66515 (= (_ bv2147483648 32) (bvmul (_ bv8388608 32) (_ bv256 32)))))
(not $x66515)))
(check-sat)
(pop 1)
; lemma: node 69 (extract, rule 0) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x62070 (= (_ bv0 8) ((_ extract 7 0) (_ bv8388608 32)))))
(not $x62070)))
(check-sat)
(pop 1)
; lemma: node 133 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 169 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 171 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 128))
(assert
 (let (($x50016 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x50016)))
(check-sat)
(pop 1)
; lemma: node 230 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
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
 (let ((?x3193 (concat x0 x1)))
(let (($x121108 (= ?x3193 (bvadd (bvmul y0 (_ bv9223372036854775808 64)) y1))))
(not $x121108))))
(check-sat)
(pop 1)
; lemma: node 258 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x17301 (= (_ bv0 1) ((_ extract 0 0) (_ bv0 64)))))
(not $x17301)))
(check-sat)
(pop 1)
; lemma: node 258 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let (($x3979 (= leaf_0 ((_ extract 62 0) ((_ zero_extend 1) leaf_0)))))
(not $x3979)))
(check-sat)
(pop 1)
; lemma: node 258 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x83824 ((_ zero_extend 1) leaf_0)))
(let (($x3982 (bvult ?x83824 (_ bv9223372036854775808 64))))
(not $x3982))))
(check-sat)
(pop 1)
; lemma: node 258 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 63))
(assert
 (let ((?x83824 ((_ zero_extend 1) leaf_0)))
(let (($x3564 (= (bvadd (bvmul (_ bv0 64) (_ bv9223372036854775808 64)) ?x83824) ?x83824)))
(not $x3564))))
(check-sat)
(pop 1)
; lemma: rule 2 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv65536 32))))
(assert
 (let ((?x3301 ((_ extract 7 0) y0)))
(let (($x80436 (= ((_ extract 23 16) x0) ?x3301)))
(not $x80436))))
(check-sat)
(pop 1)
; lemma: node 383 (extract, rule 2) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x33135 (= (_ bv2147483648 32) (bvmul (_ bv32768 32) (_ bv65536 32)))))
(not $x33135)))
(check-sat)
(pop 1)
; lemma: node 383 (extract, rule 2) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x61161 (= (_ bv0 8) ((_ extract 7 0) (_ bv32768 32)))))
(not $x61161)))
(check-sat)
(pop 1)
; lemma: node 432 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3221 (= (bvadd (_ bv49 64) leaf_0) (bvadd leaf_0 (_ bv49 64)))))
(not $x3221)))
(check-sat)
(pop 1)
; lemma: node 464 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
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
 (let ((?x14754 (concat x0 x1)))
(let (($x61160 (= ?x14754 (bvadd (bvmul y0 (_ bv256 32)) y1))))
(not $x61160))))
(check-sat)
(pop 1)
; lemma: node 485 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3181 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x3181)))
(check-sat)
(pop 1)
; lemma: node 485 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x49321 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x49321)))
(check-sat)
(pop 1)
; lemma: node 485 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3309 (bvult ?x3784 (_ bv256 32))))
(not $x3309))))
(check-sat)
(pop 1)
; lemma: node 485 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3217 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x3784) ?x3784)))
(not $x3217))))
(check-sat)
(pop 1)
; lemma: node 675 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: rule 4 (concat)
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
 (let ((?x80448 (concat x0 x1)))
(let (($x3413 (= ?x80448 (bvadd (bvmul y0 (_ bv256 31)) y1))))
(not $x3413))))
(check-sat)
(pop 1)
; lemma: node 753 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3376 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x3376)))
(check-sat)
(pop 1)
; lemma: node 753 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x82051 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x82051)))
(check-sat)
(pop 1)
; lemma: node 753 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x66647 (bvult ?x64273 (_ bv256 31))))
(not $x66647))))
(check-sat)
(pop 1)
; lemma: node 753 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x3340 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x64273) ?x64273)))
(not $x3340))))
(check-sat)
(pop 1)
; lemma: node 771 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 819 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3363 (= (bvadd (_ bv41 64) leaf_0) (bvadd leaf_0 (_ bv41 64)))))
(not $x3363)))
(check-sat)
(pop 1)
; lemma: node 915 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x915 ((_ extract 7 0) (_ bv2147483647 32))))
(let (($x3347 (= (_ bv255 8) ?x915)))
(not $x3347))))
(check-sat)
(pop 1)
; lemma: node 966 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3348 (= (bvadd (_ bv42 64) leaf_0) (bvadd leaf_0 (_ bv42 64)))))
(not $x3348)))
(check-sat)
(pop 1)
; lemma: node 1110 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(declare-fun leaf_1 () (_ BitVec 7))
(assert
 (let (($x12650 (= (bvadd (_ bv55 7) leaf_0 (bvneg leaf_1)) (bvadd (bvadd (bvneg leaf_1) leaf_0) (_ bv55 7)))))
(not $x12650)))
(check-sat)
(pop 1)
; lemma: node 1134 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 1300 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 1375 (extract)
(push 1)
; benchmark generated from python API
(assert
 (let ((?x1375 ((_ extract 7 0) (_ bv2147483648 32))))
(let (($x3349 (= (_ bv0 8) ?x1375)))
(not $x3349))))
(check-sat)
(pop 1)
; lemma: node 1516 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 1547 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4936 (= (bvadd (_ bv50 64) leaf_0) (bvadd leaf_0 (_ bv50 64)))))
(not $x4936)))
(check-sat)
(pop 1)
; lemma: node 1743 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 2158 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x45625 (= (bvsub leaf_0 (_ bv65543 64)) (bvadd leaf_0 (_ bv18446744073709486073 64)))))
(not $x45625)))
(check-sat)
(pop 1)
; lemma: node 2515 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x78031 (= (bvadd (_ bv53 64) leaf_0) (bvadd leaf_0 (_ bv53 64)))))
(not $x78031)))
(check-sat)
(pop 1)
; lemma: node 2638 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x5070 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x5070)))
(check-sat)
(pop 1)
; lemma: node 2659 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 2974 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4955 (= (bvadd (bvadd leaf_0 (_ bv1114112 64)) (_ bv60 64)) (bvadd leaf_0 (_ bv1114172 64)))))
(not $x4955)))
(check-sat)
(pop 1)
; lemma: node 3040 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x78104 (= (bvadd (_ bv18446744073708437559 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073708437559 64)))))
(not $x78104)))
(check-sat)
(pop 1)
; lemma: node 3112 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3181 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x3181)))
(check-sat)
(pop 1)
; lemma: node 3112 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x49321 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x49321)))
(check-sat)
(pop 1)
; lemma: node 3112 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3309 (bvult ?x3784 (_ bv256 32))))
(not $x3309))))
(check-sat)
(pop 1)
; lemma: node 3112 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3217 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x3784) ?x3784)))
(not $x3217))))
(check-sat)
(pop 1)
; lemma: node 3184 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let ((?x45616 (bvneg ?x64273)))
(let (($x3391 (= (bvmul (_ bv2147483647 31) ?x64273) ?x45616)))
(not $x3391)))))
(check-sat)
(pop 1)
; lemma: node 3208 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 3286 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x52580 (= (bvsub (bvadd leaf_0 (_ bv48 64)) (bvadd leaf_1 (_ bv18446744073709486073 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65591 64)))))
(not $x52580)))
(check-sat)
(pop 1)
; lemma: node 3405 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let ((?x45616 (bvneg ?x64273)))
(let (($x3391 (= (bvmul (_ bv2147483647 31) ?x64273) ?x45616)))
(not $x3391)))))
(check-sat)
(pop 1)
; lemma: node 3598 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 3692 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x20105 (bvmul (_ bv18446744073709551615 64) leaf_0)))
(let (($x63991 (= ?x20105 (bvneg leaf_0))))
(not $x63991))))
(check-sat)
(pop 1)
; lemma: rule 5 (concat)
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
 (let ((?x7568 (concat x0 x1)))
(let (($x62348 (= ?x7568 (bvadd (bvmul y0 (_ bv2147483648 32)) y1))))
(not $x62348))))
(check-sat)
(pop 1)
; lemma: node 3817 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x3630 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x3630)))
(check-sat)
(pop 1)
; lemma: node 3817 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x3934 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x3934)))
(check-sat)
(pop 1)
; lemma: node 3817 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x50019 ((_ zero_extend 1) leaf_1)))
(let (($x3779 (bvult ?x50019 (_ bv2147483648 32))))
(not $x3779))))
(check-sat)
(pop 1)
; lemma: node 3817 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x42855 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x42855)))
(check-sat)
(pop 1)
; lemma: node 3823 (concat, rule 3) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3181 (= (_ bv0 24) ((_ extract 23 0) (_ bv0 32)))))
(not $x3181)))
(check-sat)
(pop 1)
; lemma: node 3823 (concat, rule 3) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x49321 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0)))))
(not $x49321)))
(check-sat)
(pop 1)
; lemma: node 3823 (concat, rule 3) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3309 (bvult ?x3784 (_ bv256 32))))
(not $x3309))))
(check-sat)
(pop 1)
; lemma: node 3823 (concat, rule 3) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x3784 ((_ zero_extend 24) leaf_0)))
(let (($x3217 (= (bvadd (bvmul (_ bv0 32) (_ bv256 32)) ?x3784) ?x3784)))
(not $x3217))))
(check-sat)
(pop 1)
; lemma: node 3898 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4000 (= (bvadd (_ bv52 64) leaf_0) (bvadd leaf_0 (_ bv52 64)))))
(not $x4000)))
(check-sat)
(pop 1)
; lemma: node 3920 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x52807 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x52807)))
(check-sat)
(pop 1)
; lemma: node 4160 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3376 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x3376)))
(check-sat)
(pop 1)
; lemma: node 4160 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x82051 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x82051)))
(check-sat)
(pop 1)
; lemma: node 4160 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x66647 (bvult ?x64273 (_ bv256 31))))
(not $x66647))))
(check-sat)
(pop 1)
; lemma: node 4160 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x3340 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x64273) ?x64273)))
(not $x3340))))
(check-sat)
(pop 1)
; lemma: node 4307 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x5070 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x5070)))
(check-sat)
(pop 1)
; lemma: node 4457 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 4467 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 4516 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 4545 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 7))
(assert
 (let ((?x14336 (bvmul (_ bv127 7) leaf_0)))
(let (($x60627 (= ?x14336 (bvneg leaf_0))))
(not $x60627))))
(check-sat)
(pop 1)
; lemma: node 4569 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 5523 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x62170 ((_ extract 7 0) leaf_0)))
(let ((?x62160 ((_ extract 7 0) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x59641 (= ?x62160 ?x62170)))
(not $x59641)))))
(check-sat)
(pop 1)
; lemma: node 11450 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x49323 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x49323)))
(check-sat)
(pop 1)
; lemma: node 12365 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x20280 (bvadd leaf_0 (_ bv1114112 64))))
(let ((?x59164 (bvadd (_ bv1114112 64) leaf_0)))
(let (($x59264 (= ?x59164 ?x20280)))
(not $x59264)))))
(check-sat)
(pop 1)
; lemma: node 13754 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: rule 6 (concat)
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
 (let ((?x19366 (concat x0 x1 x2)))
(let (($x3101 (= ?x19366 (bvadd (bvadd (bvmul y0 (_ bv4503599627370496 63)) (bvmul y1 (_ bv2251799813685248 63))) y2))))
(not $x3101))))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let (($x2981 (= leaf_0 ((_ extract 10 0) ((_ zero_extend 52) leaf_0)))))
(not $x2981)))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) link 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x65713 (= (_ bv1 1) ((_ extract 0 0) (_ bv1 63)))))
(not $x65713)))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) bound 1
(push 1)
; benchmark generated from python API
(assert
 (let (($x3790 (bvult (_ bv1 63) (_ bv2 63))))
(not $x3790)))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let (($x81813 (= leaf_1 ((_ extract 50 0) ((_ zero_extend 12) leaf_1)))))
(not $x81813)))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(assert
 (let ((?x4595 ((_ zero_extend 12) leaf_1)))
(let (($x34541 (bvult ?x4595 (_ bv2251799813685248 63))))
(not $x34541))))
(check-sat)
(pop 1)
; lemma: node 20683 (concat, rule 6) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 51))
(declare-fun leaf_0 () (_ BitVec 11))
(assert
 (let ((?x3250 (bvadd (bvadd (bvmul (_ bv4503599627370496 63) ((_ zero_extend 52) leaf_0)) ((_ zero_extend 12) leaf_1)) (_ bv2251799813685248 63))))
(let ((?x4595 ((_ zero_extend 12) leaf_1)))
(let ((?x26827 (bvadd (bvadd (bvmul ((_ zero_extend 52) leaf_0) (_ bv4503599627370496 63)) (bvmul (_ bv1 63) (_ bv2251799813685248 63))) ?x4595)))
(let (($x29683 (= ?x26827 ?x3250)))
(not $x29683))))))
(check-sat)
(pop 1)
; lemma: node 20758 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 24479 (concat, rule 5) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x3630 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
(not $x3630)))
(check-sat)
(pop 1)
; lemma: node 24479 (concat, rule 5) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let (($x3934 (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
(not $x3934)))
(check-sat)
(pop 1)
; lemma: node 24479 (concat, rule 5) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(assert
 (let ((?x50019 ((_ zero_extend 1) leaf_1)))
(let (($x3779 (bvult ?x50019 (_ bv2147483648 32))))
(not $x3779))))
(check-sat)
(pop 1)
; lemma: node 24479 (concat, rule 5) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 31))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x42855 (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) (_ bv2147483648 32)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x42855)))
(check-sat)
(pop 1)
; lemma: node 40073 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x5070 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0))) (bvadd ((_ zero_extend 23) leaf_0) (_ bv2147483647 31)))))
(not $x5070)))
(check-sat)
(pop 1)
; lemma: node 114808 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 116400 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 121058 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 121076 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 121087 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 121099 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 121100 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 121102 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 133669 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x10434 (= (bvadd (_ bv55 64) leaf_0) (bvadd leaf_0 (_ bv55 64)))))
(not $x10434)))
(check-sat)
(pop 1)
; lemma: node 133670 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x4750 (bvadd leaf_0 (_ bv40 64))))
(let ((?x79741 (bvadd (_ bv40 64) leaf_0)))
(let (($x4753 (= ?x79741 ?x4750)))
(not $x4753)))))
(check-sat)
(pop 1)
; lemma: node 133671 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 133691 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let ((?x45616 (bvneg ?x64273)))
(let (($x3391 (= (bvmul (_ bv2147483647 31) ?x64273) ?x45616)))
(not $x3391)))))
(check-sat)
(pop 1)
; lemma: node 133715 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 133722 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: rule 7 (extract)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 32))
(declare-fun x0 () (_ BitVec 32))
(assert
 (= x0 (bvmul y0 (_ bv16777216 32))))
(assert
 (let ((?x3301 ((_ extract 7 0) y0)))
(let (($x43054 (= ((_ extract 31 24) x0) ?x3301)))
(not $x43054))))
(check-sat)
(pop 1)
; lemma: node 133725 (extract, rule 7) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x3434 (= (_ bv2147483648 32) (bvmul (_ bv128 32) (_ bv16777216 32)))))
(not $x3434)))
(check-sat)
(pop 1)
; lemma: node 133725 (extract, rule 7) recombine
(push 1)
; benchmark generated from python API
(assert
 (let (($x3320 (= (_ bv128 8) ((_ extract 7 0) (_ bv128 32)))))
(not $x3320)))
(check-sat)
(pop 1)
; lemma: node 133758 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 133763 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 133768 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x14541 (= (bvadd (_ bv51 64) leaf_0) (bvadd leaf_0 (_ bv51 64)))))
(not $x14541)))
(check-sat)
(pop 1)
; lemma: node 133779 (concat, rule 4) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x3376 (= (_ bv0 23) ((_ extract 22 0) (_ bv0 31)))))
(not $x3376)))
(check-sat)
(pop 1)
; lemma: node 133779 (concat, rule 4) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x82051 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0)))))
(not $x82051)))
(check-sat)
(pop 1)
; lemma: node 133779 (concat, rule 4) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x66647 (bvult ?x64273 (_ bv256 31))))
(not $x66647))))
(check-sat)
(pop 1)
; lemma: node 133779 (concat, rule 4) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let ((?x64273 ((_ zero_extend 23) leaf_0)))
(let (($x3340 (= (bvadd (bvmul (_ bv0 31) (_ bv256 31)) ?x64273) ?x64273)))
(not $x3340))))
(check-sat)
(pop 1)
; lemma: node 133780 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x52807 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x52807)))
(check-sat)
(pop 1)
; lemma: node 133799 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3785 (= (bvsub (bvadd leaf_0 (_ bv40 64)) (bvadd leaf_1 (_ bv18446744073709486077 64))) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv65579 64)))))
(not $x3785)))
(check-sat)
(pop 1)
; lemma: node 133800 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x3017 (= (bvsub leaf_0 (_ bv65539 64)) (bvadd leaf_0 (_ bv18446744073709486077 64)))))
(not $x3017)))
(check-sat)
(pop 1)
; lemma: node 133804 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 133806 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 133827 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 133844 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x34555 (= (bvadd (_ bv43 64) leaf_0) (bvadd leaf_0 (_ bv43 64)))))
(not $x34555)))
(check-sat)
(pop 1)
; lemma: node 133861 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (= (bvand leaf_0 (_ bv254 8)) (_ bv0 8)))
(assert
 (let (($x52807 (= (bvmul (_ bv4294967295 32) ((_ zero_extend 24) leaf_0)) (bvneg ((_ zero_extend 24) leaf_0)))))
(not $x52807)))
(check-sat)
(pop 1)
; lemma: node 133867 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 64))
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x31142 (= (bvadd (_ bv18446744073708437547 64) leaf_0 (bvneg leaf_1)) (bvadd (bvadd leaf_0 (bvneg leaf_1)) (_ bv18446744073708437547 64)))))
(not $x31142)))
(check-sat)
(pop 1)
; lemma: node 133889 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 133903 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 6))
(assert
 (let (($x61042 (= (bvadd (_ bv20 6) leaf_0) (bvadd leaf_0 (_ bv20 6)))))
(not $x61042)))
(check-sat)
(pop 1)
; lemma: node 133936 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x3018 (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
(not $x3018)))
(check-sat)
(pop 1)
; lemma: node 133936 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let (($x11137 (= leaf_1 ((_ extract 62 0) ((_ zero_extend 1) leaf_1)))))
(not $x11137)))
(check-sat)
(pop 1)
; lemma: node 133936 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(assert
 (let ((?x3430 ((_ zero_extend 1) leaf_1)))
(let (($x3025 (bvult ?x3430 (_ bv9223372036854775808 64))))
(not $x3025))))
(check-sat)
(pop 1)
; lemma: node 133936 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 63))
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let (($x3272 (= (bvadd (bvmul ((_ zero_extend 63) leaf_0) (_ bv9223372036854775808 64)) ((_ zero_extend 1) leaf_1)) (bvadd (bvmul (_ bv9223372036854775808 64) ((_ zero_extend 63) leaf_0)) ((_ zero_extend 1) leaf_1)))))
(not $x3272)))
(check-sat)
(pop 1)
; lemma: node 133950 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x4030 (= (bvadd (_ bv54 64) leaf_0) (bvadd leaf_0 (_ bv54 64)))))
(not $x4030)))
(check-sat)
(pop 1)
; lemma: node 133953 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x3395 (bvadd leaf_0 (_ bv48 64))))
(let ((?x34532 (bvadd (_ bv48 64) leaf_0)))
(let (($x30388 (= ?x34532 ?x3395)))
(not $x30388)))))
(check-sat)
(pop 1)
; lemma: node 133978 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(assert
 (let ((?x24548 (bvnot leaf_0)))
(let (($x10324 (= ?x24548 (bvadd (bvneg leaf_0) (_ bv2147483647 31)))))
(not $x10324))))
(check-sat)
(pop 1)
; lemma: node 133982 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(assert
 (let ((?x50026 (bvnot leaf_0)))
(let (($x73702 (= ?x50026 (bvadd leaf_0 (_ bv1 1)))))
(not $x73702))))
(check-sat)
(pop 1)
; lemma: node 133984 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 133985 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 133986 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 133988 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 31))
(declare-fun leaf_1 () (_ BitVec 1))
(assert
 (let ((?x62170 ((_ extract 7 0) leaf_0)))
(let ((?x62160 ((_ extract 7 0) (bvadd (bvmul (_ bv2147483648 32) ((_ zero_extend 31) leaf_1)) ((_ zero_extend 1) leaf_0)))))
(let (($x59641 (= ?x62160 ?x62170)))
(not $x59641)))))
(check-sat)
(pop 1)
; lemma: node 133998 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 133999 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 134008 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
; lemma: node 134009 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x59714 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x59714)))
(check-sat)
(pop 1)
