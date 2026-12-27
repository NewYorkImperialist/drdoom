; drdoom normalisation link for the certificate of original cJSON_DetachItemViaPointer vs recovered cJSON_DetachItemViaPointer (aarch64)
; 224 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
; sha256 recovered C: e1597d323313b7aaa8fd22ccf97a2ac58150183b1f497c2b343a927499873967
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
(define-fun drdoom_leaf_96554 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_119266 () (_ BitVec 64) in_x1)
(define-fun drdoom_leaf_6924 () (_ BitVec 8) (select mem0 drdoom_leaf_119266))
(define-fun drdoom_leaf_33686 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000001)))
(define-fun drdoom_leaf_63151 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000002)))
(define-fun drdoom_leaf_66708 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000006)))
(define-fun drdoom_leaf_72066 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000003)))
(define-fun drdoom_leaf_76787 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000007)))
(define-fun drdoom_leaf_122948 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000005)))
(define-fun drdoom_leaf_137032 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000004)))
(define-fun drdoom_leaf_5823 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000e)))
(define-fun drdoom_leaf_47075 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000a)))
(define-fun drdoom_leaf_54283 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000d)))
(define-fun drdoom_leaf_57592 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000f)))
(define-fun drdoom_leaf_128726 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000008)))
(define-fun drdoom_leaf_135028 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000c)))
(define-fun drdoom_leaf_140861 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x0000000000000009)))
(define-fun drdoom_leaf_146235 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_119266 #x000000000000000b)))
(define-fun drdoom_leaf_35162 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 63 56)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_115880 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 55 48)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_2326 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 47 40)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_150378 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 39 32)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_98511 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 31 24)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_91427 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 23 16)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_123176 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
  ((_ extract 15 8)
    (bvadd a!3
           (bvmul #x0000000001000000 ((_ zero_extend 56) drdoom_leaf_146235))))))))
(define-fun drdoom_leaf_116273 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 63 56)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_26891 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 55 48)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_91454 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 47 40)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_68502 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 39 32)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_78877 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 31 24)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_4061 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 23 16)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_143533 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
  ((_ extract 15 8)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_137032))))))))
(define-fun drdoom_leaf_140579 () (_ BitVec 8) (select mem0 drdoom_leaf_96554))
(define-fun drdoom_leaf_8213 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (= drdoom_leaf_96554
              (bvadd a!3
                     (bvmul #x0000000001000000
                            ((_ zero_extend 56) drdoom_leaf_146235))))))
  (ite a!4 drdoom_leaf_6924 drdoom_leaf_140579))))))
(define-fun drdoom_leaf_26392 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_143533 drdoom_leaf_8213))))))
(define-fun drdoom_leaf_60199 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_4061 drdoom_leaf_26392))))))
(define-fun drdoom_leaf_41130 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_78877 drdoom_leaf_60199))))))
(define-fun drdoom_leaf_95918 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_68502 drdoom_leaf_41130))))))
(define-fun drdoom_leaf_76922 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_91454 drdoom_leaf_95918))))))
(define-fun drdoom_leaf_148444 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_26891 drdoom_leaf_76922))))))
(define-fun drdoom_leaf_63160 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_116273 drdoom_leaf_148444))))))
(define-fun drdoom_leaf_118086 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_128726 drdoom_leaf_63160))))))
(define-fun drdoom_leaf_66460 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_123176 drdoom_leaf_118086))))))
(define-fun drdoom_leaf_135838 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_91427 drdoom_leaf_66460))))))
(define-fun drdoom_leaf_19146 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_98511 drdoom_leaf_135838))))))
(define-fun drdoom_leaf_138903 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_150378 drdoom_leaf_19146))))))
(define-fun drdoom_leaf_9387 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_2326 drdoom_leaf_138903))))))
(define-fun drdoom_leaf_49709 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_115880 drdoom_leaf_9387))))))
(define-fun drdoom_leaf_7359 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_35162 drdoom_leaf_49709))))))
(define-fun drdoom_leaf_80691 () (_ BitVec 8) (ite (= drdoom_leaf_96554 drdoom_leaf_119266) #x00 drdoom_leaf_7359))
(define-fun drdoom_leaf_45988 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000001))
     #x00
     drdoom_leaf_80691))
(define-fun drdoom_leaf_144142 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000002))
     #x00
     drdoom_leaf_45988))
(define-fun drdoom_leaf_12615 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000003))
     #x00
     drdoom_leaf_144142))
(define-fun drdoom_leaf_50833 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000004))
     #x00
     drdoom_leaf_12615))
(define-fun drdoom_leaf_1221 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000005))
     #x00
     drdoom_leaf_50833))
(define-fun drdoom_leaf_28199 () (_ BitVec 64) in_x0)
(define-fun drdoom_leaf_23434 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000010))
     drdoom_leaf_6924
     drdoom_leaf_140579))
(define-fun drdoom_leaf_73881 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000011))
     drdoom_leaf_143533
     drdoom_leaf_23434))
(define-fun drdoom_leaf_157785 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000012))
     drdoom_leaf_4061
     drdoom_leaf_73881))
(define-fun drdoom_leaf_127707 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000013))
     drdoom_leaf_78877
     drdoom_leaf_157785))
(define-fun drdoom_leaf_155531 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000014))
     drdoom_leaf_68502
     drdoom_leaf_127707))
(define-fun drdoom_leaf_48165 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000015))
     drdoom_leaf_91454
     drdoom_leaf_155531))
(define-fun drdoom_leaf_41482 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000016))
     drdoom_leaf_26891
     drdoom_leaf_48165))
(define-fun drdoom_leaf_75454 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000017))
     drdoom_leaf_116273
     drdoom_leaf_41482))
(define-fun drdoom_leaf_3067 () (_ BitVec 8) (ite (= drdoom_leaf_96554 drdoom_leaf_119266) #x00 drdoom_leaf_75454))
(define-fun drdoom_leaf_34493 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000001))
     #x00
     drdoom_leaf_3067))
(define-fun drdoom_leaf_149611 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000002))
     #x00
     drdoom_leaf_34493))
(define-fun drdoom_leaf_123629 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000003))
     #x00
     drdoom_leaf_149611))
(define-fun drdoom_leaf_85635 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000004))
     #x00
     drdoom_leaf_123629))
(define-fun drdoom_leaf_114185 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000005))
     #x00
     drdoom_leaf_85635))
(define-fun drdoom_leaf_135846 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000006))
     #x00
     drdoom_leaf_114185))
(define-fun drdoom_leaf_10087 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000007))
     #x00
     drdoom_leaf_135846))
(define-fun drdoom_leaf_143435 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000008))
     #x00
     drdoom_leaf_10087))
(define-fun drdoom_leaf_44025 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000009))
     #x00
     drdoom_leaf_143435))
(define-fun drdoom_leaf_54807 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000a))
     #x00
     drdoom_leaf_44025))
(define-fun drdoom_leaf_134879 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000b))
     #x00
     drdoom_leaf_54807))
(define-fun drdoom_leaf_39978 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000c))
     #x00
     drdoom_leaf_134879))
(define-fun drdoom_leaf_1526 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000d))
     #x00
     drdoom_leaf_39978))
(define-fun drdoom_leaf_66985 () (_ BitVec 64) in_sp)
(define-fun drdoom_leaf_1724 () (_ BitVec 64) (bvand drdoom_leaf_66985 #x000000000000000f))
(define-fun drdoom_leaf_6328 () (_ BitVec 64) in_x26)
(define-fun drdoom_leaf_44072 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000006))
     #x00
     drdoom_leaf_1221))
(define-fun drdoom_leaf_159203 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000007))
     #x00
     drdoom_leaf_44072))
(define-fun drdoom_leaf_92106 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000008))
     #x00
     drdoom_leaf_159203))
(define-fun drdoom_leaf_75470 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000009))
     #x00
     drdoom_leaf_92106))
(define-fun drdoom_leaf_24843 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000a))
     #x00
     drdoom_leaf_75470))
(define-fun drdoom_leaf_61976 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000b))
     #x00
     drdoom_leaf_24843))
(define-fun drdoom_leaf_124743 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000c))
     #x00
     drdoom_leaf_61976))
(define-fun drdoom_leaf_6339 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000d))
     #x00
     drdoom_leaf_124743))
(define-fun drdoom_leaf_7685 () (_ BitVec 16) ((_ extract 15 0) drdoom_leaf_28199))
(define-fun drdoom_leaf_75533 () (_ BitVec 7) ((_ extract 7 1) drdoom_leaf_47075))
(define-fun drdoom_leaf_145794 () (_ BitVec 1) ((_ extract 0 0) drdoom_leaf_47075))
(define-fun drdoom_leaf_15003 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000017)))
(define-fun drdoom_leaf_28396 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000013)))
(define-fun drdoom_leaf_89702 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000014)))
(define-fun drdoom_leaf_96564 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000010)))
(define-fun drdoom_leaf_115094 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_123844 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000015)))
(define-fun drdoom_leaf_139048 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000012)))
(define-fun drdoom_leaf_149287 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000011)))
(define-fun drdoom_leaf_152213 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_28199 #x0000000000000016)))
(define-fun drdoom_leaf_102663 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvneg drdoom_leaf_115094))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_123844)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_139048)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_149287)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_152213)))
                  #xffffffffffef000f)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_12179 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_115094))
(define-fun drdoom_leaf_102666 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_96564))
(define-fun drdoom_leaf_107538 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_149287))
(define-fun drdoom_leaf_54765 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_149287))
(define-fun drdoom_leaf_16670 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd (bvneg drdoom_leaf_115094) drdoom_leaf_119266)
         #xffffffffffef0007)))
(define-fun drdoom_leaf_68746 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_119266))
(define-fun drdoom_leaf_114050 () (_ BitVec 17) ((_ extract 16 0) drdoom_leaf_119266))
(define-fun drdoom_leaf_102078 () (_ BitVec 47) ((_ extract 63 17) drdoom_leaf_119266))
(define-fun drdoom_leaf_132037 () (_ BitVec 48) ((_ extract 63 16) drdoom_leaf_119266))
(define-fun drdoom_leaf_65217 () (_ BitVec 16) ((_ extract 15 0) drdoom_leaf_119266))
(define-fun drdoom_leaf_97575 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd (bvneg drdoom_leaf_115094) drdoom_leaf_119266)
         #xffffffffffef000f)))
