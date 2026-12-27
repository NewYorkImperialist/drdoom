; drdoom normalisation link for the certificate of original add_or_magic vs recovered add_or_magic (x86_64)
; 71 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
; sha256 recovered C: 105c798704f7be88d58a7719aad9b415a71418da470bb4eb2d0e714b5bddd9ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_RSI () (_ BitVec 64))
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
(define-fun drdoom_leaf_2898 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_98821 () (_ BitVec 64) in_RSI)
(define-fun drdoom_leaf_157092 () (_ BitVec 32) ((_ extract 31 0) drdoom_leaf_98821))
(define-fun drdoom_leaf_122696 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_121990 () (_ BitVec 27) ((_ extract 26 0) drdoom_leaf_122696))
(define-fun drdoom_leaf_157032 () (_ BitVec 32) ((_ extract 31 0) drdoom_leaf_122696))
(define-fun drdoom_leaf_3238 () (_ BitVec 32) (bvxor drdoom_leaf_157092
       (bvadd (bvmul #x00000020 ((_ zero_extend 5) drdoom_leaf_121990))
              (bvneg drdoom_leaf_157032))))
(define-fun drdoom_leaf_3707 () (_ BitVec 1) ((_ extract 24 24) drdoom_leaf_98821))
(define-fun drdoom_leaf_135470 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_16124 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000003)))
(define-fun drdoom_leaf_140533 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_18081 () (_ BitVec 8) (select mem0 drdoom_leaf_140533))
(define-fun drdoom_leaf_27647 () (_ BitVec 1) ((_ extract 0 0) drdoom_leaf_122696))
(define-fun drdoom_leaf_126071 () (_ BitVec 1) (bvmul drdoom_leaf_27647 (bvadd drdoom_leaf_27647 #b1)))
(define-fun drdoom_leaf_27119 () (_ BitVec 32) (bvadd drdoom_leaf_157032 drdoom_leaf_157092))
(define-fun drdoom_leaf_19359 () (_ BitVec 32) (ite (= drdoom_leaf_126071 #b0) drdoom_leaf_27119 drdoom_leaf_3238))
(define-fun drdoom_leaf_20864 () (_ BitVec 2) ((_ extract 19 18) drdoom_leaf_98821))
(define-fun drdoom_leaf_28629 () (_ BitVec 1) ((_ extract 20 20) drdoom_leaf_98821))
(define-fun drdoom_leaf_29600 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000004)))
(define-fun drdoom_leaf_34995 () (_ BitVec 32) (bvmul drdoom_leaf_157032 drdoom_leaf_157032))
(define-fun drdoom_leaf_36924 () (_ BitVec 1) ((_ extract 23 23) drdoom_leaf_98821))
(define-fun drdoom_leaf_41020 () (_ BitVec 64) (bvand drdoom_leaf_135470 #x000000000000000f))
(define-fun drdoom_leaf_52573 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_98821))
(define-fun drdoom_leaf_55351 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_98821))
(define-fun drdoom_leaf_55660 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000001)))
(define-fun drdoom_leaf_58113 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_58268 () (_ BitVec 2) ((_ extract 16 15) drdoom_leaf_98821))
(define-fun drdoom_leaf_58423 () (_ BitVec 1) ((_ extract 8 8) drdoom_leaf_98821))
(define-fun drdoom_leaf_59803 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000005)))
(define-fun drdoom_leaf_62141 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000006)))
(define-fun drdoom_leaf_62645 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_64389 () (_ BitVec 8) (select mem0 drdoom_leaf_135470))
(define-fun drdoom_leaf_121908 () (_ BitVec 1) ((_ extract 22 22) drdoom_leaf_98821))
(define-fun drdoom_leaf_79489 () (_ BitVec 1) ((_ extract 14 14) drdoom_leaf_98821))
(define-fun drdoom_leaf_116263 () (_ BitVec 1) ((_ extract 17 17) drdoom_leaf_98821))
(define-fun drdoom_leaf_131520 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_98821))
(define-fun drdoom_leaf_139061 () (_ BitVec 5) ((_ extract 13 9) drdoom_leaf_98821))
(define-fun drdoom_leaf_143672 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_98821))
(define-fun drdoom_leaf_150167 () (_ BitVec 4) ((_ extract 3 0) drdoom_leaf_98821))
(define-fun drdoom_leaf_153444 () (_ BitVec 22) (let ((a!1 (bvadd (bvadd (bvmul #b1111000000000000000000
                                ((_ zero_extend 20) drdoom_leaf_20864))
                         (bvmul #b0100000000000000000000
                                ((_ zero_extend 21) drdoom_leaf_28629)))
                  (bvmul #b1000000000000000000000
                         ((_ zero_extend 21) drdoom_leaf_55351)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b1111111000000000000000
                                ((_ zero_extend 20) drdoom_leaf_58268)))
                  (bvmul #b0000000000000100000000
                         ((_ zero_extend 21) drdoom_leaf_58423)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b0000000100000000000000
                                ((_ zero_extend 21) drdoom_leaf_79489)))
                  (bvmul #b0000100000000000000000
                         ((_ zero_extend 21) drdoom_leaf_116263)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #b1111111111111111100000
                                ((_ zero_extend 19) drdoom_leaf_131520)))
                  (bvmul #b1111111111111000000000
                         ((_ zero_extend 17) drdoom_leaf_139061)))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #b0000000000000000010000
                                ((_ zero_extend 21) drdoom_leaf_143672)))
                  (bvneg ((_ zero_extend 18) drdoom_leaf_150167)))))
  (bvadd a!5 #b1011011011111011101111)))))))
(define-fun drdoom_leaf_75176 () (_ BitVec 24) (let ((a!1 (bvadd (bvadd (bvmul #x800000 ((_ zero_extend 23) drdoom_leaf_36924))
                         (bvmul #x400000
                                ((_ zero_extend 23) drdoom_leaf_121908)))
                  ((_ zero_extend 2) drdoom_leaf_153444))))
  (bvadd a!1 #x800000)))
(define-fun drdoom_leaf_84134 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_88692 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_92937 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000002)))
(define-fun drdoom_leaf_99257 () (_ BitVec 4) ((_ extract 28 25) drdoom_leaf_98821))
(define-fun drdoom_leaf_110427 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_98821))
(define-fun drdoom_leaf_139968 () (_ BitVec 32) (bvmul drdoom_leaf_157092 drdoom_leaf_157092))
(define-fun drdoom_leaf_152656 () (_ BitVec 32) (ite (= (bvadd (bvneg drdoom_leaf_139968) #xffffffff)
        (bvadd drdoom_leaf_34995 (bvmul #xfffffff8 drdoom_leaf_139968)))
     #x00000000
     drdoom_leaf_19359))
(define-fun drdoom_leaf_93074 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x01000000
                                ((_ zero_extend 31) drdoom_leaf_3707))
                         (bvmul #xc0000000
                                ((_ zero_extend 30) drdoom_leaf_52573)))
                  ((_ zero_extend 8) drdoom_leaf_75176))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #xfe000000
                                ((_ zero_extend 28) drdoom_leaf_99257)))
                  (bvmul #x20000000 ((_ zero_extend 31) drdoom_leaf_110427)))))
  (ite (= drdoom_leaf_34995 #x80000001)
       (bvadd a!2 #xde000000)
       drdoom_leaf_152656))))
(define-fun drdoom_leaf_93097 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_93106 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_121223 () (_ BitVec 64) (bvand drdoom_leaf_84134 #x000000000000000f))
(define-fun drdoom_leaf_123852 () (_ BitVec 1) ((_ extract 31 31) (bvadd drdoom_leaf_157032 #xc0000002)))
(define-fun drdoom_leaf_135815 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_143567 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_135470 #x0000000000000007)))
(define-fun drdoom_leaf_148059 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_122696))
; instance: mask of leaf 41020
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 121223
(assert (let ((leaf_0 drdoom_leaf_84134)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: node 1249 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_52573)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_121990) (x1 #b00000) (y0 ((_ zero_extend 5) drdoom_leaf_121990)) (y1 #x00000000)) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x00000020) y1)))))
  (not (and (= x0 ((_ extract 26 0) y0))
            (= x1 ((_ extract 4 0) y1))
            (bvult y1 #x00000020)
            a!1)))))
; instance: node 3954 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_121990)) (= leaf_0 ((_ extract 26 0) ((_ zero_extend 5) leaf_0)))))
; instance: node 3954 (concat, rule 0) link 1
(assert (let () (= #b00000 ((_ extract 4 0) #x00000000))))
; instance: node 3954 (concat, rule 0) bound 1
(assert (let () (bvult #x00000000 #x00000020)))
; instance: node 3954 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_121990)) (= (bvadd (bvmul ((_ zero_extend 5) leaf_0) #x00000020) #x00000000)
   (bvmul #x00000020 ((_ zero_extend 5) leaf_0)))))
; instance: node 8857 (distinct)
(assert (let ((leaf_0 drdoom_leaf_58113)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 9060 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_84134)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x0000000000000035)
   (bvadd leaf_0 #x0000000000310035))))
; instance: node 10722 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_55351)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 11567 (distinct)
(assert (let ((leaf_0 drdoom_leaf_2898)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 13433 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_58268)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 13610 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_99257)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xf))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000) (x1 drdoom_leaf_27119) (y0 #x0000000000000000) (y1 ((_ zero_extend 32) drdoom_leaf_27119))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 14959 (concat, rule 1) link 0
(assert (let () (= #x00000000 ((_ extract 31 0) #x0000000000000000))))
; instance: node 14959 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_157032) (leaf_1 drdoom_leaf_157092)) (= (bvadd leaf_0 leaf_1)
   ((_ extract 31 0) ((_ zero_extend 32) (bvadd leaf_0 leaf_1))))))
; instance: node 14959 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_157032) (leaf_1 drdoom_leaf_157092)) (bvult ((_ zero_extend 32) (bvadd leaf_0 leaf_1)) #x0000000100000000)))
; instance: node 14959 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_157032) (leaf_1 drdoom_leaf_157092)) (= (bvadd (bvmul #x0000000000000000 #x0000000100000000)
          ((_ zero_extend 32) (bvadd leaf_0 leaf_1)))
   ((_ zero_extend 32) (bvadd leaf_0 leaf_1)))))
; instance: node 15925 (concat)
(assert (let ((leaf_0 drdoom_leaf_52573) (leaf_1 drdoom_leaf_110427) (leaf_2 drdoom_leaf_99257) (leaf_3 drdoom_leaf_3707) (leaf_4 drdoom_leaf_36924) (leaf_5 drdoom_leaf_121908) (leaf_6 drdoom_leaf_55351) (leaf_7 drdoom_leaf_28629) (leaf_8 drdoom_leaf_20864) (leaf_9 drdoom_leaf_116263) (leaf_10 drdoom_leaf_58268) (leaf_11 drdoom_leaf_79489) (leaf_12 drdoom_leaf_139061) (leaf_13 drdoom_leaf_58423) (leaf_14 drdoom_leaf_131520) (leaf_15 drdoom_leaf_143672) (leaf_16 drdoom_leaf_150167)) (let ((a!1 (bvadd (bvadd (bvmul #b1111000000000000000000
                                ((_ zero_extend 20) leaf_8))
                         (bvmul #b0100000000000000000000
                                ((_ zero_extend 21) leaf_7)))
                  (bvmul #b1000000000000000000000 ((_ zero_extend 21) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b1111111000000000000000
                                ((_ zero_extend 20) leaf_10)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 21) leaf_13)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b0000000100000000000000
                                ((_ zero_extend 21) leaf_11)))
                  (bvmul #b0000100000000000000000 ((_ zero_extend 21) leaf_9)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #b1111111111111111100000
                                ((_ zero_extend 19) leaf_14)))
                  (bvmul #b1111111111111000000000 ((_ zero_extend 17) leaf_12)))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #b0000000000000000010000
                                ((_ zero_extend 21) leaf_15)))
                  (bvneg ((_ zero_extend 18) leaf_16)))))
(let ((a!6 (bvadd (bvadd (bvmul #x800000 ((_ zero_extend 23) leaf_4))
                         (bvmul #x400000 ((_ zero_extend 23) leaf_5)))
                  ((_ zero_extend 2) (bvadd a!5 #b1011011011111011101111)))))
(let ((a!7 (bvadd (bvadd (bvmul #x01000000 ((_ zero_extend 31) leaf_3))
                         (bvmul #xc0000000 ((_ zero_extend 30) leaf_0)))
                  ((_ zero_extend 8) (bvadd a!6 #x800000)))))
(let ((a!8 (bvadd (bvadd a!7 (bvmul #xfe000000 ((_ zero_extend 28) leaf_2)))
                  (bvmul #x20000000 ((_ zero_extend 31) leaf_1)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (bvadd (bvneg leaf_0)
            #b11) leaf_1) (bvadd (bvneg leaf_2) #xf)) leaf_3) (bvadd leaf_4 #b1)) leaf_5) (bvadd leaf_6
            #b1)) leaf_7) (bvadd (bvneg leaf_8) #b11)) leaf_9) (bvadd (bvneg leaf_10)
            #b11)) leaf_11) (bvadd (bvneg leaf_12) #b11111)) leaf_13) (bvadd (bvneg leaf_14)
            #b111)) leaf_15) (bvadd (bvneg leaf_16) #xf))
     (bvadd a!8 #xde000000))))))))))))
; instance: node 16186 (distinct)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 18416 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_36924)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 20684 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 26551 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_20864)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 32082 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_139061)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11111))))
; instance: node 35002 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_131520)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b111))))
; instance: node 40585 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 43849 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_27647)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 49182 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 57151 (distinct)
(assert (let ((leaf_0 drdoom_leaf_62645)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 57193 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_84134)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 57544 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_150167)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xf))))
; instance: node 59629 (distinct)
(assert (let ((leaf_0 drdoom_leaf_93106)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 76203 (concat)
(assert (let ((leaf_0 drdoom_leaf_52573) (leaf_1 drdoom_leaf_110427) (leaf_2 drdoom_leaf_99257) (leaf_3 drdoom_leaf_3707) (leaf_4 drdoom_leaf_36924) (leaf_5 drdoom_leaf_121908) (leaf_6 drdoom_leaf_55351) (leaf_7 drdoom_leaf_28629) (leaf_8 drdoom_leaf_20864) (leaf_9 drdoom_leaf_116263) (leaf_10 drdoom_leaf_58268) (leaf_11 drdoom_leaf_79489) (leaf_12 drdoom_leaf_139061) (leaf_13 drdoom_leaf_58423) (leaf_14 drdoom_leaf_131520) (leaf_15 drdoom_leaf_143672) (leaf_16 drdoom_leaf_150167)) (let ((a!1 (bvadd (bvadd (bvmul #b1111000000000000000000
                                ((_ zero_extend 20) leaf_8))
                         (bvmul #b0100000000000000000000
                                ((_ zero_extend 21) leaf_7)))
                  (bvmul #b1000000000000000000000 ((_ zero_extend 21) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b1111111000000000000000
                                ((_ zero_extend 20) leaf_10)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 21) leaf_13)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b0000000100000000000000
                                ((_ zero_extend 21) leaf_11)))
                  (bvmul #b0000100000000000000000 ((_ zero_extend 21) leaf_9)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #b1111111111111111100000
                                ((_ zero_extend 19) leaf_14)))
                  (bvmul #b1111111111111000000000 ((_ zero_extend 17) leaf_12)))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #b0000000000000000010000
                                ((_ zero_extend 21) leaf_15)))
                  (bvneg ((_ zero_extend 18) leaf_16)))))
(let ((a!6 (bvadd (bvadd (bvmul #x800000 ((_ zero_extend 23) leaf_4))
                         (bvmul #x400000 ((_ zero_extend 23) leaf_5)))
                  ((_ zero_extend 2) (bvadd a!5 #b1011011011111011101111)))))
(let ((a!7 (bvadd (bvadd (bvmul #x0000000001000000 ((_ zero_extend 63) leaf_3))
                         (bvmul #xffffffffc0000000 ((_ zero_extend 62) leaf_0)))
                  ((_ zero_extend 40) (bvadd a!6 #x800000)))))
(let ((a!8 (bvadd (bvadd a!7
                         (bvmul #xfffffffffe000000 ((_ zero_extend 60) leaf_2)))
                  (bvmul #x0000000020000000 ((_ zero_extend 63) leaf_1)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat #x00000000 (bvadd (bvneg leaf_0)
            #b11)) leaf_1) (bvadd (bvneg leaf_2) #xf)) leaf_3) (bvadd leaf_4
            #b1)) leaf_5) (bvadd leaf_6 #b1)) leaf_7) (bvadd (bvneg leaf_8)
            #b11)) leaf_9) (bvadd (bvneg leaf_10) #b11)) leaf_11) (bvadd (bvneg leaf_12)
            #b11111)) leaf_13) (bvadd (bvneg leaf_14) #b111)) leaf_15) (bvadd (bvneg leaf_16)
            #xf))
     (bvadd a!8 #x00000000de000000))))))))))))
; instance: node 83848 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_157032) (leaf_1 drdoom_leaf_121990)) (= (bvadd (bvneg leaf_0) (bvmul #x00000020 ((_ zero_extend 5) leaf_1)))
   (bvadd (bvmul #x00000020 ((_ zero_extend 5) leaf_1)) (bvneg leaf_0)))))
; instance: node 84255 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 88511 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 88512 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 88513 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 96610 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 103184 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_157032)) (= (bvadd #xc0000002 leaf_0) (bvadd leaf_0 #xc0000002))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_143567) (x1 drdoom_leaf_62141) (x2 drdoom_leaf_59803) (x3 drdoom_leaf_29600) (x4 drdoom_leaf_16124) (x5 drdoom_leaf_92937) (x6 drdoom_leaf_55660) (x7 drdoom_leaf_64389) (y0 ((_ zero_extend 56) drdoom_leaf_143567)) (y1 ((_ zero_extend 56) drdoom_leaf_62141)) (y2 ((_ zero_extend 56) drdoom_leaf_59803)) (y3 ((_ zero_extend 56) drdoom_leaf_29600)) (y4 ((_ zero_extend 56) drdoom_leaf_16124)) (y5 ((_ zero_extend 56) drdoom_leaf_92937)) (y6 ((_ zero_extend 56) drdoom_leaf_55660)) (y7 ((_ zero_extend 56) drdoom_leaf_64389))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 110497 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_143567)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 110497 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_62141)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 110497 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_62141)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_59803)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 110497 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_59803)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 3
(assert (let ((leaf_3 drdoom_leaf_29600)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 110497 (concat, rule 2) bound 3
(assert (let ((leaf_3 drdoom_leaf_29600)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 4
(assert (let ((leaf_4 drdoom_leaf_16124)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 110497 (concat, rule 2) bound 4
(assert (let ((leaf_4 drdoom_leaf_16124)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 5
(assert (let ((leaf_5 drdoom_leaf_92937)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 110497 (concat, rule 2) bound 5
(assert (let ((leaf_5 drdoom_leaf_92937)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 6
(assert (let ((leaf_6 drdoom_leaf_55660)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 110497 (concat, rule 2) bound 6
(assert (let ((leaf_6 drdoom_leaf_55660)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) link 7
(assert (let ((leaf_7 drdoom_leaf_64389)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 110497 (concat, rule 2) bound 7
(assert (let ((leaf_7 drdoom_leaf_64389)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 110497 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_143567) (leaf_1 drdoom_leaf_62141) (leaf_2 drdoom_leaf_59803) (leaf_3 drdoom_leaf_29600) (leaf_4 drdoom_leaf_16124) (leaf_5 drdoom_leaf_92937) (leaf_6 drdoom_leaf_55660) (leaf_7 drdoom_leaf_64389)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd (bvadd a!5 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7)) a!6))))))
; instance: node 116096 (distinct)
(assert (let ((leaf_0 drdoom_leaf_88692)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 117448 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18081)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 117497 (distinct)
(assert (let ((leaf_0 drdoom_leaf_135815)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 127799 (distinct)
(assert (let ((leaf_0 drdoom_leaf_64389) (leaf_1 drdoom_leaf_55660) (leaf_2 drdoom_leaf_92937) (leaf_3 drdoom_leaf_16124) (leaf_4 drdoom_leaf_29600) (leaf_5 drdoom_leaf_59803) (leaf_6 drdoom_leaf_62141) (leaf_7 drdoom_leaf_143567)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
  (= (distinct a!3 a!3) false))))))
; instance: node 134531 (distinct)
(assert (let ((leaf_0 drdoom_leaf_93097)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 142288 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_157032)) (= (bvmul #xffffffff leaf_0) (bvneg leaf_0))))
; instance: node 143908 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_135470)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 157093 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_139968)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xffffffff))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000) (x1 drdoom_leaf_93074) (y0 #x0000000000000000) (y1 ((_ zero_extend 32) drdoom_leaf_93074))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 157982 (concat, rule 1) link 0
(assert (let () (= #x00000000 ((_ extract 31 0) #x0000000000000000))))
; instance: node 157982 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_93074)) (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
; instance: node 157982 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_93074)) (bvult ((_ zero_extend 32) leaf_0) #x0000000100000000)))
; instance: node 157982 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_93074)) (= (bvadd (bvmul #x0000000000000000 #x0000000100000000)
          ((_ zero_extend 32) leaf_0))
   ((_ zero_extend 32) leaf_0))))
