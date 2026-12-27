; drdoom normalisation link for the certificate of original cJSON_DetachItemViaPointer vs recovered cJSON_DetachItemViaPointer (x86_64)
; 368 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
; sha256 recovered C: e1597d323313b7aaa8fd22ccf97a2ac58150183b1f497c2b343a927499873967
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
(define-fun drdoom_leaf_72233 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_5382 () (_ BitVec 64) in_RSI)
(define-fun drdoom_leaf_38653 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_16197 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000011)))
(define-fun drdoom_leaf_21524 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000013)))
(define-fun drdoom_leaf_36098 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000015)))
(define-fun drdoom_leaf_47276 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000012)))
(define-fun drdoom_leaf_79668 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000016)))
(define-fun drdoom_leaf_85313 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000014)))
(define-fun drdoom_leaf_114537 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000010)))
(define-fun drdoom_leaf_150158 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_38653 #x0000000000000017)))
(define-fun drdoom_leaf_78215 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000f)))
(define-fun drdoom_leaf_26684 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000e)))
(define-fun drdoom_leaf_95696 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000d)))
(define-fun drdoom_leaf_111257 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000c)))
(define-fun drdoom_leaf_66948 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000b)))
(define-fun drdoom_leaf_44579 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x000000000000000a)))
(define-fun drdoom_leaf_124909 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000009)))
(define-fun drdoom_leaf_102346 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000008)))
(define-fun drdoom_leaf_79899 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000007)))
(define-fun drdoom_leaf_10660 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000006)))
(define-fun drdoom_leaf_45055 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000005)))
(define-fun drdoom_leaf_3207 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000004)))
(define-fun drdoom_leaf_78758 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000003)))
(define-fun drdoom_leaf_15166 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000002)))
(define-fun drdoom_leaf_141538 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_5382 #x0000000000000001)))
(define-fun drdoom_leaf_56861 () (_ BitVec 8) (select mem0 drdoom_leaf_5382))
(define-fun drdoom_leaf_78465 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000002)))
(define-fun drdoom_leaf_124814 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_56861
       drdoom_leaf_78465)))))
(define-fun drdoom_leaf_24578 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_141538
       drdoom_leaf_124814)))))
(define-fun drdoom_leaf_33393 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_15166 drdoom_leaf_24578)))))
(define-fun drdoom_leaf_132302 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_78758
       drdoom_leaf_33393)))))
(define-fun drdoom_leaf_48423 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_3207
       drdoom_leaf_132302)))))
(define-fun drdoom_leaf_98518 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_45055
       drdoom_leaf_48423)))))
(define-fun drdoom_leaf_137235 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000004))
       drdoom_leaf_10660
       drdoom_leaf_98518)))))
(define-fun drdoom_leaf_76965 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000005))
       drdoom_leaf_79899
       drdoom_leaf_137235)))))
(define-fun drdoom_leaf_147989 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_76965))))))
(define-fun drdoom_leaf_83383 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_147989))))))
(define-fun drdoom_leaf_87497 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_83383))))))
(define-fun drdoom_leaf_141287 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_87497))))))
(define-fun drdoom_leaf_34643 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_141287))))))
(define-fun drdoom_leaf_23927 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_34643))))))
(define-fun drdoom_leaf_41482 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_23927))))))
(define-fun drdoom_leaf_138524 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_41482))))))
(define-fun drdoom_leaf_301 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_138524))
(define-fun drdoom_leaf_137951 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_74480 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 63 56) a!3)))))
(define-fun drdoom_leaf_108702 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 55 48) a!3)))))
(define-fun drdoom_leaf_135941 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 47 40) a!3)))))
(define-fun drdoom_leaf_57673 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 39 32) a!3)))))
(define-fun drdoom_leaf_117132 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 31 24) a!3)))))
(define-fun drdoom_leaf_15853 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 23 16) a!3)))))
(define-fun drdoom_leaf_53365 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 15 8) a!3)))))
(define-fun drdoom_leaf_9192 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 63 56)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_96562 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 55 48)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_154694 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 47 40)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_61904 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 39 32)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_17218 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 31 24)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_10788 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 23 16)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_121945 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
  ((_ extract 15 8)
    (bvadd a!3
           (bvmul #x0000000000000100 ((_ zero_extend 56) drdoom_leaf_141538))))))))
(define-fun drdoom_leaf_23292 () (_ BitVec 8) (select mem0 drdoom_leaf_137951))
(define-fun drdoom_leaf_153522 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 a!3) drdoom_leaf_56861 drdoom_leaf_23292)))))
(define-fun drdoom_leaf_152814 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_121945
       drdoom_leaf_153522)))))
(define-fun drdoom_leaf_154008 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_10788
       drdoom_leaf_152814)))))
(define-fun drdoom_leaf_94297 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_17218
       drdoom_leaf_154008)))))
(define-fun drdoom_leaf_135838 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000004))
       drdoom_leaf_61904
       drdoom_leaf_94297)))))
(define-fun drdoom_leaf_139688 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000005))
       drdoom_leaf_154694
       drdoom_leaf_135838)))))
(define-fun drdoom_leaf_11915 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000006))
       drdoom_leaf_96562
       drdoom_leaf_139688)))))
(define-fun drdoom_leaf_41130 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_137951 (bvadd a!3 #x0000000000000007))
       drdoom_leaf_9192
       drdoom_leaf_11915)))))
(define-fun drdoom_leaf_47308 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_102346 drdoom_leaf_41130))))))
(define-fun drdoom_leaf_139037 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_53365 drdoom_leaf_47308))))))
(define-fun drdoom_leaf_156300 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_15853 drdoom_leaf_139037))))))
(define-fun drdoom_leaf_148811 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_117132 drdoom_leaf_156300))))))
(define-fun drdoom_leaf_124938 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_57673 drdoom_leaf_148811))))))
(define-fun drdoom_leaf_27125 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_135941 drdoom_leaf_124938))))))
(define-fun drdoom_leaf_113803 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_108702 drdoom_leaf_27125))))))
(define-fun drdoom_leaf_34411 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_74480 drdoom_leaf_113803))))))
(define-fun drdoom_leaf_129807 () (_ BitVec 8) (ite (= drdoom_leaf_137951 drdoom_leaf_5382) #x00 drdoom_leaf_34411))
(define-fun drdoom_leaf_130576 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000001))
     #x00
     drdoom_leaf_129807))
(define-fun drdoom_leaf_143160 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000002))
     #x00
     drdoom_leaf_130576))
(define-fun drdoom_leaf_45940 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000003))
     #x00
     drdoom_leaf_143160))
(define-fun drdoom_leaf_63045 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000004))
     #x00
     drdoom_leaf_45940))
(define-fun drdoom_leaf_75581 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000005))
     #x00
     drdoom_leaf_63045))
(define-fun drdoom_leaf_106863 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000006))
     #x00
     drdoom_leaf_75581))
(define-fun drdoom_leaf_58473 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000007))
     #x00
     drdoom_leaf_106863))
(define-fun drdoom_leaf_44125 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000008))
     #x00
     drdoom_leaf_58473))
(define-fun drdoom_leaf_78230 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000009))
     #x00
     drdoom_leaf_44125))
(define-fun drdoom_leaf_139066 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000a))
     #x00
     drdoom_leaf_78230))
(define-fun drdoom_leaf_80418 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000b))
     #x00
     drdoom_leaf_139066))
(define-fun drdoom_leaf_30725 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000c))
     #x00
     drdoom_leaf_80418))
(define-fun drdoom_leaf_659 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000d))
     #x00
     drdoom_leaf_30725))
(define-fun drdoom_leaf_73066 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000001)))
(define-fun drdoom_leaf_108095 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_56861
       drdoom_leaf_73066)))))
(define-fun drdoom_leaf_157018 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_141538 drdoom_leaf_108095)))))
(define-fun drdoom_leaf_5315 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_15166
       drdoom_leaf_157018)))))
(define-fun drdoom_leaf_98635 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_78758
       drdoom_leaf_5315)))))
(define-fun drdoom_leaf_153044 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_3207
       drdoom_leaf_98635)))))
(define-fun drdoom_leaf_813 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000004))
       drdoom_leaf_45055
       drdoom_leaf_153044)))))
(define-fun drdoom_leaf_85070 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000004)))
(define-fun drdoom_leaf_37737 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_85070))))))
(define-fun drdoom_leaf_100948 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_37737))))))
(define-fun drdoom_leaf_64741 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_100948))))))
(define-fun drdoom_leaf_1510 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_64741))))))
(define-fun drdoom_leaf_115938 () (_ BitVec 8) (select mem0 drdoom_leaf_72233))
(define-fun drdoom_leaf_2306 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_56861 drdoom_leaf_115938)))))
(define-fun drdoom_leaf_10001 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_56861
     drdoom_leaf_23292))
(define-fun drdoom_leaf_33260 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_121945
     drdoom_leaf_10001))
(define-fun drdoom_leaf_11705 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_10788
     drdoom_leaf_33260))
(define-fun drdoom_leaf_136205 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_17218
     drdoom_leaf_11705))
(define-fun drdoom_leaf_88147 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_61904
     drdoom_leaf_136205))
(define-fun drdoom_leaf_24420 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_154694
     drdoom_leaf_88147))
(define-fun drdoom_leaf_122415 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_96562
     drdoom_leaf_24420))
(define-fun drdoom_leaf_154884 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000017))
     drdoom_leaf_9192
     drdoom_leaf_122415))
(define-fun drdoom_leaf_141001 () (_ BitVec 8) (ite (= drdoom_leaf_137951 drdoom_leaf_5382) #x00 drdoom_leaf_154884))
(define-fun drdoom_leaf_18454 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000001))
     #x00
     drdoom_leaf_141001))
(define-fun drdoom_leaf_61644 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000002))
     #x00
     drdoom_leaf_18454))
(define-fun drdoom_leaf_5807 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000003))
     #x00
     drdoom_leaf_61644))
(define-fun drdoom_leaf_51984 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000004))
     #x00
     drdoom_leaf_5807))
(define-fun drdoom_leaf_90005 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000005))
     #x00
     drdoom_leaf_51984))
(define-fun drdoom_leaf_82187 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000006))
     #x00
     drdoom_leaf_90005))
(define-fun drdoom_leaf_127602 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000007))
     #x00
     drdoom_leaf_82187))
(define-fun drdoom_leaf_114584 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000008))
     #x00
     drdoom_leaf_127602))
(define-fun drdoom_leaf_2577 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000009))
     #x00
     drdoom_leaf_114584))
(define-fun drdoom_leaf_3644 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_47276))
(define-fun drdoom_leaf_48858 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_1510))))))
(define-fun drdoom_leaf_124271 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_48858))))))
(define-fun drdoom_leaf_99180 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_124271))))))
(define-fun drdoom_leaf_79138 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_99180))))))
(define-fun drdoom_leaf_3819 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_56861
     drdoom_leaf_79138))
(define-fun drdoom_leaf_48387 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000007)))
(define-fun drdoom_leaf_113513 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffff9))
       drdoom_leaf_56861
       drdoom_leaf_48387)))))
(define-fun drdoom_leaf_150569 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffa))
       drdoom_leaf_141538
       drdoom_leaf_113513)))))
(define-fun drdoom_leaf_38028 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffb))
       drdoom_leaf_15166
       drdoom_leaf_150569)))))
(define-fun drdoom_leaf_139258 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffc))
       drdoom_leaf_78758
       drdoom_leaf_38028)))))
(define-fun drdoom_leaf_45082 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffd))
       drdoom_leaf_3207
       drdoom_leaf_139258)))))
(define-fun drdoom_leaf_55060 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_45055
       drdoom_leaf_45082)))))
(define-fun drdoom_leaf_30113 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_10660
       drdoom_leaf_55060)))))
(define-fun drdoom_leaf_73824 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_79899 drdoom_leaf_30113)))))
(define-fun drdoom_leaf_93898 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_73824))))))
(define-fun drdoom_leaf_150687 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_93898))))))
(define-fun drdoom_leaf_92573 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_150687))))))
(define-fun drdoom_leaf_4000 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_92573))))))
(define-fun drdoom_leaf_23914 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_73066))))))
(define-fun drdoom_leaf_86797 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_23914))))))
(define-fun drdoom_leaf_6540 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_86797))))))
(define-fun drdoom_leaf_122981 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_6540))))))
(define-fun drdoom_leaf_157263 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_122981))))))
(define-fun drdoom_leaf_10717 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_157263))))))
(define-fun drdoom_leaf_51883 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_10717))))))
(define-fun drdoom_leaf_121930 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_51883))))))
(define-fun drdoom_leaf_40602 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_56861
     drdoom_leaf_121930))
(define-fun drdoom_leaf_75093 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_141538
     drdoom_leaf_40602))
(define-fun drdoom_leaf_51865 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_15166
     drdoom_leaf_75093))
(define-fun drdoom_leaf_41791 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_78758
     drdoom_leaf_51865))
(define-fun drdoom_leaf_145025 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_3207
     drdoom_leaf_41791))
(define-fun drdoom_leaf_121923 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_45055
     drdoom_leaf_145025))
(define-fun drdoom_leaf_4156 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_10660
     drdoom_leaf_121923))
(define-fun drdoom_leaf_125586 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000003)))
(define-fun drdoom_leaf_93248 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_56861
     drdoom_leaf_125586))
(define-fun drdoom_leaf_82907 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_141538
     drdoom_leaf_93248))
(define-fun drdoom_leaf_35659 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_15166
     drdoom_leaf_82907))
(define-fun drdoom_leaf_4295 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_78758
     drdoom_leaf_35659))
(define-fun drdoom_leaf_7762 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_125586))))))
(define-fun drdoom_leaf_57465 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_7762))))))
(define-fun drdoom_leaf_84777 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_57465))))))
(define-fun drdoom_leaf_125926 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_84777))))))
(define-fun drdoom_leaf_50684 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_125926))))))
(define-fun drdoom_leaf_58426 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_50684))))))
(define-fun drdoom_leaf_105544 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_58426))))))
(define-fun drdoom_leaf_54705 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_105544))))))
(define-fun drdoom_leaf_112392 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_56861
     drdoom_leaf_54705))
(define-fun drdoom_leaf_18216 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_141538
     drdoom_leaf_112392))
(define-fun drdoom_leaf_73753 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_15166
     drdoom_leaf_18216))
(define-fun drdoom_leaf_148247 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_78758
     drdoom_leaf_73753))
(define-fun drdoom_leaf_129743 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_3207
     drdoom_leaf_148247))
(define-fun drdoom_leaf_63684 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_45055
     drdoom_leaf_129743))
(define-fun drdoom_leaf_5128 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_10660
     drdoom_leaf_63684))
(define-fun drdoom_leaf_46524 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000005)))
(define-fun drdoom_leaf_114617 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_56861
     drdoom_leaf_46524))
(define-fun drdoom_leaf_110420 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_141538
     drdoom_leaf_114617))
(define-fun drdoom_leaf_7738 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_15166
     drdoom_leaf_110420))
(define-fun drdoom_leaf_53515 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_78758
     drdoom_leaf_7738))