(define-fun drdoom_leaf_28840 () (_ BitVec 49) ((_ extract 63 15) drdoom_leaf_119266))
(define-fun drdoom_leaf_26023 () (_ BitVec 15) ((_ extract 14 0) drdoom_leaf_119266))
(define-fun drdoom_leaf_122478 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_132037 #x000000000000)
                         (bvule drdoom_leaf_65217 #xbff0))
                    (not (= drdoom_leaf_132037 #x000000000000))
                    (bvule #xfff8 drdoom_leaf_65217))))
      (a!2 (and (bvule drdoom_leaf_119266 #xfffffffffffffff0)
                (or (not (= drdoom_leaf_28840
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111111000 drdoom_leaf_26023)))))
  (ite (or a!1 (not a!2)) #x0000 #x0000)))
(define-fun drdoom_leaf_86283 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_68746)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_97575
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_122478))))
(define-fun drdoom_leaf_42891 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_132037 #x000000000000)
                         (bvule drdoom_leaf_65217 #xbff8))
                    (bvule #b10000000000000000 drdoom_leaf_114050)
                    (not (= drdoom_leaf_102078
                            #b00000000000000000000000000000000000000000000000)))))
      (a!2 (and (bvule drdoom_leaf_119266 #xfffffffffffffff8)
                (or (not (= drdoom_leaf_132037 #x000000000000))
                    (bvule #x8000 drdoom_leaf_65217)))))
  (ite (or a!1 (not a!2)) #x0000 drdoom_leaf_86283)))
(define-fun drdoom_leaf_114179 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_68746)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_16670
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_42891))))
(define-fun drdoom_leaf_132966 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702))))
      (a!4 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_54765))
                         ((_ zero_extend 7) drdoom_leaf_96564))))
      (a!6 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_96564)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_149287)))
                  #xbff0))
      (a!7 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) drdoom_leaf_96564)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_149287))))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048))))
      (a!5 (or (not (and (= drdoom_leaf_107538 #b0)
                         (= drdoom_leaf_139048 #x00)
                         (= drdoom_leaf_28396 #x00)
                         (= drdoom_leaf_89702 #x00)
                         (= drdoom_leaf_123844 #x00)
                         (= drdoom_leaf_152213 #x00)
                         (= drdoom_leaf_15003 #x00)))
               a!4))
      (a!8 (or (and (= drdoom_leaf_139048 #x00)
                    (= drdoom_leaf_28396 #x00)
                    (= drdoom_leaf_89702 #x00)
                    (= drdoom_leaf_123844 #x00)
                    (= drdoom_leaf_152213 #x00)
                    (= drdoom_leaf_15003 #x00)
                    a!6)
               a!7
               (not (and (= drdoom_leaf_139048 #x00)
                         (= drdoom_leaf_28396 #x00)
                         (= drdoom_leaf_89702 #x00)
                         (= drdoom_leaf_123844 #x00)
                         (= drdoom_leaf_152213 #x00)
                         (= drdoom_leaf_15003 #x00))))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
(let ((a!9 (or (not (and (bvule a!3 #xfffffffffffffff0) a!5)) (not a!8))))
  (ite a!9 #x0000 drdoom_leaf_114179))))))
(define-fun drdoom_leaf_143043 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_102666)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_102663
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_132966))))
(define-fun drdoom_leaf_8737 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) drdoom_leaf_128726)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_140861)))))
      (a!7 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_128726)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_140861)))
                  #xbff8))
      (a!8 (bvadd (bvadd ((_ zero_extend 9) drdoom_leaf_128726)
                         (bvmul #b00000000100000000
                                ((_ zero_extend 9) drdoom_leaf_140861)))
                  (bvmul #b10000000000000000
                         ((_ zero_extend 16) drdoom_leaf_145794)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726)))
      (a!6 (or (not (and (= drdoom_leaf_47075 #x00)
                         (= drdoom_leaf_146235 #x00)
                         (= drdoom_leaf_135028 #x00)
                         (= drdoom_leaf_54283 #x00)
                         (= drdoom_leaf_5823 #x00)
                         (= drdoom_leaf_57592 #x00)))
               a!5))
      (a!9 (or (and (= drdoom_leaf_47075 #x00)
                    (= drdoom_leaf_146235 #x00)
                    (= drdoom_leaf_135028 #x00)
                    (= drdoom_leaf_54283 #x00)
                    (= drdoom_leaf_5823 #x00)
                    (= drdoom_leaf_57592 #x00)
                    a!7)
               (not (and (= drdoom_leaf_75533 #b0000000)
                         (= drdoom_leaf_146235 #x00)
                         (= drdoom_leaf_135028 #x00)
                         (= drdoom_leaf_54283 #x00)
                         (= drdoom_leaf_5823 #x00)
                         (= drdoom_leaf_57592 #x00)))
               (bvule #b10000000000000000 a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #xfffffffffffffff8)))
  (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 drdoom_leaf_143043))))))
(define-fun drdoom_leaf_105797 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x0000000000000008))
       drdoom_leaf_128726
       drdoom_leaf_63160)))))
(define-fun drdoom_leaf_131856 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x0000000000000009))
       drdoom_leaf_123176
       drdoom_leaf_105797)))))
(define-fun drdoom_leaf_67546 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000a))
       drdoom_leaf_91427
       drdoom_leaf_131856)))))
(define-fun drdoom_leaf_105814 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000b))
       drdoom_leaf_98511
       drdoom_leaf_67546)))))
(define-fun drdoom_leaf_132812 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000c))
       drdoom_leaf_150378
       drdoom_leaf_105814)))))
(define-fun drdoom_leaf_137223 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000d))
       drdoom_leaf_2326
       drdoom_leaf_132812)))))
(define-fun drdoom_leaf_104411 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000e))
       drdoom_leaf_115880
       drdoom_leaf_137223)))))
(define-fun drdoom_leaf_132814 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_15003))
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_28396)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_89702)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) drdoom_leaf_96564))
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_123844)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_139048)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_149287)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_152213)))))
  (ite (= drdoom_leaf_96554 (bvadd a!3 #x000000000000000f))
       drdoom_leaf_35162
       drdoom_leaf_104411)))))
(define-fun drdoom_leaf_26387 () (_ BitVec 8) (ite (= drdoom_leaf_96554 drdoom_leaf_119266) #x00 drdoom_leaf_132814))
(define-fun drdoom_leaf_80355 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000001))
     #x00
     drdoom_leaf_26387))
(define-fun drdoom_leaf_81448 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000002))
     #x00
     drdoom_leaf_80355))
(define-fun drdoom_leaf_81481 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000003))
     #x00
     drdoom_leaf_81448))
(define-fun drdoom_leaf_124897 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000004))
     #x00
     drdoom_leaf_81481))
(define-fun drdoom_leaf_156169 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000005))
     #x00
     drdoom_leaf_124897))
(define-fun drdoom_leaf_72700 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000006))
     #x00
     drdoom_leaf_156169))
(define-fun drdoom_leaf_113601 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000007))
     #x00
     drdoom_leaf_72700))
(define-fun drdoom_leaf_64695 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000008))
     #x00
     drdoom_leaf_113601))
(define-fun drdoom_leaf_20795 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000009))
     #x00
     drdoom_leaf_64695))
(define-fun drdoom_leaf_93456 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000a))
     #x00
     drdoom_leaf_20795))
(define-fun drdoom_leaf_159166 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000b))
     #x00
     drdoom_leaf_93456))
(define-fun drdoom_leaf_9910 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000c))
     #x00
     drdoom_leaf_159166))
(define-fun drdoom_leaf_132050 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_128726 drdoom_leaf_140579))))))
(define-fun drdoom_leaf_121199 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_123176 drdoom_leaf_132050))))))
(define-fun drdoom_leaf_72474 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_91427 drdoom_leaf_121199))))))
(define-fun drdoom_leaf_11360 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_98511 drdoom_leaf_72474))))))
(define-fun drdoom_leaf_112459 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_150378 drdoom_leaf_11360))))))
(define-fun drdoom_leaf_58896 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_2326 drdoom_leaf_112459))))))
(define-fun drdoom_leaf_43053 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_115880 drdoom_leaf_58896))))))
(define-fun drdoom_leaf_22097 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_96554 a!4) drdoom_leaf_35162 drdoom_leaf_43053))))))
(define-fun drdoom_leaf_119843 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000010))
     drdoom_leaf_6924
     drdoom_leaf_22097))
(define-fun drdoom_leaf_31551 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000011))
     drdoom_leaf_143533
     drdoom_leaf_119843))
(define-fun drdoom_leaf_144503 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000012))
     drdoom_leaf_4061
     drdoom_leaf_31551))
(define-fun drdoom_leaf_123046 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000013))
     drdoom_leaf_78877
     drdoom_leaf_144503))
(define-fun drdoom_leaf_144552 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000014))
     drdoom_leaf_68502
     drdoom_leaf_123046))
(define-fun drdoom_leaf_107131 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000015))
     drdoom_leaf_91454
     drdoom_leaf_144552))
(define-fun drdoom_leaf_31587 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000016))
     drdoom_leaf_26891
     drdoom_leaf_107131))
(define-fun drdoom_leaf_148503 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_28199 #x0000000000000017))
     drdoom_leaf_116273
     drdoom_leaf_31587))
(define-fun drdoom_leaf_123048 () (_ BitVec 8) (ite (= drdoom_leaf_96554 drdoom_leaf_119266) #x00 drdoom_leaf_148503))
(define-fun drdoom_leaf_145985 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000001))
     #x00
     drdoom_leaf_123048))
(define-fun drdoom_leaf_147203 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000002))
     #x00
     drdoom_leaf_145985))
(define-fun drdoom_leaf_117549 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000003))
     #x00
     drdoom_leaf_147203))
(define-fun drdoom_leaf_112186 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000004))
     #x00
     drdoom_leaf_117549))
(define-fun drdoom_leaf_148314 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000005))
     #x00
     drdoom_leaf_112186))
(define-fun drdoom_leaf_136771 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000006))
     #x00
     drdoom_leaf_148314))
(define-fun drdoom_leaf_148390 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000007))
     #x00
     drdoom_leaf_136771))
(define-fun drdoom_leaf_117548 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000008))
     #x00
     drdoom_leaf_148390))
(define-fun drdoom_leaf_33378 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x0000000000000009))
     #x00
     drdoom_leaf_117548))
(define-fun drdoom_leaf_108857 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000a))
     #x00
     drdoom_leaf_33378))
(define-fun drdoom_leaf_136772 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000b))
     #x00
     drdoom_leaf_108857))
(define-fun drdoom_leaf_148250 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000c))
     #x00
     drdoom_leaf_136772))
(define-fun drdoom_leaf_11662 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000d))
     #x00
     drdoom_leaf_148250))
(define-fun drdoom_leaf_12128 () (_ BitVec 64) in_x29)
(define-fun drdoom_leaf_20940 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_33686))
(define-fun drdoom_leaf_26501 () (_ BitVec 64) in_x21)
(define-fun drdoom_leaf_29364 () (_ BitVec 15) ((_ extract 14 0) drdoom_leaf_28199))
(define-fun drdoom_leaf_29765 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000e))
     #x00
     drdoom_leaf_1526))
