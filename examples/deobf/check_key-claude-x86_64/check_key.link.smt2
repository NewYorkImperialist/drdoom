; drdoom normalisation link for the certificate of original check_key vs recovered check_key (x86_64)
; 108 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
; sha256 recovered C: 8cd36c1c2a182194a5b460871f7e4045e6b3209e95477c84455f2d8e8f1fa5ae
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun in_R15 () (_ BitVec 64))
(declare-fun in_R14 () (_ BitVec 64))
(declare-fun in_R13 () (_ BitVec 64))
(declare-fun in_R12 () (_ BitVec 64))
(declare-fun in_RBP () (_ BitVec 64))
(declare-fun in_RBX () (_ BitVec 64))
(define-fun drdoom_leaf_53227 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_117912 () (_ BitVec 1) ((_ extract 0 0) drdoom_leaf_53227))
(define-fun drdoom_leaf_23080 () (_ BitVec 1) (bvadd drdoom_leaf_117912 #b1))
(define-fun drdoom_leaf_25113 () (_ BitVec 1) ((_ extract 1 1) drdoom_leaf_53227))
(define-fun drdoom_leaf_111992 () (_ BitVec 1) ((_ extract 2 2) drdoom_leaf_53227))
(define-fun drdoom_leaf_25467 () (_ BitVec 3) (let ((a!1 (bvadd (bvadd ((_ zero_extend 2) drdoom_leaf_23080)
                         (bvmul #b010 ((_ zero_extend 2) drdoom_leaf_25113)))
                  (bvmul #b100 ((_ zero_extend 2) drdoom_leaf_111992)))))
  (bvadd a!1 #b100)))
(define-fun drdoom_leaf_102451 () (_ BitVec 1) ((_ extract 3 3) drdoom_leaf_53227))
(define-fun drdoom_leaf_122603 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_53227))
(define-fun drdoom_leaf_6448 () (_ BitVec 5) (let ((a!1 (bvadd (bvadd ((_ zero_extend 2) drdoom_leaf_25467)
                         (bvmul #b01000 ((_ zero_extend 4) drdoom_leaf_102451)))
                  (bvmul #b10000 ((_ zero_extend 4) drdoom_leaf_122603)))))
  (bvadd a!1 #b10000)))
(define-fun drdoom_leaf_8903 () (_ BitVec 4) ((_ extract 16 13) drdoom_leaf_53227))
(define-fun drdoom_leaf_13599 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_95299 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_15410 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000005)))
(define-fun drdoom_leaf_17885 () (_ BitVec 1) ((_ extract 30 30) drdoom_leaf_53227))
(define-fun drdoom_leaf_19252 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_53227))
(define-fun drdoom_leaf_21358 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_28457 () (_ BitVec 64) (bvand drdoom_leaf_95299 #x000000000000000f))
(define-fun drdoom_leaf_28478 () (_ BitVec 1) ((_ extract 12 12) drdoom_leaf_53227))
(define-fun drdoom_leaf_34930 () (_ BitVec 4) ((_ extract 25 22) drdoom_leaf_53227))
(define-fun drdoom_leaf_35245 () (_ BitVec 8) (select mem0 drdoom_leaf_95299))
(define-fun drdoom_leaf_37222 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_38016 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_43107 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000007)))
(define-fun drdoom_leaf_110177 () (_ BitVec 2) ((_ extract 8 7) drdoom_leaf_53227))
(define-fun drdoom_leaf_114837 () (_ BitVec 2) ((_ extract 6 5) drdoom_leaf_53227))
(define-fun drdoom_leaf_146877 () (_ BitVec 2) ((_ extract 10 9) drdoom_leaf_53227))
(define-fun drdoom_leaf_158320 () (_ BitVec 1) ((_ extract 11 11) drdoom_leaf_53227))
(define-fun drdoom_leaf_48390 () (_ BitVec 12) (let ((a!1 (bvadd (bvadd ((_ zero_extend 7) drdoom_leaf_6448)
                         (bvmul #xf80 ((_ zero_extend 10) drdoom_leaf_110177)))
                  (bvmul #x020 ((_ zero_extend 10) drdoom_leaf_114837)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x200 ((_ zero_extend 10) drdoom_leaf_146877)))
                  (bvmul #x800 ((_ zero_extend 11) drdoom_leaf_158320)))))
  (bvadd a!2 #x980))))
(define-fun drdoom_leaf_51913 () (_ BitVec 32) ((_ extract 31 0) drdoom_leaf_53227))
(define-fun drdoom_leaf_77553 () (_ BitVec 2) ((_ extract 28 27) drdoom_leaf_53227))
(define-fun drdoom_leaf_85419 () (_ BitVec 1) ((_ extract 26 26) drdoom_leaf_53227))
(define-fun drdoom_leaf_113357 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_53227))
(define-fun drdoom_leaf_144041 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_53227))
(define-fun drdoom_leaf_70966 () (_ BitVec 1) ((_ extract 20 20) drdoom_leaf_53227))
(define-fun drdoom_leaf_79818 () (_ BitVec 3) ((_ extract 19 17) drdoom_leaf_53227))
(define-fun drdoom_leaf_148090 () (_ BitVec 21) (let ((a!1 (bvadd (bvadd (bvmul #b111111110000000000000
                                ((_ zero_extend 17) drdoom_leaf_8903))
                         (bvmul #b000000001000000000000
                                ((_ zero_extend 20) drdoom_leaf_28478)))
                  ((_ zero_extend 9) drdoom_leaf_48390))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b100000000000000000000
                                ((_ zero_extend 20) drdoom_leaf_70966)))
                  (bvmul #b000100000000000000000
                         ((_ zero_extend 18) drdoom_leaf_79818)))))
  (bvadd a!2 #b100011110000000000000))))
(define-fun drdoom_leaf_53656 () (_ BitVec 31) (let ((a!1 (bvadd (bvadd (bvmul #b1000000000000000000000000000000
                                ((_ zero_extend 30) drdoom_leaf_17885))
                         (bvmul #b1111111110000000000000000000000
                                ((_ zero_extend 27) drdoom_leaf_34930)))
                  (bvmul #b1111000000000000000000000000000
                         ((_ zero_extend 29) drdoom_leaf_77553)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b0000100000000000000000000000000
                                ((_ zero_extend 30) drdoom_leaf_85419)))
                  (bvmul #b0100000000000000000000000000000
                         ((_ zero_extend 30) drdoom_leaf_113357)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b0000000001000000000000000000000
                                ((_ zero_extend 30) drdoom_leaf_144041)))
                  ((_ zero_extend 10) drdoom_leaf_148090))))
  (bvadd a!3 #b1011011110000000000000000000000)))))
(define-fun drdoom_leaf_58996 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000004)))
(define-fun drdoom_leaf_65993 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_88023 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_53227))
(define-fun drdoom_leaf_75794 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x00004000
                                ((_ zero_extend 28) drdoom_leaf_8903))
                         (bvmul #x80000000
                                ((_ zero_extend 30) drdoom_leaf_19252)))
                  (bvmul #x00800000 ((_ zero_extend 28) drdoom_leaf_34930))))
      (a!7 (bvadd (bvadd (bvmul #x7d244000
                                ((_ zero_extend 28) drdoom_leaf_8903))
                         (bvmul #x80000000
                                ((_ zero_extend 30) drdoom_leaf_19252)))
                  (bvmul #x48800000 ((_ zero_extend 28) drdoom_leaf_34930)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 (bvneg drdoom_leaf_51913))
                         ((_ zero_extend 1) drdoom_leaf_53656))
                  (bvmul #x00200000 ((_ zero_extend 31) drdoom_leaf_70966))))
      (a!8 (bvadd (bvadd (bvadd a!7 (bvmul #xdaba0b6f drdoom_leaf_51913))
                         (bvmul #x2545f491
                                ((_ zero_extend 1) drdoom_leaf_53656)))
                  (bvmul #x92200000 ((_ zero_extend 31) drdoom_leaf_70966)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x10000000
                                ((_ zero_extend 30) drdoom_leaf_77553)))
                  (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_88023))))
      (a!9 (bvadd (bvadd a!8
                         (bvmul #x10000000
                                ((_ zero_extend 30) drdoom_leaf_77553)))
                  (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_88023)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x00000100
                                ((_ zero_extend 30) drdoom_leaf_110177)))
                  (bvmul #x00000008 ((_ zero_extend 31) drdoom_leaf_111992))))
      (a!10 (bvadd (bvadd a!9
                          (bvmul #x45f49100
                                 ((_ zero_extend 30) drdoom_leaf_110177)))
                   (bvmul #x2a2fa488 ((_ zero_extend 31) drdoom_leaf_111992)))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #x00000002
                                ((_ zero_extend 31) drdoom_leaf_117912)))
                  (bvmul #x00000020 ((_ zero_extend 31) drdoom_leaf_122603))))
      (a!11 (bvadd (bvadd a!10
                          (bvmul #x4a8be922
                                 ((_ zero_extend 31) drdoom_leaf_117912)))
                   (bvmul #xa8be9220 ((_ zero_extend 31) drdoom_leaf_122603)))))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x00001000
                                ((_ zero_extend 31) drdoom_leaf_158320)))
                  #xe09d09dd))
      (a!12 (bvadd (bvadd a!11
                          (bvmul #x5f491000
                                 ((_ zero_extend 31) drdoom_leaf_158320)))
                   #x129fa3d5)))
  (bvxor drdoom_leaf_51913 a!6 a!12))))))))
(define-fun drdoom_leaf_78439 () (_ BitVec 8) (ite (= drdoom_leaf_51913 #xe66b7a5d) #x01 #x00))
(define-fun drdoom_leaf_79139 () (_ BitVec 64) (bvand drdoom_leaf_65993 #x000000000000000f))
(define-fun drdoom_leaf_88737 () (_ BitVec 8) (select mem0 drdoom_leaf_13599))
(define-fun drdoom_leaf_88875 () (_ BitVec 8) (ite (= drdoom_leaf_75794 #x7f4a7c15) #x01 #x00))
(define-fun drdoom_leaf_98529 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000003)))
(define-fun drdoom_leaf_102371 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_114548 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000001)))
(define-fun drdoom_leaf_115006 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_133877 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000002)))
(define-fun drdoom_leaf_136954 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_143719 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_145621 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_95299 #x0000000000000006)))
; instance: mask of leaf 28457
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 78439
(assert (let ((leaf_0 drdoom_leaf_51913)) (= (bvand (ite (= leaf_0 #xe66b7a5d) #x01 #x00) #xfe) #x00)))
; instance: mask of leaf 79139
(assert (let ((leaf_0 drdoom_leaf_65993)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 88875
(assert (let ((leaf_0 drdoom_leaf_75794)) (= (bvand (ite (= leaf_0 #x7f4a7c15) #x01 #x00) #xfe) #x00)))
; instance: node 622 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_53656) (leaf_1 drdoom_leaf_88023)) (let ((a!1 (bvmul #x2545f491
                  (bvadd ((_ zero_extend 1) leaf_0)
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_1))))))
  (= a!1
     (bvadd (bvmul #x2545f491 ((_ zero_extend 1) leaf_0))
            (bvmul #x80000000 ((_ zero_extend 31) leaf_1)))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_43107) (x1 drdoom_leaf_145621) (x2 drdoom_leaf_15410) (x3 drdoom_leaf_58996) (x4 drdoom_leaf_98529) (x5 drdoom_leaf_133877) (x6 drdoom_leaf_114548) (x7 drdoom_leaf_35245) (y0 ((_ zero_extend 56) drdoom_leaf_43107)) (y1 ((_ zero_extend 56) drdoom_leaf_145621)) (y2 ((_ zero_extend 56) drdoom_leaf_15410)) (y3 ((_ zero_extend 56) drdoom_leaf_58996)) (y4 ((_ zero_extend 56) drdoom_leaf_98529)) (y5 ((_ zero_extend 56) drdoom_leaf_133877)) (y6 ((_ zero_extend 56) drdoom_leaf_114548)) (y7 ((_ zero_extend 56) drdoom_leaf_35245))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
                                (bvmul y1 #x0001000000000000))
                         (bvmul y2 #x0000010000000000))
                  (bvmul y3 #x0000000100000000))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 (bvmul y4 #x0000000001000000))
                         (bvmul y5 #x0000000000010000))
                  (bvmul y6 #x0000000000000100))))
(let ((a!3 (and (= x0 ((_ extract 7 0) y0))
                (= x1 ((_ extract 7 0) y1))
                (= x2 ((_ extract 7 0) y2))
                (= x3 ((_ extract 7 0) y3))
                (= x4 ((_ extract 7 0) y4))
                (= x5 ((_ extract 7 0) y5))
                (= x6 ((_ extract 7 0) y6))
                (= x7 ((_ extract 7 0) y7))
                (bvult y1 #x0000000000000100)
                (bvult y2 #x0000000000000100)
                (bvult y3 #x0000000000000100)
                (bvult y4 #x0000000000000100)
                (bvult y5 #x0000000000000100)
                (bvult y6 #x0000000000000100)
                (bvult y7 #x0000000000000100)
                (not (= (concat (concat (concat (concat (concat (concat (concat x0 x1) x2) x3) x4) x5) x6) x7)
                        (bvadd a!2 y7))))))
  (not a!3))))))
; instance: node 4269 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_43107)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 4269 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_145621)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 4269 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_145621)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_15410)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 4269 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_15410)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_58996)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 4269 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_58996)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_98529)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 4269 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_98529)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_133877)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 4269 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_133877)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_114548)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 4269 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_114548)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_35245)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 4269 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_35245)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 4269 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_43107) (leaf_1 drdoom_leaf_145621) (leaf_2 drdoom_leaf_15410) (leaf_3 drdoom_leaf_58996) (leaf_4 drdoom_leaf_98529) (leaf_5 drdoom_leaf_133877) (leaf_6 drdoom_leaf_114548) (leaf_7 drdoom_leaf_35245)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2))
                         ((_ zero_extend 56) leaf_7))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))))))
; instance: node 7469 (distinct)
(assert (let ((leaf_0 drdoom_leaf_88737)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 15394 (distinct)
(assert (let ((leaf_0 drdoom_leaf_115006)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 16217 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_51913) (leaf_1 drdoom_leaf_117912) (leaf_2 drdoom_leaf_111992) (leaf_3 drdoom_leaf_122603) (leaf_4 drdoom_leaf_110177) (leaf_5 drdoom_leaf_158320) (leaf_6 drdoom_leaf_8903) (leaf_7 drdoom_leaf_70966) (leaf_8 drdoom_leaf_34930) (leaf_9 drdoom_leaf_77553) (leaf_10 drdoom_leaf_19252) (leaf_11 drdoom_leaf_53656) (leaf_12 drdoom_leaf_88023)) (let ((a!1 (bvadd (bvadd (bvmul #x7d244000 ((_ zero_extend 28) leaf_6))
                         (bvmul #x80000000 ((_ zero_extend 30) leaf_10)))
                  (bvmul #x48800000 ((_ zero_extend 28) leaf_8)))))
(let ((a!2 (bvadd (bvadd a!1 (bvmul #x92200000 ((_ zero_extend 31) leaf_7)))
                  (bvmul #x10000000 ((_ zero_extend 30) leaf_9))))
      (a!6 (bvadd (bvadd (bvadd a!1 (bvmul #xdaba0b6f leaf_0))
                         (bvmul #x2545f491 ((_ zero_extend 1) leaf_11)))
                  (bvmul #x92200000 ((_ zero_extend 31) leaf_7)))))
(let ((a!3 (bvadd (bvadd a!2 (bvmul #x45f49100 ((_ zero_extend 30) leaf_4)))
                  (bvmul #x2a2fa488 ((_ zero_extend 31) leaf_2))))
      (a!7 (bvadd (bvadd a!6 (bvmul #x10000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_12)))))
(let ((a!4 (bvadd (bvadd a!3 (bvmul #x4a8be922 ((_ zero_extend 31) leaf_1)))
                  (bvmul #xa8be9220 ((_ zero_extend 31) leaf_3))))
      (a!8 (bvadd (bvadd a!7 (bvmul #x45f49100 ((_ zero_extend 30) leaf_4)))
                  (bvmul #x2a2fa488 ((_ zero_extend 31) leaf_2)))))
(let ((a!5 (bvadd #x129fa3d5
                  (bvmul #xdaba0b6f leaf_0)
                  (bvadd a!4 (bvmul #x5f491000 ((_ zero_extend 31) leaf_5)))
                  (bvadd (bvmul #x2545f491 ((_ zero_extend 1) leaf_11))
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_12)))))
      (a!9 (bvadd (bvadd a!8 (bvmul #x4a8be922 ((_ zero_extend 31) leaf_1)))
                  (bvmul #xa8be9220 ((_ zero_extend 31) leaf_3)))))
(let ((a!10 (bvadd (bvadd a!9 (bvmul #x5f491000 ((_ zero_extend 31) leaf_5)))
                   #x129fa3d5)))
  (= a!5 a!10)))))))))
; instance: node 17961 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_88875) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_88875))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 19058 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_88875)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 19058 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_88875)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 19058 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_88875)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 19058 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_88875)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 19810 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_117912)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 20684 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 24469 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_17885)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 24952 (distinct)
(assert (let ((leaf_0 drdoom_leaf_102371)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 30894 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_122603)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 33278 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 38815 (distinct)
(assert (let ((leaf_0 drdoom_leaf_38016)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_78439) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_78439))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 42534 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_78439)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 42534 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_78439)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 42534 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_78439)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 42534 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_78439)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 42823 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_34930)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xf))))
; instance: node 45344 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 47127 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_158320)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 56023 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 56806 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_70966)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 62072 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_65993)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000000c)
   (bvadd leaf_0 #x000000000031000c))))
; instance: node 80611 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_65993)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 84037 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_111992)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 84778 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_77553)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 85742 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_51913) (leaf_1 drdoom_leaf_117912) (leaf_2 drdoom_leaf_111992) (leaf_3 drdoom_leaf_122603) (leaf_4 drdoom_leaf_110177) (leaf_5 drdoom_leaf_158320) (leaf_6 drdoom_leaf_8903) (leaf_7 drdoom_leaf_70966) (leaf_8 drdoom_leaf_34930) (leaf_9 drdoom_leaf_77553) (leaf_10 drdoom_leaf_19252) (leaf_11 drdoom_leaf_53656) (leaf_12 drdoom_leaf_88023)) (let ((a!1 (bvadd (bvadd (bvmul #x00004000 ((_ zero_extend 28) leaf_6))
                         (bvmul #x80000000 ((_ zero_extend 30) leaf_10)))
                  (bvmul #x00800000 ((_ zero_extend 28) leaf_8)))))
(let ((a!2 (bvadd (bvadd a!1 (bvmul #x00200000 ((_ zero_extend 31) leaf_7)))
                  (bvmul #x10000000 ((_ zero_extend 30) leaf_9))))
      (a!6 (bvadd (bvadd (bvadd a!1 (bvneg leaf_0)) ((_ zero_extend 1) leaf_11))
                  (bvmul #x00200000 ((_ zero_extend 31) leaf_7)))))
(let ((a!3 (bvadd (bvadd a!2 (bvmul #x00000100 ((_ zero_extend 30) leaf_4)))
                  (bvmul #x00000008 ((_ zero_extend 31) leaf_2))))
      (a!7 (bvadd (bvadd a!6 (bvmul #x10000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_12)))))
(let ((a!4 (bvadd (bvadd a!3 (bvmul #x00000002 ((_ zero_extend 31) leaf_1)))
                  (bvmul #x00000020 ((_ zero_extend 31) leaf_3))))
      (a!8 (bvadd (bvadd a!7 (bvmul #x00000100 ((_ zero_extend 30) leaf_4)))
                  (bvmul #x00000008 ((_ zero_extend 31) leaf_2)))))
(let ((a!5 (bvadd #xe09d09dd
                  (bvneg leaf_0)
                  (bvadd a!4 (bvmul #x00001000 ((_ zero_extend 31) leaf_5)))
                  (bvadd ((_ zero_extend 1) leaf_11)
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_12)))))
      (a!9 (bvadd (bvadd a!8 (bvmul #x00000002 ((_ zero_extend 31) leaf_1)))
                  (bvmul #x00000020 ((_ zero_extend 31) leaf_3)))))
(let ((a!10 (bvadd (bvadd a!9 (bvmul #x00001000 ((_ zero_extend 31) leaf_5)))
                   #xe09d09dd)))
  (= a!5 a!10)))))))))
; instance: node 85897 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_51913)) (= (bvmul #xffffffff leaf_0) (bvneg leaf_0))))
; instance: node 85969 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_19252) (x1 #b0) (x2 drdoom_leaf_77553) (x3 #b0) (x4 drdoom_leaf_34930) (x5 #b0) (x6 drdoom_leaf_70966) (x7 #b000) (x8 drdoom_leaf_8903) (x9 #b0) (x10 drdoom_leaf_158320) (x11 #b00) (x12 drdoom_leaf_110177) (x13 #b00) (x14 drdoom_leaf_122603) (x15 #b0) (x16 drdoom_leaf_111992) (x17 #b0) (x18 drdoom_leaf_117912) (y0 ((_ zero_extend 30) drdoom_leaf_19252)) (y1 #x00000000) (y2 ((_ zero_extend 30) drdoom_leaf_77553)) (y3 #x00000000) (y4 ((_ zero_extend 28) drdoom_leaf_34930)) (y5 #x00000000) (y6 ((_ zero_extend 31) drdoom_leaf_70966)) (y7 #x00000000) (y8 ((_ zero_extend 28) drdoom_leaf_8903)) (y9 #x00000000) (y10 ((_ zero_extend 31) drdoom_leaf_158320)) (y11 #x00000000) (y12 ((_ zero_extend 30) drdoom_leaf_110177)) (y13 #x00000000) (y14 ((_ zero_extend 31) drdoom_leaf_122603)) (y15 #x00000000) (y16 ((_ zero_extend 31) drdoom_leaf_111992)) (y17 #x00000000) (y18 ((_ zero_extend 31) drdoom_leaf_117912))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x40000000) (bvmul y1 #x20000000))
                         (bvmul y2 #x08000000))
                  (bvmul y3 #x04000000))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 (bvmul y4 #x00400000))
                         (bvmul y5 #x00200000))
                  (bvmul y6 #x00100000))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 (bvmul y7 #x00020000))
                         (bvmul y8 #x00002000))
                  (bvmul y9 #x00001000))))
(let ((a!4 (bvadd (bvadd (bvadd a!3 (bvmul y10 #x00000800))
                         (bvmul y11 #x00000200))
                  (bvmul y12 #x00000080))))
(let ((a!5 (bvadd (bvadd (bvadd a!4 (bvmul y13 #x00000020))
                         (bvmul y14 #x00000010))
                  (bvmul y15 #x00000008))))
(let ((a!6 (bvadd (bvadd (bvadd a!5 (bvmul y16 #x00000004))
                         (bvmul y17 #x00000002))
                  y18)))
(let ((a!7 (and (= x0 ((_ extract 1 0) y0))
                (= x1 ((_ extract 0 0) y1))
                (= x2 ((_ extract 1 0) y2))
                (= x3 ((_ extract 0 0) y3))
                (= x4 ((_ extract 3 0) y4))
                (= x5 ((_ extract 0 0) y5))
                (= x6 ((_ extract 0 0) y6))
                (= x7 ((_ extract 2 0) y7))
                (= x8 ((_ extract 3 0) y8))
                (= x9 ((_ extract 0 0) y9))
                (= x10 ((_ extract 0 0) y10))
                (= x11 ((_ extract 1 0) y11))
                (= x12 ((_ extract 1 0) y12))
                (= x13 ((_ extract 1 0) y13))
                (= x14 ((_ extract 0 0) y14))
                (= x15 ((_ extract 0 0) y15))
                (= x16 ((_ extract 0 0) y16))
                (= x17 ((_ extract 0 0) y17))
                (= x18 ((_ extract 0 0) y18))
                (bvult y1 #x00000002)
                (bvult y2 #x00000004)
                (bvult y3 #x00000002)
                (bvult y4 #x00000010)
                (bvult y5 #x00000002)
                (bvult y6 #x00000002)
                (bvult y7 #x00000008)
                (bvult y8 #x00000010)
                (bvult y9 #x00000002)
                (bvult y10 #x00000002)
                (bvult y11 #x00000004)
                (bvult y12 #x00000004)
                (bvult y13 #x00000004)
                (bvult y14 #x00000002)
                (bvult y15 #x00000002)
                (bvult y16 #x00000002)
                (bvult y17 #x00000002)
                (bvult y18 #x00000002)
                (not (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat x0 x1) x2) x3) x4) x5) x6) x7) x8) x9) x10) x11) x12) x13) x14) x15) x16) x17) x18)
                        a!6)))))
  (not a!7))))))))))
; instance: node 86222 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_19252)) (= leaf_0 ((_ extract 1 0) ((_ zero_extend 30) leaf_0)))))
; instance: node 86222 (concat, rule 2) link 1
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 1
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 2
(assert (let ((leaf_1 drdoom_leaf_77553)) (= leaf_1 ((_ extract 1 0) ((_ zero_extend 30) leaf_1)))))
; instance: node 86222 (concat, rule 2) bound 2
(assert (let ((leaf_1 drdoom_leaf_77553)) (bvult ((_ zero_extend 30) leaf_1) #x00000004)))
; instance: node 86222 (concat, rule 2) link 3
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 3
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 4
(assert (let ((leaf_2 drdoom_leaf_34930)) (= leaf_2 ((_ extract 3 0) ((_ zero_extend 28) leaf_2)))))
; instance: node 86222 (concat, rule 2) bound 4
(assert (let ((leaf_2 drdoom_leaf_34930)) (bvult ((_ zero_extend 28) leaf_2) #x00000010)))
; instance: node 86222 (concat, rule 2) link 5
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 5
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 6
(assert (let ((leaf_3 drdoom_leaf_70966)) (= leaf_3 ((_ extract 0 0) ((_ zero_extend 31) leaf_3)))))
; instance: node 86222 (concat, rule 2) bound 6
(assert (let ((leaf_3 drdoom_leaf_70966)) (bvult ((_ zero_extend 31) leaf_3) #x00000002)))
; instance: node 86222 (concat, rule 2) link 7
(assert (let () (= #b000 ((_ extract 2 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 7
(assert (let () (bvult #x00000000 #x00000008)))
; instance: node 86222 (concat, rule 2) link 8
(assert (let ((leaf_4 drdoom_leaf_8903)) (= leaf_4 ((_ extract 3 0) ((_ zero_extend 28) leaf_4)))))
; instance: node 86222 (concat, rule 2) bound 8
(assert (let ((leaf_4 drdoom_leaf_8903)) (bvult ((_ zero_extend 28) leaf_4) #x00000010)))
; instance: node 86222 (concat, rule 2) link 9
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 9
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 10
(assert (let ((leaf_5 drdoom_leaf_158320)) (= leaf_5 ((_ extract 0 0) ((_ zero_extend 31) leaf_5)))))
; instance: node 86222 (concat, rule 2) bound 10
(assert (let ((leaf_5 drdoom_leaf_158320)) (bvult ((_ zero_extend 31) leaf_5) #x00000002)))
; instance: node 86222 (concat, rule 2) link 11
(assert (let () (= #b00 ((_ extract 1 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 11
(assert (let () (bvult #x00000000 #x00000004)))
; instance: node 86222 (concat, rule 2) link 12
(assert (let ((leaf_6 drdoom_leaf_110177)) (= leaf_6 ((_ extract 1 0) ((_ zero_extend 30) leaf_6)))))
; instance: node 86222 (concat, rule 2) bound 12
(assert (let ((leaf_6 drdoom_leaf_110177)) (bvult ((_ zero_extend 30) leaf_6) #x00000004)))
; instance: node 86222 (concat, rule 2) link 13
(assert (let () (= #b00 ((_ extract 1 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 13
(assert (let () (bvult #x00000000 #x00000004)))
; instance: node 86222 (concat, rule 2) link 14
(assert (let ((leaf_7 drdoom_leaf_122603)) (= leaf_7 ((_ extract 0 0) ((_ zero_extend 31) leaf_7)))))
; instance: node 86222 (concat, rule 2) bound 14
(assert (let ((leaf_7 drdoom_leaf_122603)) (bvult ((_ zero_extend 31) leaf_7) #x00000002)))
; instance: node 86222 (concat, rule 2) link 15
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 15
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 16
(assert (let ((leaf_8 drdoom_leaf_111992)) (= leaf_8 ((_ extract 0 0) ((_ zero_extend 31) leaf_8)))))
; instance: node 86222 (concat, rule 2) bound 16
(assert (let ((leaf_8 drdoom_leaf_111992)) (bvult ((_ zero_extend 31) leaf_8) #x00000002)))
; instance: node 86222 (concat, rule 2) link 17
(assert (let () (= #b0 ((_ extract 0 0) #x00000000))))
; instance: node 86222 (concat, rule 2) bound 17
(assert (let () (bvult #x00000000 #x00000002)))
; instance: node 86222 (concat, rule 2) link 18
(assert (let ((leaf_9 drdoom_leaf_117912)) (= leaf_9 ((_ extract 0 0) ((_ zero_extend 31) leaf_9)))))
; instance: node 86222 (concat, rule 2) bound 18
(assert (let ((leaf_9 drdoom_leaf_117912)) (bvult ((_ zero_extend 31) leaf_9) #x00000002)))
; instance: node 86222 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_19252) (leaf_1 drdoom_leaf_77553) (leaf_2 drdoom_leaf_34930) (leaf_3 drdoom_leaf_70966) (leaf_4 drdoom_leaf_8903) (leaf_5 drdoom_leaf_158320) (leaf_6 drdoom_leaf_110177) (leaf_7 drdoom_leaf_122603) (leaf_8 drdoom_leaf_111992) (leaf_9 drdoom_leaf_117912)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 30) leaf_0) #x40000000)
                         (bvmul #x00000000 #x20000000))
                  (bvmul ((_ zero_extend 30) leaf_1) #x08000000)))
      (a!9 (bvadd (bvadd (bvmul #x00002000 ((_ zero_extend 28) leaf_4))
                         (bvmul #x40000000 ((_ zero_extend 30) leaf_0)))
                  (bvmul #x00400000 ((_ zero_extend 28) leaf_2)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 (bvmul #x00000000 #x04000000))
                         (bvmul ((_ zero_extend 28) leaf_2) #x00400000))
                  (bvmul #x00000000 #x00200000)))
      (a!10 (bvadd (bvadd a!9 (bvmul #x00100000 ((_ zero_extend 31) leaf_3)))
                   (bvmul #x08000000 ((_ zero_extend 30) leaf_1)))))
(let ((a!3 (bvadd (bvadd a!2 (bvmul ((_ zero_extend 31) leaf_3) #x00100000))
                  (bvmul #x00000000 #x00020000)))
      (a!11 (bvadd (bvadd a!10 (bvmul #x00000080 ((_ zero_extend 30) leaf_6)))
                   (bvmul #x00000004 ((_ zero_extend 31) leaf_8)))))
(let ((a!4 (bvadd (bvadd a!3 (bvmul ((_ zero_extend 28) leaf_4) #x00002000))
                  (bvmul #x00000000 #x00001000)))
      (a!12 (bvadd (bvadd (bvadd a!11 ((_ zero_extend 31) leaf_9))
                          (bvmul #x00000010 ((_ zero_extend 31) leaf_7)))
                   (bvmul #x00000800 ((_ zero_extend 31) leaf_5)))))
(let ((a!5 (bvadd (bvadd a!4 (bvmul ((_ zero_extend 31) leaf_5) #x00000800))
                  (bvmul #x00000000 #x00000200))))
(let ((a!6 (bvadd (bvadd a!5 (bvmul ((_ zero_extend 30) leaf_6) #x00000080))
                  (bvmul #x00000000 #x00000020))))
(let ((a!7 (bvadd (bvadd a!6 (bvmul ((_ zero_extend 31) leaf_7) #x00000010))
                  (bvmul #x00000000 #x00000008))))
(let ((a!8 (bvadd (bvadd a!7 (bvmul ((_ zero_extend 31) leaf_8) #x00000004))
                  (bvmul #x00000000 #x00000002))))
  (= (bvadd a!8 ((_ zero_extend 31) leaf_9)) a!12)))))))))))
; instance: node 107591 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_110177)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 114980 (concat)
(assert (let ((leaf_0 drdoom_leaf_88023) (leaf_1 drdoom_leaf_17885) (leaf_2 drdoom_leaf_113357) (leaf_3 drdoom_leaf_77553) (leaf_4 drdoom_leaf_85419) (leaf_5 drdoom_leaf_34930) (leaf_6 drdoom_leaf_144041) (leaf_7 drdoom_leaf_70966) (leaf_8 drdoom_leaf_79818) (leaf_9 drdoom_leaf_8903) (leaf_10 drdoom_leaf_28478) (leaf_11 drdoom_leaf_158320) (leaf_12 drdoom_leaf_146877) (leaf_13 drdoom_leaf_110177) (leaf_14 drdoom_leaf_114837) (leaf_15 drdoom_leaf_122603) (leaf_16 drdoom_leaf_102451) (leaf_17 drdoom_leaf_111992) (leaf_18 drdoom_leaf_25113) (leaf_19 drdoom_leaf_117912)) (let ((a!1 (bvadd (bvadd (bvmul #b1000000000000000000000000000000
                                ((_ zero_extend 30) leaf_1))
                         (bvmul #b1111111110000000000000000000000
                                ((_ zero_extend 27) leaf_5)))
                  (bvmul #b1111000000000000000000000000000
                         ((_ zero_extend 29) leaf_3))))
      (a!3 (bvadd (bvadd ((_ zero_extend 2) (bvadd leaf_19 #b1))
                         (bvmul #b010 ((_ zero_extend 2) leaf_18)))
                  (bvmul #b100 ((_ zero_extend 2) leaf_17)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b0000100000000000000000000000000
                                ((_ zero_extend 30) leaf_4)))
                  (bvmul #b0100000000000000000000000000000
                         ((_ zero_extend 30) leaf_2))))
      (a!4 (bvadd (bvadd ((_ zero_extend 2) (bvadd a!3 #b100))
                         (bvmul #b01000 ((_ zero_extend 4) leaf_16)))
                  (bvmul #b10000 ((_ zero_extend 4) leaf_15)))))
(let ((a!5 (bvadd (bvadd ((_ zero_extend 7) (bvadd a!4 #b10000))
                         (bvmul #xf80 ((_ zero_extend 10) leaf_13)))
                  (bvmul #x020 ((_ zero_extend 10) leaf_14)))))
(let ((a!6 (bvadd (bvadd a!5 (bvmul #x200 ((_ zero_extend 10) leaf_12)))
                  (bvmul #x800 ((_ zero_extend 11) leaf_11)))))
(let ((a!7 (bvadd (bvadd (bvmul #b111111110000000000000
                                ((_ zero_extend 17) leaf_9))
                         (bvmul #b000000001000000000000
                                ((_ zero_extend 20) leaf_10)))
                  ((_ zero_extend 9) (bvadd a!6 #x980)))))
(let ((a!8 (bvadd (bvadd a!7
                         (bvmul #b100000000000000000000
                                ((_ zero_extend 20) leaf_7)))
                  (bvmul #b000100000000000000000 ((_ zero_extend 18) leaf_8)))))
(let ((a!9 (bvadd (bvadd a!2
                         (bvmul #b0000000001000000000000000000000
                                ((_ zero_extend 30) leaf_6)))
                  ((_ zero_extend 10) (bvadd a!8 #b100011110000000000000)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat leaf_0 (bvadd leaf_1
            #b1)) leaf_2) (bvadd (bvneg leaf_3) #b11)) leaf_4) (bvadd (bvneg leaf_5)
            #xf)) leaf_6) (bvadd leaf_7 #b1)) leaf_8) (bvadd (bvneg leaf_9) #xf)) leaf_10) (bvadd leaf_11
            #b1)) leaf_12) (bvadd (bvneg leaf_13) #b11)) leaf_14) (bvadd leaf_15
            #b1)) leaf_16) (bvadd leaf_17 #b1)) leaf_18) (bvadd leaf_19 #b1))
     (bvadd ((_ zero_extend 1) (bvadd a!9 #b1011011110000000000000000000000))
            (bvmul #x80000000 ((_ zero_extend 31) leaf_0)))))))))))))
; instance: node 120282 (distinct)
(assert (let ((leaf_0 drdoom_leaf_21358)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 123175 (distinct)
(assert (let ((leaf_0 drdoom_leaf_143719)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 126516 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_117912) (leaf_1 drdoom_leaf_111992) (leaf_2 drdoom_leaf_122603) (leaf_3 drdoom_leaf_110177) (leaf_4 drdoom_leaf_158320) (leaf_5 drdoom_leaf_8903) (leaf_6 drdoom_leaf_70966) (leaf_7 drdoom_leaf_34930) (leaf_8 drdoom_leaf_77553) (leaf_9 drdoom_leaf_19252)) (let ((a!1 (bvadd (bvadd (bvmul #x00002000 ((_ zero_extend 28) leaf_5))
                         (bvmul #x40000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x00400000 ((_ zero_extend 28) leaf_7))))
      (a!5 (bvadd (bvadd (bvmul #x00004000 ((_ zero_extend 28) leaf_5))
                         (bvmul #x80000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x00800000 ((_ zero_extend 28) leaf_7)))))
(let ((a!2 (bvadd (bvadd a!1 (bvmul #x00100000 ((_ zero_extend 31) leaf_6)))
                  (bvmul #x08000000 ((_ zero_extend 30) leaf_8))))
      (a!6 (bvadd (bvadd a!5 (bvmul #x00200000 ((_ zero_extend 31) leaf_6)))
                  (bvmul #x10000000 ((_ zero_extend 30) leaf_8)))))
(let ((a!3 (bvadd (bvadd a!2 (bvmul #x00000080 ((_ zero_extend 30) leaf_3)))
                  (bvmul #x00000004 ((_ zero_extend 31) leaf_1))))
      (a!7 (bvadd (bvadd a!6 (bvmul #x00000100 ((_ zero_extend 30) leaf_3)))
                  (bvmul #x00000008 ((_ zero_extend 31) leaf_1)))))
(let ((a!4 (bvadd (bvadd (bvadd a!3 ((_ zero_extend 31) leaf_0))
                         (bvmul #x00000010 ((_ zero_extend 31) leaf_2)))
                  (bvmul #x00000800 ((_ zero_extend 31) leaf_4))))
      (a!8 (bvadd (bvadd a!7 (bvmul #x00000002 ((_ zero_extend 31) leaf_0)))
                  (bvmul #x00000020 ((_ zero_extend 31) leaf_2)))))
  (= (bvmul #x00000002 a!4)
     (bvadd a!8 (bvmul #x00001000 ((_ zero_extend 31) leaf_4))))))))))
; instance: node 129773 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 130386 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 138438 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_117912) (leaf_1 drdoom_leaf_111992) (leaf_2 drdoom_leaf_122603) (leaf_3 drdoom_leaf_110177) (leaf_4 drdoom_leaf_158320) (leaf_5 drdoom_leaf_8903) (leaf_6 drdoom_leaf_70966) (leaf_7 drdoom_leaf_34930) (leaf_8 drdoom_leaf_77553) (leaf_9 drdoom_leaf_19252)) (let ((a!1 (bvadd (bvadd (bvmul #x00002000 ((_ zero_extend 28) leaf_5))
                         (bvmul #x40000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x00400000 ((_ zero_extend 28) leaf_7))))
      (a!5 (bvadd (bvadd (bvmul #x7d244000 ((_ zero_extend 28) leaf_5))
                         (bvmul #x80000000 ((_ zero_extend 30) leaf_9)))
                  (bvmul #x48800000 ((_ zero_extend 28) leaf_7)))))
(let ((a!2 (bvadd (bvadd a!1 (bvmul #x00100000 ((_ zero_extend 31) leaf_6)))
                  (bvmul #x08000000 ((_ zero_extend 30) leaf_8))))
      (a!6 (bvadd (bvadd a!5 (bvmul #x92200000 ((_ zero_extend 31) leaf_6)))
                  (bvmul #x10000000 ((_ zero_extend 30) leaf_8)))))
(let ((a!3 (bvadd (bvadd a!2 (bvmul #x00000080 ((_ zero_extend 30) leaf_3)))
                  (bvmul #x00000004 ((_ zero_extend 31) leaf_1))))
      (a!7 (bvadd (bvadd a!6 (bvmul #x45f49100 ((_ zero_extend 30) leaf_3)))
                  (bvmul #x2a2fa488 ((_ zero_extend 31) leaf_1)))))
(let ((a!4 (bvadd (bvadd (bvadd a!3 ((_ zero_extend 31) leaf_0))
                         (bvmul #x00000010 ((_ zero_extend 31) leaf_2)))
                  (bvmul #x00000800 ((_ zero_extend 31) leaf_4))))
      (a!8 (bvadd (bvadd a!7 (bvmul #x4a8be922 ((_ zero_extend 31) leaf_0)))
                  (bvmul #xa8be9220 ((_ zero_extend 31) leaf_2)))))
  (= (bvmul #x4a8be922 a!4)
     (bvadd a!8 (bvmul #x5f491000 ((_ zero_extend 31) leaf_4))))))))))
; instance: node 141274 (distinct)
(assert (let ((leaf_0 drdoom_leaf_35245) (leaf_1 drdoom_leaf_114548) (leaf_2 drdoom_leaf_133877) (leaf_3 drdoom_leaf_98529) (leaf_4 drdoom_leaf_58996) (leaf_5 drdoom_leaf_15410) (leaf_6 drdoom_leaf_145621) (leaf_7 drdoom_leaf_43107)) (let ((a!1 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))
                         ((_ zero_extend 56) leaf_0))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0001000000000000
                                   ((_ zero_extend 56) leaf_6)))
                     (bvadd a!3
                            (bvmul #x0001000000000000
                                   ((_ zero_extend 56) leaf_6))))))
  (= a!4 false)))))))
; instance: node 141785 (distinct)
(assert (let ((leaf_0 drdoom_leaf_37222)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 149034 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 151846 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_8903)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xf))))
; instance: node 152746 (distinct)
(assert (let ((leaf_0 drdoom_leaf_95299)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 157078 (distinct)
(assert (let ((leaf_0 drdoom_leaf_136954)) (= (distinct leaf_0 leaf_0) false)))