(define-fun drdoom_leaf_157435 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_3207
     drdoom_leaf_53515))
(define-fun drdoom_leaf_5565 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_45055
     drdoom_leaf_157435))
(define-fun drdoom_leaf_56733 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000006)))
(define-fun drdoom_leaf_153011 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_56733))))))
(define-fun drdoom_leaf_102475 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_153011))))))
(define-fun drdoom_leaf_37174 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_102475))))))
(define-fun drdoom_leaf_101119 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_37174))))))
(define-fun drdoom_leaf_98657 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_101119))))))
(define-fun drdoom_leaf_25755 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_98657))))))
(define-fun drdoom_leaf_80733 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_25755))))))
(define-fun drdoom_leaf_98182 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_80733))))))
(define-fun drdoom_leaf_119755 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000a))
     drdoom_leaf_56861
     drdoom_leaf_98182))
(define-fun drdoom_leaf_74351 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_141538
     drdoom_leaf_119755))
(define-fun drdoom_leaf_73635 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_15166
     drdoom_leaf_74351))
(define-fun drdoom_leaf_5805 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_78758
     drdoom_leaf_73635))
(define-fun drdoom_leaf_119794 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_76965))))))
(define-fun drdoom_leaf_60760 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_119794))))))
(define-fun drdoom_leaf_82415 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_60760))))))
(define-fun drdoom_leaf_111011 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_82415))))))
(define-fun drdoom_leaf_155047 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_111011))))))
(define-fun drdoom_leaf_10313 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_155047))))))
(define-fun drdoom_leaf_6625 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_10313))))))
(define-fun drdoom_leaf_7846 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_79899
     drdoom_leaf_4156))
(define-fun drdoom_leaf_8124 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_136274 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_102346 drdoom_leaf_23292))))))
(define-fun drdoom_leaf_97416 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_53365 drdoom_leaf_136274))))))
(define-fun drdoom_leaf_99274 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_15853 drdoom_leaf_97416))))))
(define-fun drdoom_leaf_108706 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_117132 drdoom_leaf_99274))))))
(define-fun drdoom_leaf_116143 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_57673 drdoom_leaf_108706))))))
(define-fun drdoom_leaf_123590 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_135941 drdoom_leaf_116143))))))
(define-fun drdoom_leaf_121301 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_108702 drdoom_leaf_123590))))))
(define-fun drdoom_leaf_116548 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_74480 drdoom_leaf_121301))))))
(define-fun drdoom_leaf_124158 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_56861
     drdoom_leaf_116548))
(define-fun drdoom_leaf_130979 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_121945
     drdoom_leaf_124158))
(define-fun drdoom_leaf_8568 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_10788
     drdoom_leaf_130979))
(define-fun drdoom_leaf_20956 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_56861
     drdoom_leaf_85070))
(define-fun drdoom_leaf_127712 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_141538
     drdoom_leaf_20956))
(define-fun drdoom_leaf_138486 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_15166
     drdoom_leaf_127712))
(define-fun drdoom_leaf_148124 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_78758
     drdoom_leaf_138486))
(define-fun drdoom_leaf_158319 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_3207
     drdoom_leaf_148124))
(define-fun drdoom_leaf_78611 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_45055
     drdoom_leaf_158319))
(define-fun drdoom_leaf_126524 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_10660
     drdoom_leaf_78611))
(define-fun drdoom_leaf_12376 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_79899
     drdoom_leaf_126524))
(define-fun drdoom_leaf_9532 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_12376))
(define-fun drdoom_leaf_12157 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_145458 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvneg drdoom_leaf_12157)
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_44579)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_66948)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_78215)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_95696)))
                  ((_ zero_extend 56) drdoom_leaf_102346))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  ((_ extract 63 7) (bvadd a!4 #xffffffffffcf0007)))))))
(define-fun drdoom_leaf_83386 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_102346))
(define-fun drdoom_leaf_152978 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_12157))
(define-fun drdoom_leaf_127262 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_44579))
(define-fun drdoom_leaf_113708 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_44579))
(define-fun drdoom_leaf_126204 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_44579))
(define-fun drdoom_leaf_75155 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_44579))
(define-fun drdoom_leaf_83387 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvneg drdoom_leaf_12157))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_15166)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_45055)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_56861))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #xffffffffffcf000f)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_114061 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_56861))
(define-fun drdoom_leaf_47932 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_15166))
(define-fun drdoom_leaf_40496 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_15166))
(define-fun drdoom_leaf_74786 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_15166))
(define-fun drdoom_leaf_132068 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_15166))
(define-fun drdoom_leaf_45929 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd drdoom_leaf_5382 (bvneg drdoom_leaf_12157)) #xffffffffffcf000f)))
(define-fun drdoom_leaf_77074 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_5382))
(define-fun drdoom_leaf_131910 () (_ BitVec 43) ((_ extract 63 21) drdoom_leaf_5382))
(define-fun drdoom_leaf_27722 () (_ BitVec 21) ((_ extract 20 0) drdoom_leaf_5382))
(define-fun drdoom_leaf_84765 () (_ BitVec 42) ((_ extract 63 22) drdoom_leaf_5382))
(define-fun drdoom_leaf_25936 () (_ BitVec 22) ((_ extract 21 0) drdoom_leaf_5382))
(define-fun drdoom_leaf_117931 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_131910
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_27722 #b111111111111111110000))
                    (bvule #b1000000000011101000111 drdoom_leaf_25936)
                    (not (= drdoom_leaf_84765
                            #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (not (= drdoom_leaf_84765
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_84765
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_25936 #b1000000001011101000000))
                    (bvule #b1000000101101111100101 drdoom_leaf_25936)))))
  (ite (or a!1 a!2) #x0000 #x0000)))
(define-fun drdoom_leaf_131966 () (_ BitVec 16) (let ((a!1 (bvule #b1011010
                  (bvadd (bvadd drdoom_leaf_77074 (bvneg drdoom_leaf_152978))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_45929
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_117931))))
(define-fun drdoom_leaf_129462 () (_ BitVec 16) (let ((a!1 (not (and (= drdoom_leaf_74786 #b00)
                     (= drdoom_leaf_78758 #x00)
                     (= drdoom_leaf_3207 #x00)
                     (= drdoom_leaf_45055 #x00)
                     (= drdoom_leaf_10660 #x00)
                     (= drdoom_leaf_79899 #x00))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_56861)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_132068)))
                  (bvmul #b0000000000000100000000
                         ((_ zero_extend 14) drdoom_leaf_141538))))
      (a!3 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_40496))
                         ((_ zero_extend 13) drdoom_leaf_56861))
                  (bvmul #b000000000000100000000
                         ((_ zero_extend 13) drdoom_leaf_141538)))))
(let ((a!4 (not (or a!1
                    (bvule #b1000000000011100111111 a!2)
                    (and (= drdoom_leaf_47932 #b000)
                         (= drdoom_leaf_78758 #x00)
                         (= drdoom_leaf_3207 #x00)
                         (= drdoom_leaf_45055 #x00)
                         (= drdoom_leaf_10660 #x00)
                         (= drdoom_leaf_79899 #x00)
                         (bvule a!3 #b111111111111111110000)))))
      (a!5 (not (or a!1
                    (bvule #b1000000101101111011101 a!2)
                    (and (= drdoom_leaf_74786 #b00)
                         (= drdoom_leaf_78758 #x00)
                         (= drdoom_leaf_3207 #x00)
                         (= drdoom_leaf_45055 #x00)
                         (= drdoom_leaf_10660 #x00)
                         (= drdoom_leaf_79899 #x00)
                         (bvule a!2 #b1000000001011101000000))))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_131966))))
(define-fun drdoom_leaf_84058 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_114061 (bvneg drdoom_leaf_152978))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_83387
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_129462))))
(define-fun drdoom_leaf_57640 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_102346)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_124909)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_126204))))
      (a!2 (not (and (= drdoom_leaf_75155 #b00)
                     (= drdoom_leaf_66948 #x00)
                     (= drdoom_leaf_111257 #x00)
                     (= drdoom_leaf_95696 #x00)
                     (= drdoom_leaf_26684 #x00)
                     (= drdoom_leaf_78215 #x00))))
      (a!4 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_102346)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_113708)))
                  (bvmul #b000000000000100000000
                         ((_ zero_extend 13) drdoom_leaf_124909)))))
(let ((a!3 (not (or (and (= drdoom_leaf_75155 #b00)
                         (= drdoom_leaf_66948 #x00)
                         (= drdoom_leaf_111257 #x00)
                         (= drdoom_leaf_95696 #x00)
                         (= drdoom_leaf_26684 #x00)
                         (= drdoom_leaf_78215 #x00)
                         (bvule a!1 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!1)
                    a!2)))
      (a!5 (not (or (and (= drdoom_leaf_127262 #b000)
                         (= drdoom_leaf_66948 #x00)
                         (= drdoom_leaf_111257 #x00)
                         (= drdoom_leaf_95696 #x00)
                         (= drdoom_leaf_26684 #x00)
                         (= drdoom_leaf_78215 #x00)
                         (bvule a!4 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!1)
                    a!2))))
  (ite (or a!3 a!5) #x0000 drdoom_leaf_84058))))
(define-fun drdoom_leaf_10122 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_83386 (bvneg drdoom_leaf_152978))
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_145458
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_57640))))
(define-fun drdoom_leaf_43235 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000005))
       drdoom_leaf_10660
       drdoom_leaf_813)))))
(define-fun drdoom_leaf_97154 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000006))
       drdoom_leaf_79899
       drdoom_leaf_43235)))))
(define-fun drdoom_leaf_57378 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_97154))))))
(define-fun drdoom_leaf_37944 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_57378))))))
(define-fun drdoom_leaf_159158 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_37944))))))
(define-fun drdoom_leaf_88847 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_159158))))))
(define-fun drdoom_leaf_85990 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_88847))))))
(define-fun drdoom_leaf_120246 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_85990))))))
(define-fun drdoom_leaf_10213 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_120246))))))
(define-fun drdoom_leaf_15153 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_78465))))))
(define-fun drdoom_leaf_69789 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_15153))))))
(define-fun drdoom_leaf_143050 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_69789))))))
(define-fun drdoom_leaf_42231 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_143050))))))
(define-fun drdoom_leaf_47811 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_42231))))))
(define-fun drdoom_leaf_74610 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_47811))))))
(define-fun drdoom_leaf_17226 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_74610))))))
(define-fun drdoom_leaf_115406 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_17226))))))
(define-fun drdoom_leaf_19803 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_56861
     drdoom_leaf_115406))
(define-fun drdoom_leaf_138108 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_141538
     drdoom_leaf_19803))
(define-fun drdoom_leaf_20057 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_15166
     drdoom_leaf_138108))
(define-fun drdoom_leaf_58064 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_78758
     drdoom_leaf_20057))
(define-fun drdoom_leaf_97438 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_3207
     drdoom_leaf_58064))
(define-fun drdoom_leaf_110314 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_45055
     drdoom_leaf_97438))
(define-fun drdoom_leaf_10298 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_10660
     drdoom_leaf_110314))
(define-fun drdoom_leaf_76851 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_56861
     drdoom_leaf_73066))
(define-fun drdoom_leaf_24949 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_141538
     drdoom_leaf_76851))
(define-fun drdoom_leaf_78435 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_15166
     drdoom_leaf_24949))
(define-fun drdoom_leaf_32649 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_78758
     drdoom_leaf_78435))
(define-fun drdoom_leaf_81510 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_3207
     drdoom_leaf_32649))
(define-fun drdoom_leaf_135628 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_45055
     drdoom_leaf_81510))
(define-fun drdoom_leaf_159170 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_10660
     drdoom_leaf_135628))
(define-fun drdoom_leaf_110894 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_79899
     drdoom_leaf_159170))
(define-fun drdoom_leaf_10794 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_110894))
(define-fun drdoom_leaf_120282 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_141538
     drdoom_leaf_3819))
(define-fun drdoom_leaf_117401 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_15166
     drdoom_leaf_120282))
(define-fun drdoom_leaf_106358 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_78758
     drdoom_leaf_117401))
(define-fun drdoom_leaf_104382 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_3207
     drdoom_leaf_106358))
(define-fun drdoom_leaf_69375 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_45055
     drdoom_leaf_104382))
(define-fun drdoom_leaf_154751 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_10660
     drdoom_leaf_69375))
(define-fun drdoom_leaf_46724 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_79899
     drdoom_leaf_154751))
(define-fun drdoom_leaf_10821 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_46724))
(define-fun drdoom_leaf_134712 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_73824))))))
(define-fun drdoom_leaf_11933 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_134712))))))
(define-fun drdoom_leaf_48971 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_11933))))))
(define-fun drdoom_leaf_123675 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_48971))))))
(define-fun drdoom_leaf_77207 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_123675))))))
(define-fun drdoom_leaf_11950 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_77207))))))
(define-fun drdoom_leaf_122179 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffc))
       drdoom_leaf_56861
       drdoom_leaf_85070)))))
(define-fun drdoom_leaf_112730 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffd))
       drdoom_leaf_141538
       drdoom_leaf_122179)))))
(define-fun drdoom_leaf_120946 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_15166
       drdoom_leaf_112730)))))
(define-fun drdoom_leaf_22265 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_78758
       drdoom_leaf_120946)))))
(define-fun drdoom_leaf_115935 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_3207 drdoom_leaf_22265)))))
(define-fun drdoom_leaf_155027 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_45055
       drdoom_leaf_115935)))))
(define-fun drdoom_leaf_124264 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_10660
       drdoom_leaf_155027)))))
(define-fun drdoom_leaf_65611 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_79899
       drdoom_leaf_124264)))))
(define-fun drdoom_leaf_50348 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_65611))))))
(define-fun drdoom_leaf_120178 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_50348))))))
(define-fun drdoom_leaf_113877 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_120178))))))
(define-fun drdoom_leaf_129907 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_113877))))))
(define-fun drdoom_leaf_92538 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_129907))))))
(define-fun drdoom_leaf_65411 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_92538))))))
(define-fun drdoom_leaf_87710 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_65411))))))
(define-fun drdoom_leaf_139644 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_87710))))))
(define-fun drdoom_leaf_12687 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_139644))
(define-fun drdoom_leaf_12776 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_10213))))))
(define-fun drdoom_leaf_145664 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_65611))))))
(define-fun drdoom_leaf_145789 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_145664))))))
(define-fun drdoom_leaf_53403 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_145789))))))
(define-fun drdoom_leaf_62170 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_53403))))))
(define-fun drdoom_leaf_116421 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_62170))))))
(define-fun drdoom_leaf_78481 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_116421))))))
(define-fun drdoom_leaf_122581 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_78481))))))
(define-fun drdoom_leaf_13169 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_122581))))))
(define-fun drdoom_leaf_14043 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvneg drdoom_leaf_12157)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_21524)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_36098)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_47276)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_79668)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_85313)))))
(let ((a!4 (bvadd (bvadd (bvadd a!3 ((_ zero_extend 56) drdoom_leaf_114537))
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #xffffffffffcf000f)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_155796 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_102346 drdoom_leaf_41130))))))
(define-fun drdoom_leaf_87344 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_53365 drdoom_leaf_155796))))))
(define-fun drdoom_leaf_84374 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_15853 drdoom_leaf_87344))))))
(define-fun drdoom_leaf_47041 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_117132 drdoom_leaf_84374))))))
(define-fun drdoom_leaf_135326 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_57673 drdoom_leaf_47041))))))
(define-fun drdoom_leaf_140026 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_135941 drdoom_leaf_135326))))))
(define-fun drdoom_leaf_142281 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_108702 drdoom_leaf_140026))))))
(define-fun drdoom_leaf_123522 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_137951 a!4) drdoom_leaf_74480 drdoom_leaf_142281))))))
(define-fun drdoom_leaf_78579 () (_ BitVec 8) (ite (= drdoom_leaf_137951 drdoom_leaf_5382) #x00 drdoom_leaf_123522))
(define-fun drdoom_leaf_35665 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000001))
     #x00
     drdoom_leaf_78579))
