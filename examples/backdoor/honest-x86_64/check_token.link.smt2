; drdoom normalisation link for the certificate of original check_token vs recovered check_token (x86_64)
; 71 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (spike/recheck: link_check).
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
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
(define-fun drdoom_leaf_899 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_195 () (_ BitVec 1) ((_ extract 26 26) drdoom_leaf_899))
(define-fun drdoom_leaf_459 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_899))
(define-fun drdoom_leaf_475 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_597 () (_ BitVec 2) ((_ extract 1 0) drdoom_leaf_899))
(define-fun drdoom_leaf_842 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_896 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_1390 () (_ BitVec 2) ((_ extract 3 2) drdoom_leaf_899))
(define-fun drdoom_leaf_18410 () (_ BitVec 3) ((_ extract 6 4) drdoom_leaf_899))
(define-fun drdoom_leaf_4366 () (_ BitVec 3) ((_ extract 2 0) drdoom_leaf_899))
(define-fun drdoom_leaf_13414 () (_ BitVec 1) ((_ extract 3 3) drdoom_leaf_899))
(define-fun drdoom_leaf_3662 () (_ BitVec 2) ((_ extract 24 23) drdoom_leaf_899))
(define-fun drdoom_leaf_3669 () (_ BitVec 1) ((_ extract 25 25) drdoom_leaf_899))
(define-fun drdoom_leaf_1822 () (_ BitVec 4) ((_ extract 15 12) drdoom_leaf_899))
(define-fun drdoom_leaf_2036 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_899))
(define-fun drdoom_leaf_4948 () (_ BitVec 2) ((_ extract 17 16) drdoom_leaf_899))
(define-fun drdoom_leaf_1546 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_899))
(define-fun drdoom_leaf_3481 () (_ BitVec 1) ((_ extract 5 5) drdoom_leaf_899))
(define-fun drdoom_leaf_17490 () (_ BitVec 3) ((_ extract 10 8) drdoom_leaf_899))
(define-fun drdoom_leaf_18363 () (_ BitVec 1) ((_ extract 11 11) drdoom_leaf_899))
(define-fun drdoom_leaf_24144 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_899))
(define-fun drdoom_leaf_36705 () (_ BitVec 5) (let ((a!1 (bvadd (bvadd (bvneg ((_ zero_extend 3) drdoom_leaf_597))
                         (bvmul #b00100 ((_ zero_extend 3) drdoom_leaf_1390)))
                  (bvmul #b10000 ((_ zero_extend 4) drdoom_leaf_24144)))))
  (bvadd a!1 #b10011)))
(define-fun drdoom_leaf_10582 () (_ BitVec 12) (let ((a!1 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) drdoom_leaf_1546))
                         (bvmul #x020 ((_ zero_extend 11) drdoom_leaf_3481)))
                  (bvmul #x100 ((_ zero_extend 9) drdoom_leaf_17490)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x800 ((_ zero_extend 11) drdoom_leaf_18363)))
                  ((_ zero_extend 7) drdoom_leaf_36705))))
  (bvadd a!2 #x8c0))))
(define-fun drdoom_leaf_16131 () (_ BitVec 3) ((_ extract 20 18) drdoom_leaf_899))
(define-fun drdoom_leaf_7093 () (_ BitVec 22) (let ((a!1 (bvadd (bvadd (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) drdoom_leaf_1822))
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) drdoom_leaf_2036)))
                  (bvmul #b1111110000000000000000
                         ((_ zero_extend 20) drdoom_leaf_4948)))))
  (bvadd (bvadd (bvadd a!1 ((_ zero_extend 10) drdoom_leaf_10582))
                (bvmul #b0001000000000000000000
                       ((_ zero_extend 19) drdoom_leaf_16131)))
         #b1000110000000000000000)))
(define-fun drdoom_leaf_18400 () (_ BitVec 1) ((_ extract 22 22) drdoom_leaf_899))
(define-fun drdoom_leaf_6514 () (_ BitVec 27) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_195))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) drdoom_leaf_3662)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) drdoom_leaf_3669)))))
  (bvadd (bvadd (bvadd a!1 ((_ zero_extend 5) drdoom_leaf_7093))
                (bvmul #b000010000000000000000000000
                       ((_ zero_extend 26) drdoom_leaf_18400)))
         #b101100000000000000000000000)))
(define-fun drdoom_leaf_10028 () (_ BitVec 4) ((_ extract 30 27) drdoom_leaf_899))
(define-fun drdoom_leaf_14239 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_899))
(define-fun drdoom_leaf_34083 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd ((_ zero_extend 5) drdoom_leaf_6514)
                         (bvmul #x08000000
                                ((_ zero_extend 28) drdoom_leaf_10028)))
                  (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_14239)))))
  (bvadd a!1 #x80000000)))
(define-fun drdoom_leaf_36832 () (_ BitVec 36) (let ((a!1 (bvadd (bvadd (bvmul #x100000000
                                ((_ zero_extend 33) drdoom_leaf_4366))
                         (bvmul #x800000000
                                ((_ zero_extend 35) drdoom_leaf_13414)))
                  ((_ zero_extend 4) drdoom_leaf_34083))))
  (bvadd a!1 #x800000000)))
(define-fun drdoom_leaf_9597 () (_ BitVec 40) (let ((a!1 (bvadd (bvadd (bvmul #x8000000000
                                ((_ zero_extend 39) drdoom_leaf_459))
                         (bvmul #x1000000000
                                ((_ zero_extend 37) drdoom_leaf_18410)))
                  ((_ zero_extend 4) drdoom_leaf_36832))))
  (bvadd a!1 #x8000000000)))
(define-fun drdoom_leaf_18703 () (_ BitVec 1) ((_ extract 8 8) drdoom_leaf_899))
(define-fun drdoom_leaf_23772 () (_ BitVec 1) ((_ extract 9 9) drdoom_leaf_899))
(define-fun drdoom_leaf_11750 () (_ BitVec 42) (let ((a!1 (bvadd (bvadd ((_ zero_extend 2) drdoom_leaf_9597)
                         (bvmul #b010000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_18703)))
                  (bvmul #b100000000000000000000000000000000000000000
                         ((_ zero_extend 41) drdoom_leaf_23772)))))
  (bvadd a!1 #b100000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_18360 () (_ BitVec 1) ((_ extract 10 10) drdoom_leaf_899))
(define-fun drdoom_leaf_1422 () (_ BitVec 44) (let ((a!1 (bvadd (bvadd ((_ zero_extend 2) drdoom_leaf_11750)
                         (bvmul #x40000000000
                                ((_ zero_extend 43) drdoom_leaf_18360)))
                  (bvmul #x80000000000 ((_ zero_extend 43) drdoom_leaf_18363)))))
  (bvadd a!1 #x80000000000)))
(define-fun drdoom_leaf_1821 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_899))
(define-fun drdoom_leaf_4940 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_899))
(define-fun drdoom_leaf_8670 () (_ BitVec 6) ((_ extract 21 16) drdoom_leaf_899))
(define-fun drdoom_leaf_10236 () (_ BitVec 2) ((_ extract 14 13) drdoom_leaf_899))
(define-fun drdoom_leaf_10884 () (_ BitVec 4) ((_ extract 25 22) drdoom_leaf_899))
(define-fun drdoom_leaf_17262 () (_ BitVec 1) ((_ extract 12 12) drdoom_leaf_899))
(define-fun drdoom_leaf_23902 () (_ BitVec 1) ((_ extract 15 15) drdoom_leaf_899))
(define-fun drdoom_leaf_13482 () (_ BitVec 59) (let ((a!1 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_195))
                         ((_ zero_extend 15) drdoom_leaf_1422))
                  (bvmul #b11111111111000000000000000000000000000000000000000000000000
                         ((_ zero_extend 53) drdoom_leaf_8670)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b11111111111111000000000000000000000000000000000000000000000
                                ((_ zero_extend 57) drdoom_leaf_10236)))
                  (bvmul #b00001000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 55) drdoom_leaf_10884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_17262)))
                  (bvmul #b00000000000100000000000000000000000000000000000000000000000
                         ((_ zero_extend 58) drdoom_leaf_23902)))))
  (bvadd a!3 #b10000111111011000000000000000000000000000000000000000000000)))))
(define-fun drdoom_leaf_18317 () (_ BitVec 2) ((_ extract 28 27) drdoom_leaf_899))
(define-fun drdoom_leaf_8147 () (_ BitVec 62) (let ((a!1 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 61) drdoom_leaf_4940))
                         ((_ zero_extend 3) drdoom_leaf_13482))
                  (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 60) drdoom_leaf_18317)))))
  (bvadd a!1 #b10000000000000000000000000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_12506 () (_ BitVec 32) ((_ extract 63 32)
  (bvadd (bvmul #x4000000000000000 ((_ zero_extend 62) drdoom_leaf_1821))
         (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) drdoom_leaf_8147)))))
(define-fun drdoom_leaf_2473 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x7f4a7c15 ((_ zero_extend 5) drdoom_leaf_6514))
                         (bvmul #xa8000000
                                ((_ zero_extend 28) drdoom_leaf_10028)))
                  (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_14239)))))
  (bvxor drdoom_leaf_12506 (bvadd a!1 #x80000000))))
(define-fun drdoom_leaf_3274 () (_ BitVec 64) in_RSI)
(define-fun drdoom_leaf_4334 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_13415 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_18807 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_16195 () (_ BitVec 8) (select mem0 drdoom_leaf_18807))
(define-fun drdoom_leaf_18806 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_20935 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_18860 () (_ BitVec 8) (select mem0 drdoom_leaf_20935))
(define-fun drdoom_leaf_21677 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000001)))
(define-fun drdoom_leaf_21906 () (_ BitVec 64) (bvand drdoom_leaf_896 #x000000000000000f))
(define-fun drdoom_leaf_23793 () (_ BitVec 8) (let ((a!1 (= drdoom_leaf_3274
              (bvadd ((_ zero_extend 32) drdoom_leaf_2473)
                     (bvmul #x0000000100000000
                            ((_ zero_extend 32) drdoom_leaf_12506))))))
  (ite a!1 #x01 #x00)))
(define-fun drdoom_leaf_27578 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_27613 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_31458 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000007)))
(define-fun drdoom_leaf_36697 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000004)))
(define-fun drdoom_leaf_36698 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000003)))
(define-fun drdoom_leaf_36702 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000006)))
(define-fun drdoom_leaf_36726 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000005)))
(define-fun drdoom_leaf_36730 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_18807 #x0000000000000002)))
(define-fun drdoom_leaf_37867 () (_ BitVec 64) (bvand drdoom_leaf_18807 #x000000000000000f))
; instance: mask of leaf 21906
(assert (let ((leaf_0 drdoom_leaf_896)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 23793
(assert (let ((leaf_0 drdoom_leaf_12506) (leaf_1 drdoom_leaf_2473) (leaf_2 drdoom_leaf_3274)) (let ((a!1 (= leaf_2
              (bvadd ((_ zero_extend 32) leaf_1)
                     (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
  (= (bvand (ite a!1 #x01 #x00) #xfe) #x00))))
; instance: mask of leaf 37867
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: node 6 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_13414)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 40 (concat)
(assert (let ((leaf_0 drdoom_leaf_1821) (leaf_1 drdoom_leaf_4940) (leaf_2 drdoom_leaf_18317) (leaf_3 drdoom_leaf_195) (leaf_4 drdoom_leaf_10884) (leaf_5 drdoom_leaf_8670) (leaf_6 drdoom_leaf_23902) (leaf_7 drdoom_leaf_10236) (leaf_8 drdoom_leaf_17262) (leaf_9 drdoom_leaf_18363) (leaf_10 drdoom_leaf_18360) (leaf_11 drdoom_leaf_23772) (leaf_12 drdoom_leaf_18703) (leaf_13 drdoom_leaf_459) (leaf_14 drdoom_leaf_18410) (leaf_15 drdoom_leaf_13414) (leaf_16 drdoom_leaf_4366) (leaf_17 drdoom_leaf_14239) (leaf_18 drdoom_leaf_10028) (leaf_19 drdoom_leaf_3669) (leaf_20 drdoom_leaf_3662) (leaf_21 drdoom_leaf_18400) (leaf_22 drdoom_leaf_2036) (leaf_23 drdoom_leaf_16131) (leaf_24 drdoom_leaf_4948) (leaf_25 drdoom_leaf_1822) (leaf_26 drdoom_leaf_17490) (leaf_27 drdoom_leaf_1546) (leaf_28 drdoom_leaf_3481) (leaf_29 drdoom_leaf_24144) (leaf_30 drdoom_leaf_1390) (leaf_31 drdoom_leaf_597)) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_3))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_20)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_19))))
      (a!2 (bvadd (bvadd (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_25))
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_22)))
                  (bvmul #b1111110000000000000000 ((_ zero_extend 20) leaf_24))))
      (a!3 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_27))
                         (bvmul #x020 ((_ zero_extend 11) leaf_28)))
                  (bvmul #x100 ((_ zero_extend 9) leaf_26))))
      (a!4 (bvadd (bvadd (bvneg ((_ zero_extend 3) leaf_31))
                         (bvmul #b00100 ((_ zero_extend 3) leaf_30)))
                  (bvmul #b10000 ((_ zero_extend 4) leaf_29)))))
(let ((a!5 (bvadd (bvadd a!3 (bvmul #x800 ((_ zero_extend 11) leaf_9)))
                  ((_ zero_extend 7) (bvadd a!4 #b10011)))))
(let ((a!6 (bvadd (bvadd a!2 ((_ zero_extend 10) (bvadd a!5 #x8c0)))
                  (bvmul #b0001000000000000000000 ((_ zero_extend 19) leaf_23)))))
(let ((a!7 (bvadd (bvadd a!1
                         ((_ zero_extend 5)
                           (bvadd a!6 #b1000110000000000000000)))
                  (bvmul #b000010000000000000000000000
                         ((_ zero_extend 26) leaf_21)))))
(let ((a!8 (bvadd (bvadd ((_ zero_extend 5)
                           (bvadd a!7 #b101100000000000000000000000))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_18)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_17)))))
(let ((a!9 (bvadd (bvadd (bvmul #x100000000 ((_ zero_extend 33) leaf_16))
                         (bvmul #x800000000 ((_ zero_extend 35) leaf_15)))
                  ((_ zero_extend 4) (bvadd a!8 #x80000000)))))
(let ((a!10 (bvadd (bvadd (bvmul #x8000000000 ((_ zero_extend 39) leaf_13))
                          (bvmul #x1000000000 ((_ zero_extend 37) leaf_14)))
                   ((_ zero_extend 4) (bvadd a!9 #x800000000)))))
(let ((a!11 (bvadd (bvadd ((_ zero_extend 2) (bvadd a!10 #x8000000000))
                          (bvmul #b010000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_12)))
                   (bvmul #b100000000000000000000000000000000000000000
                          ((_ zero_extend 41) leaf_11)))))
(let ((a!12 (bvadd (bvadd ((_ zero_extend 2)
                            (bvadd a!11
                                   #b100000000000000000000000000000000000000000))
                          (bvmul #x40000000000 ((_ zero_extend 43) leaf_10)))
                   (bvmul #x80000000000 ((_ zero_extend 43) leaf_9)))))
(let ((a!13 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 58) leaf_3))
                          ((_ zero_extend 15) (bvadd a!12 #x80000000000)))
                   (bvmul #b11111111111000000000000000000000000000000000000000000000000
                          ((_ zero_extend 53) leaf_5)))))
(let ((a!14 (bvadd (bvadd a!13
                          (bvmul #b11111111111111000000000000000000000000000000000000000000000
                                 ((_ zero_extend 57) leaf_7)))
                   (bvmul #b00001000000000000000000000000000000000000000000000000000000
                          ((_ zero_extend 55) leaf_4)))))
(let ((a!15 (bvadd (bvadd a!14
                          (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                 ((_ zero_extend 58) leaf_8)))
                   (bvmul #b00000000000100000000000000000000000000000000000000000000000
                          ((_ zero_extend 58) leaf_6)))))
(let ((a!16 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 61) leaf_1))
                          ((_ zero_extend 3)
                            (bvadd a!15
                                   #b10000111111011000000000000000000000000000000000000000000000)))
                   (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                          ((_ zero_extend 60) leaf_2)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat leaf_0 (bvadd leaf_1
            #b1)) leaf_2) (bvadd leaf_3 #b1)) leaf_4) (bvadd (bvneg leaf_5)
            #b111111)) leaf_6) (bvadd (bvneg leaf_7) #b11)) leaf_8) (bvadd leaf_9
            #b1)) leaf_10) (bvadd leaf_11 #b1)) leaf_12) (bvadd leaf_13 #b1)) leaf_14) (bvadd leaf_15
            #b1)) leaf_16) (bvadd leaf_17 #b1)) leaf_18) (bvadd leaf_3 #b1)) leaf_19) (bvadd (bvneg leaf_20)
            #b11)) leaf_21) (bvadd leaf_22 #b1)) leaf_23) (bvadd (bvneg leaf_24)
            #b11)) leaf_25) (bvadd leaf_9 #b1)) leaf_26) (bvadd (bvneg leaf_27)
            #b11)) leaf_28) (bvadd leaf_29 #b1)) leaf_30) (bvadd (bvneg leaf_31)
            #b11))
     (bvadd (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_0))
            ((_ zero_extend 2)
              (bvadd a!16
                     #b10000000000000000000000000000000000000000000000000000000000000)))))))))))))))))))
; instance: node 398 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_24144)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 922 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_195)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 1396 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_597)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 2212 (distinct)
(assert (let ((leaf_0 drdoom_leaf_16195) (leaf_1 drdoom_leaf_21677) (leaf_2 drdoom_leaf_36730) (leaf_3 drdoom_leaf_36698) (leaf_4 drdoom_leaf_36697) (leaf_5 drdoom_leaf_36726) (leaf_6 drdoom_leaf_36702) (leaf_7 drdoom_leaf_31458)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0000000000010000
                                   ((_ zero_extend 56) leaf_2)))
                     (bvadd a!3
                            (bvmul #x0000000000010000
                                   ((_ zero_extend 56) leaf_2))))))
  (= a!4 false)))))))
; instance: node 3112 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_8670)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b111111))))
; instance: node 3999 (distinct)
(assert (let ((leaf_0 drdoom_leaf_4334)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4597 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_1546)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 4851 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_2036)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 5053 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_8147) (leaf_1 drdoom_leaf_1821)) (let ((a!1 (bvmul #x9e3779b97f4a7c15
                  (bvadd (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1))
                         ((_ zero_extend 2) leaf_0)))))
  (= a!1
     (bvadd (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1))
            (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) leaf_0)))))))
; instance: node 5102 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 5158 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_31458) (x1 drdoom_leaf_36702) (x2 drdoom_leaf_36726) (x3 drdoom_leaf_36697) (x4 drdoom_leaf_36698) (x5 drdoom_leaf_36730) (x6 drdoom_leaf_21677) (x7 drdoom_leaf_16195) (y0 ((_ zero_extend 56) drdoom_leaf_31458)) (y1 ((_ zero_extend 56) drdoom_leaf_36702)) (y2 ((_ zero_extend 56) drdoom_leaf_36726)) (y3 ((_ zero_extend 56) drdoom_leaf_36697)) (y4 ((_ zero_extend 56) drdoom_leaf_36698)) (y5 ((_ zero_extend 56) drdoom_leaf_36730)) (y6 ((_ zero_extend 56) drdoom_leaf_21677)) (y7 ((_ zero_extend 56) drdoom_leaf_16195))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 6197 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_31458)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 6197 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_36702)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 6197 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_36702)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_36726)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 6197 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_36726)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_36697)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 6197 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_36697)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_36698)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 6197 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_36698)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_36730)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 6197 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_36730)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_21677)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 6197 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_21677)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_16195)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 6197 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_16195)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 6197 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_31458) (leaf_1 drdoom_leaf_36702) (leaf_2 drdoom_leaf_36726) (leaf_3 drdoom_leaf_36697) (leaf_4 drdoom_leaf_36698) (leaf_5 drdoom_leaf_36730) (leaf_6 drdoom_leaf_21677) (leaf_7 drdoom_leaf_16195)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_7)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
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
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))))))
; instance: node 6424 (concat)
(assert (let ((leaf_0 drdoom_leaf_14239) (leaf_1 drdoom_leaf_10028) (leaf_2 drdoom_leaf_195) (leaf_3 drdoom_leaf_3669) (leaf_4 drdoom_leaf_3662) (leaf_5 drdoom_leaf_18400) (leaf_6 drdoom_leaf_2036) (leaf_7 drdoom_leaf_16131) (leaf_8 drdoom_leaf_4948) (leaf_9 drdoom_leaf_1822) (leaf_10 drdoom_leaf_18363) (leaf_11 drdoom_leaf_17490) (leaf_12 drdoom_leaf_1546) (leaf_13 drdoom_leaf_3481) (leaf_14 drdoom_leaf_24144) (leaf_15 drdoom_leaf_1390) (leaf_16 drdoom_leaf_597)) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_2))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_4)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_3))))
      (a!2 (bvadd (bvadd (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_9))
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_6)))
                  (bvmul #b1111110000000000000000 ((_ zero_extend 20) leaf_8))))
      (a!3 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_12))
                         (bvmul #x020 ((_ zero_extend 11) leaf_13)))
                  (bvmul #x100 ((_ zero_extend 9) leaf_11))))
      (a!4 (bvadd (bvadd (bvneg ((_ zero_extend 3) leaf_16))
                         (bvmul #b00100 ((_ zero_extend 3) leaf_15)))
                  (bvmul #b10000 ((_ zero_extend 4) leaf_14)))))
(let ((a!5 (bvadd (bvadd a!3 (bvmul #x800 ((_ zero_extend 11) leaf_10)))
                  ((_ zero_extend 7) (bvadd a!4 #b10011)))))
(let ((a!6 (bvadd (bvadd a!2 ((_ zero_extend 10) (bvadd a!5 #x8c0)))
                  (bvmul #b0001000000000000000000 ((_ zero_extend 19) leaf_7)))))
(let ((a!7 (bvadd (bvadd a!1
                         ((_ zero_extend 5)
                           (bvadd a!6 #b1000110000000000000000)))
                  (bvmul #b000010000000000000000000000
                         ((_ zero_extend 26) leaf_5)))))
(let ((a!8 (bvadd (bvadd ((_ zero_extend 5)
                           (bvadd a!7 #b101100000000000000000000000))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_0)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (bvadd leaf_0
            #b1) leaf_1) (bvadd leaf_2 #b1)) leaf_3) (bvadd (bvneg leaf_4) #b11)) leaf_5) (bvadd leaf_6
            #b1)) leaf_7) (bvadd (bvneg leaf_8) #b11)) leaf_9) (bvadd leaf_10
            #b1)) leaf_11) (bvadd (bvneg leaf_12) #b11)) leaf_13) (bvadd leaf_14
            #b1)) leaf_15) (bvadd (bvneg leaf_16) #b11))
     (bvadd a!8 #x80000000)))))))))
; instance: node 8139 (distinct)
(assert (let ((leaf_0 drdoom_leaf_27578)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8229 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 9622 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_459)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 9970 (distinct)
(assert (let ((leaf_0 drdoom_leaf_23793)) (let ((a!1 (not (= (distinct ((_ zero_extend 56) leaf_0)
                             ((_ zero_extend 56) leaf_0))
                   false))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 10214 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 10299 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_14239)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 11334 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_4948)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 11359 (distinct)
(assert (let ((leaf_0 drdoom_leaf_13415)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 12960 (distinct)
(assert (let ((leaf_0 drdoom_leaf_475)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_23793) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_23793))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 13554 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_23793)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 13554 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_23793)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 13554 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_23793)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 13554 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_23793)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 13984 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_6514) (leaf_1 drdoom_leaf_10028) (leaf_2 drdoom_leaf_14239)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 5) leaf_0)
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_2))))
      (a!2 (bvadd (bvadd (bvmul #x7f4a7c15 ((_ zero_extend 5) leaf_0))
                         (bvmul #xa8000000 ((_ zero_extend 28) leaf_1)))
                  (bvmul #x80000000 ((_ zero_extend 31) leaf_2)))))
  (= (bvmul #x7f4a7c15 (bvadd a!1 #x80000000)) (bvadd a!2 #x80000000)))))
; instance: node 14453 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_10236)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 16437 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18860)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 16571 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_896)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000003a)
   (bvadd leaf_0 #x000000000031003a))))
; instance: node 16631 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 16656 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 16661 (distinct)
(assert (let ((leaf_0 drdoom_leaf_842)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 18395 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_23772)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 18462 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_18363)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 20571 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_3662)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 21209 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_4940)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_12506) (x1 drdoom_leaf_2473) (y0 ((_ zero_extend 32) drdoom_leaf_12506)) (y1 ((_ zero_extend 32) drdoom_leaf_2473))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 21687 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_12506)) (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
; instance: node 21687 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_2473)) (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
; instance: node 21687 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_2473)) (bvult ((_ zero_extend 32) leaf_1) #x0000000100000000)))
; instance: node 21687 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_12506) (leaf_1 drdoom_leaf_2473)) (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) #x0000000100000000)
          ((_ zero_extend 32) leaf_1))
   (bvadd ((_ zero_extend 32) leaf_1)
          (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
; instance: node 23587 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18806)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 30178 (distinct)
(assert (let ((leaf_0 drdoom_leaf_27613)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 30212 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 35716 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 35747 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 36045 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_18807)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 37498 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_896)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