(define-fun drdoom_leaf_30031 () (_ BitVec 64) in_x27)
(define-fun drdoom_leaf_114184 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000d))
     #x00
     drdoom_leaf_9910))
(define-fun drdoom_leaf_99259 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000e))
     #x00
     drdoom_leaf_114184))
(define-fun drdoom_leaf_30810 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000f))
     #x00
     drdoom_leaf_99259))
(define-fun drdoom_leaf_148397 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000e))
     #x00
     drdoom_leaf_11662))
(define-fun drdoom_leaf_33374 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000f))
     #x00
     drdoom_leaf_148397))
(define-fun drdoom_leaf_43015 () (_ BitVec 128) in_q15)
(define-fun drdoom_leaf_43519 () (_ BitVec 64) in_x25)
(define-fun drdoom_leaf_46599 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_33686))
(define-fun drdoom_leaf_47543 () (_ BitVec 128) in_q9)
(define-fun drdoom_leaf_50539 () (_ BitVec 64) in_x23)
(define-fun drdoom_leaf_123059 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000e))
     #x00
     drdoom_leaf_6339))
(define-fun drdoom_leaf_51089 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000f))
     #x00
     drdoom_leaf_123059))
(define-fun drdoom_leaf_54419 () (_ BitVec 128) in_q13)
(define-fun drdoom_leaf_56027 () (_ BitVec 64) in_x28)
(define-fun drdoom_leaf_152729 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvneg drdoom_leaf_115094))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_122948)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_137032)))))
  ((_ extract 63 7) (bvadd a!4 #xffffffffffef000f)))))))
(define-fun drdoom_leaf_93552 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_6924))
(define-fun drdoom_leaf_114192 () (_ BitVec 16) (let ((a!1 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_6924)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_33686)))
                  #xbff0))
      (a!2 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) drdoom_leaf_6924)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_33686)))))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151))))
      (a!8 (bvule #b111111111111000
                  (bvadd ((_ zero_extend 7) drdoom_leaf_6924)
                         (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_20940))))))