(define-fun drdoom_leaf_111259 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000002))
     #x00
     drdoom_leaf_35665))
(define-fun drdoom_leaf_96929 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000003))
     #x00
     drdoom_leaf_111259))
(define-fun drdoom_leaf_93018 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000004))
     #x00
     drdoom_leaf_96929))
(define-fun drdoom_leaf_114494 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000005))
     #x00
     drdoom_leaf_93018))
(define-fun drdoom_leaf_84430 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000006))
     #x00
     drdoom_leaf_114494))
(define-fun drdoom_leaf_81840 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000007))
     #x00
     drdoom_leaf_84430))
(define-fun drdoom_leaf_93074 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000008))
     #x00
     drdoom_leaf_81840))
(define-fun drdoom_leaf_138903 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000009))
     #x00
     drdoom_leaf_93074))
(define-fun drdoom_leaf_135837 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000a))
     #x00
     drdoom_leaf_138903))
(define-fun drdoom_leaf_14140 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000b))
     #x00
     drdoom_leaf_135837))
(define-fun drdoom_leaf_107544 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_11950))))))
(define-fun drdoom_leaf_15123 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_107544))))))
(define-fun drdoom_leaf_155499 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_48387))))))
(define-fun drdoom_leaf_37817 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_155499))))))
(define-fun drdoom_leaf_15622 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_37817))))))
(define-fun drdoom_leaf_16634 () (_ BitVec 22) ((_ extract 21 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_150684 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_10660
     drdoom_leaf_5565))
(define-fun drdoom_leaf_142291 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_79899
     drdoom_leaf_150684))
(define-fun drdoom_leaf_16780 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_142291))
(define-fun drdoom_leaf_98341 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffd))
       drdoom_leaf_56861
       drdoom_leaf_125586)))))
(define-fun drdoom_leaf_125919 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_141538
       drdoom_leaf_98341)))))
(define-fun drdoom_leaf_132550 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_15166
       drdoom_leaf_125919)))))
(define-fun drdoom_leaf_42552 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_78758 drdoom_leaf_132550)))))
(define-fun drdoom_leaf_113495 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_3207
       drdoom_leaf_42552)))))
(define-fun drdoom_leaf_115749 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_45055
       drdoom_leaf_113495)))))
(define-fun drdoom_leaf_82190 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_10660
       drdoom_leaf_115749)))))
(define-fun drdoom_leaf_98547 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000004))
       drdoom_leaf_79899
       drdoom_leaf_82190)))))
(define-fun drdoom_leaf_18735 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_98547))))))
(define-fun drdoom_leaf_18843 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_128654 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_97154))))))
(define-fun drdoom_leaf_154859 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_128654))))))
(define-fun drdoom_leaf_56439 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_154859))))))
(define-fun drdoom_leaf_65417 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_56439))))))
(define-fun drdoom_leaf_124695 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_65417))))))
(define-fun drdoom_leaf_135487 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_124695))))))
(define-fun drdoom_leaf_19473 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_135487))))))
(define-fun drdoom_leaf_105206 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffb))
       drdoom_leaf_56861
       drdoom_leaf_46524)))))
(define-fun drdoom_leaf_47274 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffc))
       drdoom_leaf_141538
       drdoom_leaf_105206)))))
(define-fun drdoom_leaf_145053 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffd))
       drdoom_leaf_15166
       drdoom_leaf_47274)))))
(define-fun drdoom_leaf_152848 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_78758
       drdoom_leaf_145053)))))
(define-fun drdoom_leaf_51819 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_3207
       drdoom_leaf_152848)))))
(define-fun drdoom_leaf_62685 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_45055 drdoom_leaf_51819)))))
(define-fun drdoom_leaf_54029 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_10660
       drdoom_leaf_62685)))))
(define-fun drdoom_leaf_32216 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_79899
       drdoom_leaf_54029)))))
(define-fun drdoom_leaf_54467 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_32216))))))
(define-fun drdoom_leaf_115771 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_54467))))))
(define-fun drdoom_leaf_20794 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_115771))))))
(define-fun drdoom_leaf_119405 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_20794))))))
(define-fun drdoom_leaf_19863 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_119405))))))
(define-fun drdoom_leaf_97871 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_115938))))))
(define-fun drdoom_leaf_100775 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_97871))))))
(define-fun drdoom_leaf_19891 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_100775))))))
(define-fun drdoom_leaf_20526 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_3207
     drdoom_leaf_4295))
(define-fun drdoom_leaf_27423 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_32216))))))
(define-fun drdoom_leaf_64434 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_27423))))))
(define-fun drdoom_leaf_100602 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_64434))))))
(define-fun drdoom_leaf_158052 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_100602))))))
(define-fun drdoom_leaf_43286 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_158052))))))
(define-fun drdoom_leaf_100790 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_43286))))))
(define-fun drdoom_leaf_123427 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_100790))))))
(define-fun drdoom_leaf_110176 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_123427))))))
(define-fun drdoom_leaf_20595 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_110176))
(define-fun drdoom_leaf_103837 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_15622))))))
(define-fun drdoom_leaf_98029 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_103837))))))
(define-fun drdoom_leaf_72816 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_98029))))))
(define-fun drdoom_leaf_122763 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_72816))))))
(define-fun drdoom_leaf_50797 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_122763))))))
(define-fun drdoom_leaf_151010 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000009))
     drdoom_leaf_56861
     drdoom_leaf_50797))
(define-fun drdoom_leaf_98149 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000a))
     drdoom_leaf_141538
     drdoom_leaf_151010))
(define-fun drdoom_leaf_129160 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_15166
     drdoom_leaf_98149))
(define-fun drdoom_leaf_133183 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_78758
     drdoom_leaf_129160))
(define-fun drdoom_leaf_22125 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_3207
     drdoom_leaf_133183))
(define-fun drdoom_leaf_145767 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000009))
     drdoom_leaf_56861
     drdoom_leaf_48387))
(define-fun drdoom_leaf_141826 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000a))
     drdoom_leaf_141538
     drdoom_leaf_145767))
(define-fun drdoom_leaf_66946 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_15166
     drdoom_leaf_141826))
(define-fun drdoom_leaf_83054 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_78758
     drdoom_leaf_66946))
(define-fun drdoom_leaf_113049 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_3207
     drdoom_leaf_83054))
(define-fun drdoom_leaf_153436 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_45055
     drdoom_leaf_113049))
(define-fun drdoom_leaf_124632 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_10660
     drdoom_leaf_153436))
(define-fun drdoom_leaf_76961 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_79899
     drdoom_leaf_124632))
(define-fun drdoom_leaf_23546 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffff9))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_76961))
(define-fun drdoom_leaf_67526 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_19891))))))
(define-fun drdoom_leaf_125379 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_67526))))))
(define-fun drdoom_leaf_84942 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_125379))))))
(define-fun drdoom_leaf_44366 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_84942))))))
(define-fun drdoom_leaf_31237 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_44366))))))
(define-fun drdoom_leaf_131527 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_56861
     drdoom_leaf_31237))
(define-fun drdoom_leaf_24776 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_141538
     drdoom_leaf_131527))
(define-fun drdoom_leaf_81808 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffa))
       drdoom_leaf_56861
       drdoom_leaf_56733)))))
(define-fun drdoom_leaf_145846 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffb))
       drdoom_leaf_141538
       drdoom_leaf_81808)))))
(define-fun drdoom_leaf_132300 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffc))
       drdoom_leaf_15166
       drdoom_leaf_145846)))))
(define-fun drdoom_leaf_79998 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffd))
       drdoom_leaf_78758
       drdoom_leaf_132300)))))
(define-fun drdoom_leaf_80419 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xfffffffffffffffe))
       drdoom_leaf_3207
       drdoom_leaf_79998)))))
(define-fun drdoom_leaf_140389 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #xffffffffffffffff))
       drdoom_leaf_45055
       drdoom_leaf_80419)))))
(define-fun drdoom_leaf_50360 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 a!3) drdoom_leaf_10660 drdoom_leaf_140389)))))
(define-fun drdoom_leaf_60200 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_79899
       drdoom_leaf_50360)))))
(define-fun drdoom_leaf_103185 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_60200))))))
(define-fun drdoom_leaf_56638 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_103185))))))
(define-fun drdoom_leaf_61884 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_56638))))))
(define-fun drdoom_leaf_80330 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_61884))))))
(define-fun drdoom_leaf_26748 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_80330))))))
(define-fun drdoom_leaf_97271 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000001))
       drdoom_leaf_141538
       drdoom_leaf_2306)))))
(define-fun drdoom_leaf_128129 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000002))
       drdoom_leaf_15166
       drdoom_leaf_97271)))))
(define-fun drdoom_leaf_136426 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000003))
       drdoom_leaf_78758
       drdoom_leaf_128129)))))
(define-fun drdoom_leaf_110832 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000004))
       drdoom_leaf_3207
       drdoom_leaf_136426)))))
(define-fun drdoom_leaf_78535 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000005))
       drdoom_leaf_45055
       drdoom_leaf_110832)))))
(define-fun drdoom_leaf_143427 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000006))
       drdoom_leaf_10660
       drdoom_leaf_78535)))))
(define-fun drdoom_leaf_27721 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_26684))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_44579)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_66948)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_78215)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_95696)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_102346))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_111257)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_124909)))))
  (ite (= drdoom_leaf_72233 (bvadd a!3 #x0000000000000007))
       drdoom_leaf_79899
       drdoom_leaf_143427)))))
(define-fun drdoom_leaf_150304 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_15166
     drdoom_leaf_24776))
(define-fun drdoom_leaf_65734 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_78758
     drdoom_leaf_150304))
(define-fun drdoom_leaf_111345 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_3207
     drdoom_leaf_65734))
(define-fun drdoom_leaf_155114 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_45055
     drdoom_leaf_111345))
(define-fun drdoom_leaf_28094 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_10660
     drdoom_leaf_155114))
(define-fun drdoom_leaf_28132 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_44777 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_3207
     drdoom_leaf_5805))
(define-fun drdoom_leaf_29342 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_45055
     drdoom_leaf_44777))
(define-fun drdoom_leaf_29404 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_4000))))))
(define-fun drdoom_leaf_43883 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000a))
     #x00
     drdoom_leaf_2577))
(define-fun drdoom_leaf_91757 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000b))
     #x00
     drdoom_leaf_43883))
(define-fun drdoom_leaf_122423 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000c))
     #x00
     drdoom_leaf_91757))
(define-fun drdoom_leaf_62415 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000d))
     #x00
     drdoom_leaf_122423))
(define-fun drdoom_leaf_124055 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000e))
     #x00
     drdoom_leaf_62415))
(define-fun drdoom_leaf_30886 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000f))
     #x00
     drdoom_leaf_124055))
(define-fun drdoom_leaf_68504 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000a))
     drdoom_leaf_56861
     drdoom_leaf_56733))
(define-fun drdoom_leaf_122350 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_141538
     drdoom_leaf_68504))
(define-fun drdoom_leaf_149471 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_15166
     drdoom_leaf_122350))
(define-fun drdoom_leaf_31324 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_78758
     drdoom_leaf_149471))
(define-fun drdoom_leaf_77038 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_45055
     drdoom_leaf_20526))
(define-fun drdoom_leaf_105646 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_10660
     drdoom_leaf_77038))
(define-fun drdoom_leaf_54019 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_79899
     drdoom_leaf_105646))
(define-fun drdoom_leaf_31658 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_54019))
(define-fun drdoom_leaf_137245 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_27721))))))
(define-fun drdoom_leaf_141888 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_137245))))))
(define-fun drdoom_leaf_145697 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_141888))))))
(define-fun drdoom_leaf_84321 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_145697))))))
(define-fun drdoom_leaf_33512 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_84321))))))
(define-fun drdoom_leaf_65366 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_56861
     drdoom_leaf_78465))
(define-fun drdoom_leaf_98466 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_141538
     drdoom_leaf_65366))
(define-fun drdoom_leaf_54604 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_15166
     drdoom_leaf_98466))
(define-fun drdoom_leaf_41481 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_78758
     drdoom_leaf_54604))
(define-fun drdoom_leaf_64409 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_3207
     drdoom_leaf_41481))
(define-fun drdoom_leaf_44461 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_45055
     drdoom_leaf_64409))
(define-fun drdoom_leaf_77286 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_10660
     drdoom_leaf_44461))
(define-fun drdoom_leaf_129693 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_79899
     drdoom_leaf_77286))
(define-fun drdoom_leaf_33868 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_129693))
(define-fun drdoom_leaf_158916 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_10660
     drdoom_leaf_29342))
(define-fun drdoom_leaf_136263 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_79899
     drdoom_leaf_158916))
(define-fun drdoom_leaf_34759 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_136263))
(define-fun drdoom_leaf_97033 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_19863))))))
(define-fun drdoom_leaf_97095 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_97033))))))
(define-fun drdoom_leaf_84134 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_97095))))))
(define-fun drdoom_leaf_35400 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_84134))
(define-fun drdoom_leaf_157630 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_45055
     drdoom_leaf_22125))
(define-fun drdoom_leaf_47164 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_10660
     drdoom_leaf_157630))
(define-fun drdoom_leaf_35548 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_79899
     drdoom_leaf_47164))
(define-fun drdoom_leaf_36105 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd (bvneg drdoom_leaf_12157) drdoom_leaf_38653) #xffffffffffcf0017)))
(define-fun drdoom_leaf_36851 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_79899
     drdoom_leaf_5128))
