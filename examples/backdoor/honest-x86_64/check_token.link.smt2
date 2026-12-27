; drdoom normalisation link for the certificate of original check_token vs recovered check_token (x86_64)
; 71 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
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
(define-fun drdoom_leaf_31473 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_394 () (_ BitVec 3) ((_ extract 2 0) drdoom_leaf_31473))
(define-fun drdoom_leaf_406 () (_ BitVec 4) ((_ extract 30 27) drdoom_leaf_31473))
(define-fun drdoom_leaf_408 () (_ BitVec 1) ((_ extract 3 3) drdoom_leaf_31473))
(define-fun drdoom_leaf_431 () (_ BitVec 4) ((_ extract 25 22) drdoom_leaf_31473))
(define-fun drdoom_leaf_433 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_31473))
(define-fun drdoom_leaf_463 () (_ BitVec 2) ((_ extract 17 16) drdoom_leaf_31473))
(define-fun drdoom_leaf_608 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_31473))
(define-fun drdoom_leaf_648 () (_ BitVec 1) ((_ extract 25 25) drdoom_leaf_31473))
(define-fun drdoom_leaf_650 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_31473))
(define-fun drdoom_leaf_746 () (_ BitVec 2) ((_ extract 24 23) drdoom_leaf_31473))
(define-fun drdoom_leaf_774 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_31473))
(define-fun drdoom_leaf_39890 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_808 () (_ BitVec 64) (bvand drdoom_leaf_39890 #x000000000000000f))
(define-fun drdoom_leaf_1068 () (_ BitVec 4) ((_ extract 15 12) drdoom_leaf_31473))
(define-fun drdoom_leaf_3498 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000004)))
(define-fun drdoom_leaf_5011 () (_ BitVec 3) ((_ extract 20 18) drdoom_leaf_31473))
(define-fun drdoom_leaf_5159 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000003)))
(define-fun drdoom_leaf_5185 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000005)))
(define-fun drdoom_leaf_5527 () (_ BitVec 2) ((_ extract 28 27) drdoom_leaf_31473))
(define-fun drdoom_leaf_5536 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_31473))
(define-fun drdoom_leaf_6491 () (_ BitVec 3) ((_ extract 10 8) drdoom_leaf_31473))
(define-fun drdoom_leaf_6511 () (_ BitVec 6) ((_ extract 21 16) drdoom_leaf_31473))
(define-fun drdoom_leaf_6524 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_6539 () (_ BitVec 8) (select mem0 drdoom_leaf_39890))
(define-fun drdoom_leaf_7914 () (_ BitVec 2) ((_ extract 1 0) drdoom_leaf_31473))
(define-fun drdoom_leaf_12579 () (_ BitVec 2) ((_ extract 3 2) drdoom_leaf_31473))
(define-fun drdoom_leaf_9682 () (_ BitVec 5) (let ((a!1 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) drdoom_leaf_433))
                         (bvneg ((_ zero_extend 3) drdoom_leaf_7914)))
                  (bvmul #b00100 ((_ zero_extend 3) drdoom_leaf_12579)))))
  (bvadd a!1 #b10011)))
(define-fun drdoom_leaf_39016 () (_ BitVec 1) ((_ extract 5 5) drdoom_leaf_31473))
(define-fun drdoom_leaf_42203 () (_ BitVec 1) ((_ extract 11 11) drdoom_leaf_31473))
(define-fun drdoom_leaf_14366 () (_ BitVec 12) (let ((a!1 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) drdoom_leaf_774))
                         (bvmul #x100 ((_ zero_extend 9) drdoom_leaf_6491)))
                  ((_ zero_extend 7) drdoom_leaf_9682))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x020 ((_ zero_extend 11) drdoom_leaf_39016)))
                  (bvmul #x800 ((_ zero_extend 11) drdoom_leaf_42203)))))
  (bvadd a!2 #x8c0))))
(define-fun drdoom_leaf_10005 () (_ BitVec 22) (let ((a!1 (bvadd (bvadd (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) drdoom_leaf_463))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) drdoom_leaf_1068)))
                  (bvmul #b0001000000000000000000
                         ((_ zero_extend 19) drdoom_leaf_5011)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) drdoom_leaf_5536)))
                  ((_ zero_extend 10) drdoom_leaf_14366))))
  (bvadd a!2 #b1000110000000000000000))))
(define-fun drdoom_leaf_10033 () (_ BitVec 1) ((_ extract 22 22) drdoom_leaf_31473))
(define-fun drdoom_leaf_28510 () (_ BitVec 1) ((_ extract 26 26) drdoom_leaf_31473))
(define-fun drdoom_leaf_7880 () (_ BitVec 27) (let ((a!1 (bvadd (bvadd (bvmul #b010000000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_648))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) drdoom_leaf_746)))
                  ((_ zero_extend 5) drdoom_leaf_10005))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_10033)))
                  (bvmul #b100000000000000000000000000
                         ((_ zero_extend 26) drdoom_leaf_28510)))))
  (bvadd a!2 #b101100000000000000000000000))))
(define-fun drdoom_leaf_14353 () (_ BitVec 1) ((_ extract 8 8) drdoom_leaf_31473))
(define-fun drdoom_leaf_38684 () (_ BitVec 1) ((_ extract 9 9) drdoom_leaf_31473))
(define-fun drdoom_leaf_38027 () (_ BitVec 3) ((_ extract 6 4) drdoom_leaf_31473))
(define-fun drdoom_leaf_38893 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x08000000 ((_ zero_extend 28) drdoom_leaf_406))
                         (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_650)))
                  ((_ zero_extend 5) drdoom_leaf_7880))))
  (bvadd a!1 #x80000000)))
(define-fun drdoom_leaf_42814 () (_ BitVec 36) (let ((a!1 (bvadd (bvadd (bvmul #x100000000
                                ((_ zero_extend 33) drdoom_leaf_394))
                         (bvmul #x800000000
                                ((_ zero_extend 35) drdoom_leaf_408)))
                  ((_ zero_extend 4) drdoom_leaf_38893))))
  (bvadd a!1 #x800000000)))
(define-fun drdoom_leaf_40169 () (_ BitVec 40) (let ((a!1 (bvadd (bvadd (bvmul #x8000000000
                                ((_ zero_extend 39) drdoom_leaf_608))
                         (bvmul #x1000000000
                                ((_ zero_extend 37) drdoom_leaf_38027)))
                  ((_ zero_extend 4) drdoom_leaf_42814))))
  (bvadd a!1 #x8000000000)))
(define-fun drdoom_leaf_17709 () (_ BitVec 42) (let ((a!1 (bvadd (bvadd (bvmul #b010000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_14353))
                         (bvmul #b100000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_38684)))
                  ((_ zero_extend 2) drdoom_leaf_40169))))
  (bvadd a!1 #b100000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_29235 () (_ BitVec 1) ((_ extract 10 10) drdoom_leaf_31473))
(define-fun drdoom_leaf_17131 () (_ BitVec 44) (let ((a!1 (bvadd (bvadd ((_ zero_extend 2) drdoom_leaf_17709)
                         (bvmul #x40000000000
                                ((_ zero_extend 43) drdoom_leaf_29235)))
                  (bvmul #x80000000000 ((_ zero_extend 43) drdoom_leaf_42203)))))
  (bvadd a!1 #x80000000000)))
(define-fun drdoom_leaf_30989 () (_ BitVec 1) ((_ extract 12 12) drdoom_leaf_31473))
(define-fun drdoom_leaf_31212 () (_ BitVec 1) ((_ extract 15 15) drdoom_leaf_31473))
(define-fun drdoom_leaf_38004 () (_ BitVec 2) ((_ extract 14 13) drdoom_leaf_31473))
(define-fun drdoom_leaf_9434 () (_ BitVec 59) (let ((a!1 (bvadd (bvadd (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 55) drdoom_leaf_431))
                         (bvmul #b11111111111000000000000000000000000000000000000000000000000
                                ((_ zero_extend 53) drdoom_leaf_6511)))
                  ((_ zero_extend 15) drdoom_leaf_17131))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_28510)))
                  (bvmul #b00000000000000100000000000000000000000000000000000000000000
                         ((_ zero_extend 58) drdoom_leaf_30989)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b00000000000100000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_31212)))
                  (bvmul #b11111111111111000000000000000000000000000000000000000000000
                         ((_ zero_extend 57) drdoom_leaf_38004)))))
  (bvadd a!3 #b10000111111011000000000000000000000000000000000000000000000)))))
(define-fun drdoom_leaf_9812 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_31473))
(define-fun drdoom_leaf_33174 () (_ BitVec 62) (let ((a!1 (bvadd (bvadd (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 60) drdoom_leaf_5527))
                         ((_ zero_extend 3) drdoom_leaf_9434))
                  (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 61) drdoom_leaf_9812)))))
  (bvadd a!1 #b10000000000000000000000000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_44828 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_31473))
(define-fun drdoom_leaf_11134 () (_ BitVec 32) ((_ extract 63 32)
  (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) drdoom_leaf_33174))
         (bvmul #x4000000000000000 ((_ zero_extend 62) drdoom_leaf_44828)))))
(define-fun drdoom_leaf_11522 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_15767 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_12296 () (_ BitVec 8) (select mem0 drdoom_leaf_15767))
(define-fun drdoom_leaf_13661 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000001)))
(define-fun drdoom_leaf_17326 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_22182 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000006)))
(define-fun drdoom_leaf_23132 () (_ BitVec 64) (bvand drdoom_leaf_11522 #x000000000000000f))
(define-fun drdoom_leaf_23690 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000007)))
(define-fun drdoom_leaf_27379 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_28385 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_39890 #x0000000000000002)))
(define-fun drdoom_leaf_31701 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_38007 () (_ BitVec 64) in_RSI)
(define-fun drdoom_leaf_38185 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #xa8000000 ((_ zero_extend 28) drdoom_leaf_406))
                         (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_650)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) drdoom_leaf_7880)))))
  (bvxor drdoom_leaf_11134 (bvadd a!1 #x80000000))))
(define-fun drdoom_leaf_35637 () (_ BitVec 8) (let ((a!1 (= drdoom_leaf_38007
              (bvadd (bvmul #x0000000100000000
                            ((_ zero_extend 32) drdoom_leaf_11134))
                     ((_ zero_extend 32) drdoom_leaf_38185)))))
  (ite a!1 #x01 #x00)))
(define-fun drdoom_leaf_39182 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_42790 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_44829 () (_ BitVec 64) in_R12)
; instance: mask of leaf 808
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 23132
(assert (let ((leaf_0 drdoom_leaf_11522)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 35637
(assert (let ((leaf_0 drdoom_leaf_38185) (leaf_1 drdoom_leaf_11134) (leaf_2 drdoom_leaf_38007)) (let ((a!1 (= leaf_2
              (bvadd (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_1))
                     ((_ zero_extend 32) leaf_0)))))
  (= (bvand (ite a!1 #x01 #x00) #xfe) #x00))))
; instance: node 386 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_650)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 423 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_463)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 524 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 652 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_746)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 758 (concat)
(assert (let ((leaf_0 drdoom_leaf_44828) (leaf_1 drdoom_leaf_9812) (leaf_2 drdoom_leaf_5527) (leaf_3 drdoom_leaf_28510) (leaf_4 drdoom_leaf_431) (leaf_5 drdoom_leaf_6511) (leaf_6 drdoom_leaf_31212) (leaf_7 drdoom_leaf_38004) (leaf_8 drdoom_leaf_30989) (leaf_9 drdoom_leaf_42203) (leaf_10 drdoom_leaf_29235) (leaf_11 drdoom_leaf_38684) (leaf_12 drdoom_leaf_14353) (leaf_13 drdoom_leaf_608) (leaf_14 drdoom_leaf_38027) (leaf_15 drdoom_leaf_408) (leaf_16 drdoom_leaf_394) (leaf_17 drdoom_leaf_650) (leaf_18 drdoom_leaf_406) (leaf_19 drdoom_leaf_648) (leaf_20 drdoom_leaf_746) (leaf_21 drdoom_leaf_10033) (leaf_22 drdoom_leaf_5536) (leaf_23 drdoom_leaf_5011) (leaf_24 drdoom_leaf_463) (leaf_25 drdoom_leaf_1068) (leaf_26 drdoom_leaf_6491) (leaf_27 drdoom_leaf_774) (leaf_28 drdoom_leaf_39016) (leaf_29 drdoom_leaf_433) (leaf_30 drdoom_leaf_12579) (leaf_31 drdoom_leaf_7914)) (let ((a!1 (bvadd (bvadd (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) leaf_24))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_25)))
                  (bvmul #b0001000000000000000000 ((_ zero_extend 19) leaf_23))))
      (a!2 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) leaf_29))
                         (bvneg ((_ zero_extend 3) leaf_31)))
                  (bvmul #b00100 ((_ zero_extend 3) leaf_30)))))
(let ((a!3 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_27))
                         (bvmul #x100 ((_ zero_extend 9) leaf_26)))
                  ((_ zero_extend 7) (bvadd a!2 #b10011)))))
(let ((a!4 (bvadd (bvadd a!3 (bvmul #x020 ((_ zero_extend 11) leaf_28)))
                  (bvmul #x800 ((_ zero_extend 11) leaf_9)))))
(let ((a!5 (bvadd (bvadd a!1
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_22)))
                  ((_ zero_extend 10) (bvadd a!4 #x8c0)))))
(let ((a!6 (bvadd (bvadd (bvmul #b010000000000000000000000000
                                ((_ zero_extend 26) leaf_19))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_20)))
                  ((_ zero_extend 5) (bvadd a!5 #b1000110000000000000000)))))
(let ((a!7 (bvadd (bvadd a!6
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_21)))
                  (bvmul #b100000000000000000000000000
                         ((_ zero_extend 26) leaf_3)))))
(let ((a!8 (bvadd (bvadd (bvmul #x08000000 ((_ zero_extend 28) leaf_18))
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_17)))
                  ((_ zero_extend 5) (bvadd a!7 #b101100000000000000000000000)))))
(let ((a!9 (bvadd (bvadd (bvmul #x100000000 ((_ zero_extend 33) leaf_16))
                         (bvmul #x800000000 ((_ zero_extend 35) leaf_15)))
                  ((_ zero_extend 4) (bvadd a!8 #x80000000)))))
(let ((a!10 (bvadd (bvadd (bvmul #x8000000000 ((_ zero_extend 39) leaf_13))
                          (bvmul #x1000000000 ((_ zero_extend 37) leaf_14)))
                   ((_ zero_extend 4) (bvadd a!9 #x800000000)))))
(let ((a!11 (bvadd (bvadd (bvmul #b010000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_12))
                          (bvmul #b100000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_11)))
                   ((_ zero_extend 2) (bvadd a!10 #x8000000000)))))
(let ((a!12 (bvadd (bvadd ((_ zero_extend 2)
                            (bvadd a!11
                                   #b100000000000000000000000000000000000000000))
                          (bvmul #x40000000000 ((_ zero_extend 43) leaf_10)))
                   (bvmul #x80000000000 ((_ zero_extend 43) leaf_9)))))
(let ((a!13 (bvadd (bvadd (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 55) leaf_4))
                          (bvmul #b11111111111000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 53) leaf_5)))
                   ((_ zero_extend 15) (bvadd a!12 #x80000000000)))))
(let ((a!14 (bvadd (bvadd a!13
                          (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 58) leaf_3)))
                   (bvmul #b00000000000000100000000000000000000000000000000000000000000
                          ((_ zero_extend 58) leaf_8)))))
(let ((a!15 (bvadd (bvadd a!14
                          (bvmul #b00000000000100000000000000000000000000000000000000000000000
                                 ((_ zero_extend 58) leaf_6)))
                   (bvmul #b11111111111111000000000000000000000000000000000000000000000
                          ((_ zero_extend 57) leaf_7)))))
(let ((a!16 (bvadd (bvadd (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 60) leaf_2))
                          ((_ zero_extend 3)
                            (bvadd a!15
                                   #b10000111111011000000000000000000000000000000000000000000000)))
                   (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                          ((_ zero_extend 61) leaf_1)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat leaf_0 (bvadd leaf_1
            #b1)) leaf_2) (bvadd leaf_3 #b1)) leaf_4) (bvadd (bvneg leaf_5)
            #b111111)) leaf_6) (bvadd (bvneg leaf_7) #b11)) leaf_8) (bvadd leaf_9
            #b1)) leaf_10) (bvadd leaf_11 #b1)) leaf_12) (bvadd leaf_13 #b1)) leaf_14) (bvadd leaf_15
            #b1)) leaf_16) (bvadd leaf_17 #b1)) leaf_18) (bvadd leaf_3 #b1)) leaf_19) (bvadd (bvneg leaf_20)
            #b11)) leaf_21) (bvadd leaf_22 #b1)) leaf_23) (bvadd (bvneg leaf_24)
            #b11)) leaf_25) (bvadd leaf_9 #b1)) leaf_26) (bvadd (bvneg leaf_27)
            #b11)) leaf_28) (bvadd leaf_29 #b1)) leaf_30) (bvadd (bvneg leaf_31)
            #b11))
     (bvadd ((_ zero_extend 2)
              (bvadd a!16
                     #b10000000000000000000000000000000000000000000000000000000000000))
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_0)))))))))))))))))))))
; instance: node 900 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 1542 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_33174) (leaf_1 drdoom_leaf_44828)) (let ((a!1 (bvmul #x9e3779b97f4a7c15
                  (bvadd ((_ zero_extend 2) leaf_0)
                         (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1))))))
  (= a!1
     (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) leaf_0))
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1)))))))
; instance: node 2678 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_7880) (leaf_1 drdoom_leaf_406) (leaf_2 drdoom_leaf_650)) (let ((a!1 (bvadd (bvadd (bvmul #x08000000 ((_ zero_extend 28) leaf_1))
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_2)))
                  ((_ zero_extend 5) leaf_0)))
      (a!2 (bvadd (bvadd (bvmul #xa8000000 ((_ zero_extend 28) leaf_1))
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_2)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) leaf_0)))))
  (= (bvmul #x7f4a7c15 (bvadd a!1 #x80000000)) (bvadd a!2 #x80000000)))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_11134) (x1 drdoom_leaf_38185) (y0 ((_ zero_extend 32) drdoom_leaf_11134)) (y1 ((_ zero_extend 32) drdoom_leaf_38185))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 3007 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_11134)) (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
; instance: node 3007 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_38185)) (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
; instance: node 3007 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_38185)) (bvult ((_ zero_extend 32) leaf_1) #x0000000100000000)))
; instance: node 3007 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_11134) (leaf_1 drdoom_leaf_38185)) (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) #x0000000100000000)
          ((_ zero_extend 32) leaf_1))
   (bvadd (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))
          ((_ zero_extend 32) leaf_1)))))
; instance: node 5073 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_5536)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 7622 (distinct)
(assert (let ((leaf_0 drdoom_leaf_27379)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 9592 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_6511)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b111111))))
; instance: node 10591 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_38004)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 12095 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_38684)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 13389 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_774)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 14256 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 15601 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_28510)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 16137 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_7914)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 18425 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_408)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 18877 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_608)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 19648 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_9812)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 21725 (distinct)
(assert (let ((leaf_0 drdoom_leaf_39182)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 23538 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11522)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 23957 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_433)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 24509 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 26863 (distinct)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 31261 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_42203)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 31737 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11522)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000003a)
   (bvadd leaf_0 #x000000000031003a))))
; instance: node 32660 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6539) (leaf_1 drdoom_leaf_13661) (leaf_2 drdoom_leaf_28385) (leaf_3 drdoom_leaf_5159) (leaf_4 drdoom_leaf_3498) (leaf_5 drdoom_leaf_5185) (leaf_6 drdoom_leaf_22182) (leaf_7 drdoom_leaf_23690)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
  (= (distinct a!3 a!3) false))))))
; instance: node 32670 (distinct)
(assert (let ((leaf_0 drdoom_leaf_35637)) (let ((a!1 (not (= (distinct ((_ zero_extend 56) leaf_0)
                             ((_ zero_extend 56) leaf_0))
                   false))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 32680 (distinct)
(assert (let ((leaf_0 drdoom_leaf_44829)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 32699 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6524)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 32715 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 35061 (distinct)
(assert (let ((leaf_0 drdoom_leaf_17326)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 36517 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 38111 (concat)
(assert (let ((leaf_0 drdoom_leaf_650) (leaf_1 drdoom_leaf_406) (leaf_2 drdoom_leaf_28510) (leaf_3 drdoom_leaf_648) (leaf_4 drdoom_leaf_746) (leaf_5 drdoom_leaf_10033) (leaf_6 drdoom_leaf_5536) (leaf_7 drdoom_leaf_5011) (leaf_8 drdoom_leaf_463) (leaf_9 drdoom_leaf_1068) (leaf_10 drdoom_leaf_42203) (leaf_11 drdoom_leaf_6491) (leaf_12 drdoom_leaf_774) (leaf_13 drdoom_leaf_39016) (leaf_14 drdoom_leaf_433) (leaf_15 drdoom_leaf_12579) (leaf_16 drdoom_leaf_7914)) (let ((a!1 (bvadd (bvadd (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) leaf_8))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_9)))
                  (bvmul #b0001000000000000000000 ((_ zero_extend 19) leaf_7))))
      (a!2 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) leaf_14))
                         (bvneg ((_ zero_extend 3) leaf_16)))
                  (bvmul #b00100 ((_ zero_extend 3) leaf_15)))))
(let ((a!3 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_12))
                         (bvmul #x100 ((_ zero_extend 9) leaf_11)))
                  ((_ zero_extend 7) (bvadd a!2 #b10011)))))
(let ((a!4 (bvadd (bvadd a!3 (bvmul #x020 ((_ zero_extend 11) leaf_13)))
                  (bvmul #x800 ((_ zero_extend 11) leaf_10)))))
(let ((a!5 (bvadd (bvadd a!1
                         (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_6)))
                  ((_ zero_extend 10) (bvadd a!4 #x8c0)))))
(let ((a!6 (bvadd (bvadd (bvmul #b010000000000000000000000000
                                ((_ zero_extend 26) leaf_3))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_4)))
                  ((_ zero_extend 5) (bvadd a!5 #b1000110000000000000000)))))
(let ((a!7 (bvadd (bvadd a!6
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_5)))
                  (bvmul #b100000000000000000000000000
                         ((_ zero_extend 26) leaf_2)))))
(let ((a!8 (bvadd (bvadd (bvmul #x08000000 ((_ zero_extend 28) leaf_1))
                         (bvmul #x80000000 ((_ zero_extend 31) leaf_0)))
                  ((_ zero_extend 5) (bvadd a!7 #b101100000000000000000000000)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (bvadd leaf_0
            #b1) leaf_1) (bvadd leaf_2 #b1)) leaf_3) (bvadd (bvneg leaf_4) #b11)) leaf_5) (bvadd leaf_6
            #b1)) leaf_7) (bvadd (bvneg leaf_8) #b11)) leaf_9) (bvadd leaf_10
            #b1)) leaf_11) (bvadd (bvneg leaf_12) #b11)) leaf_13) (bvadd leaf_14
            #b1)) leaf_15) (bvadd (bvneg leaf_16) #b11))
     (bvadd a!8 #x80000000)))))))))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_35637) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_35637))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 38263 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_35637)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 38263 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_35637)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 38263 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_35637)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 38263 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_35637)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 39605 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 39730 (distinct)
(assert (let ((leaf_0 drdoom_leaf_12296)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 39743 (distinct)
(assert (let ((leaf_0 drdoom_leaf_42790)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 40212 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_23690) (x1 drdoom_leaf_22182) (x2 drdoom_leaf_5185) (x3 drdoom_leaf_3498) (x4 drdoom_leaf_5159) (x5 drdoom_leaf_28385) (x6 drdoom_leaf_13661) (x7 drdoom_leaf_6539) (y0 ((_ zero_extend 56) drdoom_leaf_23690)) (y1 ((_ zero_extend 56) drdoom_leaf_22182)) (y2 ((_ zero_extend 56) drdoom_leaf_5185)) (y3 ((_ zero_extend 56) drdoom_leaf_3498)) (y4 ((_ zero_extend 56) drdoom_leaf_5159)) (y5 ((_ zero_extend 56) drdoom_leaf_28385)) (y6 ((_ zero_extend 56) drdoom_leaf_13661)) (y7 ((_ zero_extend 56) drdoom_leaf_6539))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 42178 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_23690)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 42178 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_22182)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 42178 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_22182)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_5185)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 42178 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_5185)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 3
(assert (let ((leaf_3 drdoom_leaf_3498)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 42178 (concat, rule 2) bound 3
(assert (let ((leaf_3 drdoom_leaf_3498)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 4
(assert (let ((leaf_4 drdoom_leaf_5159)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 42178 (concat, rule 2) bound 4
(assert (let ((leaf_4 drdoom_leaf_5159)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 5
(assert (let ((leaf_5 drdoom_leaf_28385)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 42178 (concat, rule 2) bound 5
(assert (let ((leaf_5 drdoom_leaf_28385)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 6
(assert (let ((leaf_6 drdoom_leaf_13661)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 42178 (concat, rule 2) bound 6
(assert (let ((leaf_6 drdoom_leaf_13661)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) link 7
(assert (let ((leaf_7 drdoom_leaf_6539)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 42178 (concat, rule 2) bound 7
(assert (let ((leaf_7 drdoom_leaf_6539)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 42178 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_23690) (leaf_1 drdoom_leaf_22182) (leaf_2 drdoom_leaf_5185) (leaf_3 drdoom_leaf_3498) (leaf_4 drdoom_leaf_5159) (leaf_5 drdoom_leaf_28385) (leaf_6 drdoom_leaf_13661) (leaf_7 drdoom_leaf_6539)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd (bvadd a!4 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7)) a!6))))))
; instance: node 44375 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_39890)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 44680 (distinct)
(assert (let ((leaf_0 drdoom_leaf_31701)) (= (distinct leaf_0 leaf_0) false)))
