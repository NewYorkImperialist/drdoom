; drdoom normalisation link for the certificate of original check_token vs recovered check_token (aarch64)
; 58 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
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
(define-fun drdoom_leaf_11733 () (_ BitVec 128) in_q14)
(define-fun drdoom_leaf_28778 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_11733))
(define-fun drdoom_leaf_50229 () (_ BitVec 64) in_x1)
(define-fun drdoom_leaf_157042 () (_ BitVec 64) in_x0)
(define-fun drdoom_leaf_154946 () (_ BitVec 4) ((_ extract 25 22) drdoom_leaf_157042))
(define-fun drdoom_leaf_156515 () (_ BitVec 2) ((_ extract 14 13) drdoom_leaf_157042))
(define-fun drdoom_leaf_156516 () (_ BitVec 1) ((_ extract 15 15) drdoom_leaf_157042))
(define-fun drdoom_leaf_156527 () (_ BitVec 6) ((_ extract 21 16) drdoom_leaf_157042))
(define-fun drdoom_leaf_156530 () (_ BitVec 1) ((_ extract 26 26) drdoom_leaf_157042))
(define-fun drdoom_leaf_156546 () (_ BitVec 1) ((_ extract 12 12) drdoom_leaf_157042))
(define-fun drdoom_leaf_156518 () (_ BitVec 1) ((_ extract 11 11) drdoom_leaf_157042))
(define-fun drdoom_leaf_156534 () (_ BitVec 1) ((_ extract 10 10) drdoom_leaf_157042))
(define-fun drdoom_leaf_154956 () (_ BitVec 1) ((_ extract 9 9) drdoom_leaf_157042))
(define-fun drdoom_leaf_156512 () (_ BitVec 1) ((_ extract 8 8) drdoom_leaf_157042))
(define-fun drdoom_leaf_156503 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_157042))
(define-fun drdoom_leaf_156540 () (_ BitVec 3) ((_ extract 6 4) drdoom_leaf_157042))
(define-fun drdoom_leaf_154776 () (_ BitVec 3) ((_ extract 2 0) drdoom_leaf_157042))
(define-fun drdoom_leaf_156520 () (_ BitVec 1) ((_ extract 3 3) drdoom_leaf_157042))
(define-fun drdoom_leaf_156498 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_157042))
(define-fun drdoom_leaf_156499 () (_ BitVec 4) ((_ extract 30 27) drdoom_leaf_157042))
(define-fun drdoom_leaf_156491 () (_ BitVec 1) ((_ extract 22 22) drdoom_leaf_157042))
(define-fun drdoom_leaf_156492 () (_ BitVec 2) ((_ extract 24 23) drdoom_leaf_157042))
(define-fun drdoom_leaf_156514 () (_ BitVec 1) ((_ extract 25 25) drdoom_leaf_157042))
(define-fun drdoom_leaf_154965 () (_ BitVec 3) ((_ extract 20 18) drdoom_leaf_157042))
(define-fun drdoom_leaf_156473 () (_ BitVec 4) ((_ extract 15 12) drdoom_leaf_157042))
(define-fun drdoom_leaf_156488 () (_ BitVec 1) ((_ extract 21 21) drdoom_leaf_157042))
(define-fun drdoom_leaf_156501 () (_ BitVec 2) ((_ extract 17 16) drdoom_leaf_157042))
(define-fun drdoom_leaf_154774 () (_ BitVec 3) ((_ extract 10 8) drdoom_leaf_157042))
(define-fun drdoom_leaf_154971 () (_ BitVec 1) ((_ extract 5 5) drdoom_leaf_157042))
(define-fun drdoom_leaf_156474 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_157042))
(define-fun drdoom_leaf_154975 () (_ BitVec 2) ((_ extract 3 2) drdoom_leaf_157042))
(define-fun drdoom_leaf_156466 () (_ BitVec 2) ((_ extract 1 0) drdoom_leaf_157042))
(define-fun drdoom_leaf_156483 () (_ BitVec 1) ((_ extract 4 4) drdoom_leaf_157042))
(define-fun drdoom_leaf_156769 () (_ BitVec 5) (let ((a!1 (bvadd (bvadd (bvmul #b00100 ((_ zero_extend 3) drdoom_leaf_154975))
                         (bvneg ((_ zero_extend 3) drdoom_leaf_156466)))
                  (bvmul #b10000 ((_ zero_extend 4) drdoom_leaf_156483)))))
  (bvadd a!1 #b10011)))
(define-fun drdoom_leaf_156780 () (_ BitVec 12) (let ((a!1 (bvadd (bvadd (bvmul #x100 ((_ zero_extend 9) drdoom_leaf_154774))
                         (bvmul #x020 ((_ zero_extend 11) drdoom_leaf_154971)))
                  (bvmul #xfc0 ((_ zero_extend 10) drdoom_leaf_156474)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x800 ((_ zero_extend 11) drdoom_leaf_156518)))
                  ((_ zero_extend 7) drdoom_leaf_156769))))
  (bvadd a!2 #x8c0))))
(define-fun drdoom_leaf_156822 () (_ BitVec 22) (let ((a!1 (bvadd (bvadd (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) drdoom_leaf_154965))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) drdoom_leaf_156473)))
                  (bvmul #b1000000000000000000000
                         ((_ zero_extend 21) drdoom_leaf_156488)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) drdoom_leaf_156501)))
                  ((_ zero_extend 10) drdoom_leaf_156780))))
  (bvadd a!2 #b1000110000000000000000))))
(define-fun drdoom_leaf_156810 () (_ BitVec 27) (let ((a!1 (bvadd (bvadd (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_156491))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) drdoom_leaf_156492)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) drdoom_leaf_156514)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) drdoom_leaf_156530)))
                  ((_ zero_extend 5) drdoom_leaf_156822))))
  (bvadd a!2 #b101100000000000000000000000))))
(define-fun drdoom_leaf_156792 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x80000000
                                ((_ zero_extend 31) drdoom_leaf_156498))
                         (bvmul #x08000000
                                ((_ zero_extend 28) drdoom_leaf_156499)))
                  ((_ zero_extend 5) drdoom_leaf_156810))))
  (bvadd a!1 #x80000000)))
(define-fun drdoom_leaf_156901 () (_ BitVec 36) (let ((a!1 (bvadd (bvadd (bvmul #x100000000
                                ((_ zero_extend 33) drdoom_leaf_154776))
                         (bvmul #x800000000
                                ((_ zero_extend 35) drdoom_leaf_156520)))
                  ((_ zero_extend 4) drdoom_leaf_156792))))
  (bvadd a!1 #x800000000)))
(define-fun drdoom_leaf_156760 () (_ BitVec 40) (let ((a!1 (bvadd (bvadd (bvmul #x8000000000
                                ((_ zero_extend 39) drdoom_leaf_156503))
                         (bvmul #x1000000000
                                ((_ zero_extend 37) drdoom_leaf_156540)))
                  ((_ zero_extend 4) drdoom_leaf_156901))))
  (bvadd a!1 #x8000000000)))
(define-fun drdoom_leaf_156667 () (_ BitVec 42) (let ((a!1 (bvadd (bvadd (bvmul #b100000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_154956))
                         (bvmul #b010000000000000000000000000000000000000000
                                ((_ zero_extend 41) drdoom_leaf_156512)))
                  ((_ zero_extend 2) drdoom_leaf_156760))))
  (bvadd a!1 #b100000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_156656 () (_ BitVec 44) (let ((a!1 (bvadd (bvadd (bvmul #x80000000000
                                ((_ zero_extend 43) drdoom_leaf_156518))
                         (bvmul #x40000000000
                                ((_ zero_extend 43) drdoom_leaf_156534)))
                  ((_ zero_extend 2) drdoom_leaf_156667))))
  (bvadd a!1 #x80000000000)))
(define-fun drdoom_leaf_38551 () (_ BitVec 59) (let ((a!1 (bvadd (bvadd (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 55) drdoom_leaf_154946))
                         (bvmul #b11111111111111000000000000000000000000000000000000000000000
                                ((_ zero_extend 57) drdoom_leaf_156515)))
                  (bvmul #b00000000000100000000000000000000000000000000000000000000000
                         ((_ zero_extend 58) drdoom_leaf_156516)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b11111111111000000000000000000000000000000000000000000000000
                                ((_ zero_extend 53) drdoom_leaf_156527)))
                  (bvmul #b10000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 58) drdoom_leaf_156530)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                ((_ zero_extend 58) drdoom_leaf_156546)))
                  ((_ zero_extend 15) drdoom_leaf_156656))))
  (bvadd a!3 #b10000111111011000000000000000000000000000000000000000000000)))))
(define-fun drdoom_leaf_156522 () (_ BitVec 2) ((_ extract 28 27) drdoom_leaf_157042))
(define-fun drdoom_leaf_156523 () (_ BitVec 1) ((_ extract 29 29) drdoom_leaf_157042))
(define-fun drdoom_leaf_35832 () (_ BitVec 62) (let ((a!1 (bvadd (bvadd ((_ zero_extend 3) drdoom_leaf_38551)
                         (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 60) drdoom_leaf_156522)))
                  (bvmul #b10000000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 61) drdoom_leaf_156523)))))
  (bvadd a!1 #b10000000000000000000000000000000000000000000000000000000000000)))
(define-fun drdoom_leaf_156601 () (_ BitVec 2) ((_ extract 31 30) drdoom_leaf_157042))
(define-fun drdoom_leaf_38358 () (_ BitVec 32) ((_ extract 63 32)
  (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) drdoom_leaf_35832))
         (bvmul #x4000000000000000 ((_ zero_extend 62) drdoom_leaf_156601)))))
(define-fun drdoom_leaf_38348 () (_ BitVec 32) (let ((a!1 (bvadd (bvadd (bvmul #x80000000
                                ((_ zero_extend 31) drdoom_leaf_156498))
                         (bvmul #xa8000000
                                ((_ zero_extend 28) drdoom_leaf_156499)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) drdoom_leaf_156810)))))
  (bvxor drdoom_leaf_38358 (bvadd a!1 #x80000000))))
(define-fun drdoom_leaf_35626 () (_ BitVec 8) (let ((a!1 (= drdoom_leaf_50229
              (bvadd ((_ zero_extend 32) drdoom_leaf_38348)
                     (bvmul #x0000000100000000
                            ((_ zero_extend 32) drdoom_leaf_38358))))))
  (ite a!1 #x01 #x00)))
(define-fun drdoom_leaf_38549 () (_ BitVec 64) in_x27)
(define-fun drdoom_leaf_39489 () (_ BitVec 64) in_x30)
(define-fun drdoom_leaf_47137 () (_ BitVec 64) in_x20)
(define-fun drdoom_leaf_47155 () (_ BitVec 64) in_x21)
(define-fun drdoom_leaf_157091 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_47318 () (_ BitVec 64) (bvand drdoom_leaf_157091 #x0000000000000003))
(define-fun drdoom_leaf_95600 () (_ BitVec 128) in_q8)
(define-fun drdoom_leaf_47324 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95600))
(define-fun drdoom_leaf_47327 () (_ BitVec 64) in_x28)
(define-fun drdoom_leaf_47343 () (_ BitVec 64) in_x22)
(define-fun drdoom_leaf_50003 () (_ BitVec 64) in_x26)
(define-fun drdoom_leaf_50006 () (_ BitVec 64) in_x25)
(define-fun drdoom_leaf_50034 () (_ BitVec 64) in_sp)
(define-fun drdoom_leaf_96186 () (_ BitVec 128) in_q10)
(define-fun drdoom_leaf_50036 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_96186))
(define-fun drdoom_leaf_95991 () (_ BitVec 128) in_q11)
(define-fun drdoom_leaf_50042 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95991))
(define-fun drdoom_leaf_95989 () (_ BitVec 128) in_q13)
(define-fun drdoom_leaf_50079 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95989))
(define-fun drdoom_leaf_95990 () (_ BitVec 128) in_q12)
(define-fun drdoom_leaf_50080 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95990))
(define-fun drdoom_leaf_157079 () (_ BitVec 128) in_q15)
(define-fun drdoom_leaf_50169 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_157079))
(define-fun drdoom_leaf_50194 () (_ BitVec 64) in_x23)
(define-fun drdoom_leaf_95687 () (_ BitVec 64) in_x19)
(define-fun drdoom_leaf_95992 () (_ BitVec 128) in_q9)
(define-fun drdoom_leaf_96020 () (_ BitVec 64) in_x24)
(define-fun drdoom_leaf_96038 () (_ BitVec 64) in_x29)
(define-fun drdoom_leaf_156451 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_95992))
(define-fun drdoom_leaf_156732 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_156909 () (_ BitVec 8) (select mem0 drdoom_leaf_156732))
(define-fun drdoom_leaf_156986 () (_ BitVec 64) (bvand drdoom_leaf_50034 #x000000000000000f))
; instance: mask of leaf 35626
(assert (let ((leaf_0 drdoom_leaf_38358) (leaf_1 drdoom_leaf_38348) (leaf_2 drdoom_leaf_50229)) (let ((a!1 (= leaf_2
              (bvadd ((_ zero_extend 32) leaf_1)
                     (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
  (= (bvand (ite a!1 #x01 #x00) #xfe) #x00))))
; instance: mask of leaf 47318
(assert (let ((leaf_0 drdoom_leaf_157091)) (= (bvand (bvand leaf_0 #x0000000000000003) #xfffffffffffffffc)
   #x0000000000000000)))
; instance: mask of leaf 156986
(assert (let ((leaf_0 drdoom_leaf_50034)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: node 20091 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50194)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 47130 (distinct)
(assert (let ((leaf_0 drdoom_leaf_47343)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 47142 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_50034)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 47143 (distinct)
(assert (let ((leaf_0 drdoom_leaf_96020)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 47145 (distinct)
(assert (let ((leaf_0 drdoom_leaf_47155)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 47156 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_157091)) (= (bvadd #x0000000000110000 leaf_0) (bvadd leaf_0 #x0000000000110000))))
; instance: node 47159 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_157091)) (= (bvadd (bvadd leaf_0 #x0000000000110000) #x0000000000000040)
   (bvadd leaf_0 #x0000000000110040))))
; instance: rule 0 (concat)
(assert (let ((x0 #x00000000000000) (x1 drdoom_leaf_35626) (y0 #x0000000000000000) (y1 ((_ zero_extend 56) drdoom_leaf_35626))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000000000100) y1)))))
  (not (and (= x0 ((_ extract 55 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0000000000000100)
            a!1)))))
; instance: node 47344 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_35626)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x00000000000000 ((_ extract 55 0) #x0000000000000000))))))
  (not a!1))))
; instance: node 47344 (concat, rule 0) link 1
(assert (let ((leaf_0 drdoom_leaf_35626)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 47344 (concat, rule 0) bound 1
(assert (let ((leaf_0 drdoom_leaf_35626)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 56) leaf_0) #x0000000000000100)))))
  (not a!1))))
; instance: node 47344 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_35626)) (let ((a!1 (not (= (bvadd (bvmul #x0000000000000000 #x0000000000000100)
                          ((_ zero_extend 56) leaf_0))
                   ((_ zero_extend 56) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 47359 (distinct)
(assert (let ((leaf_0 drdoom_leaf_35626)) (let ((a!1 (not (= (distinct ((_ zero_extend 56) leaf_0)
                             ((_ zero_extend 56) leaf_0))
                   false))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 50217 (distinct)
(assert (let ((leaf_0 drdoom_leaf_95687)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 50242 (distinct)
(assert (let ((leaf_0 drdoom_leaf_39489)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 95628 (distinct)
(assert (let ((leaf_0 drdoom_leaf_47324)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 154944 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156523)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 154960 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156503)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 154961 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156492)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_38358) (x1 drdoom_leaf_38348) (y0 ((_ zero_extend 32) drdoom_leaf_38358)) (y1 ((_ zero_extend 32) drdoom_leaf_38348))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0000000100000000) y1)))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 31 0) y1))
            (bvult y1 #x0000000100000000)
            a!1)))))
; instance: node 156446 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_38358)) (= leaf_0 ((_ extract 31 0) ((_ zero_extend 32) leaf_0)))))
; instance: node 156446 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_38348)) (= leaf_1 ((_ extract 31 0) ((_ zero_extend 32) leaf_1)))))
; instance: node 156446 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_38348)) (bvult ((_ zero_extend 32) leaf_1) #x0000000100000000)))
; instance: node 156446 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_38358) (leaf_1 drdoom_leaf_38348)) (= (bvadd (bvmul ((_ zero_extend 32) leaf_0) #x0000000100000000)
          ((_ zero_extend 32) leaf_1))
   (bvadd ((_ zero_extend 32) leaf_1)
          (bvmul #x0000000100000000 ((_ zero_extend 32) leaf_0))))))
; instance: node 156467 (concat)
(assert (let ((leaf_0 drdoom_leaf_156601) (leaf_1 drdoom_leaf_156523) (leaf_2 drdoom_leaf_156522) (leaf_3 drdoom_leaf_156530) (leaf_4 drdoom_leaf_154946) (leaf_5 drdoom_leaf_156527) (leaf_6 drdoom_leaf_156516) (leaf_7 drdoom_leaf_156515) (leaf_8 drdoom_leaf_156546) (leaf_9 drdoom_leaf_156518) (leaf_10 drdoom_leaf_156534) (leaf_11 drdoom_leaf_154956) (leaf_12 drdoom_leaf_156512) (leaf_13 drdoom_leaf_156503) (leaf_14 drdoom_leaf_156540) (leaf_15 drdoom_leaf_156520) (leaf_16 drdoom_leaf_154776) (leaf_17 drdoom_leaf_156498) (leaf_18 drdoom_leaf_156499) (leaf_19 drdoom_leaf_156514) (leaf_20 drdoom_leaf_156492) (leaf_21 drdoom_leaf_156491) (leaf_22 drdoom_leaf_156488) (leaf_23 drdoom_leaf_154965) (leaf_24 drdoom_leaf_156501) (leaf_25 drdoom_leaf_156473) (leaf_26 drdoom_leaf_154774) (leaf_27 drdoom_leaf_156474) (leaf_28 drdoom_leaf_154971) (leaf_29 drdoom_leaf_156483) (leaf_30 drdoom_leaf_154975) (leaf_31 drdoom_leaf_156466)) (let ((a!1 (bvadd (bvadd (bvmul #b00001000000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 55) leaf_4))
                         (bvmul #b11111111111111000000000000000000000000000000000000000000000
                                ((_ zero_extend 57) leaf_7)))
                  (bvmul #b00000000000100000000000000000000000000000000000000000000000
                         ((_ zero_extend 58) leaf_6))))
      (a!3 (bvadd (bvadd (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_21))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_20)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_19))))
      (a!4 (bvadd (bvadd (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) leaf_23))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_25)))
                  (bvmul #b1000000000000000000000 ((_ zero_extend 21) leaf_22))))
      (a!5 (bvadd (bvadd (bvmul #x100 ((_ zero_extend 9) leaf_26))
                         (bvmul #x020 ((_ zero_extend 11) leaf_28)))
                  (bvmul #xfc0 ((_ zero_extend 10) leaf_27))))
      (a!6 (bvadd (bvadd (bvmul #b00100 ((_ zero_extend 3) leaf_30))
                         (bvneg ((_ zero_extend 3) leaf_31)))
                  (bvmul #b10000 ((_ zero_extend 4) leaf_29)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #b11111111111000000000000000000000000000000000000000000000000
                                ((_ zero_extend 53) leaf_5)))
                  (bvmul #b10000000000000000000000000000000000000000000000000000000000
                         ((_ zero_extend 58) leaf_3))))
      (a!7 (bvadd (bvadd a!5 (bvmul #x800 ((_ zero_extend 11) leaf_9)))
                  ((_ zero_extend 7) (bvadd a!6 #b10011)))))
(let ((a!8 (bvadd (bvadd a!4
                         (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) leaf_24)))
                  ((_ zero_extend 10) (bvadd a!7 #x8c0)))))
(let ((a!9 (bvadd (bvadd a!3
                         (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_3)))
                  ((_ zero_extend 5) (bvadd a!8 #b1000110000000000000000)))))
(let ((a!10 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_17))
                          (bvmul #x08000000 ((_ zero_extend 28) leaf_18)))
                   ((_ zero_extend 5) (bvadd a!9 #b101100000000000000000000000)))))
(let ((a!11 (bvadd (bvadd (bvmul #x100000000 ((_ zero_extend 33) leaf_16))
                          (bvmul #x800000000 ((_ zero_extend 35) leaf_15)))
                   ((_ zero_extend 4) (bvadd a!10 #x80000000)))))
(let ((a!12 (bvadd (bvadd (bvmul #x8000000000 ((_ zero_extend 39) leaf_13))
                          (bvmul #x1000000000 ((_ zero_extend 37) leaf_14)))
                   ((_ zero_extend 4) (bvadd a!11 #x800000000)))))
(let ((a!13 (bvadd (bvadd (bvmul #b100000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_11))
                          (bvmul #b010000000000000000000000000000000000000000
                                 ((_ zero_extend 41) leaf_12)))
                   ((_ zero_extend 2) (bvadd a!12 #x8000000000)))))
(let ((a!14 (bvadd (bvadd (bvmul #x80000000000 ((_ zero_extend 43) leaf_9))
                          (bvmul #x40000000000 ((_ zero_extend 43) leaf_10)))
                   ((_ zero_extend 2)
                     (bvadd a!13 #b100000000000000000000000000000000000000000)))))
(let ((a!15 (bvadd (bvadd a!2
                          (bvmul #b00000000000000100000000000000000000000000000000000000000000
                                 ((_ zero_extend 58) leaf_8)))
                   ((_ zero_extend 15) (bvadd a!14 #x80000000000)))))
(let ((a!16 (bvadd (bvadd ((_ zero_extend 3)
                            (bvadd a!15
                                   #b10000111111011000000000000000000000000000000000000000000000))
                          (bvmul #b00100000000000000000000000000000000000000000000000000000000000
                                 ((_ zero_extend 60) leaf_2)))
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
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_0)))))))))))))))))
; instance: node 156468 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156483)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156484 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156466)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 156485 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_35832) (leaf_1 drdoom_leaf_156601)) (let ((a!1 (bvmul #x9e3779b97f4a7c15
                  (bvadd ((_ zero_extend 2) leaf_0)
                         (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1))))))
  (= a!1
     (bvadd (bvmul #x9e3779b97f4a7c15 ((_ zero_extend 2) leaf_0))
            (bvmul #x4000000000000000 ((_ zero_extend 62) leaf_1)))))))
; instance: node 156490 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156474)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 156497 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156520)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156500 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156498)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156502 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156501)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 156506 (distinct)
(assert (let ((leaf_0 drdoom_leaf_47137)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156508 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156488)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156509 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156518)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156510 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_154956)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156517 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156515)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b11))))
; instance: node 156526 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156530)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 156531 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_156527)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b111111))))
; instance: node 156866 (concat)
(assert (let ((leaf_0 drdoom_leaf_156498) (leaf_1 drdoom_leaf_156499) (leaf_2 drdoom_leaf_156530) (leaf_3 drdoom_leaf_156514) (leaf_4 drdoom_leaf_156492) (leaf_5 drdoom_leaf_156491) (leaf_6 drdoom_leaf_156488) (leaf_7 drdoom_leaf_154965) (leaf_8 drdoom_leaf_156501) (leaf_9 drdoom_leaf_156473) (leaf_10 drdoom_leaf_156518) (leaf_11 drdoom_leaf_154774) (leaf_12 drdoom_leaf_156474) (leaf_13 drdoom_leaf_154971) (leaf_14 drdoom_leaf_156483) (leaf_15 drdoom_leaf_154975) (leaf_16 drdoom_leaf_156466)) (let ((a!1 (bvadd (bvadd (bvmul #b000010000000000000000000000
                                ((_ zero_extend 26) leaf_5))
                         (bvmul #b111100000000000000000000000
                                ((_ zero_extend 25) leaf_4)))
                  (bvmul #b010000000000000000000000000
                         ((_ zero_extend 26) leaf_3))))
      (a!2 (bvadd (bvadd (bvmul #b0001000000000000000000
                                ((_ zero_extend 19) leaf_7))
                         (bvmul #b0000000001000000000000
                                ((_ zero_extend 18) leaf_9)))
                  (bvmul #b1000000000000000000000 ((_ zero_extend 21) leaf_6))))
      (a!3 (bvadd (bvadd (bvmul #x100 ((_ zero_extend 9) leaf_11))
                         (bvmul #x020 ((_ zero_extend 11) leaf_13)))
                  (bvmul #xfc0 ((_ zero_extend 10) leaf_12))))
      (a!4 (bvadd (bvadd (bvmul #b00100 ((_ zero_extend 3) leaf_15))
                         (bvneg ((_ zero_extend 3) leaf_16)))
                  (bvmul #b10000 ((_ zero_extend 4) leaf_14)))))
(let ((a!5 (bvadd (bvadd a!3 (bvmul #x800 ((_ zero_extend 11) leaf_10)))
                  ((_ zero_extend 7) (bvadd a!4 #b10011)))))
(let ((a!6 (bvadd (bvadd a!2
                         (bvmul #b1111110000000000000000
                                ((_ zero_extend 20) leaf_8)))
                  ((_ zero_extend 10) (bvadd a!5 #x8c0)))))
(let ((a!7 (bvadd (bvadd a!1
                         (bvmul #b100000000000000000000000000
                                ((_ zero_extend 26) leaf_2)))
                  ((_ zero_extend 5) (bvadd a!6 #b1000110000000000000000)))))
(let ((a!8 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_0))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  ((_ zero_extend 5) (bvadd a!7 #b101100000000000000000000000)))))
  (= (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (concat (bvadd leaf_0
            #b1) leaf_1) (bvadd leaf_2 #b1)) leaf_3) (bvadd (bvneg leaf_4) #b11)) leaf_5) (bvadd leaf_6
            #b1)) leaf_7) (bvadd (bvneg leaf_8) #b11)) leaf_9) (bvadd leaf_10
            #b1)) leaf_11) (bvadd (bvneg leaf_12) #b11)) leaf_13) (bvadd leaf_14
            #b1)) leaf_15) (bvadd (bvneg leaf_16) #b11))
     (bvadd a!8 #x80000000)))))))))
; instance: node 156872 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50006)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156875 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50003)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156878 (distinct)
(assert (let ((leaf_0 drdoom_leaf_38549)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156879 (distinct)
(assert (let ((leaf_0 drdoom_leaf_47327)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156896 (distinct)
(assert (let ((leaf_0 drdoom_leaf_156451)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156897 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50036)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156898 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50042)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156899 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50080)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156902 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50169)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156910 (distinct)
(assert (let ((leaf_0 drdoom_leaf_156909)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156913 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_156810) (leaf_1 drdoom_leaf_156499) (leaf_2 drdoom_leaf_156498)) (let ((a!1 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_2))
                         (bvmul #x08000000 ((_ zero_extend 28) leaf_1)))
                  ((_ zero_extend 5) leaf_0)))
      (a!2 (bvadd (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_2))
                         (bvmul #xa8000000 ((_ zero_extend 28) leaf_1)))
                  (bvmul #x7f4a7c15 ((_ zero_extend 5) leaf_0)))))
  (= (bvmul #x7f4a7c15 (bvadd a!1 #x80000000)) (bvadd a!2 #x80000000)))))
; instance: node 156926 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50034)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156927 (distinct)
(assert (let ((leaf_0 drdoom_leaf_96038)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156954 (distinct)
(assert (let ((leaf_0 drdoom_leaf_28778)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156955 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50079)) (= (distinct leaf_0 leaf_0) false)))