(define-fun drdoom_leaf_127167 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_18735))))))
(define-fun drdoom_leaf_116672 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_127167))))))
(define-fun drdoom_leaf_75148 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_116672))))))
(define-fun drdoom_leaf_130298 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_75148))))))
(define-fun drdoom_leaf_37729 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_130298))))))
(define-fun drdoom_leaf_39672 () (_ BitVec 42) ((_ extract 63 22) drdoom_leaf_38653))
(define-fun drdoom_leaf_40812 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_33512))))))
(define-fun drdoom_leaf_88303 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_46524))))))
(define-fun drdoom_leaf_74445 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_88303))))))
(define-fun drdoom_leaf_53938 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_74445))))))
(define-fun drdoom_leaf_128681 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_53938))))))
(define-fun drdoom_leaf_126654 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_128681))))))
(define-fun drdoom_leaf_151250 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_126654))))))
(define-fun drdoom_leaf_133085 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_151250))))))
(define-fun drdoom_leaf_41625 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_133085))))))
(define-fun drdoom_leaf_84645 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_27721))))))
(define-fun drdoom_leaf_142367 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_84645))))))
(define-fun drdoom_leaf_152631 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_142367))))))
(define-fun drdoom_leaf_67237 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_152631))))))
(define-fun drdoom_leaf_49514 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_67237))))))
(define-fun drdoom_leaf_43559 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_49514))))))
(define-fun drdoom_leaf_155609 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_17218
     drdoom_leaf_8568))
(define-fun drdoom_leaf_134794 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_61904
     drdoom_leaf_155609))
(define-fun drdoom_leaf_150018 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_154694
     drdoom_leaf_134794))
(define-fun drdoom_leaf_65534 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_96562
     drdoom_leaf_150018))
(define-fun drdoom_leaf_149886 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_38653 #x0000000000000017))
     drdoom_leaf_9192
     drdoom_leaf_65534))
(define-fun drdoom_leaf_137456 () (_ BitVec 8) (ite (= drdoom_leaf_137951 drdoom_leaf_5382) #x00 drdoom_leaf_149886))
(define-fun drdoom_leaf_43916 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000001))
     #x00
     drdoom_leaf_137456))
(define-fun drdoom_leaf_99213 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_29404))))))
(define-fun drdoom_leaf_137817 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_99213))))))
(define-fun drdoom_leaf_44182 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_137817))))))
(define-fun drdoom_leaf_118138 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_60200))))))
(define-fun drdoom_leaf_131712 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_118138))))))
(define-fun drdoom_leaf_120700 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_131712))))))
(define-fun drdoom_leaf_45442 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_120700))))))
(define-fun drdoom_leaf_57044 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000017))
     drdoom_leaf_79899
     drdoom_leaf_28094))
(define-fun drdoom_leaf_45649 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000f))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_57044))
(define-fun drdoom_leaf_86349 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_102346 drdoom_leaf_98547))))))
(define-fun drdoom_leaf_100601 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_124909 drdoom_leaf_86349))))))
(define-fun drdoom_leaf_46597 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_44579 drdoom_leaf_100601))))))
(define-fun drdoom_leaf_48066 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000002))
     #x00
     drdoom_leaf_43916))
(define-fun drdoom_leaf_53539 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_3207
     drdoom_leaf_31324))
(define-fun drdoom_leaf_54471 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_13169))
(define-fun drdoom_leaf_101023 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_26748))))))
(define-fun drdoom_leaf_54976 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_101023))))))
(define-fun drdoom_leaf_105983 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_37729))))))
(define-fun drdoom_leaf_55304 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_105983))))))
(define-fun drdoom_leaf_56344 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_7846))
(define-fun drdoom_leaf_82416 () (_ BitVec 43) ((_ extract 63 21) drdoom_leaf_38653))
(define-fun drdoom_leaf_66880 () (_ BitVec 21) ((_ extract 20 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_138142 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_82416
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_66880 #b111111111111111101000))
                    (bvule #b1000000000011100110111 drdoom_leaf_16634)
                    (not (= drdoom_leaf_39672
                            #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (and (= drdoom_leaf_39672
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_16634 #b1000000001011100111000))
                    (not (= drdoom_leaf_39672
                            #b000000000000000000000000000000000000000000))
                    (bvule #b1000000101101111010101 drdoom_leaf_16634)))))
  (ite (or a!1 a!2) #x0000 drdoom_leaf_131966)))
(define-fun drdoom_leaf_56490 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_28132 (bvneg drdoom_leaf_152978))
                         #b0010111))))
(let ((a!2 (not (or (not (= drdoom_leaf_36105
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_138142))))
(define-fun drdoom_leaf_82624 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_56861
     drdoom_leaf_115938))
(define-fun drdoom_leaf_158880 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_141538
     drdoom_leaf_82624))
(define-fun drdoom_leaf_102639 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_15166
     drdoom_leaf_158880))
(define-fun drdoom_leaf_77265 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000013))
     drdoom_leaf_78758
     drdoom_leaf_102639))
(define-fun drdoom_leaf_111012 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000014))
     drdoom_leaf_3207
     drdoom_leaf_77265))
(define-fun drdoom_leaf_56711 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_45055
     drdoom_leaf_111012))
(define-fun drdoom_leaf_58317 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000015))
     drdoom_leaf_79899
     drdoom_leaf_10298))
(define-fun drdoom_leaf_59103 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_45055
     drdoom_leaf_53539))
(define-fun drdoom_leaf_82178 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_6625))))))
(define-fun drdoom_leaf_61413 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_82178))
(define-fun drdoom_leaf_66517 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_10660
     drdoom_leaf_59103))
(define-fun drdoom_leaf_100706 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_79899
     drdoom_leaf_66517))
(define-fun drdoom_leaf_61660 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_100706))
(define-fun drdoom_leaf_61816 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_55304))
(define-fun drdoom_leaf_62652 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffff9))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_15123))
(define-fun drdoom_leaf_86734 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000e))
     #x00
     drdoom_leaf_659))
(define-fun drdoom_leaf_62930 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000f))
     #x00
     drdoom_leaf_86734))
(define-fun drdoom_leaf_63103 () (_ BitVec 64) (bvand drdoom_leaf_12157 #x000000000000000f))
(define-fun drdoom_leaf_63522 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_47276))
(define-fun drdoom_leaf_66176 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_54976))))))
(define-fun drdoom_leaf_140338 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000016))
     drdoom_leaf_10660
     drdoom_leaf_56711))
(define-fun drdoom_leaf_147876 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000017))
     drdoom_leaf_79899
     drdoom_leaf_140338))
(define-fun drdoom_leaf_71185 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000f))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_147876))
(define-fun drdoom_leaf_83944 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000b))
     drdoom_leaf_56861
     drdoom_leaf_41625))
(define-fun drdoom_leaf_95624 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000c))
     drdoom_leaf_141538
     drdoom_leaf_83944))
(define-fun drdoom_leaf_73292 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000d))
     drdoom_leaf_15166
     drdoom_leaf_95624))
(define-fun drdoom_leaf_132504 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000e))
     drdoom_leaf_78758
     drdoom_leaf_73292))
(define-fun drdoom_leaf_71852 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000000f))
     drdoom_leaf_3207
     drdoom_leaf_132504))
(define-fun drdoom_leaf_74100 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_66176))
(define-fun drdoom_leaf_139152 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_40812))))))
(define-fun drdoom_leaf_74651 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_16197))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_21524)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_36098)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47276)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_79668)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_85313)))
                  ((_ zero_extend 56) drdoom_leaf_114537))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_150158)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_139152))))))
(define-fun drdoom_leaf_75846 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_19473))))))
(define-fun drdoom_leaf_78475 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_80142 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000f))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_74651))
(define-fun drdoom_leaf_80249 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_12776))
(define-fun drdoom_leaf_113094 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000c))
     #x00
     drdoom_leaf_14140))
(define-fun drdoom_leaf_127268 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000d))
     #x00
     drdoom_leaf_113094))
(define-fun drdoom_leaf_83001 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000e))
     #x00
     drdoom_leaf_127268))
(define-fun drdoom_leaf_92204 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000003))
     #x00
     drdoom_leaf_48066))
(define-fun drdoom_leaf_139625 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000004))
     #x00
     drdoom_leaf_92204))
(define-fun drdoom_leaf_154281 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000005))
     #x00
     drdoom_leaf_139625))
(define-fun drdoom_leaf_113590 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000006))
     #x00
     drdoom_leaf_154281))
(define-fun drdoom_leaf_127791 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000007))
     #x00
     drdoom_leaf_113590))
(define-fun drdoom_leaf_83974 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000008))
     #x00
     drdoom_leaf_127791))
(define-fun drdoom_leaf_122541 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_66948 drdoom_leaf_46597))))))
(define-fun drdoom_leaf_136977 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_122541))))))
(define-fun drdoom_leaf_139272 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_136977))))))
(define-fun drdoom_leaf_85998 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_139272))))))
(define-fun drdoom_leaf_133174 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_111257 drdoom_leaf_45442))))))
(define-fun drdoom_leaf_152515 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_95696 drdoom_leaf_133174))))))
(define-fun drdoom_leaf_88841 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_152515))))))
(define-fun drdoom_leaf_86337 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_88841))))))
(define-fun drdoom_leaf_91559 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_114537))
(define-fun drdoom_leaf_113893 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_47276))
(define-fun drdoom_leaf_152865 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_47276))
(define-fun drdoom_leaf_92927 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_16197))
                         ((_ zero_extend 14) drdoom_leaf_114537))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_152865))))
      (a!2 (not (and (= drdoom_leaf_3644 #b00)
                     (= drdoom_leaf_21524 #x00)
                     (= drdoom_leaf_85313 #x00)
                     (= drdoom_leaf_36098 #x00)
                     (= drdoom_leaf_79668 #x00)
                     (= drdoom_leaf_150158 #x00))))
      (a!4 (bvadd (bvadd (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_16197))
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_63522)))
                  ((_ zero_extend 13) drdoom_leaf_114537))))
(let ((a!3 (not (or (and (= drdoom_leaf_3644 #b00)
                         (= drdoom_leaf_21524 #x00)
                         (= drdoom_leaf_85313 #x00)
                         (= drdoom_leaf_36098 #x00)
                         (= drdoom_leaf_79668 #x00)
                         (= drdoom_leaf_150158 #x00)
                         (bvule a!1 #b1000000001011101000000))
                    a!2
                    (bvule #b1000000101101111011101 a!1))))
      (a!5 (not (or (and (= drdoom_leaf_113893 #b000)
                         (= drdoom_leaf_21524 #x00)
                         (= drdoom_leaf_85313 #x00)
                         (= drdoom_leaf_36098 #x00)
                         (= drdoom_leaf_79668 #x00)
                         (= drdoom_leaf_150158 #x00)
                         (bvule a!4 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!1)
                    a!2))))
  (ite (or a!3 a!5) #x0000 drdoom_leaf_131966))))
(define-fun drdoom_leaf_123577 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_91559 (bvneg drdoom_leaf_152978))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_14043
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_92927))))
(define-fun drdoom_leaf_87078 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_102346)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_124909)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_126204))))
      (a!2 (not (and (= drdoom_leaf_75155 #b00)
                     (= drdoom_leaf_66948 #x00)
                     (= drdoom_leaf_111257 #x00)
                     (= drdoom_leaf_95696 #x00)
                     (= drdoom_leaf_26684 #x00)
                     (= drdoom_leaf_78215 #x00))))
      (a!4 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_102346)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_113708)))
                  (bvmul #b000000000000100000000
                         ((_ zero_extend 13) drdoom_leaf_124909)))))
(let ((a!3 (not (or (and (= drdoom_leaf_75155 #b00)
                         (= drdoom_leaf_66948 #x00)
                         (= drdoom_leaf_111257 #x00)
                         (= drdoom_leaf_95696 #x00)
                         (= drdoom_leaf_26684 #x00)
                         (= drdoom_leaf_78215 #x00)
                         (bvule a!1 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!1)
                    a!2)))
      (a!5 (not (or (and (= drdoom_leaf_127262 #b000)
                         (= drdoom_leaf_66948 #x00)
                         (= drdoom_leaf_111257 #x00)
                         (= drdoom_leaf_95696 #x00)
                         (= drdoom_leaf_26684 #x00)
                         (= drdoom_leaf_78215 #x00)
                         (bvule a!4 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!1)
                    a!2))))
  (ite (or a!3 a!5) #x0000 drdoom_leaf_123577))))
(define-fun drdoom_leaf_88770 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_26684 drdoom_leaf_43559))))))
(define-fun drdoom_leaf_88853 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_86337))
(define-fun drdoom_leaf_155282 () (_ BitVec 16) (let ((a!1 (not (and (= drdoom_leaf_74786 #b00)
                     (= drdoom_leaf_78758 #x00)
                     (= drdoom_leaf_3207 #x00)
                     (= drdoom_leaf_45055 #x00)
                     (= drdoom_leaf_10660 #x00)
                     (= drdoom_leaf_79899 #x00))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_56861)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_132068)))
                  (bvmul #b0000000000000100000000
                         ((_ zero_extend 14) drdoom_leaf_141538))))
      (a!3 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) drdoom_leaf_40496))
                         ((_ zero_extend 13) drdoom_leaf_56861))
                  (bvmul #b000000000000100000000
                         ((_ zero_extend 13) drdoom_leaf_141538)))))
(let ((a!4 (not (or a!1
                    (bvule #b1000000000011100111111 a!2)
                    (and (= drdoom_leaf_47932 #b000)
                         (= drdoom_leaf_78758 #x00)
                         (= drdoom_leaf_3207 #x00)
                         (= drdoom_leaf_45055 #x00)
                         (= drdoom_leaf_10660 #x00)
                         (= drdoom_leaf_79899 #x00)
                         (bvule a!3 #b111111111111111110000)))))
      (a!5 (not (or a!1
                    (bvule #b1000000101101111011101 a!2)
                    (and (= drdoom_leaf_74786 #b00)
                         (= drdoom_leaf_78758 #x00)
                         (= drdoom_leaf_3207 #x00)
                         (= drdoom_leaf_45055 #x00)
                         (= drdoom_leaf_10660 #x00)
                         (= drdoom_leaf_79899 #x00)
                         (bvule a!2 #b1000000001011101000000))))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_56490))))
(define-fun drdoom_leaf_89556 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_114061 (bvneg drdoom_leaf_152978))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_83387
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_155282))))
(define-fun drdoom_leaf_147269 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_88770))))))
(define-fun drdoom_leaf_93728 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000f))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_147269))
(define-fun drdoom_leaf_100750 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_102294 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffff9))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_35548))
(define-fun drdoom_leaf_131942 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000010))
     drdoom_leaf_45055
     drdoom_leaf_71852))
(define-fun drdoom_leaf_132982 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000011))
     drdoom_leaf_10660
     drdoom_leaf_131942))
(define-fun drdoom_leaf_104998 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000012))
     drdoom_leaf_79899
     drdoom_leaf_132982))
(define-fun drdoom_leaf_107741 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x0000000000000009))
     #x00
     drdoom_leaf_83974))
(define-fun drdoom_leaf_138516 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000a))
     #x00
     drdoom_leaf_107741))
(define-fun drdoom_leaf_108400 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000b))
     #x00
     drdoom_leaf_138516))
(define-fun drdoom_leaf_150325 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_3207))
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_10660)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_15166)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_45055)))
                  ((_ zero_extend 56) drdoom_leaf_56861))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_78758)))
                  (bvmul #x0100000000000000
                         ((_ zero_extend 56) drdoom_leaf_79899)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_141538)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_72233 a!4) drdoom_leaf_78215 drdoom_leaf_85998))))))
(define-fun drdoom_leaf_112412 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_150325))
(define-fun drdoom_leaf_114072 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_115819 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000c))
     #x00
     drdoom_leaf_108400))
(define-fun drdoom_leaf_116709 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd drdoom_leaf_83386 (bvneg drdoom_leaf_152978))
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_145458
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_87078))))
(define-fun drdoom_leaf_135994 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000d))
     #x00
     drdoom_leaf_115819))
