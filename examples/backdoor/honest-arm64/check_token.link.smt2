; drdoom normalisation link for the certificate of original check_token vs recovered check_token (aarch64)
; 58 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (spike/recheck: link_check).
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_sp () (_ BitVec 64))
(declare-fun in_x0 () (_ BitVec 64))
(declare-fun in_x1 () (_ BitVec 64))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun in_q15 () (_ BitVec 128))
(declare-fun in_q14 () (_ BitVec 128))
(declare-fun in_q13 () (_ BitVec 128))
(declare-fun in_q12 () (_ BitVec 128))
(declare-fun in_q11 () (_ BitVec 128))
(declare-fun in_q10 () (_ BitVec 128))
(declare-fun in_q9 () (_ BitVec 128))
(declare-fun in_q8 () (_ BitVec 128))
(declare-fun in_x29 () (_ BitVec 64))
(declare-fun in_x28 () (_ BitVec 64))
(declare-fun in_x27 () (_ BitVec 64))
(declare-fun in_x26 () (_ BitVec 64))
(declare-fun in_x25 () (_ BitVec 64))
(declare-fun in_x24 () (_ BitVec 64))
(declare-fun in_x23 () (_ BitVec 64))
(declare-fun in_x22 () (_ BitVec 64))
(declare-fun in_x21 () (_ BitVec 64))
(declare-fun in_x20 () (_ BitVec 64))
(declare-fun in_x19 () (_ BitVec 64))
(declare-fun in_x30 () (_ BitVec 64))
(define-fun drdoom_leaf_7735 () (_ BitVec 64) in_x21)
(define-fun drdoom_leaf_8174 () (_ BitVec 64) in_x28)
(define-fun drdoom_leaf_11744 () (_ BitVec 64) in_x23)
(define-fun drdoom_leaf_14404 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_15067 () (_ BitVec 128) in_q12)
(define-fun drdoom_leaf_18896 () (_ BitVec 64) in_x26)
(define-fun drdoom_leaf_94816 () (_ BitVec 128) in_q11)
(define-fun drdoom_leaf_22315 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_94816))
(define-fun drdoom_leaf_29073 () (_ BitVec 64) in_x25)
(define-fun drdoom_leaf_38188 () (_ BitVec 64) in_x20)
(define-fun drdoom_leaf_94870 () (_ BitVec 64) in_x0)
(define-fun drdoom_leaf_131181 () (_ BitVec 1) ((_ extract 26 26) drdoom_leaf_94870))
(define-fun drdoom_leaf_132625 () (_ BitVec 1) ((_ extract 12 12) drdoom_leaf_94870))
(define-fun drdoom_leaf_132626 () (_ BitVec 2) ((_ extract 14 13) drdoom_leaf_94870))
(define-fun drdoom_leaf_132633 () (_ BitVec 1) ((_ extract 15 15) drdoom_leaf_94870))
(define-fun drdoom_leaf_132647 () (_ BitVec 6) ((_ extract 21 16) drdoom_leaf_94870))
(define-fun drdoom_leaf_132658 () (_ BitVec 4) ((_ extract 25 22) drdoom_leaf_94870))
(define-fun drdoom_leaf_131185 () (_ BitVec 1) ((_ extract 10 10) drdoom_leaf_94870))
(define-fun drdoom_leaf_132646 () (_ BitVec 1) ((_ extract 11 11) drdoom_leaf_94870))
(define-fun drdoom_leaf_132618 () (_ BitVec 1) ((_ extract 9 9) drdoom_leaf_94870))
(define-fun drdoom_leaf_132620 () (_ BitVec 1) ((_ extract 8 8) drdoom_leaf_94870))
(define-fun drdoom_leaf_132619 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_94870))
(define-fun drdoom_leaf_132649 () (_ BitVec 3) ((_ extract 6 4) drdoom_leaf_94870))
(define-fun drdoom_leaf_130834 () (_ BitVec 1) ((_ extract 3 3) drdoom_leaf_94870))
(define-fun drdoom_leaf_132604 () (_ BitVec 3) ((_ extract 2 0) drdoom_leaf_94870))
(define-fun drdoom_leaf_132598 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_94870))
(define-fun drdoom_leaf_132622 () (_ BitVec 4) ((_ extract 30 27) drdoom_leaf_94870))
(define-fun drdoom_leaf_132608 () (_ BitVec 2) ((_ extract 24 23) drdoom_leaf_94870))
(define-fun drdoom_leaf_132623 () (_ BitVec 1) ((_ extract 25 25) drdoom_leaf_94870))
(define-fun drdoom_leaf_132628 () (_ BitVec 1) ((_ extract 22 22) drdoom_leaf_94870))
(define-fun drdoom_leaf_131190 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_94870))
(define-fun drdoom_leaf_131072 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_94870))
(define-fun drdoom_leaf_132584 () (_ BitVec 3) ((_ extract 10 8) drdoom_leaf_94870))
(define-fun drdoom_leaf_132594 () (_ BitVec 1) ((_ extract 5 5) drdoom_leaf_94870))
(define-fun drdoom_leaf_131074 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_94870))
(define-fun drdoom_leaf_132609 () (_ BitVec 2) ((_ extract 3 2) drdoom_leaf_94870))
(define-fun drdoom_leaf_132611 () (_ BitVec 2) ((_ extract 1 0) drdoom_leaf_94870))
(define-fun drdoom_leaf_132680 () (_ BitVec 5) (let ((a!1 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) drdoom_leaf_131074))
                         (bvmul #b00100 ((_ zero_extend 3) drdoom_leaf_132609)))
                  (bvneg ((_ zero_extend 3) drdoom_leaf_132611)))))
  (bvadd a!1 #b10011)))
(define-fun drdoom_leaf_132570 () (_ BitVec 12) (let ((a!1 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) drdoom_leaf_131072))
                         (bvmul #x100 ((_ zero_extend 9) drdoom_leaf_132584)))
                  (bvmul #x020 ((_ zero_extend 11) drdoom_leaf_132594)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x800 ((_ zero_extend 11) drdoom_leaf_132646)))
                  ((_ zero_extend 7) drdoom_leaf_132680))))
  (bvadd a!2 #x8c0))))
(define-fun drdoom_leaf_132590 () (_ BitVec 2) ((_ extract 17 16) drdoom_leaf_94870))
(define-fun drdoom_leaf_132600 () (_ BitVec 3) ((_ extract 20 18) drdoom_leaf_94870))
(define-fun drdoom_leaf_132602 () (_ BitVec 4) ((_ extract 15 12) drdoom_leaf_94870))
(define-fun drdoom_leaf_132929 () (_ BitVec 22) (let ((a!1 (bvadd (bvadd (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) drdoom_leaf_131190))
                         ((_ zero_extend 10) drdoom_leaf_132570))
                  (bvmul #b1111110000000000000000
                         ((_ zero_extend 20) drdoom_leaf_132590)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) drdoom_leaf_132600)))
                  (bvmul #b0000000001000000000000
                         ((_ zero_extend 18) drdoom_leaf_132602)))))
  (bvadd a!2 #b1000110000000000000000))))
(define-fun drdoom_leaf_133028 () (_ BitVec 27) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_131181))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) drdoom_leaf_132608)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) drdoom_leaf_132623)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_132628)))
                  ((_ zero_extend 5) drdoom_leaf_132929))))
  (bvadd a!2 #b101100000000000000000000000))))
(define-fun drdoom_leaf_132964 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x80000000
                                ((_ zero_extend 31) drdoom_leaf_132598))
                         (bvmul #x08000000
                                ((_ zero_extend 28) drdoom_leaf_132622)))
                  ((_ zero_extend 5) drdoom_leaf_133028))))
  (bvadd a!1 #x80000000)))
(define-fun drdoom_leaf_132985 () (_ BitVec 36) (let ((a!1 (bvadd (bvadd (bvmul #x800000000
                                ((_ zero_extend 35) drdoom_leaf_130834))
                         (bvmul #x100000000
                                ((_ zero_extend 33) drdoom_leaf_132604)))
                  ((_ zero_extend 4) drdoom_leaf_132964))))
  (bvadd a!1 #x800000000)))
(define-fun drdoom_leaf_132792 () (_ BitVec 40) (let ((a!1 (bvadd (bvadd (bvmul #x8000000000
                                ((_ zero_extend 39) drdoom_leaf_132619))
                         (bvmul #x1000000000
                                ((_ zero_extend 37) drdoom_leaf_132649)))
                  ((_ zero_extend 4) drdoom_leaf_132985))))
  (bvadd a!1 #x8000000000)))
(define-fun drdoom_leaf_132735 () (_ BitVec 42) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_132618))
                         (bvmul #b010000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_132620)))
                  ((_ zero_extend 2) drdoom_leaf_132792))))
  (bvadd a!1 #b100000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_132790 () (_ BitVec 44) (let ((a!1 (bvadd (bvadd (bvmul #x40000000000
                                ((_ zero_extend 43) drdoom_leaf_131185))
                         (bvmul #x80000000000
                                ((_ zero_extend 43) drdoom_leaf_132646)))
                  ((_ zero_extend 2) drdoom_leaf_132735))))
  (bvadd a!1 #x80000000000)))
(define-fun drdoom_leaf_61540 () (_ BitVec 59) (let ((a!1 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_131181))
                         (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_132625)))
                  (bvmul #b11111111111111000000000000000000000000000000000000000000000
                         ((_ zero_extend 57) drdoom_leaf_132626)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b00000000000100000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_132633)))
                  (bvmul #b11111111111000000000000000000000000000000000000000000000000
                         ((_ zero_extend 53) drdoom_leaf_132647)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 55) drdoom_leaf_132658)))
                  ((_ zero_extend 15) drdoom_leaf_132790))))
  (bvadd a!3 #b10000111111011000000000000000000000000000000000000000000000)))))
(define-fun drdoom_leaf_132636 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_94870))
(define-fun drdoom_leaf_132662 () (_ BitVec 2) ((_ extract 28 27) drdoom_leaf_94870))
(define-fun drdoom_leaf_61520 () (_ BitVec 62) (let ((a!1 (bvadd (bvadd ((_ zero_extend 3) drdoom_leaf_61540)
                         (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 61) drdoom_leaf_132636)))
                  (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 60) drdoom_leaf_132662)))))
  (bvadd a!1 #b10000000000000000000000000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_61978 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_94870))
(define-fun drdoom_leaf_61453 () (_ BitVec 32) ((_ extract 63 32)
  (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) drdoom_leaf_61520))
         (bvmul #x4000000000000000 ((_ zero_extend 62) drdoom_leaf_61978)))))
(define-fun drdoom_leaf_61435 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x80000000
                                ((_ zero_extend 31) drdoom_leaf_132598))
                         (bvmul #xa8000000
                                ((_ zero_extend 28) drdoom_leaf_132622)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) drdoom_leaf_133028)))))
  (bvxor drdoom_leaf_61453 (bvadd a!1 #x80000000))))
(define-fun drdoom_leaf_62022 () (_ BitVec 64) in_x1)
(define-fun drdoom_leaf_62027 () (_ BitVec 64) in_sp)
(define-fun drdoom_leaf_63139 () (_ BitVec 8) (let ((a!1 (= drdoom_leaf_62022
              (bvadd ((_ zero_extend 32) drdoom_leaf_61435)
                     (bvmul #x0000000100000000
                            ((_ zero_extend 32) drdoom_leaf_61453))))))
  (ite a!1 #x01 #x00)))
(define-fun drdoom_leaf_63147 () (_ BitVec 64) in_x19)
(define-fun drdoom_leaf_63166 () (_ BitVec 128) in_q15)
(define-fun drdoom_leaf_63169 () (_ BitVec 128) in_q13)
(define-fun drdoom_leaf_63173 () (_ BitVec 128) in_q14)
(define-fun drdoom_leaf_63247 () (_ BitVec 64) in_x24)
(define-fun drdoom_leaf_63248 () (_ BitVec 64) in_x30)
(define-fun drdoom_leaf_63256 () (_ BitVec 64) in_x29)
(define-fun drdoom_leaf_63261 () (_ BitVec 64) (bvand drdoom_leaf_62027 #x000000000000000f))
(define-fun drdoom_leaf_94817 () (_ BitVec 128) in_q10)
(define-fun drdoom_leaf_94421 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_94817))
(define-fun drdoom_leaf_94468 () (_ BitVec 64) in_x22)
(define-fun drdoom_leaf_94818 () (_ BitVec 128) in_q9)
(define-fun drdoom_leaf_95187 () (_ BitVec 128) in_q8)
(define-fun drdoom_leaf_95261 () (_ BitVec 64) in_x27)
(define-fun drdoom_leaf_132819 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_63173))
(define-fun drdoom_leaf_132868 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95187))
(define-fun drdoom_leaf_132919 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_15067))
(define-fun drdoom_leaf_132921 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_63169))
(define-fun drdoom_leaf_132990 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_63166))
(define-fun drdoom_leaf_133019 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_94818))
(define-fun drdoom_leaf_133103 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_133054 () (_ BitVec 8) (select mem0 drdoom_leaf_133103))
(define-fun drdoom_leaf_133165 () (_ BitVec 64) (bvand drdoom_leaf_14404 #x0000000000000003))
; instance: mask of leaf 63139
(assert (let ((leaf_0 drdoom_leaf_61453) (leaf_1 drdoom_leaf_61435) (leaf_2 drdoom_leaf_62022)) (let ((a!1 (= leaf_2
              (bvadd ((_ zero_extend 32) leaf_1)
                     (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
  (= (bvand (ite a!1 #x01 #x00) #xfe) #x00))))
; instance: mask of leaf 63261
(assert (let ((leaf_0 drdoom_leaf_62027)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 133165
(assert (let ((leaf_0 drdoom_leaf_14404)) (= (bvand (bvand leaf_0 #x0000000000000003) #xfffffffffffffffc)
   #x0000000000000000)))
; instance: node 16750 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14404)) (= (bvadd #x0000000000110000 leaf_0) (bvadd leaf_0 #x0000000000110000))))
; instance: node 23997 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_62027)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 63145 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14404)) (= (bvadd (bvadd leaf_0 #x0000000000110000) #x0000000000000040)
   (bvadd leaf_0 #x0000000000110040))))
; instance: node 130832 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132590)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 131063 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132647)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b111111))))
; instance: node 131064 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132626)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 132592 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_131072)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 132597 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_131190)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132601 (concat)
(assert (let ((leaf_0 drdoom_leaf_61978) (leaf_1 drdoom_leaf_132636) (leaf_2 drdoom_leaf_132662) (leaf_3 drdoom_leaf_131181) (leaf_4 drdoom_leaf_132658) (leaf_5 drdoom_leaf_132647) (leaf_6 drdoom_leaf_132633) (leaf_7 drdoom_leaf_132626) (leaf_8 drdoom_leaf_132625) (leaf_9 drdoom_leaf_132646) (leaf_10 drdoom_leaf_131185) (leaf_11 drdoom_leaf_132618) (leaf_12 drdoom_leaf_132620) (leaf_13 drdoom_leaf_132619) (leaf_14 drdoom_leaf_132649) (leaf_15 drdoom_leaf_130834) (leaf_16 drdoom_leaf_132604) (leaf_17 drdoom_leaf_132598) (leaf_18 drdoom_leaf_132622) (leaf_19 drdoom_leaf_132623) (leaf_20 drdoom_leaf_132608) (leaf_21 drdoom_leaf_132628) (leaf_22 drdoom_leaf_131190) (leaf_23 drdoom_leaf_132600) (leaf_24 drdoom_leaf_132590) (leaf_25 drdoom_leaf_132602) (leaf_26 drdoom_leaf_132584) (leaf_27 drdoom_leaf_131072) (leaf_28 drdoom_leaf_132594) (leaf_29 drdoom_leaf_131074) (leaf_30 drdoom_leaf_132609) (leaf_31 drdoom_leaf_132611)) (let ((a!1 (bvadd (bvadd (bvmul #b10000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) leaf_3))
                         (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                ((_ zero_extend 58) leaf_8)))
                  (bvmul #b11111111111111000000000000000000000000000000000000000000000
                         ((_ zero_extend 57) leaf_7))))
      (a!3 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_3))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_20)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_19))))
      (a!4 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_27))
                         (bvmul #x100 ((_ zero_extend 9) leaf_26)))
                  (bvmul #x020 ((_ zero_extend 11) leaf_28))))
      (a!5 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) leaf_29))
                         (bvmul #b00100 ((_ zero_extend 3) leaf_30)))
                  (bvneg ((_ zero_extend 3) leaf_31)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b00000000000100000000000000000000000000000000000000000000000
                                ((_ zero_extend 58) leaf_6)))
                  (bvmul #b11111111111000000000000000000000000000000000000000000000000
                         ((_ zero_extend 53) leaf_5))))
      (a!6 (bvadd (bvadd a!4 (bvmul #x800 ((_ zero_extend 11) leaf_9)))
                  ((_ zero_extend 7) (bvadd a!5 #b10011)))))
(let ((a!7 (bvadd (bvadd (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_22))
                         ((_ zero_extend 10) (bvadd a!6 #x8c0)))
                  (bvmul #b1111110000000000000000 ((_ zero_extend 20) leaf_24)))))
(let ((a!8 (bvadd (bvadd a!7
                         (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) leaf_23)))
                  (bvmul #b0000000001000000000000 ((_ zero_extend 18) leaf_25)))))
(let ((a!9 (bvadd (bvadd a!3
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_21)))
                  ((_ zero_extend 5) (bvadd a!8 #b1000110000000000000000)))))
(let ((a!10 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_17))
                          (bvmul #x08000000 ((_ zero_extend 28) leaf_18)))
                   ((_ zero_extend 5) (bvadd a!9 #b101100000000000000000000000)))))
(let ((a!11 (bvadd (bvadd (bvmul #x800000000 ((_ zero_extend 35) leaf_15))
                          (bvmul #x100000000 ((_ zero_extend 33) leaf_16)))
                   ((_ zero_extend 4) (bvadd a!10 #x80000000)))))
(let ((a!12 (bvadd (bvadd (bvmul #x8000000000 ((_ zero_extend 39) leaf_13))
                          (bvmul #x1000000000 ((_ zero_extend 37) leaf_14)))
                   ((_ zero_extend 4) (bvadd a!11 #x800000000)))))
(let ((a!13 (bvadd (bvadd (bvmul #b100000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_11))
                          (bvmul #b010000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_12)))
                   ((_ zero_extend 2) (bvadd a!12 #x8000000000)))))
(let ((a!14 (bvadd (bvadd (bvmul #x40000000000 ((_ zero_extend 43) leaf_10))
                          (bvmul #x80000000000 ((_ zero_extend 43) leaf_9)))
                   ((_ zero_extend 2)
                     (bvadd a!13 #b100000000000000000000000000000000000000000)))))
(let ((a!15 (bvadd (bvadd a!2
                          (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 55) leaf_4)))
                   ((_ zero_extend 15) (bvadd a!14 #x80000000000)))))
(let ((a!16 (bvadd (bvadd ((_ zero_extend 3)
                            (bvadd a!15
                                   #b10000111111011000000000000000000000000000000000000000000000))
                          (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 61) leaf_1)))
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
     (bvadd ((_ zero_extend 2)
              (bvadd a!16
                     #b10000000000000000000000000000000000000000000000000000000000000))
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_0))))))))))))))))))
; instance: node 132607 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132598)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132610 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_131074)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132614 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132611)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 132615 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_130834)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132616 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132608)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 132617 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_61520) (leaf_1 drdoom_leaf_61978)) (let ((a!1 (bvmul #x9e3779b97f4a7c15
                  (bvadd ((_ zero_extend 2) leaf_0)
                         (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1))))))
  (= a!1
     (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) leaf_0))
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1)))))))
; instance: node 132621 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132619)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132634 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132646)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132638 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132636)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132639 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_131181)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 132648 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_132618)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: rule 0 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_63139) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_63139))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 132695 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_63139)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 132695 (concat, rule 0) link 1
(assert (let ((leaf_0 drdoom_leaf_63139)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 132695 (concat, rule 0) bound 1
(assert (let ((leaf_0 drdoom_leaf_63139)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 132695 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_63139)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 132856 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_133028) (leaf_1 drdoom_leaf_132622) (leaf_2 drdoom_leaf_132598)) (let ((a!1 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_2))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  ((_ zero_extend 5) leaf_0)))
      (a!2 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_2))
                         (bvmul #xa8000000 ((_ zero_extend 28) leaf_1)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) leaf_0)))))
  (= (bvmul #x7f4a7c15 (bvadd a!1 #x80000000)) (bvadd a!2 #x80000000)))))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_61453) (x1 drdoom_leaf_61435) (y0 ((_ zero_extend 32) drdoom_leaf_61453)) (y1 ((_ zero_extend 32) drdoom_leaf_61435))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 132865 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_61453)) (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
; instance: node 132865 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_61435)) (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
; instance: node 132865 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_61435)) (bvult ((_ zero_extend 32) leaf_1) #x0000000100000000)))
; instance: node 132865 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_61453) (leaf_1 drdoom_leaf_61435)) (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) #x0000000100000000)
          ((_ zero_extend 32) leaf_1))
   (bvadd ((_ zero_extend 32) leaf_1)
          (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
; instance: node 133029 (concat)
(assert (let ((leaf_0 drdoom_leaf_132598) (leaf_1 drdoom_leaf_132622) (leaf_2 drdoom_leaf_131181) (leaf_3 drdoom_leaf_132623) (leaf_4 drdoom_leaf_132608) (leaf_5 drdoom_leaf_132628) (leaf_6 drdoom_leaf_131190) (leaf_7 drdoom_leaf_132600) (leaf_8 drdoom_leaf_132590) (leaf_9 drdoom_leaf_132602) (leaf_10 drdoom_leaf_132646) (leaf_11 drdoom_leaf_132584) (leaf_12 drdoom_leaf_131072) (leaf_13 drdoom_leaf_132594) (leaf_14 drdoom_leaf_131074) (leaf_15 drdoom_leaf_132609) (leaf_16 drdoom_leaf_132611)) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_2))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_4)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_3))))
      (a!2 (bvadd (bvadd (bvmul #xfc0 ((_ zero_extend 10) leaf_12))
                         (bvmul #x100 ((_ zero_extend 9) leaf_11)))
                  (bvmul #x020 ((_ zero_extend 11) leaf_13))))
      (a!3 (bvadd (bvadd (bvmul #b10000 ((_ zero_extend 4) leaf_14))
                         (bvmul #b00100 ((_ zero_extend 3) leaf_15)))
                  (bvneg ((_ zero_extend 3) leaf_16)))))
(let ((a!4 (bvadd (bvadd a!2 (bvmul #x800 ((_ zero_extend 11) leaf_10)))
                  ((_ zero_extend 7) (bvadd a!3 #b10011)))))
(let ((a!5 (bvadd (bvadd (bvmul #b1000000000000000000000
                                ((_ zero_extend 21) leaf_6))
                         ((_ zero_extend 10) (bvadd a!4 #x8c0)))
                  (bvmul #b1111110000000000000000 ((_ zero_extend 20) leaf_8)))))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) leaf_7)))
                  (bvmul #b0000000001000000000000 ((_ zero_extend 18) leaf_9)))))
(let ((a!7 (bvadd (bvadd a!1
                         (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_5)))
                  ((_ zero_extend 5) (bvadd a!6 #b1000110000000000000000)))))
(let ((a!8 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_0))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  ((_ zero_extend 5) (bvadd a!7 #b101100000000000000000000000)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (bvadd leaf_0
            #b1) leaf_1) (bvadd leaf_2 #b1)) leaf_3) (bvadd (bvneg leaf_4) #b11)) leaf_5) (bvadd leaf_6
            #b1)) leaf_7) (bvadd (bvneg leaf_8) #b11)) leaf_9) (bvadd leaf_10
            #b1)) leaf_11) (bvadd (bvneg leaf_12) #b11)) leaf_13) (bvadd leaf_14
            #b1)) leaf_15) (bvadd (bvneg leaf_16) #b11))
     (bvadd a!8 #x80000000))))))))))
; instance: node 133048 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133054)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133062 (distinct)
(assert (let ((leaf_0 drdoom_leaf_132921)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133068 (distinct)
(assert (let ((leaf_0 drdoom_leaf_132919)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133069 (distinct)
(assert (let ((leaf_0 drdoom_leaf_132868)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133070 (distinct)
(assert (let ((leaf_0 drdoom_leaf_132819)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133071 (distinct)
(assert (let ((leaf_0 drdoom_leaf_132990)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133075 (distinct)
(assert (let ((leaf_0 drdoom_leaf_62027)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133076 (distinct)
(assert (let ((leaf_0 drdoom_leaf_29073)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133078 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133019)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133079 (distinct)
(assert (let ((leaf_0 drdoom_leaf_94421)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133082 (distinct)
(assert (let ((leaf_0 drdoom_leaf_63247)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133084 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18896)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133085 (distinct)
(assert (let ((leaf_0 drdoom_leaf_95261)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133086 (distinct)
(assert (let ((leaf_0 drdoom_leaf_8174)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133089 (distinct)
(assert (let ((leaf_0 drdoom_leaf_63147)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133091 (distinct)
(assert (let ((leaf_0 drdoom_leaf_38188)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133092 (distinct)
(assert (let ((leaf_0 drdoom_leaf_7735)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133093 (distinct)
(assert (let ((leaf_0 drdoom_leaf_94468)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133100 (distinct)
(assert (let ((leaf_0 drdoom_leaf_63248)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133133 (distinct)
(assert (let ((leaf_0 drdoom_leaf_22315)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133139 (distinct)
(assert (let ((leaf_0 drdoom_leaf_63256)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133145 (distinct)
(assert (let ((leaf_0 drdoom_leaf_11744)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133151 (distinct)
(assert (let ((leaf_0 drdoom_leaf_63139)) (let ((a!1 (not (= (distinct ((_ zero_extend 56) leaf_0)
                             ((_ zero_extend 56) leaf_0))
                   false))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