(let ((a!3 (or (and (= drdoom_leaf_63151 #x00)
                    (= drdoom_leaf_72066 #x00)
                    (= drdoom_leaf_137032 #x00)
                    (= drdoom_leaf_122948 #x00)
                    (= drdoom_leaf_66708 #x00)
                    (= drdoom_leaf_76787 #x00)
                    a!1)
               a!2
               (not (and (= drdoom_leaf_63151 #x00)
                         (= drdoom_leaf_72066 #x00)
                         (= drdoom_leaf_137032 #x00)
                         (= drdoom_leaf_122948 #x00)
                         (= drdoom_leaf_66708 #x00)
                         (= drdoom_leaf_76787 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066))))
      (a!9 (or (not (and (= drdoom_leaf_46599 #b0)
                         (= drdoom_leaf_63151 #x00)
                         (= drdoom_leaf_72066 #x00)
                         (= drdoom_leaf_137032 #x00)
                         (= drdoom_leaf_122948 #x00)
                         (= drdoom_leaf_66708 #x00)
                         (= drdoom_leaf_76787 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #xfffffffffffffff0)))
  (ite (or (not a!3) (not (and a!7 a!9))) #x0000 drdoom_leaf_114179))))))
(define-fun drdoom_leaf_62279 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_93552)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_152729
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_114192))))
(define-fun drdoom_leaf_62942 () (_ BitVec 48) ((_ extract 63 16) drdoom_leaf_28199))
(define-fun drdoom_leaf_69423 () (_ BitVec 64) (bvand drdoom_leaf_115094 #x0000000000000003))
(define-fun drdoom_leaf_72757 () (_ BitVec 64) in_x24)
(define-fun drdoom_leaf_73771 () (_ BitVec 128) in_q14)
(define-fun drdoom_leaf_157360 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd drdoom_leaf_28199 (bvneg drdoom_leaf_115094))
         #xffffffffffef0017)))
(define-fun drdoom_leaf_138100 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_28199))
(define-fun drdoom_leaf_97437 () (_ BitVec 49) ((_ extract 63 15) drdoom_leaf_28199))
(define-fun drdoom_leaf_122530 () (_ BitVec 16) (let ((a!1 (and (bvule drdoom_leaf_28199 #xffffffffffffffe8)
                (or (not (= drdoom_leaf_97437
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 drdoom_leaf_29364))))
      (a!2 (not (or (and (= drdoom_leaf_62942 #x000000000000)
                         (bvule drdoom_leaf_7685 #xbfe8))
                    (not (= drdoom_leaf_62942 #x000000000000))
                    (bvule #xfff0 drdoom_leaf_7685)))))
  (ite (or (not a!1) a!2) #x0000 drdoom_leaf_114179)))
(define-fun drdoom_leaf_122531 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_138100)
                         #b0010111))))
(let ((a!2 (not (or (not (= drdoom_leaf_157360
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_122530))))
(define-fun drdoom_leaf_115663 () (_ BitVec 16) (let ((a!1 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_6924)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_33686)))
                  #xbff0))
      (a!2 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) drdoom_leaf_6924)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_33686)))))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6924)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_33686)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_63151))))
      (a!8 (bvule #b111111111111000
                  (bvadd ((_ zero_extend 7) drdoom_leaf_6924)
                         (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_20940))))))
(let ((a!3 (or (and (= drdoom_leaf_63151 #x00)
                    (= drdoom_leaf_72066 #x00)
                    (= drdoom_leaf_137032 #x00)
                    (= drdoom_leaf_122948 #x00)
                    (= drdoom_leaf_66708 #x00)
                    (= drdoom_leaf_76787 #x00)
                    a!1)
               a!2
               (not (and (= drdoom_leaf_63151 #x00)
                         (= drdoom_leaf_72066 #x00)
                         (= drdoom_leaf_137032 #x00)
                         (= drdoom_leaf_122948 #x00)
                         (= drdoom_leaf_66708 #x00)
                         (= drdoom_leaf_76787 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_66708)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_72066))))
      (a!9 (or (not (and (= drdoom_leaf_46599 #b0)
                         (= drdoom_leaf_63151 #x00)
                         (= drdoom_leaf_72066 #x00)
                         (= drdoom_leaf_137032 #x00)
                         (= drdoom_leaf_122948 #x00)
                         (= drdoom_leaf_66708 #x00)
                         (= drdoom_leaf_76787 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_76787)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_122948)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_137032)))
                  #xfffffffffffffff0)))
  (ite (or (not a!3) (not (and a!7 a!9))) #x0000 drdoom_leaf_122531))))))
(define-fun drdoom_leaf_74781 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_93552)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_152729
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_115663))))
(define-fun drdoom_leaf_143861 () (_ BitVec 128) in_q8)
(define-fun drdoom_leaf_82024 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_143861))
(define-fun drdoom_leaf_84118 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_128726))
(define-fun drdoom_leaf_86929 () (_ BitVec 64) in_x22)
(define-fun drdoom_leaf_149263 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  (bvneg drdoom_leaf_115094))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) drdoom_leaf_128726))
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #xffffffffffef0007)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_114187 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_5823))
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_47075)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_54283))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) drdoom_leaf_128726)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_140861)))))
      (a!7 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_128726)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_140861)))
                  #xbff8))
      (a!8 (bvadd (bvadd ((_ zero_extend 9) drdoom_leaf_128726)
                         (bvmul #b00000000100000000
                                ((_ zero_extend 9) drdoom_leaf_140861)))
                  (bvmul #b10000000000000000
                         ((_ zero_extend 16) drdoom_leaf_145794)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_57592)))
                  ((_ zero_extend 56) drdoom_leaf_128726)))
      (a!6 (or (not (and (= drdoom_leaf_47075 #x00)
                         (= drdoom_leaf_146235 #x00)
                         (= drdoom_leaf_135028 #x00)
                         (= drdoom_leaf_54283 #x00)
                         (= drdoom_leaf_5823 #x00)
                         (= drdoom_leaf_57592 #x00)))
               a!5))
      (a!9 (or (and (= drdoom_leaf_47075 #x00)
                    (= drdoom_leaf_146235 #x00)
                    (= drdoom_leaf_135028 #x00)
                    (= drdoom_leaf_54283 #x00)
                    (= drdoom_leaf_5823 #x00)
                    (= drdoom_leaf_57592 #x00)
                    a!7)
               (not (and (= drdoom_leaf_75533 #b0000000)
                         (= drdoom_leaf_146235 #x00)
                         (= drdoom_leaf_135028 #x00)
                         (= drdoom_leaf_54283 #x00)
                         (= drdoom_leaf_5823 #x00)
                         (= drdoom_leaf_57592 #x00)))
               (bvule #b10000000000000000 a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_135028)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_140861)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_146235)))
                  #xfffffffffffffff8)))
  (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 drdoom_leaf_62279))))))
(define-fun drdoom_leaf_103927 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_84118)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_149263
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_114187))))
(define-fun drdoom_leaf_105145 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_54419))
(define-fun drdoom_leaf_127300 () (_ BitVec 128) in_q10)
(define-fun drdoom_leaf_105149 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_127300))
(define-fun drdoom_leaf_106909 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_47543))
(define-fun drdoom_leaf_109808 () (_ BitVec 64) in_x19)
(define-fun drdoom_leaf_117838 () (_ BitVec 128) in_q11)
(define-fun drdoom_leaf_110282 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_117838))
(define-fun drdoom_leaf_114268 () (_ BitVec 8) (ite (= drdoom_leaf_96554 (bvadd drdoom_leaf_119266 #x000000000000000f))
     #x00
     drdoom_leaf_29765))
(define-fun drdoom_leaf_125285 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_12179) drdoom_leaf_84118)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_149263
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_8737))))
(define-fun drdoom_leaf_128457 () (_ BitVec 128) in_q12)
(define-fun drdoom_leaf_131516 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_73771))
(define-fun drdoom_leaf_133244 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_43015))
(define-fun drdoom_leaf_134960 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_128457))
(define-fun drdoom_leaf_152228 () (_ BitVec 64) in_x30)
(define-fun drdoom_leaf_157653 () (_ BitVec 64) in_x20)
; instance: mask of leaf 1724
(assert (let ((leaf_0 drdoom_leaf_66985)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 8737
(assert (let ((leaf_0 drdoom_leaf_143043) (leaf_1 drdoom_leaf_145794) (leaf_2 drdoom_leaf_140861) (leaf_3 drdoom_leaf_128726) (leaf_4 drdoom_leaf_57592) (leaf_5 drdoom_leaf_5823) (leaf_6 drdoom_leaf_54283) (leaf_7 drdoom_leaf_135028) (leaf_8 drdoom_leaf_146235) (leaf_9 drdoom_leaf_75533) (leaf_10 drdoom_leaf_47075)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_10)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_3)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_2)))))
      (a!7 (bvule (bvadd ((_ zero_extend 8) leaf_3)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_2)))
                  #xbff8))
      (a!8 (bvadd (bvadd ((_ zero_extend 9) leaf_3)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_2)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_3)))
      (a!6 (or (not (and (= leaf_10 #x00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)))
               a!5))
      (a!9 (or (and (= leaf_10 #x00)
                    (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    a!7)
               (not (and (= leaf_9 #b0000000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)))
               (bvule #b10000000000000000 a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_8)))
                  #xfffffffffffffff8)))
(let ((a!10 (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 42891
(assert (let ((leaf_0 drdoom_leaf_86283) (leaf_1 drdoom_leaf_65217) (leaf_2 drdoom_leaf_132037) (leaf_3 drdoom_leaf_119266) (leaf_4 drdoom_leaf_102078) (leaf_5 drdoom_leaf_114050)) (let ((a!1 (not (or (and (= leaf_2 #x000000000000) (bvule leaf_1 #xbff8))
                    (bvule #b10000000000000000 leaf_5)
                    (not (= leaf_4
                            #b00000000000000000000000000000000000000000000000)))))
      (a!2 (and (bvule leaf_3 #xfffffffffffffff8)
                (or (not (= leaf_2 #x000000000000)) (bvule #x8000 leaf_1)))))
(let ((a!3 (bvand (ite (or a!1 (not a!2)) #x0000 leaf_0) #xffff)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not (= a!3 #x0000))))))))
; instance: mask of leaf 62279
(assert (let ((leaf_0 drdoom_leaf_114192) (leaf_1 drdoom_leaf_93552) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_152729)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 69423
(assert (let ((leaf_0 drdoom_leaf_115094)) (= (bvand (bvand leaf_0 #x0000000000000003) #xfffffffffffffffc)
   #x0000000000000000)))
; instance: mask of leaf 74781
(assert (let ((leaf_0 drdoom_leaf_115663) (leaf_1 drdoom_leaf_93552) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_152729)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 86283
(assert (let ((leaf_0 drdoom_leaf_122478) (leaf_1 drdoom_leaf_68746) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_97575)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 103927
(assert (let ((leaf_0 drdoom_leaf_114187) (leaf_1 drdoom_leaf_84118) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_149263)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 114179
(assert (let ((leaf_0 drdoom_leaf_42891) (leaf_1 drdoom_leaf_68746) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_16670)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 114187
(assert (let ((leaf_0 drdoom_leaf_62279) (leaf_1 drdoom_leaf_145794) (leaf_2 drdoom_leaf_140861) (leaf_3 drdoom_leaf_128726) (leaf_4 drdoom_leaf_57592) (leaf_5 drdoom_leaf_5823) (leaf_6 drdoom_leaf_54283) (leaf_7 drdoom_leaf_135028) (leaf_8 drdoom_leaf_146235) (leaf_9 drdoom_leaf_75533) (leaf_10 drdoom_leaf_47075)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_5))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_10)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_3)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_2)))))
      (a!7 (bvule (bvadd ((_ zero_extend 8) leaf_3)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_2)))
                  #xbff8))
      (a!8 (bvadd (bvadd ((_ zero_extend 9) leaf_3)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_2)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_3)))
      (a!6 (or (not (and (= leaf_10 #x00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)))
               a!5))
      (a!9 (or (and (= leaf_10 #x00)
                    (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    a!7)
               (not (and (= leaf_9 #b0000000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)))
               (bvule #b10000000000000000 a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_8)))
                  #xfffffffffffffff8)))
(let ((a!10 (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 114192
(assert (let ((leaf_0 drdoom_leaf_114179) (leaf_1 drdoom_leaf_20940) (leaf_2 drdoom_leaf_6924) (leaf_3 drdoom_leaf_76787) (leaf_4 drdoom_leaf_66708) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_137032) (leaf_7 drdoom_leaf_72066) (leaf_8 drdoom_leaf_63151) (leaf_9 drdoom_leaf_46599) (leaf_10 drdoom_leaf_33686)) (let ((a!1 (bvule (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_10)))
                  #xbff0))
      (a!2 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_10)))))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_2)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_10)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8))))
      (a!8 (bvule #b111111111111000
                  (bvadd ((_ zero_extend 7) leaf_2)
                         (bvmul #b000000100000000 ((_ zero_extend 8) leaf_1))))))
(let ((a!3 (or (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!1)
               a!2
               (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7))))
      (a!9 (or (not (and (= leaf_9 #b0)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  #xfffffffffffffff0)))
(let ((a!10 (ite (or (not a!3) (not (and a!7 a!9))) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 115663
(assert (let ((leaf_0 drdoom_leaf_122531) (leaf_1 drdoom_leaf_20940) (leaf_2 drdoom_leaf_6924) (leaf_3 drdoom_leaf_76787) (leaf_4 drdoom_leaf_66708) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_137032) (leaf_7 drdoom_leaf_72066) (leaf_8 drdoom_leaf_63151) (leaf_9 drdoom_leaf_46599) (leaf_10 drdoom_leaf_33686)) (let ((a!1 (bvule (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_10)))
                  #xbff0))
      (a!2 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_10)))))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_2)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_10)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8))))
      (a!8 (bvule #b111111111111000
                  (bvadd ((_ zero_extend 7) leaf_2)
                         (bvmul #b000000100000000 ((_ zero_extend 8) leaf_1))))))
(let ((a!3 (or (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!1)
               a!2
               (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7))))
      (a!9 (or (not (and (= leaf_9 #b0)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  #xfffffffffffffff0)))
(let ((a!10 (ite (or (not a!3) (not (and a!7 a!9))) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 122478
(assert (let ((leaf_0 drdoom_leaf_26023) (leaf_1 drdoom_leaf_28840) (leaf_2 drdoom_leaf_119266) (leaf_3 drdoom_leaf_65217) (leaf_4 drdoom_leaf_132037)) (let ((a!1 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff0))
                    (not (= leaf_4 #x000000000000))
                    (bvule #xfff8 leaf_3))))
      (a!2 (and (bvule leaf_2 #xfffffffffffffff0)
                (or (not (= leaf_1
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111111000 leaf_0)))))
(let ((a!3 (bvand (ite (or a!1 (not a!2)) #x0000 #x0000) #xffff)))
  (= a!3 #x0000)))))
; instance: mask of leaf 122530
(assert (let ((leaf_0 drdoom_leaf_114179) (leaf_1 drdoom_leaf_7685) (leaf_2 drdoom_leaf_62942) (leaf_3 drdoom_leaf_29364) (leaf_4 drdoom_leaf_97437) (leaf_5 drdoom_leaf_28199)) (let ((a!1 (and (bvule leaf_5 #xffffffffffffffe8)
                (or (not (= leaf_4
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 leaf_3))))
      (a!2 (not (or (and (= leaf_2 #x000000000000) (bvule leaf_1 #xbfe8))
                    (not (= leaf_2 #x000000000000))
                    (bvule #xfff0 leaf_1)))))
(let ((a!3 (bvand (ite (or (not a!1) a!2) #x0000 leaf_0) #xffff)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not (= a!3 #x0000))))))))
; instance: mask of leaf 122531
(assert (let ((leaf_0 drdoom_leaf_122530) (leaf_1 drdoom_leaf_138100) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_157360)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0010111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 125285
(assert (let ((leaf_0 drdoom_leaf_8737) (leaf_1 drdoom_leaf_84118) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_149263)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 132966
(assert (let ((leaf_0 drdoom_leaf_114179) (leaf_1 drdoom_leaf_15003) (leaf_2 drdoom_leaf_152213) (leaf_3 drdoom_leaf_123844) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_28396) (leaf_6 drdoom_leaf_139048) (leaf_7 drdoom_leaf_149287) (leaf_8 drdoom_leaf_96564) (leaf_9 drdoom_leaf_54765) (leaf_10 drdoom_leaf_107538)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!4 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_9))
                         ((_ zero_extend 7) leaf_8))))
      (a!6 (bvule (bvadd ((_ zero_extend 8) leaf_8)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_7)))
                  #xbff0))
      (a!7 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) leaf_8)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_7))))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_8))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_6))))
      (a!5 (or (not (and (= leaf_10 #b0)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)))
               a!4))
      (a!8 (or (and (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    (= leaf_2 #x00)
                    (= leaf_1 #x00)
                    a!6)
               a!7
               (not (and (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00))))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!9 (or (not (and (bvule a!3 #xfffffffffffffff0) a!5)) (not a!8))))
(let ((a!10 (not (= (bvand (ite a!9 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!10)))))))))
; instance: mask of leaf 143043
(assert (let ((leaf_0 drdoom_leaf_132966) (leaf_1 drdoom_leaf_102666) (leaf_2 drdoom_leaf_12179) (leaf_3 drdoom_leaf_102663)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: node 289 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_119266) (leaf_1 drdoom_leaf_66985)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #x0000000000010007))))
; instance: node 2229 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 2760 (distinct)
(assert (let ((leaf_0 drdoom_leaf_114268)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4940 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_93552) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 7097 (distinct)
(assert (let ((leaf_0 drdoom_leaf_74781)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 11385 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6328)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 11736 (distinct)
(assert (let ((leaf_0 drdoom_leaf_26023) (leaf_1 drdoom_leaf_28840) (leaf_2 drdoom_leaf_119266) (leaf_3 drdoom_leaf_65217) (leaf_4 drdoom_leaf_132037) (leaf_5 drdoom_leaf_68746) (leaf_6 drdoom_leaf_12179) (leaf_7 drdoom_leaf_97575) (leaf_8 drdoom_leaf_102078) (leaf_9 drdoom_leaf_114050) (leaf_10 drdoom_leaf_16670) (leaf_11 drdoom_leaf_20940) (leaf_12 drdoom_leaf_6924) (leaf_13 drdoom_leaf_76787) (leaf_14 drdoom_leaf_66708) (leaf_15 drdoom_leaf_122948) (leaf_16 drdoom_leaf_137032) (leaf_17 drdoom_leaf_72066) (leaf_18 drdoom_leaf_63151) (leaf_19 drdoom_leaf_46599) (leaf_20 drdoom_leaf_33686) (leaf_21 drdoom_leaf_93552) (leaf_22 drdoom_leaf_152729) (leaf_23 drdoom_leaf_145794) (leaf_24 drdoom_leaf_140861) (leaf_25 drdoom_leaf_128726) (leaf_26 drdoom_leaf_57592) (leaf_27 drdoom_leaf_5823) (leaf_28 drdoom_leaf_54283) (leaf_29 drdoom_leaf_135028) (leaf_30 drdoom_leaf_146235) (leaf_31 drdoom_leaf_75533) (leaf_32 drdoom_leaf_47075) (leaf_33 drdoom_leaf_84118) (leaf_34 drdoom_leaf_149263)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_33) #b0000111)))
      (a!3 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_27))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_32)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_28))))
      (a!7 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_25)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_24)))))
      (a!9 (bvule (bvadd ((_ zero_extend 8) leaf_25)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_24)))
                  #xbff8))
      (a!10 (bvadd (bvadd ((_ zero_extend 9) leaf_25)
                          (bvmul #b00000000100000000
                                 ((_ zero_extend 9) leaf_24)))
                   (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_23))))
      (a!12 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_21) #b0001111)))
      (a!14 (bvule (bvadd ((_ zero_extend 8) leaf_12)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_20)))
                   #xbff0))
      (a!15 (bvule #xfff8
                   (bvadd ((_ zero_extend 8) leaf_12)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_20)))))
      (a!17 (bvadd (bvadd ((_ zero_extend 56) leaf_12)
                          (bvmul #x0000000000000100
                                 ((_ zero_extend 56) leaf_20)))
                   (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_18))))
      (a!21 (bvule #b111111111111000
                   (bvadd ((_ zero_extend 7) leaf_12)
                          (bvmul #b000000100000000 ((_ zero_extend 8) leaf_11)))))
      (a!23 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!25 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!26 (and (bvule leaf_2 #xfffffffffffffff8)
                 (or (not (= leaf_4 #x000000000000)) (bvule #x8000 leaf_3))))
      (a!27 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!29 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff0))
                     (not (= leaf_4 #x000000000000))
                     (bvule #xfff8 leaf_3))))
      (a!30 (and (bvule leaf_2 #xfffffffffffffff0)
                 (or (not (= leaf_1
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_34
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_26)))
                  ((_ zero_extend 56) leaf_25)))
      (a!8 (or (not (and (= leaf_32 #x00)
                         (= leaf_30 #x00)
                         (= leaf_29 #x00)
                         (= leaf_28 #x00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)))
               a!7))
      (a!11 (or (and (= leaf_32 #x00)
                     (= leaf_30 #x00)
                     (= leaf_29 #x00)
                     (= leaf_28 #x00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     a!9)
                (not (and (= leaf_31 #b0000000)
                          (= leaf_30 #x00)
                          (= leaf_29 #x00)
                          (= leaf_28 #x00)
                          (= leaf_27 #x00)
                          (= leaf_26 #x00)))
                (bvule #b10000000000000000 a!10)))
      (a!13 (not (or (not (= leaf_22
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12)))
      (a!16 (or (and (= leaf_18 #x00)
                     (= leaf_17 #x00)
                     (= leaf_16 #x00)
                     (= leaf_15 #x00)
                     (= leaf_14 #x00)
                     (= leaf_13 #x00)
                     a!14)
                a!15
                (not (and (= leaf_18 #x00)
                          (= leaf_17 #x00)
                          (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)))))
      (a!18 (bvadd (bvadd a!17
                          (bvmul #x0001000000000000
                                 ((_ zero_extend 56) leaf_14)))
                   (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_17))))
      (a!22 (or (not (and (= leaf_19 #b0)
                          (= leaf_18 #x00)
                          (= leaf_17 #x00)
                          (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)))
                a!21))
      (a!24 (not (or (not (= leaf_10
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!23)))
      (a!28 (not (or (not (= leaf_7
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!27))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_29)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_24))))
      (a!19 (bvadd (bvadd a!18
                          (bvmul #x0100000000000000
                                 ((_ zero_extend 56) leaf_13)))
                   (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_15)))))
(let ((a!6 (bvule (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_30)))
                  #xfffffffffffffff8))
      (a!20 (bvule (bvadd a!19
                          (bvmul #x0000000100000000
                                 ((_ zero_extend 56) leaf_16)))
                   #xfffffffffffffff0)))
(let ((a!31 (or a!2
                (or (not (and a!6 a!8)) (not a!11))
                a!13
                (or (not a!16) (not (and a!20 a!22)))
                a!24
                (or a!25 (not a!26))
                a!28
                (or a!29 (not a!30)))))
  (= (distinct a!31 a!31) false))))))))
; instance: node 12101 (distinct)
(assert (let ((leaf_0 drdoom_leaf_72757)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 17346 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_138100) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0010111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0010111))))
; instance: rule 0 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000010000000000)
                (not (= ((_ extract 47 40) x0) #x00)))))
  (not a!1))))
; instance: node 20396 (extract, rule 0) bound 0
(assert (bvult #x0000000000000000 #x0000010000000000))
; instance: node 21618 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30810)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 1 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000000000100)
                (not (= ((_ extract 15 8) x0) #x00)))))
  (not a!1))))
; instance: node 23237 (extract, rule 1) bound 0
(assert (bvult #x0000000000000000 #x0000000000000100))
; instance: node 23352 (distinct)
(assert (let ((leaf_0 drdoom_leaf_152228)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 23481 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 24449 (distinct)
(assert (let ((leaf_0 drdoom_leaf_26023) (leaf_1 drdoom_leaf_28840) (leaf_2 drdoom_leaf_119266) (leaf_3 drdoom_leaf_65217) (leaf_4 drdoom_leaf_132037) (leaf_5 drdoom_leaf_68746) (leaf_6 drdoom_leaf_12179) (leaf_7 drdoom_leaf_97575) (leaf_8 drdoom_leaf_102078) (leaf_9 drdoom_leaf_114050) (leaf_10 drdoom_leaf_16670) (leaf_11 drdoom_leaf_15003) (leaf_12 drdoom_leaf_152213) (leaf_13 drdoom_leaf_123844) (leaf_14 drdoom_leaf_89702) (leaf_15 drdoom_leaf_28396) (leaf_16 drdoom_leaf_139048) (leaf_17 drdoom_leaf_149287) (leaf_18 drdoom_leaf_96564) (leaf_19 drdoom_leaf_54765) (leaf_20 drdoom_leaf_107538) (leaf_21 drdoom_leaf_102666) (leaf_22 drdoom_leaf_102663) (leaf_23 drdoom_leaf_145794) (leaf_24 drdoom_leaf_140861) (leaf_25 drdoom_leaf_128726) (leaf_26 drdoom_leaf_57592) (leaf_27 drdoom_leaf_5823) (leaf_28 drdoom_leaf_54283) (leaf_29 drdoom_leaf_135028) (leaf_30 drdoom_leaf_146235) (leaf_31 drdoom_leaf_75533) (leaf_32 drdoom_leaf_47075) (leaf_33 drdoom_leaf_84118) (leaf_34 drdoom_leaf_149263)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_33) #b0000111)))
      (a!3 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_27))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_32)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_28))))
      (a!7 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_25)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_24)))))
      (a!9 (bvule (bvadd ((_ zero_extend 8) leaf_25)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_24)))
                  #xbff8))
      (a!10 (bvadd (bvadd ((_ zero_extend 9) leaf_25)
                          (bvmul #b00000000100000000
                                 ((_ zero_extend 9) leaf_24)))
                   (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_23))))
      (a!12 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_21) #b0001111)))
      (a!14 (bvadd (bvadd (bvmul #x0100000000000000
                                 ((_ zero_extend 56) leaf_11))
                          (bvmul #x0000000001000000
                                 ((_ zero_extend 56) leaf_15)))
                   (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_14))))
      (a!17 (bvule #b111111111111000
                   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_19))
                          ((_ zero_extend 7) leaf_18))))
      (a!19 (bvule (bvadd ((_ zero_extend 8) leaf_18)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_17)))
                   #xbff0))
      (a!20 (bvule #xfff8
                   (bvadd ((_ zero_extend 8) leaf_18)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_17)))))
      (a!23 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!25 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!26 (and (bvule leaf_2 #xfffffffffffffff8)
                 (or (not (= leaf_4 #x000000000000)) (bvule #x8000 leaf_3))))
      (a!27 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!29 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff0))
                     (not (= leaf_4 #x000000000000))
                     (bvule #xfff8 leaf_3))))
      (a!30 (and (bvule leaf_2 #xfffffffffffffff0)
                 (or (not (= leaf_1
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_34
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_26)))
                  ((_ zero_extend 56) leaf_25)))
      (a!8 (or (not (and (= leaf_32 #x00)
                         (= leaf_30 #x00)
                         (= leaf_29 #x00)
                         (= leaf_28 #x00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)))
               a!7))
      (a!11 (or (and (= leaf_32 #x00)
                     (= leaf_30 #x00)
                     (= leaf_29 #x00)
                     (= leaf_28 #x00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     a!9)
                (not (and (= leaf_31 #b0000000)
                          (= leaf_30 #x00)
                          (= leaf_29 #x00)
                          (= leaf_28 #x00)
                          (= leaf_27 #x00)
                          (= leaf_26 #x00)))
                (bvule #b10000000000000000 a!10)))
      (a!13 (not (or (not (= leaf_22
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12)))
      (a!15 (bvadd (bvadd (bvadd a!14 ((_ zero_extend 56) leaf_18))
                          (bvmul #x0000010000000000
                                 ((_ zero_extend 56) leaf_13)))
                   (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_16))))
      (a!18 (or (not (and (= leaf_20 #b0)
                          (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)))
                a!17))
      (a!21 (or (and (= leaf_16 #x00)
                     (= leaf_15 #x00)
                     (= leaf_14 #x00)
                     (= leaf_13 #x00)
                     (= leaf_12 #x00)
                     (= leaf_11 #x00)
                     a!19)
                a!20
                (not (and (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)))))
      (a!24 (not (or (not (= leaf_10
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!23)))
      (a!28 (not (or (not (= leaf_7
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!27))))
(let ((a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_29)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_24))))
      (a!16 (bvadd (bvadd a!15
                          (bvmul #x0000000000000100
                                 ((_ zero_extend 56) leaf_17)))
                   (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_12)))))
(let ((a!6 (bvule (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_30)))
                  #xfffffffffffffff8))
      (a!22 (or (not (and (bvule a!16 #xfffffffffffffff0) a!18)) (not a!21))))
(let ((a!31 (or a!2
                (or (not (and a!6 a!8)) (not a!11))
                a!13
                a!22
                a!24
                (or a!25 (not a!26))
                a!28
                (or a!29 (not a!30)))))
  (= (distinct a!31 a!31) false))))))))
; instance: node 25266 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000014 leaf_0) (bvadd leaf_0 #x0000000000000014))))
; instance: node 25664 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 28593 (distinct)
(assert (let ((leaf_0 drdoom_leaf_26501)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 28918 (distinct)
(assert (let ((leaf_0 drdoom_leaf_26023) (leaf_1 drdoom_leaf_28840) (leaf_2 drdoom_leaf_119266) (leaf_3 drdoom_leaf_65217) (leaf_4 drdoom_leaf_132037) (leaf_5 drdoom_leaf_68746) (leaf_6 drdoom_leaf_12179) (leaf_7 drdoom_leaf_97575) (leaf_8 drdoom_leaf_102078) (leaf_9 drdoom_leaf_114050) (leaf_10 drdoom_leaf_16670) (leaf_11 drdoom_leaf_7685) (leaf_12 drdoom_leaf_62942) (leaf_13 drdoom_leaf_29364) (leaf_14 drdoom_leaf_97437) (leaf_15 drdoom_leaf_28199) (leaf_16 drdoom_leaf_138100) (leaf_17 drdoom_leaf_157360) (leaf_18 drdoom_leaf_20940) (leaf_19 drdoom_leaf_6924) (leaf_20 drdoom_leaf_76787) (leaf_21 drdoom_leaf_66708) (leaf_22 drdoom_leaf_122948) (leaf_23 drdoom_leaf_137032) (leaf_24 drdoom_leaf_72066) (leaf_25 drdoom_leaf_63151) (leaf_26 drdoom_leaf_46599) (leaf_27 drdoom_leaf_33686) (leaf_28 drdoom_leaf_93552) (leaf_29 drdoom_leaf_152729)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_28) #b0001111)))
      (a!3 (bvule (bvadd ((_ zero_extend 8) leaf_19)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_27)))
                  #xbff0))
      (a!4 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) leaf_19)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_27)))))
      (a!6 (bvadd (bvadd ((_ zero_extend 56) leaf_19)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_27)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_25))))
      (a!10 (bvule #b111111111111000
                   (bvadd ((_ zero_extend 7) leaf_19)
                          (bvmul #b000000100000000 ((_ zero_extend 8) leaf_18)))))
      (a!12 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_16) #b0010111)))
      (a!14 (and (bvule leaf_15 #xffffffffffffffe8)
                 (or (not (= leaf_14
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111110000 leaf_13))))
      (a!15 (not (or (and (= leaf_12 #x000000000000) (bvule leaf_11 #xbfe8))
                     (not (= leaf_12 #x000000000000))
                     (bvule #xfff0 leaf_11))))
      (a!16 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!18 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!19 (and (bvule leaf_2 #xfffffffffffffff8)
                 (or (not (= leaf_4 #x000000000000)) (bvule #x8000 leaf_3))))
      (a!20 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!22 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff0))
                     (not (= leaf_4 #x000000000000))
                     (bvule #xfff8 leaf_3))))
      (a!23 (and (bvule leaf_2 #xfffffffffffffff0)
                 (or (not (= leaf_1
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_29
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!5 (or (and (= leaf_25 #x00)
                    (= leaf_24 #x00)
                    (= leaf_23 #x00)
                    (= leaf_22 #x00)
                    (= leaf_21 #x00)
                    (= leaf_20 #x00)
                    a!3)
               a!4
               (not (and (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_21)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_24))))
      (a!11 (or (not (and (= leaf_26 #b0)
                          (= leaf_25 #x00)
                          (= leaf_24 #x00)
                          (= leaf_23 #x00)
                          (= leaf_22 #x00)
                          (= leaf_21 #x00)
                          (= leaf_20 #x00)))
                a!10))
      (a!13 (not (or (not (= leaf_17
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12)))
      (a!17 (not (or (not (= leaf_10
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!16)))
      (a!21 (not (or (not (= leaf_7
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!20))))
(let ((a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_20)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_22)))))
(let ((a!9 (bvule (bvadd a!8
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_23)))
                  #xfffffffffffffff0)))
(let ((a!24 (or a!2
                (or (not a!5) (not (and a!9 a!11)))
                a!13
                (or (not a!14) a!15)
                a!17
                (or a!18 (not a!19))
                a!21
                (or a!22 (not a!23)))))
  (= (distinct a!24 a!24) false))))))))
; instance: node 31761 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000013 leaf_0) (bvadd leaf_0 #x0000000000000013))))
; instance: node 38553 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30031)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 2 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000100000000)
                (not (= ((_ extract 39 32) x0) #x00)))))
  (not a!1))))
; instance: node 38564 (extract, rule 2) bound 0
(assert (bvult #x0000000000000000 #x0000000100000000))
; instance: node 42998 (distinct)
(assert (let ((leaf_0 drdoom_leaf_33374)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 43669 (distinct)
(assert (let ((leaf_0 drdoom_leaf_51089)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 44936 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 45610 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 46746 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x0000000000000009 a!3) (bvadd a!3 #x0000000000000009)))))))
; instance: rule 3 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000001000000)
                (not (= ((_ extract 31 24) x0) #x00)))))
  (not a!1))))
; instance: node 50837 (extract, rule 3) bound 0
(assert (bvult #x0000000000000000 #x0000000001000000))
; instance: node 51855 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 54829 (distinct)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 56414 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_115094)) (= (bvadd (bvadd leaf_0 #x0000000000110000) #x0000000000000058)
   (bvadd leaf_0 #x0000000000110058))))
; instance: node 58004 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_84118) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0000111))))
; instance: node 58572 (distinct)
(assert (let ((leaf_0 drdoom_leaf_50539)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 58868 (distinct)
(assert (let ((leaf_0 drdoom_leaf_12128)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 59891 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_68746) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: rule 4 (concat)
(assert (let ((x0 drdoom_leaf_33686) (x1 drdoom_leaf_6924) (y0 ((_ zero_extend 8) drdoom_leaf_33686)) (y1 ((_ zero_extend 8) drdoom_leaf_6924))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 62046 (concat, rule 4) link 0
(assert (let ((leaf_0 drdoom_leaf_33686)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 62046 (concat, rule 4) link 1
(assert (let ((leaf_1 drdoom_leaf_6924)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 62046 (concat, rule 4) bound 1
(assert (let ((leaf_1 drdoom_leaf_6924)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 62046 (concat, rule 4) recombine
(assert (let ((leaf_0 drdoom_leaf_33686) (leaf_1 drdoom_leaf_6924)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd ((_ zero_extend 8) leaf_1) (bvmul #x0100 ((_ zero_extend 8) leaf_0))))))
; instance: rule 5 (concat)
(assert (let ((x0 drdoom_leaf_15003) (x1 drdoom_leaf_152213) (x2 drdoom_leaf_123844) (x3 drdoom_leaf_89702) (x4 drdoom_leaf_28396) (x5 drdoom_leaf_139048) (x6 drdoom_leaf_149287) (x7 drdoom_leaf_96564) (y0 ((_ zero_extend 56) drdoom_leaf_15003)) (y1 ((_ zero_extend 56) drdoom_leaf_152213)) (y2 ((_ zero_extend 56) drdoom_leaf_123844)) (y3 ((_ zero_extend 56) drdoom_leaf_89702)) (y4 ((_ zero_extend 56) drdoom_leaf_28396)) (y5 ((_ zero_extend 56) drdoom_leaf_139048)) (y6 ((_ zero_extend 56) drdoom_leaf_149287)) (y7 ((_ zero_extend 56) drdoom_leaf_96564))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 63130 (concat, rule 5) link 0
(assert (let ((leaf_0 drdoom_leaf_15003)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 63130 (concat, rule 5) link 1
(assert (let ((leaf_1 drdoom_leaf_152213)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 63130 (concat, rule 5) bound 1
(assert (let ((leaf_1 drdoom_leaf_152213)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 2
(assert (let ((leaf_2 drdoom_leaf_123844)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 63130 (concat, rule 5) bound 2
(assert (let ((leaf_2 drdoom_leaf_123844)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 3
(assert (let ((leaf_3 drdoom_leaf_89702)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 63130 (concat, rule 5) bound 3
(assert (let ((leaf_3 drdoom_leaf_89702)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 4
(assert (let ((leaf_4 drdoom_leaf_28396)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 63130 (concat, rule 5) bound 4
(assert (let ((leaf_4 drdoom_leaf_28396)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 5
(assert (let ((leaf_5 drdoom_leaf_139048)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 63130 (concat, rule 5) bound 5
(assert (let ((leaf_5 drdoom_leaf_139048)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 6
(assert (let ((leaf_6 drdoom_leaf_149287)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 63130 (concat, rule 5) bound 6
(assert (let ((leaf_6 drdoom_leaf_149287)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) link 7
(assert (let ((leaf_7 drdoom_leaf_96564)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 63130 (concat, rule 5) bound 7
(assert (let ((leaf_7 drdoom_leaf_96564)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 63130 (concat, rule 5) recombine
(assert (let ((leaf_0 drdoom_leaf_15003) (leaf_1 drdoom_leaf_152213) (leaf_2 drdoom_leaf_123844) (leaf_3 drdoom_leaf_89702) (leaf_4 drdoom_leaf_28396) (leaf_5 drdoom_leaf_139048) (leaf_6 drdoom_leaf_149287) (leaf_7 drdoom_leaf_96564)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd (bvadd a!4 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7)) a!6))))))
; instance: node 64214 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_115094)) (= (bvadd #x0000000000110000 leaf_0) (bvadd leaf_0 #x0000000000110000))))
; instance: node 65160 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 66659 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 67160 (extract)
(assert (= #x00 ((_ extract 7 0) #x0000000000000000)))
; instance: node 68496 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199) (leaf_1 drdoom_leaf_115094)) (= (bvadd #xffffffffffef0017 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #xffffffffffef0017))))
; instance: node 68802 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000011 leaf_0) (bvadd leaf_0 #x0000000000000011))))
; instance: node 68887 (distinct)
(assert (let ((leaf_0 drdoom_leaf_140579)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 70359 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_115094) (leaf_1 drdoom_leaf_6924) (leaf_2 drdoom_leaf_33686) (leaf_3 drdoom_leaf_63151) (leaf_4 drdoom_leaf_72066) (leaf_5 drdoom_leaf_137032) (leaf_6 drdoom_leaf_122948) (leaf_7 drdoom_leaf_66708) (leaf_8 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvneg leaf_0))))
(let ((a!4 (bvadd #xffffffffffef000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
  (= a!4 (bvadd a!6 #xffffffffffef000f))))))))
; instance: node 71314 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787) (leaf_8 drdoom_leaf_66985)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3))))
      (a!5 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvneg leaf_8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000008))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9))
     (bvadd a!7 #x000000000001000f))))))))
; instance: rule 6 (concat)
(assert (let ((x0 drdoom_leaf_145794) (x1 drdoom_leaf_140861) (x2 drdoom_leaf_128726) (y0 ((_ zero_extend 16) drdoom_leaf_145794)) (y1 ((_ zero_extend 9) drdoom_leaf_140861)) (y2 ((_ zero_extend 9) drdoom_leaf_128726))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b10000000000000000)
                            (bvmul y1 #b00000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b00000000100000000)
            (bvult y2 #b00000000100000000)
            (not a!1))))))
; instance: node 71439 (concat, rule 6) link 0
(assert (let ((leaf_0 drdoom_leaf_145794)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 71439 (concat, rule 6) link 1
(assert (let ((leaf_1 drdoom_leaf_140861)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 9) leaf_1)))))
; instance: node 71439 (concat, rule 6) bound 1
(assert (let ((leaf_1 drdoom_leaf_140861)) (bvult ((_ zero_extend 9) leaf_1) #b00000000100000000)))
; instance: node 71439 (concat, rule 6) link 2
(assert (let ((leaf_2 drdoom_leaf_128726)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 9) leaf_2)))))
; instance: node 71439 (concat, rule 6) bound 2
(assert (let ((leaf_2 drdoom_leaf_128726)) (bvult ((_ zero_extend 9) leaf_2) #b00000000100000000)))
; instance: node 71439 (concat, rule 6) recombine
(assert (let ((leaf_0 drdoom_leaf_145794) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_128726)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0) #b10000000000000000)
                         (bvmul ((_ zero_extend 9) leaf_1) #b00000000100000000))
                  ((_ zero_extend 9) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 9) leaf_2)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_1)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 71829 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x0000000000000008 a!3) (bvadd a!3 #x0000000000000008)))))))
; instance: node 72233 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x0000000000000009
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000009)))
  (= a!4 a!5)))))))
; instance: node 74018 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266) (leaf_1 drdoom_leaf_115094)) (= (bvadd #xffffffffffef0007 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffef0007))))
; instance: node 74362 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000c a!3) (bvadd a!3 #x000000000000000c)))))))
; instance: node 75694 (distinct)
(assert (let ((leaf_0 drdoom_leaf_157653)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 76006 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_28199) (leaf_1 drdoom_leaf_66985)) (= (bvsub (bvadd leaf_0 #x0000000000000010) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010017))))
; instance: node 81925 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592) (leaf_8 drdoom_leaf_66985)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0)))
      (a!5 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvneg leaf_8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))))
      (a!6 (bvadd (bvadd (bvadd a!5 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvsub (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvadd leaf_8 #xfffffffffffefff9)))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000010007)))
  (= a!4 a!7)))))))
; instance: node 82191 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: node 86242 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_66985)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 86664 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000f
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000f)))
  (= a!4 a!5)))))))
; instance: node 87036 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_68746) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0000111))))
; instance: node 87792 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000a
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000a)))
  (= a!4 a!5)))))))
; instance: node 88284 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000a a!3) (bvadd a!3 #x000000000000000a)))))))
; instance: node 91372 (distinct)
(assert (let ((leaf_0 drdoom_leaf_86929)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 92418 (distinct)
(assert (let ((leaf_0 drdoom_leaf_103927)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: rule 4 (concat)
(assert (let ((x0 drdoom_leaf_140861) (x1 drdoom_leaf_128726) (y0 ((_ zero_extend 8) drdoom_leaf_140861)) (y1 ((_ zero_extend 8) drdoom_leaf_128726))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 96386 (concat, rule 4) link 0
(assert (let ((leaf_0 drdoom_leaf_140861)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 96386 (concat, rule 4) link 1
(assert (let ((leaf_1 drdoom_leaf_128726)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 96386 (concat, rule 4) bound 1
(assert (let ((leaf_1 drdoom_leaf_128726)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 96386 (concat, rule 4) recombine
(assert (let ((leaf_0 drdoom_leaf_140861) (leaf_1 drdoom_leaf_128726)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd ((_ zero_extend 8) leaf_1) (bvmul #x0100 ((_ zero_extend 8) leaf_0))))))
; instance: node 97541 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: node 102488 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003) (leaf_8 drdoom_leaf_66985)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvneg leaf_8))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!7 (bvadd (bvadd a!6
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvsub (bvadd a!3 #x0000000000000008) (bvadd leaf_8 #xfffffffffffefff9))
     (bvadd a!7 #x000000000001000f))))))))
; instance: node 104924 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 105151 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000e
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000e)))
  (= a!4 a!5)))))))
; instance: node 105808 (distinct)
(assert (let ((leaf_0 drdoom_leaf_109808)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 106244 (distinct)
(assert (let ((leaf_0 drdoom_leaf_106909)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 106890 (extract)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))))
  (= a!4 leaf_0)))))))
; instance: node 106920 (extract)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3))))))
  (= a!4 leaf_0)))))))
; instance: node 107069 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: node 107070 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000d
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000d)))
  (= a!4 a!5)))))))
; instance: rule 5 (concat)
(assert (let ((x0 drdoom_leaf_57592) (x1 drdoom_leaf_5823) (x2 drdoom_leaf_54283) (x3 drdoom_leaf_135028) (x4 drdoom_leaf_146235) (x5 drdoom_leaf_47075) (x6 drdoom_leaf_140861) (x7 drdoom_leaf_128726) (y0 ((_ zero_extend 56) drdoom_leaf_57592)) (y1 ((_ zero_extend 56) drdoom_leaf_5823)) (y2 ((_ zero_extend 56) drdoom_leaf_54283)) (y3 ((_ zero_extend 56) drdoom_leaf_135028)) (y4 ((_ zero_extend 56) drdoom_leaf_146235)) (y5 ((_ zero_extend 56) drdoom_leaf_47075)) (y6 ((_ zero_extend 56) drdoom_leaf_140861)) (y7 ((_ zero_extend 56) drdoom_leaf_128726))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 107081 (concat, rule 5) link 0
(assert (let ((leaf_0 drdoom_leaf_57592)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 107081 (concat, rule 5) link 1
(assert (let ((leaf_1 drdoom_leaf_5823)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 107081 (concat, rule 5) bound 1
(assert (let ((leaf_1 drdoom_leaf_5823)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 2
(assert (let ((leaf_2 drdoom_leaf_54283)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 107081 (concat, rule 5) bound 2
(assert (let ((leaf_2 drdoom_leaf_54283)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 3
(assert (let ((leaf_3 drdoom_leaf_135028)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 107081 (concat, rule 5) bound 3
(assert (let ((leaf_3 drdoom_leaf_135028)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 4
(assert (let ((leaf_4 drdoom_leaf_146235)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 107081 (concat, rule 5) bound 4
(assert (let ((leaf_4 drdoom_leaf_146235)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 5
(assert (let ((leaf_5 drdoom_leaf_47075)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 107081 (concat, rule 5) bound 5
(assert (let ((leaf_5 drdoom_leaf_47075)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 6
(assert (let ((leaf_6 drdoom_leaf_140861)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 107081 (concat, rule 5) bound 6
(assert (let ((leaf_6 drdoom_leaf_140861)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) link 7
(assert (let ((leaf_7 drdoom_leaf_128726)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 107081 (concat, rule 5) bound 7
(assert (let ((leaf_7 drdoom_leaf_128726)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 107081 (concat, rule 5) recombine
(assert (let ((leaf_0 drdoom_leaf_57592) (leaf_1 drdoom_leaf_5823) (leaf_2 drdoom_leaf_54283) (leaf_3 drdoom_leaf_135028) (leaf_4 drdoom_leaf_146235) (leaf_5 drdoom_leaf_47075) (leaf_6 drdoom_leaf_140861) (leaf_7 drdoom_leaf_128726)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  ((_ zero_extend 56) leaf_7))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))))))
; instance: node 107085 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 107470 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x0000000000000008
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000008)))
  (= a!4 a!5)))))))
; instance: node 108052 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266) (leaf_1 drdoom_leaf_115094)) (= (bvadd #xffffffffffef000f leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffef000f))))
; instance: node 108800 (distinct)
(assert (let ((leaf_0 drdoom_leaf_134960)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 109677 (distinct)
(assert (let ((leaf_0 drdoom_leaf_131516)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 112447 (distinct)
(assert (let ((leaf_0 drdoom_leaf_66985)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 116440 (distinct)
(assert (let ((leaf_0 drdoom_leaf_26023) (leaf_1 drdoom_leaf_28840) (leaf_2 drdoom_leaf_119266) (leaf_3 drdoom_leaf_65217) (leaf_4 drdoom_leaf_132037) (leaf_5 drdoom_leaf_68746) (leaf_6 drdoom_leaf_12179) (leaf_7 drdoom_leaf_97575) (leaf_8 drdoom_leaf_102078) (leaf_9 drdoom_leaf_114050) (leaf_10 drdoom_leaf_16670) (leaf_11 drdoom_leaf_7685) (leaf_12 drdoom_leaf_62942) (leaf_13 drdoom_leaf_29364) (leaf_14 drdoom_leaf_97437) (leaf_15 drdoom_leaf_28199) (leaf_16 drdoom_leaf_138100) (leaf_17 drdoom_leaf_157360)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_16) #b0010111)))
      (a!3 (and (bvule leaf_15 #xffffffffffffffe8)
                (or (not (= leaf_14
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 leaf_13))))
      (a!4 (not (or (and (= leaf_12 #x000000000000) (bvule leaf_11 #xbfe8))
                    (not (= leaf_12 #x000000000000))
                    (bvule #xfff0 leaf_11))))
      (a!5 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!7 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff8))
                    (bvule #b10000000000000000 leaf_9)
                    (not (= leaf_8
                            #b00000000000000000000000000000000000000000000000)))))
      (a!8 (and (bvule leaf_2 #xfffffffffffffff8)
                (or (not (= leaf_4 #x000000000000)) (bvule #x8000 leaf_3))))
      (a!9 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!11 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff0))
                     (not (= leaf_4 #x000000000000))
                     (bvule #xfff8 leaf_3))))
      (a!12 (and (bvule leaf_2 #xfffffffffffffff0)
                 (or (not (= leaf_1
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_0)))))
(let ((a!2 (not (or (not (= leaf_17
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!6 (not (or (not (= leaf_10
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!5)))
      (a!10 (not (or (not (= leaf_7
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!9))))
(let ((a!13 (or a!2
                (or (not a!3) a!4)
                a!6
                (or a!7 (not a!8))
                a!10
                (or a!11 (not a!12)))))
  (= (distinct a!13 a!13) false))))))
; instance: node 117537 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000b a!3) (bvadd a!3 #x000000000000000b)))))))
; instance: node 117907 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000e a!3) (bvadd a!3 #x000000000000000e)))))))
; instance: node 119723 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000016 leaf_0) (bvadd leaf_0 #x0000000000000016))))
; instance: rule 7 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0001000000000000)
                (not (= ((_ extract 55 48) x0) #x00)))))
  (not a!1))))
; instance: node 120032 (extract, rule 7) bound 0
(assert (bvult #x0000000000000000 #x0001000000000000))
; instance: node 120233 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000010 leaf_0) (bvadd leaf_0 #x0000000000000010))))
; instance: node 121357 (distinct)
(assert (let ((leaf_0 drdoom_leaf_105149)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 122827 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_102666) (leaf_1 drdoom_leaf_12179)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 123459 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_12179)) (= (bvmul #b1111111 leaf_0) (bvneg leaf_0))))
; instance: node 124623 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000f a!3) (bvadd a!3 #x000000000000000f)))))))
; instance: node 125250 (distinct)
(assert (let ((leaf_0 drdoom_leaf_43519)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 130854 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 130865 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000c
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000c)))
  (= a!4 a!5)))))))
; instance: node 131463 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_96564) (leaf_1 drdoom_leaf_149287) (leaf_2 drdoom_leaf_139048) (leaf_3 drdoom_leaf_28396) (leaf_4 drdoom_leaf_89702) (leaf_5 drdoom_leaf_123844) (leaf_6 drdoom_leaf_152213) (leaf_7 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd #x000000000000000d a!3) (bvadd a!3 #x000000000000000d)))))))
; instance: rule 8 (concat)
(assert (let ((x0 drdoom_leaf_54765) (x1 drdoom_leaf_96564) (y0 ((_ zero_extend 8) drdoom_leaf_54765)) (y1 ((_ zero_extend 7) drdoom_leaf_96564))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #b000000100000000) y1)))))
  (not (and (= x0 ((_ extract 6 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #b000000100000000)
            a!1)))))
; instance: node 131542 (concat, rule 8) link 0
(assert (let ((leaf_0 drdoom_leaf_54765)) (= leaf_0 ((_ extract 6 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 131542 (concat, rule 8) link 1
(assert (let ((leaf_1 drdoom_leaf_96564)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 7) leaf_1)))))
; instance: node 131542 (concat, rule 8) bound 1
(assert (let ((leaf_1 drdoom_leaf_96564)) (bvult ((_ zero_extend 7) leaf_1) #b000000100000000)))
; instance: node 131542 (concat, rule 8) recombine
(assert (let ((leaf_0 drdoom_leaf_54765) (leaf_1 drdoom_leaf_96564)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #b000000100000000)
          ((_ zero_extend 7) leaf_1))
   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_0))
          ((_ zero_extend 7) leaf_1)))))
; instance: node 131636 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_115094) (leaf_1 drdoom_leaf_128726) (leaf_2 drdoom_leaf_140861) (leaf_3 drdoom_leaf_47075) (leaf_4 drdoom_leaf_146235) (leaf_5 drdoom_leaf_135028) (leaf_6 drdoom_leaf_54283) (leaf_7 drdoom_leaf_5823) (leaf_8 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  ((_ zero_extend 56) leaf_1)))
      (a!5 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvneg leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2))))
      (a!6 (bvadd (bvadd (bvadd a!5 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (bvadd #xffffffffffef0007
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  #xffffffffffef0007)))
  (= a!4 a!7)))))))
; instance: node 132027 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_115094)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 132150 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_115094) (leaf_1 drdoom_leaf_96564) (leaf_2 drdoom_leaf_149287) (leaf_3 drdoom_leaf_139048) (leaf_4 drdoom_leaf_28396) (leaf_5 drdoom_leaf_89702) (leaf_6 drdoom_leaf_123844) (leaf_7 drdoom_leaf_152213) (leaf_8 drdoom_leaf_15003)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3))))
      (a!4 (bvadd (bvadd (bvadd a!1 ((_ zero_extend 56) leaf_1)) (bvneg leaf_0))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  #xffffffffffef000f)))
  (= (bvadd #xffffffffffef000f (bvneg leaf_0) a!3) a!6)))))))
; instance: node 133242 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 133260 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_119266) (leaf_1 drdoom_leaf_66985)) (= (bvsub (bvadd leaf_0 #x0000000000000008) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #x000000000001000f))))
; instance: node 133644 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 133834 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 134161 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000015 leaf_0) (bvadd leaf_0 #x0000000000000015))))
; instance: node 134378 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: rule 5 (concat)
(assert (let ((x0 drdoom_leaf_76787) (x1 drdoom_leaf_66708) (x2 drdoom_leaf_122948) (x3 drdoom_leaf_137032) (x4 drdoom_leaf_72066) (x5 drdoom_leaf_63151) (x6 drdoom_leaf_33686) (x7 drdoom_leaf_6924) (y0 ((_ zero_extend 56) drdoom_leaf_76787)) (y1 ((_ zero_extend 56) drdoom_leaf_66708)) (y2 ((_ zero_extend 56) drdoom_leaf_122948)) (y3 ((_ zero_extend 56) drdoom_leaf_137032)) (y4 ((_ zero_extend 56) drdoom_leaf_72066)) (y5 ((_ zero_extend 56) drdoom_leaf_63151)) (y6 ((_ zero_extend 56) drdoom_leaf_33686)) (y7 ((_ zero_extend 56) drdoom_leaf_6924))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 134955 (concat, rule 5) link 0
(assert (let ((leaf_0 drdoom_leaf_76787)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 134955 (concat, rule 5) link 1
(assert (let ((leaf_1 drdoom_leaf_66708)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 134955 (concat, rule 5) bound 1
(assert (let ((leaf_1 drdoom_leaf_66708)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 2
(assert (let ((leaf_2 drdoom_leaf_122948)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 134955 (concat, rule 5) bound 2
(assert (let ((leaf_2 drdoom_leaf_122948)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 3
(assert (let ((leaf_3 drdoom_leaf_137032)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 134955 (concat, rule 5) bound 3
(assert (let ((leaf_3 drdoom_leaf_137032)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 4
(assert (let ((leaf_4 drdoom_leaf_72066)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 134955 (concat, rule 5) bound 4
(assert (let ((leaf_4 drdoom_leaf_72066)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 5
(assert (let ((leaf_5 drdoom_leaf_63151)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 134955 (concat, rule 5) bound 5
(assert (let ((leaf_5 drdoom_leaf_63151)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 6
(assert (let ((leaf_6 drdoom_leaf_33686)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 134955 (concat, rule 5) bound 6
(assert (let ((leaf_6 drdoom_leaf_33686)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) link 7
(assert (let ((leaf_7 drdoom_leaf_6924)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 134955 (concat, rule 5) bound 7
(assert (let ((leaf_7 drdoom_leaf_6924)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 134955 (concat, rule 5) recombine
(assert (let ((leaf_0 drdoom_leaf_76787) (leaf_1 drdoom_leaf_66708) (leaf_2 drdoom_leaf_122948) (leaf_3 drdoom_leaf_137032) (leaf_4 drdoom_leaf_72066) (leaf_5 drdoom_leaf_63151) (leaf_6 drdoom_leaf_33686) (leaf_7 drdoom_leaf_6924)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_7)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))))))
; instance: node 135581 (distinct)
(assert (= (distinct #x0000000000000000 #x0000000000000000) false))
; instance: node 136756 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000017 leaf_0) (bvadd leaf_0 #x0000000000000017))))
; instance: node 137880 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133244)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 138453 (distinct)
(assert (let ((leaf_0 drdoom_leaf_125285)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: rule 8 (concat)
(assert (let ((x0 drdoom_leaf_20940) (x1 drdoom_leaf_6924) (y0 ((_ zero_extend 8) drdoom_leaf_20940)) (y1 ((_ zero_extend 7) drdoom_leaf_6924))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #b000000100000000) y1)))))
  (not (and (= x0 ((_ extract 6 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #b000000100000000)
            a!1)))))
; instance: node 141271 (concat, rule 8) link 0
(assert (let ((leaf_0 drdoom_leaf_20940)) (= leaf_0 ((_ extract 6 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 141271 (concat, rule 8) link 1
(assert (let ((leaf_1 drdoom_leaf_6924)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 7) leaf_1)))))
; instance: node 141271 (concat, rule 8) bound 1
(assert (let ((leaf_1 drdoom_leaf_6924)) (bvult ((_ zero_extend 7) leaf_1) #b000000100000000)))
; instance: node 141271 (concat, rule 8) recombine
(assert (let ((leaf_0 drdoom_leaf_20940) (leaf_1 drdoom_leaf_6924)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #b000000100000000)
          ((_ zero_extend 7) leaf_1))
   (bvadd ((_ zero_extend 7) leaf_1)
          (bvmul #b000000100000000 ((_ zero_extend 8) leaf_0))))))
; instance: node 141822 (distinct)
(assert (let ((leaf_0 drdoom_leaf_82024)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 144326 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 146189 (distinct)
(assert (let ((leaf_0 drdoom_leaf_110282)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 146258 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 146950 (distinct)
(assert (let ((leaf_0 drdoom_leaf_122531)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 147043 (distinct)
(assert (let ((leaf_0 drdoom_leaf_56027)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 4 (concat)
(assert (let ((x0 drdoom_leaf_149287) (x1 drdoom_leaf_96564) (y0 ((_ zero_extend 8) drdoom_leaf_149287)) (y1 ((_ zero_extend 8) drdoom_leaf_96564))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 147371 (concat, rule 4) link 0
(assert (let ((leaf_0 drdoom_leaf_149287)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 147371 (concat, rule 4) link 1
(assert (let ((leaf_1 drdoom_leaf_96564)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 147371 (concat, rule 4) bound 1
(assert (let ((leaf_1 drdoom_leaf_96564)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 147371 (concat, rule 4) recombine
(assert (let ((leaf_0 drdoom_leaf_149287) (leaf_1 drdoom_leaf_96564)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd ((_ zero_extend 8) leaf_1) (bvmul #x0100 ((_ zero_extend 8) leaf_0))))))
; instance: rule 9 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000000010000)
                (not (= ((_ extract 23 16) x0) #x00)))))
  (not a!1))))
; instance: node 147866 (extract, rule 9) bound 0
(assert (bvult #x0000000000000000 #x0000000000010000))
; instance: node 148962 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_128726) (leaf_1 drdoom_leaf_140861) (leaf_2 drdoom_leaf_47075) (leaf_3 drdoom_leaf_146235) (leaf_4 drdoom_leaf_135028) (leaf_5 drdoom_leaf_54283) (leaf_6 drdoom_leaf_5823) (leaf_7 drdoom_leaf_57592)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: rule 10 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0100000000000000)
                (not (= ((_ extract 63 56) x0) #x00)))))
  (not a!1))))
; instance: node 152680 (extract, rule 10) bound 0
(assert (bvult #x0000000000000000 #x0100000000000000))
; instance: node 153354 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6924) (leaf_1 drdoom_leaf_33686) (leaf_2 drdoom_leaf_63151) (leaf_3 drdoom_leaf_72066) (leaf_4 drdoom_leaf_137032) (leaf_5 drdoom_leaf_122948) (leaf_6 drdoom_leaf_66708) (leaf_7 drdoom_leaf_76787)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!4 (bvadd #x000000000000000b
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x000000000000000b)))
  (= a!4 a!5)))))))
; instance: node 154888 (distinct)
(assert (let ((leaf_0 drdoom_leaf_105145)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 156286 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_119266)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 157523 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_66985)) (= (bvsub leaf_0 #x0000000000010007) (bvadd leaf_0 #xfffffffffffefff9))))
; instance: node 158135 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_28199)) (= (bvadd #x0000000000000012 leaf_0) (bvadd leaf_0 #x0000000000000012))))