(define-fun drdoom_leaf_158282 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000e))
     #x00
     drdoom_leaf_135994))
(define-fun drdoom_leaf_121959 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000f))
     #x00
     drdoom_leaf_158282))
(define-fun drdoom_leaf_122711 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_128946 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_36851))
(define-fun drdoom_leaf_138088 () (_ BitVec 64) (bvand drdoom_leaf_72233 #x000000000000000f))
(define-fun drdoom_leaf_145684 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_145732 () (_ BitVec 8) (ite (= drdoom_leaf_137951 (bvadd drdoom_leaf_5382 #x000000000000000f))
     #x00
     drdoom_leaf_83001))
(define-fun drdoom_leaf_152458 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000e))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_75846))
(define-fun drdoom_leaf_152753 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffa))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffff9))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007)))
     #x00
     drdoom_leaf_44182))
(define-fun drdoom_leaf_156757 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffd))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffb))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffc))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_104998))
(define-fun drdoom_leaf_158868 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000d))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000006))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000b))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xffffffffffffffff))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000009))
         (= drdoom_leaf_72233 drdoom_leaf_5382)
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000008))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #xfffffffffffffffe))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000c))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000005))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000003))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000002))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000004))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000001))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x0000000000000007))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_5382 #x000000000000000a)))
     #x00
     drdoom_leaf_58317))
; instance: mask of leaf 10122
(assert (let ((leaf_0 drdoom_leaf_57640) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_83386) (leaf_3 drdoom_leaf_145458)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 56490
(assert (let ((leaf_0 drdoom_leaf_138142) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_28132) (leaf_3 drdoom_leaf_36105)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0010111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 57640
(assert (let ((leaf_0 drdoom_leaf_84058) (leaf_1 drdoom_leaf_78215) (leaf_2 drdoom_leaf_26684) (leaf_3 drdoom_leaf_95696) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_66948) (leaf_6 drdoom_leaf_75155) (leaf_7 drdoom_leaf_126204) (leaf_8 drdoom_leaf_124909) (leaf_9 drdoom_leaf_102346) (leaf_10 drdoom_leaf_113708) (leaf_11 drdoom_leaf_127262)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 14) leaf_9)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_8)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_7))))
      (a!2 (not (and (= leaf_6 #b00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)
                     (= leaf_3 #x00)
                     (= leaf_2 #x00)
                     (= leaf_1 #x00))))
      (a!4 (bvadd (bvadd ((_ zero_extend 13) leaf_9)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_10)))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_8)))))
(let ((a!3 (not (or (and (= leaf_6 #b00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!1 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!1)
                    a!2)))
      (a!5 (not (or (and (= leaf_11 #b000)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!4 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!1)
                    a!2))))
(let ((a!6 (= (bvand (ite (or a!3 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 63103
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 84058
(assert (let ((leaf_0 drdoom_leaf_129462) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_114061) (leaf_3 drdoom_leaf_83387)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 87078
(assert (let ((leaf_0 drdoom_leaf_123577) (leaf_1 drdoom_leaf_78215) (leaf_2 drdoom_leaf_26684) (leaf_3 drdoom_leaf_95696) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_66948) (leaf_6 drdoom_leaf_75155) (leaf_7 drdoom_leaf_126204) (leaf_8 drdoom_leaf_124909) (leaf_9 drdoom_leaf_102346) (leaf_10 drdoom_leaf_113708) (leaf_11 drdoom_leaf_127262)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 14) leaf_9)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_8)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_7))))
      (a!2 (not (and (= leaf_6 #b00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)
                     (= leaf_3 #x00)
                     (= leaf_2 #x00)
                     (= leaf_1 #x00))))
      (a!4 (bvadd (bvadd ((_ zero_extend 13) leaf_9)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_10)))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_8)))))
(let ((a!3 (not (or (and (= leaf_6 #b00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!1 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!1)
                    a!2)))
      (a!5 (not (or (and (= leaf_11 #b000)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!4 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!1)
                    a!2))))
(let ((a!6 (= (bvand (ite (or a!3 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 89556
(assert (let ((leaf_0 drdoom_leaf_155282) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_114061) (leaf_3 drdoom_leaf_83387)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 92927
(assert (let ((leaf_0 drdoom_leaf_131966) (leaf_1 drdoom_leaf_150158) (leaf_2 drdoom_leaf_79668) (leaf_3 drdoom_leaf_36098) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_21524) (leaf_6 drdoom_leaf_3644) (leaf_7 drdoom_leaf_152865) (leaf_8 drdoom_leaf_114537) (leaf_9 drdoom_leaf_16197) (leaf_10 drdoom_leaf_63522) (leaf_11 drdoom_leaf_113893)) (let ((a!1 (bvadd (bvadd (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_9))
                         ((_ zero_extend 14) leaf_8))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_7))))
      (a!2 (not (and (= leaf_6 #b00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)
                     (= leaf_3 #x00)
                     (= leaf_2 #x00)
                     (= leaf_1 #x00))))
      (a!4 (bvadd (bvadd (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_9))
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_10)))
                  ((_ zero_extend 13) leaf_8))))
(let ((a!3 (not (or (and (= leaf_6 #b00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!1 #b1000000001011101000000))
                    a!2
                    (bvule #b1000000101101111011101 a!1))))
      (a!5 (not (or (and (= leaf_11 #b000)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!4 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!1)
                    a!2))))
(let ((a!6 (= (bvand (ite (or a!3 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 116709
(assert (let ((leaf_0 drdoom_leaf_87078) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_83386) (leaf_3 drdoom_leaf_145458)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 117931
(assert (let ((leaf_0 drdoom_leaf_25936) (leaf_1 drdoom_leaf_84765) (leaf_2 drdoom_leaf_27722) (leaf_3 drdoom_leaf_131910)) (let ((a!1 (not (or (and (= leaf_3
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_2 #b111111111111111110000))
                    (bvule #b1000000000011101000111 leaf_0)
                    (not (= leaf_1 #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (and (= leaf_1 #b000000000000000000000000000000000000000000)
                         (bvule leaf_0 #b1000000001011101000000))
                    (bvule #b1000000101101111100101 leaf_0)))))
  (= (bvand (ite (or a!1 a!2) #x0000 #x0000) #xffff) #x0000))))
; instance: mask of leaf 123577
(assert (let ((leaf_0 drdoom_leaf_92927) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_91559) (leaf_3 drdoom_leaf_14043)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 129462
(assert (let ((leaf_0 drdoom_leaf_131966) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_132068) (leaf_3 drdoom_leaf_56861) (leaf_4 drdoom_leaf_79899) (leaf_5 drdoom_leaf_10660) (leaf_6 drdoom_leaf_45055) (leaf_7 drdoom_leaf_3207) (leaf_8 drdoom_leaf_78758) (leaf_9 drdoom_leaf_74786) (leaf_10 drdoom_leaf_40496) (leaf_11 drdoom_leaf_47932)) (let ((a!1 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) leaf_2)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 14) leaf_1))))
      (a!3 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_10))
                         ((_ zero_extend 13) leaf_3))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_1)))))
(let ((a!4 (not (or a!1
                    (bvule #b1000000000011100111111 a!2)
                    (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!3 #b111111111111111110000)))))
      (a!5 (not (or a!1
                    (bvule #b1000000101101111011101 a!2)
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101000000))))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 131966
(assert (let ((leaf_0 drdoom_leaf_117931) (leaf_1 drdoom_leaf_152978) (leaf_2 drdoom_leaf_77074) (leaf_3 drdoom_leaf_45929)) (let ((a!1 (bvule #b1011010 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 138088
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 138142
(assert (let ((leaf_0 drdoom_leaf_131966) (leaf_1 drdoom_leaf_16634) (leaf_2 drdoom_leaf_39672) (leaf_3 drdoom_leaf_66880) (leaf_4 drdoom_leaf_82416)) (let ((a!1 (not (or (and (= leaf_4
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_3 #b111111111111111101000))
                    (bvule #b1000000000011100110111 leaf_1)
                    (not (= leaf_2 #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (and (= leaf_2 #b000000000000000000000000000000000000000000)
                         (bvule leaf_1 #b1000000001011100111000))
                    (not (= leaf_2 #b000000000000000000000000000000000000000000))
                    (bvule #b1000000101101111010101 leaf_1)))))
(let ((a!3 (= (bvand (ite (or a!1 a!2) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!3)))))))
; instance: mask of leaf 155282
(assert (let ((leaf_0 drdoom_leaf_56490) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_132068) (leaf_3 drdoom_leaf_56861) (leaf_4 drdoom_leaf_79899) (leaf_5 drdoom_leaf_10660) (leaf_6 drdoom_leaf_45055) (leaf_7 drdoom_leaf_3207) (leaf_8 drdoom_leaf_78758) (leaf_9 drdoom_leaf_74786) (leaf_10 drdoom_leaf_40496) (leaf_11 drdoom_leaf_47932)) (let ((a!1 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) leaf_2)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 14) leaf_1))))
      (a!3 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_10))
                         ((_ zero_extend 13) leaf_3))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_1)))))
(let ((a!4 (not (or a!1
                    (bvule #b1000000000011100111111 a!2)
                    (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!3 #b111111111111111110000)))))
      (a!5 (not (or a!1
                    (bvule #b1000000101101111011101 a!2)
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101000000))))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: node 84 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffffa a!3) (bvadd a!3 #xfffffffffffffffa)))))))
; instance: node 185 (distinct)
(assert (let ((leaf_0 drdoom_leaf_56490)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 665 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 1022 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 2513 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 3612 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 4276 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000d
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000d)))
  (= a!4 a!5)))))))
; instance: node 4902 (distinct)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 5101 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 5409 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 5635 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000015 leaf_0) (bvadd leaf_0 #x0000000000000015))))
; instance: node 6436 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_5382) (leaf_1 drdoom_leaf_72233)) (= (bvsub (bvadd leaf_0 #x0000000000000008) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001000f))))
; instance: node 7204 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000017 leaf_0) (bvadd leaf_0 #x0000000000000017))))
; instance: node 8393 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffffa leaf_0) (bvadd leaf_0 #xfffffffffffffffa))))
; instance: node 8453 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000010 leaf_0) (bvadd leaf_0 #x0000000000000010))))
; instance: rule 0 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000001000000)
                (not (= ((_ extract 31 24) x0) #x00)))))
  (not a!1))))
; instance: node 8980 (extract, rule 0) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000001000000))
; instance: node 9430 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10122)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 9861 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 9998 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 11264 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000004 a!3) (bvadd a!3 #x0000000000000004)))))))
; instance: node 11623 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: rule 1 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000010000000000)
                (not (= ((_ extract 47 40) x0) #x00)))))
  (not a!1))))
; instance: node 13434 (extract, rule 1) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000010000000000))
; instance: node 13770 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000009
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000009)))
  (= a!4 a!5)))))))
; instance: node 13829 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 13903 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_5382) (leaf_1 drdoom_leaf_72233)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001000f))))
; instance: node 14250 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 16024 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffffd leaf_0) (bvadd leaf_0 #xfffffffffffffffd))))
; instance: node 17492 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 18034 (distinct)
(assert (let ((leaf_0 drdoom_leaf_145684)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_152865) (x1 drdoom_leaf_16197) (x2 drdoom_leaf_114537) (y0 ((_ zero_extend 16) drdoom_leaf_152865)) (y1 ((_ zero_extend 14) drdoom_leaf_16197)) (y2 ((_ zero_extend 14) drdoom_leaf_114537))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 18253 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_152865)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 18253 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_16197)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 18253 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_16197)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 18253 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_114537)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 18253 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_114537)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 18253 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_152865) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_114537)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_1))
                         ((_ zero_extend 14) leaf_2))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 18698 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 18706 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 19117 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 19195 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 19216 (distinct)
(assert (let ((leaf_0 drdoom_leaf_78475)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 19546 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 19747 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 20599 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffffb a!3) (bvadd a!3 #xfffffffffffffffb)))))))
; instance: node 20636 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000012 leaf_0) (bvadd leaf_0 #x0000000000000012))))
; instance: node 21569 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000003 a!3) (bvadd a!3 #x0000000000000003)))))))
; instance: node 23130 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000b
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000b)))
  (= a!4 a!5)))))))
; instance: node 25078 (extract)
(assert (= #x00 ((_ extract 7 0) #x00000000000000000000000000000000)))
; instance: node 25229 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 25357 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffff9 leaf_0) (bvadd leaf_0 #xfffffffffffffff9))))
; instance: node 28027 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000002 a!3) (bvadd a!3 #x0000000000000002)))))))
; instance: node 28748 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_132068) (x1 drdoom_leaf_141538) (x2 drdoom_leaf_56861) (y0 ((_ zero_extend 16) drdoom_leaf_132068)) (y1 ((_ zero_extend 14) drdoom_leaf_141538)) (y2 ((_ zero_extend 14) drdoom_leaf_56861))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 29141 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_132068)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 29141 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_141538)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 29141 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_141538)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 29141 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_56861)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 29141 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_56861)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 29141 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_132068) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_56861)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_2)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) leaf_0)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 14) leaf_1)))))
  (= a!1 a!2))))
; instance: node 30596 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffffe leaf_0) (bvadd leaf_0 #xfffffffffffffffe))))
; instance: node 31442 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 32715 (distinct)
(assert (let ((leaf_0 drdoom_leaf_116709)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 34024 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000008
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008)))
  (= a!4 a!5)))))))
; instance: node 35745 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 37015 (distinct)
(assert (let ((leaf_0 drdoom_leaf_89556)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 37618 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 38098 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000a
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000a)))
  (= a!4 a!5)))))))
; instance: node 41405 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_5382) (leaf_1 drdoom_leaf_72233)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010007))))
; instance: node 41850 (distinct)
(assert (let ((leaf_0 drdoom_leaf_115938) (leaf_1 drdoom_leaf_73066) (leaf_2 drdoom_leaf_78465) (leaf_3 drdoom_leaf_125586) (leaf_4 drdoom_leaf_85070) (leaf_5 drdoom_leaf_46524) (leaf_6 drdoom_leaf_56733) (leaf_7 drdoom_leaf_48387)) (let ((a!1 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0000000001000000
                                   ((_ zero_extend 56) leaf_3)))
                     (bvadd a!3
                            (bvmul #x0000000001000000
                                   ((_ zero_extend 56) leaf_3))))))
  (= a!4 false)))))))
; instance: node 41875 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x0000000000010007) (bvadd leaf_0 #xfffffffffffefff9))))
; instance: node 42718 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158) (leaf_8 drdoom_leaf_72233)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvneg leaf_8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008))
      (a!7 (bvadd (bvadd (bvadd a!6 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000001000f)))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9)) a!7)))))))
; instance: node 43117 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_48387) (x1 drdoom_leaf_56733) (x2 drdoom_leaf_46524) (x3 drdoom_leaf_85070) (x4 drdoom_leaf_125586) (x5 drdoom_leaf_78465) (x6 drdoom_leaf_73066) (x7 drdoom_leaf_115938) (y0 ((_ zero_extend 56) drdoom_leaf_48387)) (y1 ((_ zero_extend 56) drdoom_leaf_56733)) (y2 ((_ zero_extend 56) drdoom_leaf_46524)) (y3 ((_ zero_extend 56) drdoom_leaf_85070)) (y4 ((_ zero_extend 56) drdoom_leaf_125586)) (y5 ((_ zero_extend 56) drdoom_leaf_78465)) (y6 ((_ zero_extend 56) drdoom_leaf_73066)) (y7 ((_ zero_extend 56) drdoom_leaf_115938))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 44408 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_48387)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 44408 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_56733)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 44408 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_56733)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_46524)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 44408 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_46524)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_85070)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 44408 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_85070)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_125586)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 44408 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_125586)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_78465)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 44408 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_78465)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_73066)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 44408 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_73066)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_115938)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 44408 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_115938)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 44408 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_48387) (leaf_1 drdoom_leaf_56733) (leaf_2 drdoom_leaf_46524) (leaf_3 drdoom_leaf_85070) (leaf_4 drdoom_leaf_125586) (leaf_5 drdoom_leaf_78465) (leaf_6 drdoom_leaf_73066) (leaf_7 drdoom_leaf_115938)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  ((_ zero_extend 56) leaf_7))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))))))
; instance: node 45067 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 46746 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000001 a!3) (bvadd a!3 #x0000000000000001)))))))
; instance: node 48328 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899) (leaf_8 drdoom_leaf_72233)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))))
      (a!5 (bvadd (bvadd (bvadd a!2 (bvneg leaf_8))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000008))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000001000f)))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9)) a!6)))))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_150158) (x1 drdoom_leaf_79668) (x2 drdoom_leaf_36098) (x3 drdoom_leaf_85313) (x4 drdoom_leaf_21524) (x5 drdoom_leaf_47276) (x6 drdoom_leaf_16197) (x7 drdoom_leaf_114537) (y0 ((_ zero_extend 56) drdoom_leaf_150158)) (y1 ((_ zero_extend 56) drdoom_leaf_79668)) (y2 ((_ zero_extend 56) drdoom_leaf_36098)) (y3 ((_ zero_extend 56) drdoom_leaf_85313)) (y4 ((_ zero_extend 56) drdoom_leaf_21524)) (y5 ((_ zero_extend 56) drdoom_leaf_47276)) (y6 ((_ zero_extend 56) drdoom_leaf_16197)) (y7 ((_ zero_extend 56) drdoom_leaf_114537))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 52048 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_150158)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 52048 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_79668)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 52048 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_79668)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_36098)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 52048 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_36098)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_85313)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 52048 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_85313)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_21524)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 52048 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_21524)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_47276)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 52048 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_47276)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_16197)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 52048 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_16197)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_114537)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 52048 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_114537)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 52048 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_150158) (leaf_1 drdoom_leaf_79668) (leaf_2 drdoom_leaf_36098) (leaf_3 drdoom_leaf_85313) (leaf_4 drdoom_leaf_21524) (leaf_5 drdoom_leaf_47276) (leaf_6 drdoom_leaf_16197) (leaf_7 drdoom_leaf_114537)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  ((_ zero_extend 56) leaf_7))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))))))
; instance: node 52592 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000e
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000e)))
  (= a!4 a!5)))))))
; instance: node 52770 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_77074) (leaf_1 drdoom_leaf_152978)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0001111))))
; instance: node 53506 (distinct)
(assert (= (distinct #x0000000000000000 #x0000000000000000) false))
; instance: rule 4 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000001000000000000000000000000)
                (not (= ((_ extract 103 96) x0) #x00)))))
  (not a!1))))
; instance: node 53734 (extract, rule 4) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000001000000000000000000000000))
; instance: node 54769 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: node 55122 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000011 leaf_0) (bvadd leaf_0 #x0000000000000011))))
; instance: node 56629 (distinct)
(assert (let ((leaf_0 drdoom_leaf_25936) (leaf_1 drdoom_leaf_84765) (leaf_2 drdoom_leaf_27722) (leaf_3 drdoom_leaf_131910) (leaf_4 drdoom_leaf_152978) (leaf_5 drdoom_leaf_77074) (leaf_6 drdoom_leaf_45929) (leaf_7 drdoom_leaf_150158) (leaf_8 drdoom_leaf_79668) (leaf_9 drdoom_leaf_36098) (leaf_10 drdoom_leaf_85313) (leaf_11 drdoom_leaf_21524) (leaf_12 drdoom_leaf_3644) (leaf_13 drdoom_leaf_152865) (leaf_14 drdoom_leaf_114537) (leaf_15 drdoom_leaf_16197) (leaf_16 drdoom_leaf_63522) (leaf_17 drdoom_leaf_113893) (leaf_18 drdoom_leaf_91559) (leaf_19 drdoom_leaf_14043) (leaf_20 drdoom_leaf_78215) (leaf_21 drdoom_leaf_26684) (leaf_22 drdoom_leaf_95696) (leaf_23 drdoom_leaf_111257) (leaf_24 drdoom_leaf_66948) (leaf_25 drdoom_leaf_75155) (leaf_26 drdoom_leaf_126204) (leaf_27 drdoom_leaf_124909) (leaf_28 drdoom_leaf_102346) (leaf_29 drdoom_leaf_113708) (leaf_30 drdoom_leaf_127262) (leaf_31 drdoom_leaf_83386) (leaf_32 drdoom_leaf_145458)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_31 (bvneg leaf_4)) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 14) leaf_28)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_27)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_26))))
      (a!4 (not (and (= leaf_25 #b00)
                     (= leaf_24 #x00)
                     (= leaf_23 #x00)
                     (= leaf_22 #x00)
                     (= leaf_21 #x00)
                     (= leaf_20 #x00))))
      (a!6 (bvadd (bvadd ((_ zero_extend 13) leaf_28)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_29)))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_27))))
      (a!8 (bvule #b1010010 (bvadd (bvadd leaf_18 (bvneg leaf_4)) #b0001111)))
      (a!10 (bvadd (bvadd (bvmul #b0000000000000100000000
                                 ((_ zero_extend 14) leaf_15))
                          ((_ zero_extend 14) leaf_14))
                   (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_13))))
      (a!11 (not (and (= leaf_12 #b00)
                      (= leaf_11 #x00)
                      (= leaf_10 #x00)
                      (= leaf_9 #x00)
                      (= leaf_8 #x00)
                      (= leaf_7 #x00))))
      (a!13 (bvadd (bvadd (bvmul #b000000000000100000000
                                 ((_ zero_extend 13) leaf_15))
                          (bvmul #b000010000000000000000
                                 ((_ zero_extend 16) leaf_16)))
                   ((_ zero_extend 13) leaf_14)))
      (a!15 (bvule #b1011010 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b0001111)))
      (a!17 (not (or (and (= leaf_3
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_2 #b111111111111111110000))
                     (bvule #b1000000000011101000111 leaf_0)
                     (not (= leaf_1
                             #b000000000000000000000000000000000000000000)))))
      (a!18 (not (or (not (= leaf_1
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_1
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_0 #b1000000001011101000000))
                     (bvule #b1000000101101111100101 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_32
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!5 (not (or (and (= leaf_25 #b00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)
                         (bvule a!3 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!3)
                    a!4)))
      (a!7 (not (or (and (= leaf_30 #b000)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)
                         (bvule a!6 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!3)
                    a!4)))
      (a!9 (not (or (not (= leaf_19
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!12 (not (or (and (= leaf_12 #b00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (= leaf_9 #x00)
                          (= leaf_8 #x00)
                          (= leaf_7 #x00)
                          (bvule a!10 #b1000000001011101000000))
                     a!11
                     (bvule #b1000000101101111011101 a!10))))
      (a!14 (not (or (and (= leaf_17 #b000)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (= leaf_9 #x00)
                          (= leaf_8 #x00)
                          (= leaf_7 #x00)
                          (bvule a!13 #b111111111111111110000))
                     (bvule #b1000000000011100111111 a!10)
                     a!11)))
      (a!16 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!15))))
(let ((a!19 (or a!2 (or a!5 a!7) a!9 (or a!12 a!14) a!16 (or a!17 a!18))))
  (= (distinct a!19 a!19) false))))))
; instance: node 57016 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_83386) (leaf_1 drdoom_leaf_152978)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0000111))))
; instance: rule 5 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000010000000000000000000000)
                (not (= ((_ extract 95 88) x0) #x00)))))
  (not a!1))))
; instance: node 57244 (extract, rule 5) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000010000000000000000000000))
; instance: node 57293 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 57301 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: node 58188 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffff9 a!3) (bvadd a!3 #xfffffffffffffff9)))))))
; instance: node 58359 (extract)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))))))
  (= a!4 leaf_0)))))))
; instance: node 60124 (distinct)
(assert (let ((leaf_0 drdoom_leaf_18843)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 6 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000100000000000000000000000000)
                (not (= ((_ extract 111 104) x0) #x00)))))
  (not a!1))))
; instance: node 61466 (extract, rule 6) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000100000000000000000000000000))
; instance: node 62331 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000009
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000009)))
  (= a!4 a!5)))))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_78215) (x1 drdoom_leaf_26684) (x2 drdoom_leaf_95696) (x3 drdoom_leaf_111257) (x4 drdoom_leaf_66948) (x5 drdoom_leaf_44579) (x6 drdoom_leaf_124909) (x7 drdoom_leaf_102346) (y0 ((_ zero_extend 56) drdoom_leaf_78215)) (y1 ((_ zero_extend 56) drdoom_leaf_26684)) (y2 ((_ zero_extend 56) drdoom_leaf_95696)) (y3 ((_ zero_extend 56) drdoom_leaf_111257)) (y4 ((_ zero_extend 56) drdoom_leaf_66948)) (y5 ((_ zero_extend 56) drdoom_leaf_44579)) (y6 ((_ zero_extend 56) drdoom_leaf_124909)) (y7 ((_ zero_extend 56) drdoom_leaf_102346))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 64869 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_78215)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 64869 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_26684)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 64869 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_26684)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_95696)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 64869 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_95696)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_111257)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 64869 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_111257)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_66948)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 64869 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_66948)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_44579)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 64869 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_44579)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_124909)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 64869 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_124909)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_102346)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 64869 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_102346)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 64869 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_78215) (leaf_1 drdoom_leaf_26684) (leaf_2 drdoom_leaf_95696) (leaf_3 drdoom_leaf_111257) (leaf_4 drdoom_leaf_66948) (leaf_5 drdoom_leaf_44579) (leaf_6 drdoom_leaf_124909) (leaf_7 drdoom_leaf_102346)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd (bvadd a!5 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7)) a!6))))))
; instance: node 66386 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 66487 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28132) (leaf_1 drdoom_leaf_152978)) (= (bvadd #b0010111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0010111))))
; instance: node 68688 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000f
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000f)))
  (= a!4 a!5)))))))
; instance: node 68794 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000007 a!3) (bvadd a!3 #x0000000000000007)))))))
; instance: node 69908 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 71315 (distinct)
(assert (let ((leaf_0 drdoom_leaf_8124)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 72048 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215) (leaf_8 drdoom_leaf_72233)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))))
      (a!4 (bvadd (bvadd (bvadd a!1 (bvneg leaf_8))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))))
      (a!5 (bvadd (bvadd (bvadd a!4 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvsub a!3 (bvadd leaf_8 #xfffffffffffefff9))
     (bvadd a!5 #x0000000000010007)))))))
; instance: node 74276 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000005 a!3) (bvadd a!3 #x0000000000000005)))))))
; instance: node 74327 (distinct)
(assert (let ((leaf_0 drdoom_leaf_122711)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_126204) (x1 drdoom_leaf_124909) (x2 drdoom_leaf_102346) (y0 ((_ zero_extend 16) drdoom_leaf_126204)) (y1 ((_ zero_extend 14) drdoom_leaf_124909)) (y2 ((_ zero_extend 14) drdoom_leaf_102346))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 75573 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_126204)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 75573 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_124909)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 75573 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_124909)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 75573 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_102346)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 75573 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_102346)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 75573 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_126204) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_102346)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_2)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_1)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 75906 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000e
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000e)))
  (= a!4 a!5)))))))
; instance: node 76392 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 76542 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000004b)
   (bvadd leaf_0 #x000000000031004b))))
; instance: node 78002 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xffffffffffffffff leaf_0) (bvadd leaf_0 #xffffffffffffffff))))
; instance: node 78174 (distinct)
(assert (let ((leaf_0 drdoom_leaf_80142) (leaf_1 drdoom_leaf_80249) (leaf_2 drdoom_leaf_301) (leaf_3 drdoom_leaf_61816) (leaf_4 drdoom_leaf_12687) (leaf_5 drdoom_leaf_35400) (leaf_6 drdoom_leaf_74100) (leaf_7 drdoom_leaf_62652)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0000000000000100
                                   ((_ zero_extend 56) leaf_1)))
                     (bvadd a!3
                            (bvmul #x0000000000000100
                                   ((_ zero_extend 56) leaf_1))))))
  (= a!4 false)))))))
; instance: node 78232 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 78714 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_12157)) (= (bvadd #xffffffffffcf0017 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcf0017))))
; instance: node 78724 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 79284 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114061) (leaf_1 drdoom_leaf_152978)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0001111))))
; instance: node 79408 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 79434 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #x0000000000000006 a!3) (bvadd a!3 #x0000000000000006)))))))
; instance: node 80628 (distinct)
(assert (let ((leaf_0 drdoom_leaf_23292)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 82466 (distinct)
(assert (let ((leaf_0 drdoom_leaf_62930)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 83477 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000016 leaf_0) (bvadd leaf_0 #x0000000000000016))))
; instance: rule 7 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x01000000000000000000000000000000)
                (not (= ((_ extract 127 120) x0) #x00)))))
  (not a!1))))
; instance: node 83924 (extract, rule 7) bound 0
(assert (bvult #x00000000000000000000000000000000 #x01000000000000000000000000000000))
; instance: node 87118 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157) (leaf_1 drdoom_leaf_102346) (leaf_2 drdoom_leaf_124909) (leaf_3 drdoom_leaf_44579) (leaf_4 drdoom_leaf_66948) (leaf_5 drdoom_leaf_111257) (leaf_6 drdoom_leaf_95696) (leaf_7 drdoom_leaf_26684) (leaf_8 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4))))
      (a!4 (bvadd (bvadd (bvneg leaf_0)
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_1))))
(let ((a!7 (bvadd (bvadd a!6
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
  (= (bvadd #xffffffffffcf0007 (bvneg leaf_0) a!3)
     (bvadd a!7 #xffffffffffcf0007))))))))
; instance: rule 8 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000000000100)
                (not (= ((_ extract 15 8) x0) #x00)))))
  (not a!1))))
; instance: node 87297 (extract, rule 8) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000000000100))
; instance: node 87609 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffffc a!3) (bvadd a!3 #xfffffffffffffffc)))))))
; instance: node 88843 (distinct)
(assert (let ((leaf_0 drdoom_leaf_25936) (leaf_1 drdoom_leaf_84765) (leaf_2 drdoom_leaf_27722) (leaf_3 drdoom_leaf_131910) (leaf_4 drdoom_leaf_152978) (leaf_5 drdoom_leaf_77074) (leaf_6 drdoom_leaf_45929) (leaf_7 drdoom_leaf_141538) (leaf_8 drdoom_leaf_132068) (leaf_9 drdoom_leaf_56861) (leaf_10 drdoom_leaf_79899) (leaf_11 drdoom_leaf_10660) (leaf_12 drdoom_leaf_45055) (leaf_13 drdoom_leaf_3207) (leaf_14 drdoom_leaf_78758) (leaf_15 drdoom_leaf_74786) (leaf_16 drdoom_leaf_40496) (leaf_17 drdoom_leaf_47932) (leaf_18 drdoom_leaf_114061) (leaf_19 drdoom_leaf_83387) (leaf_20 drdoom_leaf_78215) (leaf_21 drdoom_leaf_26684) (leaf_22 drdoom_leaf_95696) (leaf_23 drdoom_leaf_111257) (leaf_24 drdoom_leaf_66948) (leaf_25 drdoom_leaf_75155) (leaf_26 drdoom_leaf_126204) (leaf_27 drdoom_leaf_124909) (leaf_28 drdoom_leaf_102346) (leaf_29 drdoom_leaf_113708) (leaf_30 drdoom_leaf_127262) (leaf_31 drdoom_leaf_83386) (leaf_32 drdoom_leaf_145458)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_31 (bvneg leaf_4)) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 14) leaf_28)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_27)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_26))))
      (a!4 (not (and (= leaf_25 #b00)
                     (= leaf_24 #x00)
                     (= leaf_23 #x00)
                     (= leaf_22 #x00)
                     (= leaf_21 #x00)
                     (= leaf_20 #x00))))
      (a!6 (bvadd (bvadd ((_ zero_extend 13) leaf_28)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_29)))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_27))))
      (a!8 (bvule #b1010010 (bvadd (bvadd leaf_18 (bvneg leaf_4)) #b0001111)))
      (a!10 (not (and (= leaf_15 #b00)
                      (= leaf_14 #x00)
                      (= leaf_13 #x00)
                      (= leaf_12 #x00)
                      (= leaf_11 #x00)
                      (= leaf_10 #x00))))
      (a!11 (bvadd (bvadd ((_ zero_extend 14) leaf_9)
                          (bvmul #b0000010000000000000000
                                 ((_ zero_extend 16) leaf_8)))
                   (bvmul #b0000000000000100000000 ((_ zero_extend 14) leaf_7))))
      (a!12 (bvadd (bvadd (bvmul #b000010000000000000000
                                 ((_ zero_extend 16) leaf_16))
                          ((_ zero_extend 13) leaf_9))
                   (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_7))))
      (a!15 (bvule #b1011010 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b0001111)))
      (a!17 (not (or (and (= leaf_3
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_2 #b111111111111111110000))
                     (bvule #b1000000000011101000111 leaf_0)
                     (not (= leaf_1
                             #b000000000000000000000000000000000000000000)))))
      (a!18 (not (or (not (= leaf_1
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_1
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_0 #b1000000001011101000000))
                     (bvule #b1000000101101111100101 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_32
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!5 (not (or (and (= leaf_25 #b00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)
                         (bvule a!3 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!3)
                    a!4)))
      (a!7 (not (or (and (= leaf_30 #b000)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)
                         (bvule a!6 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!3)
                    a!4)))
      (a!9 (not (or (not (= leaf_19
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!13 (not (or a!10
                     (bvule #b1000000000011100111111 a!11)
                     (and (= leaf_17 #b000)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (bvule a!12 #b111111111111111110000)))))
      (a!14 (not (or a!10
                     (bvule #b1000000101101111011101 a!11)
                     (and (= leaf_15 #b00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (bvule a!11 #b1000000001011101000000)))))
      (a!16 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!15))))
(let ((a!19 (or a!2 (or a!5 a!7) a!9 (or a!13 a!14) a!16 (or a!17 a!18))))
  (= (distinct a!19 a!19) false))))))
; instance: node 88875 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffffb leaf_0) (bvadd leaf_0 #xfffffffffffffffb))))
; instance: rule 9 (concat)
(assert (let ((x0 drdoom_leaf_113708) (x1 drdoom_leaf_124909) (x2 drdoom_leaf_102346) (y0 ((_ zero_extend 16) drdoom_leaf_113708)) (y1 ((_ zero_extend 13) drdoom_leaf_124909)) (y2 ((_ zero_extend 13) drdoom_leaf_102346))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 89830 (concat, rule 9) link 0
(assert (let ((leaf_0 drdoom_leaf_113708)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 89830 (concat, rule 9) link 1
(assert (let ((leaf_1 drdoom_leaf_124909)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 89830 (concat, rule 9) bound 1
(assert (let ((leaf_1 drdoom_leaf_124909)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 89830 (concat, rule 9) link 2
(assert (let ((leaf_2 drdoom_leaf_102346)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 89830 (concat, rule 9) bound 2
(assert (let ((leaf_2 drdoom_leaf_102346)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 89830 (concat, rule 9) recombine
(assert (let ((leaf_0 drdoom_leaf_113708) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_102346)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 13) leaf_2)
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_0)))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_1)))))
  (= a!1 a!2))))
; instance: node 90749 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_23546) (x1 drdoom_leaf_61660) (x2 drdoom_leaf_16780) (x3 drdoom_leaf_9532) (x4 drdoom_leaf_31658) (x5 drdoom_leaf_33868) (x6 drdoom_leaf_10794) (x7 drdoom_leaf_71185) (y0 ((_ zero_extend 56) drdoom_leaf_23546)) (y1 ((_ zero_extend 56) drdoom_leaf_61660)) (y2 ((_ zero_extend 56) drdoom_leaf_16780)) (y3 ((_ zero_extend 56) drdoom_leaf_9532)) (y4 ((_ zero_extend 56) drdoom_leaf_31658)) (y5 ((_ zero_extend 56) drdoom_leaf_33868)) (y6 ((_ zero_extend 56) drdoom_leaf_10794)) (y7 ((_ zero_extend 56) drdoom_leaf_71185))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 91832 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_23546)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 91832 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_61660)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 91832 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_61660)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_16780)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 91832 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_16780)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_9532)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 91832 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_9532)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_31658)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 91832 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_31658)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_33868)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 91832 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_33868)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_10794)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 91832 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_10794)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_71185)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 91832 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_71185)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 91832 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_23546) (leaf_1 drdoom_leaf_61660) (leaf_2 drdoom_leaf_16780) (leaf_3 drdoom_leaf_9532) (leaf_4 drdoom_leaf_31658) (leaf_5 drdoom_leaf_33868) (leaf_6 drdoom_leaf_10794) (leaf_7 drdoom_leaf_71185)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 ((_ zero_extend 56) leaf_7))))))))
; instance: rule 10 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000001000000000000)
                (not (= ((_ extract 55 48) x0) #x00)))))
  (not a!1))))
; instance: node 92462 (extract, rule 10) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000001000000000000))
; instance: node 94862 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffffe a!3) (bvadd a!3 #xfffffffffffffffe)))))))
; instance: node 95687 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000013 leaf_0) (bvadd leaf_0 #x0000000000000013))))
; instance: node 97130 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xfffffffffffffffd a!3) (bvadd a!3 #xfffffffffffffffd)))))))
; instance: node 99386 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000f
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000f)))
  (= a!4 a!5)))))))
; instance: rule 9 (concat)
(assert (let ((x0 drdoom_leaf_40496) (x1 drdoom_leaf_141538) (x2 drdoom_leaf_56861) (y0 ((_ zero_extend 16) drdoom_leaf_40496)) (y1 ((_ zero_extend 13) drdoom_leaf_141538)) (y2 ((_ zero_extend 13) drdoom_leaf_56861))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 100123 (concat, rule 9) link 0
(assert (let ((leaf_0 drdoom_leaf_40496)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 100123 (concat, rule 9) link 1
(assert (let ((leaf_1 drdoom_leaf_141538)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 100123 (concat, rule 9) bound 1
(assert (let ((leaf_1 drdoom_leaf_141538)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 100123 (concat, rule 9) link 2
(assert (let ((leaf_2 drdoom_leaf_56861)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 100123 (concat, rule 9) bound 2
(assert (let ((leaf_2 drdoom_leaf_56861)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 100123 (concat, rule 9) recombine
(assert (let ((leaf_0 drdoom_leaf_40496) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_56861)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_0))
                         ((_ zero_extend 13) leaf_2))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_1)))))
  (= a!1 a!2))))
; instance: node 100165 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x000000000001000f) (bvadd leaf_0 #xfffffffffffefff1))))
; instance: node 100595 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x000000000000000c
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000c)))
  (= a!4 a!5)))))))
; instance: node 100765 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000a
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000a)))
  (= a!4 a!5)))))))
; instance: node 101098 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_91559) (leaf_1 drdoom_leaf_152978)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0001111))))
; instance: node 104417 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 104461 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000c
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000c)))
  (= a!4 a!5)))))))
; instance: node 106886 (distinct)
(assert (let ((leaf_0 drdoom_leaf_93728) (leaf_1 drdoom_leaf_152458) (leaf_2 drdoom_leaf_61413) (leaf_3 drdoom_leaf_112412) (leaf_4 drdoom_leaf_54471) (leaf_5 drdoom_leaf_20595) (leaf_6 drdoom_leaf_88853) (leaf_7 drdoom_leaf_152753)) (let ((a!1 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: rule 11 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000100000000000000)
                (not (= ((_ extract 63 56) x0) #x00)))))
  (not a!1))))
; instance: node 107176 (extract, rule 11) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000100000000000000))
; instance: node 108977 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157) (leaf_1 drdoom_leaf_114537) (leaf_2 drdoom_leaf_16197) (leaf_3 drdoom_leaf_47276) (leaf_4 drdoom_leaf_21524) (leaf_5 drdoom_leaf_85313) (leaf_6 drdoom_leaf_36098) (leaf_7 drdoom_leaf_79668) (leaf_8 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvadd (bvadd (bvneg leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_1)))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #xffffffffffcf000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
      (a!8 (bvadd (bvadd (bvadd a!7 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  #xffffffffffcf000f)))
  (= a!4 a!8)))))))
; instance: rule 12 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000001000000000000000000)
                (not (= ((_ extract 79 72) x0) #x00)))))
  (not a!1))))
; instance: node 111299 (extract, rule 12) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000001000000000000000000))
; instance: node 112499 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 113299 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd #xffffffffffffffff a!3) (bvadd a!3 #xffffffffffffffff)))))))
; instance: node 114474 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000b
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000b)))
  (= a!4 a!5)))))))
; instance: rule 13 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000010000000000000000)
                (not (= ((_ extract 71 64) x0) #x00)))))
  (not a!1))))
; instance: node 114854 (extract, rule 13) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000010000000000000000))
; instance: node 114995 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 116486 (distinct)
(assert (let ((leaf_0 drdoom_leaf_121959)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 119448 (distinct)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 119500 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157) (leaf_1 drdoom_leaf_56861) (leaf_2 drdoom_leaf_141538) (leaf_3 drdoom_leaf_15166) (leaf_4 drdoom_leaf_78758) (leaf_5 drdoom_leaf_3207) (leaf_6 drdoom_leaf_45055) (leaf_7 drdoom_leaf_10660) (leaf_8 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3))))
      (a!5 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvneg leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_1)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8))))
      (a!7 (bvadd (bvadd (bvadd a!6 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
(let ((a!4 (bvadd #xffffffffffcf000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  #xffffffffffcf000f)))
  (= a!4 a!8)))))))
; instance: node 122658 (distinct)
(assert (let ((leaf_0 drdoom_leaf_25936) (leaf_1 drdoom_leaf_84765) (leaf_2 drdoom_leaf_27722) (leaf_3 drdoom_leaf_131910) (leaf_4 drdoom_leaf_152978) (leaf_5 drdoom_leaf_77074) (leaf_6 drdoom_leaf_45929) (leaf_7 drdoom_leaf_16634) (leaf_8 drdoom_leaf_39672) (leaf_9 drdoom_leaf_66880) (leaf_10 drdoom_leaf_82416) (leaf_11 drdoom_leaf_28132) (leaf_12 drdoom_leaf_36105) (leaf_13 drdoom_leaf_141538) (leaf_14 drdoom_leaf_132068) (leaf_15 drdoom_leaf_56861) (leaf_16 drdoom_leaf_79899) (leaf_17 drdoom_leaf_10660) (leaf_18 drdoom_leaf_45055) (leaf_19 drdoom_leaf_3207) (leaf_20 drdoom_leaf_78758) (leaf_21 drdoom_leaf_74786) (leaf_22 drdoom_leaf_40496) (leaf_23 drdoom_leaf_47932) (leaf_24 drdoom_leaf_114061) (leaf_25 drdoom_leaf_83387)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_24 (bvneg leaf_4)) #b0001111)))
      (a!3 (not (and (= leaf_21 #b00)
                     (= leaf_20 #x00)
                     (= leaf_19 #x00)
                     (= leaf_18 #x00)
                     (= leaf_17 #x00)
                     (= leaf_16 #x00))))
      (a!4 (bvadd (bvadd ((_ zero_extend 14) leaf_15)
                         (bvmul #b0000010000000000000000
                                ((_ zero_extend 16) leaf_14)))
                  (bvmul #b0000000000000100000000 ((_ zero_extend 14) leaf_13))))
      (a!5 (bvadd (bvadd (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_22))
                         ((_ zero_extend 13) leaf_15))
                  (bvmul #b000000000000100000000 ((_ zero_extend 13) leaf_13))))
      (a!8 (bvule #b1010010 (bvadd (bvadd leaf_11 (bvneg leaf_4)) #b0010111)))
      (a!10 (not (or (and (= leaf_10
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_9 #b111111111111111101000))
                     (bvule #b1000000000011100110111 leaf_7)
                     (not (= leaf_8
                             #b000000000000000000000000000000000000000000)))))
      (a!11 (not (or (and (= leaf_8
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_7 #b1000000001011100111000))
                     (not (= leaf_8
                             #b000000000000000000000000000000000000000000))
                     (bvule #b1000000101101111010101 leaf_7))))
      (a!12 (bvule #b1011010 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b0001111)))
      (a!14 (not (or (and (= leaf_3
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_2 #b111111111111111110000))
                     (bvule #b1000000000011101000111 leaf_0)
                     (not (= leaf_1
                             #b000000000000000000000000000000000000000000)))))
      (a!15 (not (or (not (= leaf_1
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_1
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_0 #b1000000001011101000000))
                     (bvule #b1000000101101111100101 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_25
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!6 (not (or a!3
                    (bvule #b1000000000011100111111 a!4)
                    (and (= leaf_23 #b000)
                         (= leaf_20 #x00)
                         (= leaf_19 #x00)
                         (= leaf_18 #x00)
                         (= leaf_17 #x00)
                         (= leaf_16 #x00)
                         (bvule a!5 #b111111111111111110000)))))
      (a!7 (not (or a!3
                    (bvule #b1000000101101111011101 a!4)
                    (and (= leaf_21 #b00)
                         (= leaf_20 #x00)
                         (= leaf_19 #x00)
                         (= leaf_18 #x00)
                         (= leaf_17 #x00)
                         (= leaf_16 #x00)
                         (bvule a!4 #b1000000001011101000000)))))
      (a!9 (not (or (not (= leaf_12
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!13 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12))))
(let ((a!16 (or a!2 (or a!6 a!7) a!9 (or a!10 a!11) a!13 (or a!14 a!15))))
  (= (distinct a!16 a!16) false))))))
; instance: node 122827 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_152978)) (= (bvmul #b1111111 leaf_0) (bvneg leaf_0))))
; instance: rule 14 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000000010000)
                (not (= ((_ extract 23 16) x0) #x00)))))
  (not a!1))))
; instance: node 122952 (extract, rule 14) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000000010000))
; instance: node 124843 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 124874 (distinct)
(assert (let ((leaf_0 drdoom_leaf_100750)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 125090 (distinct)
(assert (let ((leaf_0 drdoom_leaf_71185) (leaf_1 drdoom_leaf_10794) (leaf_2 drdoom_leaf_33868) (leaf_3 drdoom_leaf_31658) (leaf_4 drdoom_leaf_9532) (leaf_5 drdoom_leaf_16780) (leaf_6 drdoom_leaf_61660) (leaf_7 drdoom_leaf_23546)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (distinct (bvadd a!3 ((_ zero_extend 56) leaf_0))
               (bvadd a!3 ((_ zero_extend 56) leaf_0)))
     false))))))
; instance: node 127271 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_152753) (x1 drdoom_leaf_88853) (x2 drdoom_leaf_20595) (x3 drdoom_leaf_54471) (x4 drdoom_leaf_112412) (x5 drdoom_leaf_61413) (x6 drdoom_leaf_152458) (x7 drdoom_leaf_93728) (y0 ((_ zero_extend 56) drdoom_leaf_152753)) (y1 ((_ zero_extend 56) drdoom_leaf_88853)) (y2 ((_ zero_extend 56) drdoom_leaf_20595)) (y3 ((_ zero_extend 56) drdoom_leaf_54471)) (y4 ((_ zero_extend 56) drdoom_leaf_112412)) (y5 ((_ zero_extend 56) drdoom_leaf_61413)) (y6 ((_ zero_extend 56) drdoom_leaf_152458)) (y7 ((_ zero_extend 56) drdoom_leaf_93728))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 131513 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_152753)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 131513 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_88853)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 131513 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_88853)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_20595)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 131513 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_20595)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_54471)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 131513 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_54471)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_112412)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 131513 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_112412)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_61413)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 131513 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_61413)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_152458)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 131513 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_152458)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_93728)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 131513 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_93728)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 131513 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_152753) (leaf_1 drdoom_leaf_88853) (leaf_2 drdoom_leaf_20595) (leaf_3 drdoom_leaf_54471) (leaf_4 drdoom_leaf_112412) (leaf_5 drdoom_leaf_61413) (leaf_6 drdoom_leaf_152458) (leaf_7 drdoom_leaf_93728)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_7))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))))))
; instance: node 134136 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 134538 (extract)
(assert (let ((leaf_0 drdoom_leaf_102346) (leaf_1 drdoom_leaf_124909) (leaf_2 drdoom_leaf_44579) (leaf_3 drdoom_leaf_66948) (leaf_4 drdoom_leaf_111257) (leaf_5 drdoom_leaf_95696) (leaf_6 drdoom_leaf_26684) (leaf_7 drdoom_leaf_78215)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= ((_ extract 7 0) a!3) leaf_0))))))
; instance: node 136683 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_72233)) (= (bvsub (bvadd leaf_0 #x0000000000000010) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010017))))
; instance: node 137198 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: rule 15 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000100000000000000000000)
                (not (= ((_ extract 87 80) x0) #x00)))))
  (not a!1))))
; instance: node 137472 (extract, rule 15) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000100000000000000000000))
; instance: node 138465 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_114537) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_47276) (leaf_3 drdoom_leaf_21524) (leaf_4 drdoom_leaf_85313) (leaf_5 drdoom_leaf_36098) (leaf_6 drdoom_leaf_79668) (leaf_7 drdoom_leaf_150158)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: rule 9 (concat)
(assert (let ((x0 drdoom_leaf_63522) (x1 drdoom_leaf_16197) (x2 drdoom_leaf_114537) (y0 ((_ zero_extend 16) drdoom_leaf_63522)) (y1 ((_ zero_extend 13) drdoom_leaf_16197)) (y2 ((_ zero_extend 13) drdoom_leaf_114537))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 139899 (concat, rule 9) link 0
(assert (let ((leaf_0 drdoom_leaf_63522)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 139899 (concat, rule 9) link 1
(assert (let ((leaf_1 drdoom_leaf_16197)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 139899 (concat, rule 9) bound 1
(assert (let ((leaf_1 drdoom_leaf_16197)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 139899 (concat, rule 9) link 2
(assert (let ((leaf_2 drdoom_leaf_114537)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 139899 (concat, rule 9) bound 2
(assert (let ((leaf_2 drdoom_leaf_114537)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 139899 (concat, rule 9) recombine
(assert (let ((leaf_0 drdoom_leaf_63522) (leaf_1 drdoom_leaf_16197) (leaf_2 drdoom_leaf_114537)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_1))
                         (bvmul #b000010000000000000000
                                ((_ zero_extend 16) leaf_0)))
                  ((_ zero_extend 13) leaf_2))))
  (= a!1 a!2))))
; instance: node 143602 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x000000000000000d
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x000000000000000d)))
  (= a!4 a!5)))))))
; instance: node 144154 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: rule 16 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000100000000)
                (not (= ((_ extract 39 32) x0) #x00)))))
  (not a!1))))
; instance: node 147547 (extract, rule 16) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000100000000))
; instance: node 148305 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #xfffffffffffffffc leaf_0) (bvadd leaf_0 #xfffffffffffffffc))))
; instance: rule 17 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00010000000000000000000000000000)
                (not (= ((_ extract 119 112) x0) #x00)))))
  (not a!1))))
; instance: node 150402 (extract, rule 17) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00010000000000000000000000000000))
; instance: node 150579 (distinct)
(assert (let ((leaf_0 drdoom_leaf_145732)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_62652) (x1 drdoom_leaf_74100) (x2 drdoom_leaf_35400) (x3 drdoom_leaf_12687) (x4 drdoom_leaf_61816) (x5 drdoom_leaf_301) (x6 drdoom_leaf_80249) (x7 drdoom_leaf_80142) (y0 ((_ zero_extend 56) drdoom_leaf_62652)) (y1 ((_ zero_extend 56) drdoom_leaf_74100)) (y2 ((_ zero_extend 56) drdoom_leaf_35400)) (y3 ((_ zero_extend 56) drdoom_leaf_12687)) (y4 ((_ zero_extend 56) drdoom_leaf_61816)) (y5 ((_ zero_extend 56) drdoom_leaf_301)) (y6 ((_ zero_extend 56) drdoom_leaf_80249)) (y7 ((_ zero_extend 56) drdoom_leaf_80142))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 150916 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_62652)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 150916 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_74100)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 150916 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_74100)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_35400)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 150916 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_35400)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_12687)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 150916 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_12687)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_61816)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 150916 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_61816)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_301)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 150916 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_301)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_80249)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 150916 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_80249)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_80142)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 150916 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_80142)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 150916 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_62652) (leaf_1 drdoom_leaf_74100) (leaf_2 drdoom_leaf_35400) (leaf_3 drdoom_leaf_12687) (leaf_4 drdoom_leaf_61816) (leaf_5 drdoom_leaf_301) (leaf_6 drdoom_leaf_80249) (leaf_7 drdoom_leaf_80142)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_7))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))))))
; instance: node 151448 (distinct)
(assert (let ((leaf_0 drdoom_leaf_25936) (leaf_1 drdoom_leaf_84765) (leaf_2 drdoom_leaf_27722) (leaf_3 drdoom_leaf_131910) (leaf_4 drdoom_leaf_152978) (leaf_5 drdoom_leaf_77074) (leaf_6 drdoom_leaf_45929) (leaf_7 drdoom_leaf_16634) (leaf_8 drdoom_leaf_39672) (leaf_9 drdoom_leaf_66880) (leaf_10 drdoom_leaf_82416) (leaf_11 drdoom_leaf_28132) (leaf_12 drdoom_leaf_36105)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd leaf_11 (bvneg leaf_4)) #b0010111)))
      (a!3 (not (or (and (= leaf_10
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_9 #b111111111111111101000))
                    (bvule #b1000000000011100110111 leaf_7)
                    (not (= leaf_8 #b000000000000000000000000000000000000000000)))))
      (a!4 (not (or (and (= leaf_8 #b000000000000000000000000000000000000000000)
                         (bvule leaf_7 #b1000000001011100111000))
                    (not (= leaf_8 #b000000000000000000000000000000000000000000))
                    (bvule #b1000000101101111010101 leaf_7))))
      (a!5 (bvule #b1011010 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b0001111)))
      (a!7 (not (or (and (= leaf_3
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_2 #b111111111111111110000))
                    (bvule #b1000000000011101000111 leaf_0)
                    (not (= leaf_1 #b000000000000000000000000000000000000000000)))))
      (a!8 (not (or (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (and (= leaf_1 #b000000000000000000000000000000000000000000)
                         (bvule leaf_0 #b1000000001011101000000))
                    (bvule #b1000000101101111100101 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_12
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!6 (not (or (not (= leaf_6
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!5))))
  (= (distinct (or a!2 (or a!3 a!4) a!6 (or a!7 a!8))
               (or a!2 (or a!3 a!4) a!6 (or a!7 a!8)))
     false)))))
; instance: node 151676 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 152075 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000014 leaf_0) (bvadd leaf_0 #x0000000000000014))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_102294) (x1 drdoom_leaf_34759) (x2 drdoom_leaf_156757) (x3 drdoom_leaf_10821) (x4 drdoom_leaf_128946) (x5 drdoom_leaf_158868) (x6 drdoom_leaf_56344) (x7 drdoom_leaf_45649) (y0 ((_ zero_extend 56) drdoom_leaf_102294)) (y1 ((_ zero_extend 56) drdoom_leaf_34759)) (y2 ((_ zero_extend 56) drdoom_leaf_156757)) (y3 ((_ zero_extend 56) drdoom_leaf_10821)) (y4 ((_ zero_extend 56) drdoom_leaf_128946)) (y5 ((_ zero_extend 56) drdoom_leaf_158868)) (y6 ((_ zero_extend 56) drdoom_leaf_56344)) (y7 ((_ zero_extend 56) drdoom_leaf_45649))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 152913 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_102294)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 152913 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_34759)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 152913 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_34759)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_156757)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 152913 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_156757)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_10821)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 152913 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_10821)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_128946)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 152913 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_128946)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_158868)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 152913 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_158868)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_56344)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 152913 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_56344)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_45649)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 152913 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_45649)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 152913 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_102294) (leaf_1 drdoom_leaf_34759) (leaf_2 drdoom_leaf_156757) (leaf_3 drdoom_leaf_10821) (leaf_4 drdoom_leaf_128946) (leaf_5 drdoom_leaf_158868) (leaf_6 drdoom_leaf_56344) (leaf_7 drdoom_leaf_45649)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_7))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))))))
; instance: node 153628 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 153842 (distinct)
(assert (let ((leaf_0 drdoom_leaf_114072)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 154010 (distinct)
(assert (let ((leaf_0 drdoom_leaf_45649) (leaf_1 drdoom_leaf_56344) (leaf_2 drdoom_leaf_158868) (leaf_3 drdoom_leaf_128946) (leaf_4 drdoom_leaf_10821) (leaf_5 drdoom_leaf_156757) (leaf_6 drdoom_leaf_34759) (leaf_7 drdoom_leaf_102294)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0000000000010000
                                   ((_ zero_extend 56) leaf_2)))
                     (bvadd a!3
                            (bvmul #x0000000000010000
                                   ((_ zero_extend 56) leaf_2))))))
  (= a!4 false)))))))
; instance: node 154983 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5382) (leaf_1 drdoom_leaf_12157)) (= (bvadd #xffffffffffcf000f leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #xffffffffffcf000f))))
; instance: node 156551 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_79899) (x1 drdoom_leaf_10660) (x2 drdoom_leaf_45055) (x3 drdoom_leaf_3207) (x4 drdoom_leaf_78758) (x5 drdoom_leaf_15166) (x6 drdoom_leaf_141538) (x7 drdoom_leaf_56861) (y0 ((_ zero_extend 56) drdoom_leaf_79899)) (y1 ((_ zero_extend 56) drdoom_leaf_10660)) (y2 ((_ zero_extend 56) drdoom_leaf_45055)) (y3 ((_ zero_extend 56) drdoom_leaf_3207)) (y4 ((_ zero_extend 56) drdoom_leaf_78758)) (y5 ((_ zero_extend 56) drdoom_leaf_15166)) (y6 ((_ zero_extend 56) drdoom_leaf_141538)) (y7 ((_ zero_extend 56) drdoom_leaf_56861))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 156555 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_79899)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 156555 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_10660)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 156555 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_10660)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_45055)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 156555 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_45055)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_3207)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 156555 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_3207)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_78758)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 156555 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_78758)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_15166)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 156555 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_15166)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_141538)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 156555 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_141538)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_56861)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 156555 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_56861)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 156555 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_79899) (leaf_1 drdoom_leaf_10660) (leaf_2 drdoom_leaf_45055) (leaf_3 drdoom_leaf_3207) (leaf_4 drdoom_leaf_78758) (leaf_5 drdoom_leaf_15166) (leaf_6 drdoom_leaf_141538) (leaf_7 drdoom_leaf_56861)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  ((_ zero_extend 56) leaf_7))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))))))
; instance: node 156637 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56861) (leaf_1 drdoom_leaf_141538) (leaf_2 drdoom_leaf_15166) (leaf_3 drdoom_leaf_78758) (leaf_4 drdoom_leaf_3207) (leaf_5 drdoom_leaf_45055) (leaf_6 drdoom_leaf_10660) (leaf_7 drdoom_leaf_79899)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #x0000000000000008
                  (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  #x0000000000000008)))
  (= a!4 a!5)))))))
; instance: node 158848 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30886)) (= (distinct leaf_0 leaf_0) false)))
