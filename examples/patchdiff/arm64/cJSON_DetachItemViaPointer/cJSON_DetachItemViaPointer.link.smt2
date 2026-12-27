; drdoom normalisation link for the certificate of original cJSON_DetachItemViaPointer vs recovered cJSON_DetachItemViaPointer (aarch64)
; 224 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (spike/recheck: link_check).
; sha256 recovered C: e1597d323313b7aaa8fd22ccf97a2ac58150183b1f497c2b343a927499873967
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_sp () (_ BitVec 64))
(declare-fun in_x0 () (_ BitVec 64))
(declare-fun in_x1 () (_ BitVec 64))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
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
(define-fun drdoom_leaf_12 () (_ BitVec 64) in_x27)
(define-fun drdoom_leaf_46 () (_ BitVec 8) (select mem0 #x0000000000004b15))
(define-fun drdoom_leaf_56554 () (_ BitVec 64) in_x1)
(define-fun drdoom_leaf_121185 () (_ BitVec 49) ((_ extract 63 15) drdoom_leaf_56554))
(define-fun drdoom_leaf_3650 () (_ BitVec 15) ((_ extract 14 0) drdoom_leaf_56554))
(define-fun drdoom_leaf_4163 () (_ BitVec 16) ((_ extract 15 0) drdoom_leaf_56554))
(define-fun drdoom_leaf_3745 () (_ BitVec 48) ((_ extract 63 16) drdoom_leaf_56554))
(define-fun drdoom_leaf_915 () (_ BitVec 16) (let ((a!1 (and (bvule drdoom_leaf_56554 #xfffffffffffffff0)
                (or (not (= drdoom_leaf_121185
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111111000 drdoom_leaf_3650))))
      (a!2 (not (or (and (= drdoom_leaf_3745 #x000000000000)
                         (bvule drdoom_leaf_4163 #xbff0))
                    (bvule #xfff8 drdoom_leaf_4163)
                    (not (= drdoom_leaf_3745 #x000000000000))))))
  (ite (or (not a!1) a!2) #x0000 #x0000)))
(define-fun drdoom_leaf_6241 () (_ BitVec 128) in_q13)
(define-fun drdoom_leaf_1697 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_6241))
(define-fun drdoom_leaf_8552 () (_ BitVec 64) in_x0)
(define-fun drdoom_leaf_2344 () (_ BitVec 49) ((_ extract 63 15) drdoom_leaf_8552))
(define-fun drdoom_leaf_6240 () (_ BitVec 128) in_q8)
(define-fun drdoom_leaf_3235 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_6240))
(define-fun drdoom_leaf_11210 () (_ BitVec 8) (select mem0 drdoom_leaf_56554))
(define-fun drdoom_leaf_3522 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_11210))
(define-fun drdoom_leaf_3525 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_8552))
(define-fun drdoom_leaf_125908 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_3868 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_125908))
(define-fun drdoom_leaf_4283 () (_ BitVec 48) ((_ extract 63 16) drdoom_leaf_8552))
(define-fun drdoom_leaf_5523 () (_ BitVec 128) in_q12)
(define-fun drdoom_leaf_4509 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_5523))
(define-fun drdoom_leaf_4542 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_56554))
(define-fun drdoom_leaf_5712 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000007)))
(define-fun drdoom_leaf_6268 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000001)))
(define-fun drdoom_leaf_13878 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000004)))
(define-fun drdoom_leaf_13884 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000005)))
(define-fun drdoom_leaf_13896 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000002)))
(define-fun drdoom_leaf_14062 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000003)))
(define-fun drdoom_leaf_14138 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000006)))
(define-fun drdoom_leaf_4663 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 63 56)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_4707 () (_ BitVec 8) (select mem0 #x0000000000004b03))
(define-fun drdoom_leaf_4727 () (_ BitVec 8) (select mem0 #x0000000000004ae0))
(define-fun drdoom_leaf_6318 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000008)))
(define-fun drdoom_leaf_7125 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000d)))
(define-fun drdoom_leaf_7126 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x0000000000000009)))
(define-fun drdoom_leaf_7128 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000b)))
(define-fun drdoom_leaf_7130 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000a)))
(define-fun drdoom_leaf_9081 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000f)))
(define-fun drdoom_leaf_14678 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000e)))
(define-fun drdoom_leaf_14685 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_56554 #x000000000000000c)))
(define-fun drdoom_leaf_4979 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  (bvneg drdoom_leaf_125908))))
  ((_ extract 63 7) (bvadd a!4 #xffffffffffef0007)))))))
(define-fun drdoom_leaf_5153 () (_ BitVec 7) ((_ extract 7 1) drdoom_leaf_7130))
(define-fun drdoom_leaf_133703 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_49471 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 55 48)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_22023 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 47 40)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_49475 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 39 32)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_8415 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 31 24)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_11877 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 23 16)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_22249 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
  ((_ extract 15 8)
    (bvadd a!3
           (bvmul #x0001000000000000 ((_ zero_extend 56) drdoom_leaf_14138))))))))
(define-fun drdoom_leaf_133720 () (_ BitVec 8) (select mem0 drdoom_leaf_133703))
(define-fun drdoom_leaf_44780 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000010))
     drdoom_leaf_11210
     drdoom_leaf_133720))
(define-fun drdoom_leaf_42700 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000011))
     drdoom_leaf_22249
     drdoom_leaf_44780))
(define-fun drdoom_leaf_42701 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000012))
     drdoom_leaf_11877
     drdoom_leaf_42700))
(define-fun drdoom_leaf_42702 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000013))
     drdoom_leaf_8415
     drdoom_leaf_42701))
(define-fun drdoom_leaf_5832 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000014))
     drdoom_leaf_49475
     drdoom_leaf_42702))
(define-fun drdoom_leaf_5841 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000015))
     drdoom_leaf_22023
     drdoom_leaf_5832))
(define-fun drdoom_leaf_6219 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000016))
     drdoom_leaf_49471
     drdoom_leaf_5841))
(define-fun drdoom_leaf_35268 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000017))
     drdoom_leaf_4663
     drdoom_leaf_6219))
(define-fun drdoom_leaf_86420 () (_ BitVec 8) (ite (= drdoom_leaf_133703 drdoom_leaf_56554) #x00 drdoom_leaf_35268))
(define-fun drdoom_leaf_86419 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000001))
     #x00
     drdoom_leaf_86420))
(define-fun drdoom_leaf_13818 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000002))
     #x00
     drdoom_leaf_86419))
(define-fun drdoom_leaf_13594 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000003))
     #x00
     drdoom_leaf_13818))
(define-fun drdoom_leaf_13627 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000004))
     #x00
     drdoom_leaf_13594))
(define-fun drdoom_leaf_13628 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000005))
     #x00
     drdoom_leaf_13627))
(define-fun drdoom_leaf_13651 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000006))
     #x00
     drdoom_leaf_13628))
(define-fun drdoom_leaf_7808 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000007))
     #x00
     drdoom_leaf_13651))
(define-fun drdoom_leaf_13652 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000008))
     #x00
     drdoom_leaf_7808))
(define-fun drdoom_leaf_37830 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000009))
     #x00
     drdoom_leaf_13652))
(define-fun drdoom_leaf_9957 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000a))
     #x00
     drdoom_leaf_37830))
(define-fun drdoom_leaf_14244 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000b))
     #x00
     drdoom_leaf_9957))
(define-fun drdoom_leaf_5343 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000c))
     #x00
     drdoom_leaf_14244))
(define-fun drdoom_leaf_5426 () (_ BitVec 8) (select mem0 #x0000000000004b01))
(define-fun drdoom_leaf_5463 () (_ BitVec 8) (select mem0 #x0000000000004b0d))
(define-fun drdoom_leaf_5543 () (_ BitVec 8) (select mem0 #x0000000000004ae9))
(define-fun drdoom_leaf_5556 () (_ BitVec 8) (select mem0 #x0000000000004aed))
(define-fun drdoom_leaf_5561 () (_ BitVec 8) (select mem0 #x0000000000004af2))
(define-fun drdoom_leaf_5605 () (_ BitVec 8) (select mem0 #x0000000000004b06))
(define-fun drdoom_leaf_8603 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (= drdoom_leaf_133703
              (bvadd a!3
                     (bvmul #x0000000100000000
                            ((_ zero_extend 56) drdoom_leaf_14685))))))
  (ite a!4 drdoom_leaf_11210 drdoom_leaf_133720))))))
(define-fun drdoom_leaf_5763 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_22249 drdoom_leaf_8603))))))
(define-fun drdoom_leaf_5720 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_11877 drdoom_leaf_5763))))))
(define-fun drdoom_leaf_5722 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_6268))
(define-fun drdoom_leaf_5771 () (_ BitVec 8) (select mem0 #x0000000000004ae6))
(define-fun drdoom_leaf_5792 () (_ BitVec 128) in_q11)
(define-fun drdoom_leaf_5833 () (_ BitVec 8) (select mem0 #x0000000000004af7))
(define-fun drdoom_leaf_5866 () (_ BitVec 8) (select mem0 #x0000000000004ae1))
(define-fun drdoom_leaf_5867 () (_ BitVec 8) (select mem0 #x0000000000004ae2))
(define-fun drdoom_leaf_5969 () (_ BitVec 8) (select mem0 #x0000000000004b04))
(define-fun drdoom_leaf_6118 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_6268))
(define-fun drdoom_leaf_6139 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  (bvneg drdoom_leaf_125908))))
  ((_ extract 63 7) (bvadd a!4 #xffffffffffef000f)))))))
(define-fun drdoom_leaf_6146 () (_ BitVec 8) (select mem0 #x0000000000004add))
(define-fun drdoom_leaf_6224 () (_ BitVec 8) (select mem0 #x0000000000004aeb))
(define-fun drdoom_leaf_6274 () (_ BitVec 8) (select mem0 #x0000000000004ae4))
(define-fun drdoom_leaf_6632 () (_ BitVec 8) (select mem0 #x0000000000004adc))
(define-fun drdoom_leaf_7475 () (_ BitVec 8) (select mem0 #x0000000000004b0a))
(define-fun drdoom_leaf_7889 () (_ BitVec 64) in_x22)
(define-fun drdoom_leaf_8108 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 31 24)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_8623 () (_ BitVec 8) (select mem0 #x0000000000004adf))
(define-fun drdoom_leaf_44575 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd drdoom_leaf_56554 (bvneg drdoom_leaf_125908))
         #xffffffffffef0007)))
(define-fun drdoom_leaf_121196 () (_ BitVec 17) ((_ extract 16 0) drdoom_leaf_56554))
(define-fun drdoom_leaf_121194 () (_ BitVec 47) ((_ extract 63 17) drdoom_leaf_56554))
(define-fun drdoom_leaf_39716 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd drdoom_leaf_56554 (bvneg drdoom_leaf_125908))
         #xffffffffffef000f)))
(define-fun drdoom_leaf_30219 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_3868) drdoom_leaf_4542)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_39716
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_915))))
(define-fun drdoom_leaf_30223 () (_ BitVec 16) (let ((a!1 (and (bvule drdoom_leaf_56554 #xfffffffffffffff8)
                (or (not (= drdoom_leaf_3745 #x000000000000))
                    (bvule #x8000 drdoom_leaf_4163))))
      (a!2 (not (or (and (= drdoom_leaf_3745 #x000000000000)
                         (bvule drdoom_leaf_4163 #xbff8))
                    (bvule #b10000000000000000 drdoom_leaf_121196)
                    (not (= drdoom_leaf_121194
                            #b00000000000000000000000000000000000000000000000))))))
  (ite (or (not a!1) a!2) #x0000 drdoom_leaf_30219)))
(define-fun drdoom_leaf_9124 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_3868) drdoom_leaf_4542)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_44575
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_30223))))
(define-fun drdoom_leaf_9227 () (_ BitVec 8) (select mem0 #x0000000000004b0f))
(define-fun drdoom_leaf_9387 () (_ BitVec 128) in_q10)
(define-fun drdoom_leaf_15420 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000d))
     #x00
     drdoom_leaf_5343))
(define-fun drdoom_leaf_9587 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000e))
     #x00
     drdoom_leaf_15420))
(define-fun drdoom_leaf_9730 () (_ BitVec 8) (select mem0 #x0000000000004af8))
(define-fun drdoom_leaf_9754 () (_ BitVec 8) (select mem0 #x0000000000004afa))
(define-fun drdoom_leaf_9933 () (_ BitVec 8) (select mem0 #x0000000000004af5))
(define-fun drdoom_leaf_9935 () (_ BitVec 8) (select mem0 #x0000000000004aec))
(define-fun drdoom_leaf_9982 () (_ BitVec 64) (bvand drdoom_leaf_125908 #x0000000000000003))
(define-fun drdoom_leaf_9997 () (_ BitVec 8) (select mem0 #x0000000000004af3))
(define-fun drdoom_leaf_10136 () (_ BitVec 8) (select mem0 #x0000000000004b0e))
(define-fun drdoom_leaf_10474 () (_ BitVec 8) (select mem0 #x0000000000004ae7))
(define-fun drdoom_leaf_10879 () (_ BitVec 8) (select mem0 #x0000000000004b02))
(define-fun drdoom_leaf_11384 () (_ BitVec 1) ((_ extract 0 0) drdoom_leaf_7130))
(define-fun drdoom_leaf_11410 () (_ BitVec 8) (select mem0 #x0000000000004afd))
(define-fun drdoom_leaf_11419 () (_ BitVec 8) (select mem0 #x0000000000004b13))
(define-fun drdoom_leaf_11854 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 15 8)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_12282 () (_ BitVec 8) (select mem0 #x0000000000004aff))
(define-fun drdoom_leaf_12287 () (_ BitVec 8) (select mem0 #x0000000000004b0b))
(define-fun drdoom_leaf_12313 () (_ BitVec 8) (select mem0 #x0000000000004af0))
(define-fun drdoom_leaf_12359 () (_ BitVec 8) (select mem0 #x0000000000004aee))
(define-fun drdoom_leaf_12368 () (_ BitVec 8) (select mem0 #x0000000000004b09))
(define-fun drdoom_leaf_12380 () (_ BitVec 8) (select mem0 #x0000000000004b07))
(define-fun drdoom_leaf_13548 () (_ BitVec 8) (select mem0 #x0000000000004b10))
(define-fun drdoom_leaf_13930 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_6318))
(define-fun drdoom_leaf_14964 () (_ BitVec 8) (select mem0 #x0000000000004b12))
(define-fun drdoom_leaf_16231 () (_ BitVec 8) (select mem0 #x0000000000004afc))
(define-fun drdoom_leaf_37809 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 23 16)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_86529 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_8415 drdoom_leaf_5720))))))
(define-fun drdoom_leaf_86527 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_49475 drdoom_leaf_86529))))))
(define-fun drdoom_leaf_16721 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_22023 drdoom_leaf_86527))))))
(define-fun drdoom_leaf_16720 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_49471 drdoom_leaf_16721))))))
(define-fun drdoom_leaf_25734 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_4663 drdoom_leaf_16720))))))
(define-fun drdoom_leaf_25901 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_6318 drdoom_leaf_25734))))))
(define-fun drdoom_leaf_16714 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_11854 drdoom_leaf_25901))))))
(define-fun drdoom_leaf_16713 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_37809 drdoom_leaf_16714))))))
(define-fun drdoom_leaf_114668 () (_ BitVec 64) in_sp)
(define-fun drdoom_leaf_16885 () (_ BitVec 64) (bvand drdoom_leaf_114668 #x000000000000000f))
(define-fun drdoom_leaf_21353 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 39 32)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_23309 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 47 40)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_23971 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000f))
     #x00
     drdoom_leaf_9587))
(define-fun drdoom_leaf_133708 () (_ BitVec 16) ((_ extract 15 0) drdoom_leaf_8552))
(define-fun drdoom_leaf_133695 () (_ BitVec 15) ((_ extract 14 0) drdoom_leaf_8552))
(define-fun drdoom_leaf_24610 () (_ BitVec 16) (let ((a!1 (not (or (bvule #xfff0 drdoom_leaf_133708)
                    (and (= drdoom_leaf_4283 #x000000000000)
                         (bvule drdoom_leaf_133708 #xbfe8))
                    (not (= drdoom_leaf_4283 #x000000000000)))))
      (a!2 (and (bvule drdoom_leaf_8552 #xffffffffffffffe8)
                (or (not (= drdoom_leaf_2344
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 drdoom_leaf_133695)))))
  (ite (or a!1 (not a!2)) #x0000 drdoom_leaf_9124)))
(define-fun drdoom_leaf_35363 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 63 56)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_28375 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
  ((_ extract 55 48)
    (bvadd a!3
           (bvmul #x0000000100000000 ((_ zero_extend 56) drdoom_leaf_14685))))))))
(define-fun drdoom_leaf_40643 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_6318 drdoom_leaf_133720))))))
(define-fun drdoom_leaf_40536 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_11854 drdoom_leaf_40643))))))
(define-fun drdoom_leaf_42190 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_37809 drdoom_leaf_40536))))))
(define-fun drdoom_leaf_24662 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_8108 drdoom_leaf_42190))))))
(define-fun drdoom_leaf_24957 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_21353 drdoom_leaf_24662))))))
(define-fun drdoom_leaf_24651 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_23309 drdoom_leaf_24957))))))
(define-fun drdoom_leaf_87278 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_28375 drdoom_leaf_24651))))))
(define-fun drdoom_leaf_24637 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_35363 drdoom_leaf_87278))))))
(define-fun drdoom_leaf_87273 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000010))
     drdoom_leaf_11210
     drdoom_leaf_24637))
(define-fun drdoom_leaf_24664 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000011))
     drdoom_leaf_22249
     drdoom_leaf_87273))
(define-fun drdoom_leaf_87271 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000012))
     drdoom_leaf_11877
     drdoom_leaf_24664))
(define-fun drdoom_leaf_24673 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000013))
     drdoom_leaf_8415
     drdoom_leaf_87271))
(define-fun drdoom_leaf_87263 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000014))
     drdoom_leaf_49475
     drdoom_leaf_24673))
(define-fun drdoom_leaf_24676 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000015))
     drdoom_leaf_22023
     drdoom_leaf_87263))
(define-fun drdoom_leaf_24668 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000016))
     drdoom_leaf_49471
     drdoom_leaf_24676))
(define-fun drdoom_leaf_24936 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_8552 #x0000000000000017))
     drdoom_leaf_4663
     drdoom_leaf_24668))
(define-fun drdoom_leaf_87261 () (_ BitVec 8) (ite (= drdoom_leaf_133703 drdoom_leaf_56554) #x00 drdoom_leaf_24936))
(define-fun drdoom_leaf_24688 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000001))
     #x00
     drdoom_leaf_87261))
(define-fun drdoom_leaf_38421 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000002))
     #x00
     drdoom_leaf_24688))
(define-fun drdoom_leaf_38418 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000003))
     #x00
     drdoom_leaf_38421))
(define-fun drdoom_leaf_39605 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000004))
     #x00
     drdoom_leaf_38418))
(define-fun drdoom_leaf_39633 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000005))
     #x00
     drdoom_leaf_39605))
(define-fun drdoom_leaf_39610 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000006))
     #x00
     drdoom_leaf_39633))
(define-fun drdoom_leaf_30355 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000007))
     #x00
     drdoom_leaf_39610))
(define-fun drdoom_leaf_30353 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000008))
     #x00
     drdoom_leaf_30355))
(define-fun drdoom_leaf_30341 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000009))
     #x00
     drdoom_leaf_30353))
(define-fun drdoom_leaf_24633 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000a))
     #x00
     drdoom_leaf_30341))
(define-fun drdoom_leaf_24689 () (_ BitVec 8) (select mem0 #x0000000000004af6))
(define-fun drdoom_leaf_42714 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000010)))
(define-fun drdoom_leaf_42716 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000011)))
(define-fun drdoom_leaf_42718 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000012)))
(define-fun drdoom_leaf_42720 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000013)))
(define-fun drdoom_leaf_42722 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000014)))
(define-fun drdoom_leaf_42724 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000015)))
(define-fun drdoom_leaf_42726 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000016)))
(define-fun drdoom_leaf_44562 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_8552 #x0000000000000017)))
(define-fun drdoom_leaf_30297 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_6318 drdoom_leaf_25734))))))
(define-fun drdoom_leaf_30272 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_11854 drdoom_leaf_30297))))))
(define-fun drdoom_leaf_30299 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_37809 drdoom_leaf_30272))))))
(define-fun drdoom_leaf_25034 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_8108 drdoom_leaf_30299))))))
(define-fun drdoom_leaf_30298 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_21353 drdoom_leaf_25034))))))
(define-fun drdoom_leaf_30301 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_23309 drdoom_leaf_30298))))))
(define-fun drdoom_leaf_30300 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_28375 drdoom_leaf_30301))))))
(define-fun drdoom_leaf_30271 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_35363 drdoom_leaf_30300))))))
(define-fun drdoom_leaf_30285 () (_ BitVec 8) (ite (= drdoom_leaf_133703 drdoom_leaf_56554) #x00 drdoom_leaf_30271))
(define-fun drdoom_leaf_30282 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000001))
     #x00
     drdoom_leaf_30285))
(define-fun drdoom_leaf_30281 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000002))
     #x00
     drdoom_leaf_30282))
(define-fun drdoom_leaf_30284 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000003))
     #x00
     drdoom_leaf_30281))
(define-fun drdoom_leaf_30283 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000004))
     #x00
     drdoom_leaf_30284))
(define-fun drdoom_leaf_30261 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000005))
     #x00
     drdoom_leaf_30283))
(define-fun drdoom_leaf_25011 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000006))
     #x00
     drdoom_leaf_30261))
(define-fun drdoom_leaf_35415 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_8108 drdoom_leaf_16713))))))
(define-fun drdoom_leaf_35402 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_21353 drdoom_leaf_35415))))))
(define-fun drdoom_leaf_26233 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_23309 drdoom_leaf_35402))))))
(define-fun drdoom_leaf_26316 () (_ BitVec 8) (select mem0 #x0000000000004b08))
(define-fun drdoom_leaf_27506 () (_ BitVec 8) (select mem0 #x0000000000004b16))
(define-fun drdoom_leaf_28449 () (_ BitVec 8) (select mem0 #x0000000000004af1))
(define-fun drdoom_leaf_28541 () (_ BitVec 128) in_q15)
(define-fun drdoom_leaf_28542 () (_ BitVec 8) (select mem0 #x0000000000004ade))
(define-fun drdoom_leaf_28551 () (_ BitVec 8) (select mem0 #x0000000000004ae5))
(define-fun drdoom_leaf_30154 () (_ BitVec 1) ((_ extract 7 7) drdoom_leaf_42716))
(define-fun drdoom_leaf_44625 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd drdoom_leaf_8552 (bvneg drdoom_leaf_125908)) #xffffffffffef0017)))
(define-fun drdoom_leaf_30306 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd drdoom_leaf_3525 (bvneg drdoom_leaf_3868))
                         #b0010111))))
(let ((a!2 (not (or (not (= drdoom_leaf_44625
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_24610))))
(define-fun drdoom_leaf_34359 () (_ BitVec 16) (let ((a!1 (bvule #xfff8
                  (bvadd (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_6268))
                         ((_ zero_extend 8) drdoom_leaf_11210))))
      (a!2 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_6268))
                         ((_ zero_extend 8) drdoom_leaf_11210))
                  #xbff0))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210)))
      (a!8 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_5722))
                         ((_ zero_extend 7) drdoom_leaf_11210)))))
(let ((a!3 (or a!1
               (and (= drdoom_leaf_13896 #x00)
                    (= drdoom_leaf_14062 #x00)
                    (= drdoom_leaf_13878 #x00)
                    (= drdoom_leaf_13884 #x00)
                    (= drdoom_leaf_14138 #x00)
                    (= drdoom_leaf_5712 #x00)
                    a!2)
               (not (and (= drdoom_leaf_13896 #x00)
                         (= drdoom_leaf_14062 #x00)
                         (= drdoom_leaf_13878 #x00)
                         (= drdoom_leaf_13884 #x00)
                         (= drdoom_leaf_14138 #x00)
                         (= drdoom_leaf_5712 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884))))
      (a!9 (or (not (and (= drdoom_leaf_6118 #b0)
                         (= drdoom_leaf_13896 #x00)
                         (= drdoom_leaf_14062 #x00)
                         (= drdoom_leaf_13878 #x00)
                         (= drdoom_leaf_13884 #x00)
                         (= drdoom_leaf_14138 #x00)
                         (= drdoom_leaf_5712 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #xfffffffffffffff0)))
  (ite (or (not a!3) (not (and a!7 a!9))) #x0000 drdoom_leaf_30306))))))
(define-fun drdoom_leaf_30165 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd drdoom_leaf_3522 (bvneg drdoom_leaf_3868))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_6139
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_34359))))
(define-fun drdoom_leaf_31947 () (_ BitVec 16) (let ((a!1 (bvule #xfff8
                  (bvadd (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_6268))
                         ((_ zero_extend 8) drdoom_leaf_11210))))
      (a!2 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_6268))
                         ((_ zero_extend 8) drdoom_leaf_11210))
                  #xbff0))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210)))
      (a!8 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_5722))
                         ((_ zero_extend 7) drdoom_leaf_11210)))))
(let ((a!3 (or a!1
               (and (= drdoom_leaf_13896 #x00)
                    (= drdoom_leaf_14062 #x00)
                    (= drdoom_leaf_13878 #x00)
                    (= drdoom_leaf_13884 #x00)
                    (= drdoom_leaf_14138 #x00)
                    (= drdoom_leaf_5712 #x00)
                    a!2)
               (not (and (= drdoom_leaf_13896 #x00)
                         (= drdoom_leaf_14062 #x00)
                         (= drdoom_leaf_13878 #x00)
                         (= drdoom_leaf_13884 #x00)
                         (= drdoom_leaf_14138 #x00)
                         (= drdoom_leaf_5712 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884))))
      (a!9 (or (not (and (= drdoom_leaf_6118 #b0)
                         (= drdoom_leaf_13896 #x00)
                         (= drdoom_leaf_14062 #x00)
                         (= drdoom_leaf_13878 #x00)
                         (= drdoom_leaf_13884 #x00)
                         (= drdoom_leaf_14138 #x00)
                         (= drdoom_leaf_5712 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #xfffffffffffffff0)))
  (ite (or (not a!3) (not (and a!7 a!9))) #x0000 drdoom_leaf_9124))))))
(define-fun drdoom_leaf_30220 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd drdoom_leaf_3522 (bvneg drdoom_leaf_3868))
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_6139
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_31947))))
(define-fun drdoom_leaf_30190 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) drdoom_leaf_6318)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_7126)))))
      (a!7 (bvadd (bvadd ((_ zero_extend 9) drdoom_leaf_6318)
                         (bvmul #b00000000100000000
                                ((_ zero_extend 9) drdoom_leaf_7126)))
                  (bvmul #b10000000000000000
                         ((_ zero_extend 16) drdoom_leaf_11384))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_6318)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_7126)))
                  #xbff8)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130))))
      (a!6 (or (not (and (= drdoom_leaf_7130 #x00)
                         (= drdoom_leaf_7128 #x00)
                         (= drdoom_leaf_14685 #x00)
                         (= drdoom_leaf_7125 #x00)
                         (= drdoom_leaf_14678 #x00)
                         (= drdoom_leaf_9081 #x00)))
               a!5))
      (a!9 (or (not (and (= drdoom_leaf_5153 #b0000000)
                         (= drdoom_leaf_7128 #x00)
                         (= drdoom_leaf_14685 #x00)
                         (= drdoom_leaf_7125 #x00)
                         (= drdoom_leaf_14678 #x00)
                         (= drdoom_leaf_9081 #x00)))
               (bvule #b10000000000000000 a!7)
               (and (= drdoom_leaf_7130 #x00)
                    (= drdoom_leaf_7128 #x00)
                    (= drdoom_leaf_14685 #x00)
                    (= drdoom_leaf_7125 #x00)
                    (= drdoom_leaf_14678 #x00)
                    (= drdoom_leaf_9081 #x00)
                    a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #xfffffffffffffff8)))
  (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 drdoom_leaf_30220))))))
(define-fun drdoom_leaf_30189 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_3868) drdoom_leaf_13930)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_4979
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_30190))))
(define-fun drdoom_leaf_30200 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  (bvneg drdoom_leaf_125908))))
  ((_ extract 63 7) (bvadd a!4 #xffffffffffef000f)))))))
(define-fun drdoom_leaf_36950 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_28375 drdoom_leaf_26233))))))
(define-fun drdoom_leaf_35351 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_5712))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_6268)))
                  ((_ zero_extend 56) drdoom_leaf_11210))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_13878)))
                  (bvmul #x0000010000000000
                         ((_ zero_extend 56) drdoom_leaf_13884)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000
                                ((_ zero_extend 56) drdoom_leaf_13896)))
                  (bvmul #x0000000001000000
                         ((_ zero_extend 56) drdoom_leaf_14062)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000
                                ((_ zero_extend 56) drdoom_leaf_14138)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_133703 a!4) drdoom_leaf_35363 drdoom_leaf_36950))))))
(define-fun drdoom_leaf_35361 () (_ BitVec 8) (ite (= drdoom_leaf_133703 drdoom_leaf_56554) #x00 drdoom_leaf_35351))
(define-fun drdoom_leaf_30243 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000001))
     #x00
     drdoom_leaf_35361))
(define-fun drdoom_leaf_30242 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000002))
     #x00
     drdoom_leaf_30243))
(define-fun drdoom_leaf_30226 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000003))
     #x00
     drdoom_leaf_30242))
(define-fun drdoom_leaf_30225 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000004))
     #x00
     drdoom_leaf_30226))
(define-fun drdoom_leaf_30240 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000005))
     #x00
     drdoom_leaf_30225))
(define-fun drdoom_leaf_30238 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000006))
     #x00
     drdoom_leaf_30240))
(define-fun drdoom_leaf_30236 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000007))
     #x00
     drdoom_leaf_30238))
(define-fun drdoom_leaf_30234 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000008))
     #x00
     drdoom_leaf_30236))
(define-fun drdoom_leaf_44574 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000009))
     #x00
     drdoom_leaf_30234))
(define-fun drdoom_leaf_35761 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000a))
     #x00
     drdoom_leaf_44574))
(define-fun drdoom_leaf_30241 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000b))
     #x00
     drdoom_leaf_35761))
(define-fun drdoom_leaf_30239 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000c))
     #x00
     drdoom_leaf_30241))
(define-fun drdoom_leaf_30207 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000d))
     #x00
     drdoom_leaf_30239))
(define-fun drdoom_leaf_30222 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000e))
     #x00
     drdoom_leaf_30207))
(define-fun drdoom_leaf_30218 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000f))
     #x00
     drdoom_leaf_30222))
(define-fun drdoom_leaf_30260 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000007))
     #x00
     drdoom_leaf_25011))
(define-fun drdoom_leaf_30266 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000008))
     #x00
     drdoom_leaf_30260))
(define-fun drdoom_leaf_30265 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x0000000000000009))
     #x00
     drdoom_leaf_30266))
(define-fun drdoom_leaf_30268 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000a))
     #x00
     drdoom_leaf_30265))
(define-fun drdoom_leaf_30267 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000b))
     #x00
     drdoom_leaf_30268))
(define-fun drdoom_leaf_30257 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000c))
     #x00
     drdoom_leaf_30267))
(define-fun drdoom_leaf_30231 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000d))
     #x00
     drdoom_leaf_30257))
(define-fun drdoom_leaf_30232 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000e))
     #x00
     drdoom_leaf_30231))
(define-fun drdoom_leaf_30252 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000f))
     #x00
     drdoom_leaf_30232))
(define-fun drdoom_leaf_30356 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000b))
     #x00
     drdoom_leaf_24633))
(define-fun drdoom_leaf_30357 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000c))
     #x00
     drdoom_leaf_30356))
(define-fun drdoom_leaf_30354 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000d))
     #x00
     drdoom_leaf_30357))
(define-fun drdoom_leaf_30324 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000e))
     #x00
     drdoom_leaf_30354))
(define-fun drdoom_leaf_30323 () (_ BitVec 8) (ite (= drdoom_leaf_133703 (bvadd drdoom_leaf_56554 #x000000000000000f))
     #x00
     drdoom_leaf_30324))
(define-fun drdoom_leaf_34191 () (_ BitVec 128) in_q9)
(define-fun drdoom_leaf_34224 () (_ BitVec 128) in_q14)
(define-fun drdoom_leaf_36712 () (_ BitVec 8) (select mem0 #x0000000000004b14))
(define-fun drdoom_leaf_36966 () (_ BitVec 8) (select mem0 #x0000000000004aea))
(define-fun drdoom_leaf_37376 () (_ BitVec 8) (select mem0 #x0000000000004b05))
(define-fun drdoom_leaf_37394 () (_ BitVec 8) (select mem0 #x0000000000004b00))
(define-fun drdoom_leaf_37431 () (_ BitVec 8) (select mem0 #x0000000000004af9))
(define-fun drdoom_leaf_37433 () (_ BitVec 8) (select mem0 #x0000000000004af4))
(define-fun drdoom_leaf_37447 () (_ BitVec 8) (select mem0 #x0000000000004afb))
(define-fun drdoom_leaf_37481 () (_ BitVec 8) (select mem0 #x0000000000004aef))
(define-fun drdoom_leaf_37765 () (_ BitVec 8) (select mem0 #x0000000000004ae8))
(define-fun drdoom_leaf_37782 () (_ BitVec 8) (select mem0 #x0000000000004ae3))
(define-fun drdoom_leaf_39400 () (_ BitVec 8) (select mem0 #x0000000000004b0c))
(define-fun drdoom_leaf_39916 () (_ BitVec 8) (select mem0 #x0000000000004b11))
(define-fun drdoom_leaf_40333 () (_ BitVec 64) in_x23)
(define-fun drdoom_leaf_40334 () (_ BitVec 64) in_x28)
(define-fun drdoom_leaf_40335 () (_ BitVec 64) in_x29)
(define-fun drdoom_leaf_40338 () (_ BitVec 64) in_x24)
(define-fun drdoom_leaf_40351 () (_ BitVec 64) in_x19)
(define-fun drdoom_leaf_87623 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_42714))
(define-fun drdoom_leaf_40859 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_42716))
(define-fun drdoom_leaf_40862 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_42714)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_42716)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_42718))))
      (a!5 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000
                                ((_ zero_extend 8) drdoom_leaf_40859))
                         ((_ zero_extend 7) drdoom_leaf_42714))))
      (a!7 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) drdoom_leaf_42714)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_42716)))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_42714)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_42716)))
                  #xbff0)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_42720)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_42722))))
      (a!6 (or (not (and (= drdoom_leaf_30154 #b0)
                         (= drdoom_leaf_42718 #x00)
                         (= drdoom_leaf_42720 #x00)
                         (= drdoom_leaf_42722 #x00)
                         (= drdoom_leaf_42724 #x00)
                         (= drdoom_leaf_42726 #x00)
                         (= drdoom_leaf_44562 #x00)))
               a!5))
      (a!9 (or a!7
               (and (= drdoom_leaf_42718 #x00)
                    (= drdoom_leaf_42720 #x00)
                    (= drdoom_leaf_42722 #x00)
                    (= drdoom_leaf_42724 #x00)
                    (= drdoom_leaf_42726 #x00)
                    (= drdoom_leaf_44562 #x00)
                    a!8)
               (not (and (= drdoom_leaf_42718 #x00)
                         (= drdoom_leaf_42720 #x00)
                         (= drdoom_leaf_42722 #x00)
                         (= drdoom_leaf_42724 #x00)
                         (= drdoom_leaf_42726 #x00)
                         (= drdoom_leaf_44562 #x00))))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_42724)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_42726)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_44562)))
                  #xfffffffffffffff0)))
  (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 drdoom_leaf_9124))))))
(define-fun drdoom_leaf_40911 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_3868) drdoom_leaf_87623)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_30200
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_40862))))
(define-fun drdoom_leaf_40760 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_6318)
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_7125)))
                  (bvmul #x0000000000000100
                         ((_ zero_extend 56) drdoom_leaf_7126))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) drdoom_leaf_6318)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_7126)))))
      (a!7 (bvadd (bvadd ((_ zero_extend 9) drdoom_leaf_6318)
                         (bvmul #b00000000100000000
                                ((_ zero_extend 9) drdoom_leaf_7126)))
                  (bvmul #b10000000000000000
                         ((_ zero_extend 16) drdoom_leaf_11384))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) drdoom_leaf_6318)
                         (bvmul #x0100 ((_ zero_extend 8) drdoom_leaf_7126)))
                  #xbff8)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_7128)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_7130))))
      (a!6 (or (not (and (= drdoom_leaf_7130 #x00)
                         (= drdoom_leaf_7128 #x00)
                         (= drdoom_leaf_14685 #x00)
                         (= drdoom_leaf_7125 #x00)
                         (= drdoom_leaf_14678 #x00)
                         (= drdoom_leaf_9081 #x00)))
               a!5))
      (a!9 (or (not (and (= drdoom_leaf_5153 #b0000000)
                         (= drdoom_leaf_7128 #x00)
                         (= drdoom_leaf_14685 #x00)
                         (= drdoom_leaf_7125 #x00)
                         (= drdoom_leaf_14678 #x00)
                         (= drdoom_leaf_9081 #x00)))
               (bvule #b10000000000000000 a!7)
               (and (= drdoom_leaf_7130 #x00)
                    (= drdoom_leaf_7128 #x00)
                    (= drdoom_leaf_14685 #x00)
                    (= drdoom_leaf_7125 #x00)
                    (= drdoom_leaf_14678 #x00)
                    (= drdoom_leaf_9081 #x00)
                    a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9081)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_14678)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000100000000
                                ((_ zero_extend 56) drdoom_leaf_14685)))
                  #xfffffffffffffff8)))
  (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 drdoom_leaf_40911))))))
(define-fun drdoom_leaf_40792 () (_ BitVec 16) (let ((a!1 (bvule #b1011111
                  (bvadd (bvadd (bvneg drdoom_leaf_3868) drdoom_leaf_13930)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_4979
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_40760))))
(define-fun drdoom_leaf_62163 () (_ BitVec 8) (select mem0 #x0000000000004afe))
(define-fun drdoom_leaf_120553 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_9387))
(define-fun drdoom_leaf_120556 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_5792))
(define-fun drdoom_leaf_121324 () (_ BitVec 64) in_x26)
(define-fun drdoom_leaf_121325 () (_ BitVec 64) in_x30)
(define-fun drdoom_leaf_125828 () (_ BitVec 64) in_x21)
(define-fun drdoom_leaf_125829 () (_ BitVec 64) in_x25)
(define-fun drdoom_leaf_125849 () (_ BitVec 64) in_x20)
(define-fun drdoom_leaf_133562 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_34224))
(define-fun drdoom_leaf_133566 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_28541))
(define-fun drdoom_leaf_133576 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_34191))
; instance: mask of leaf 915
(assert (let ((leaf_0 drdoom_leaf_3745) (leaf_1 drdoom_leaf_4163) (leaf_2 drdoom_leaf_3650) (leaf_3 drdoom_leaf_121185) (leaf_4 drdoom_leaf_56554)) (let ((a!1 (and (bvule leaf_4 #xfffffffffffffff0)
                (or (not (= leaf_3
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111111000 leaf_2))))
      (a!2 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff0))
                    (bvule #xfff8 leaf_1)
                    (not (= leaf_0 #x000000000000))))))
(let ((a!3 (bvand (ite (or (not a!1) a!2) #x0000 #x0000) #xffff)))
  (= a!3 #x0000)))))
; instance: mask of leaf 9124
(assert (let ((leaf_0 drdoom_leaf_30223) (leaf_1 drdoom_leaf_4542) (leaf_2 drdoom_leaf_3868) (leaf_3 drdoom_leaf_44575)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 9982
(assert (let ((leaf_0 drdoom_leaf_125908)) (= (bvand (bvand leaf_0 #x0000000000000003) #xfffffffffffffffc)
   #x0000000000000000)))
; instance: mask of leaf 16885
(assert (let ((leaf_0 drdoom_leaf_114668)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 24610
(assert (let ((leaf_0 drdoom_leaf_9124) (leaf_1 drdoom_leaf_133695) (leaf_2 drdoom_leaf_2344) (leaf_3 drdoom_leaf_8552) (leaf_4 drdoom_leaf_4283) (leaf_5 drdoom_leaf_133708)) (let ((a!1 (not (or (bvule #xfff0 leaf_5)
                    (and (= leaf_4 #x000000000000) (bvule leaf_5 #xbfe8))
                    (not (= leaf_4 #x000000000000)))))
      (a!2 (and (bvule leaf_3 #xffffffffffffffe8)
                (or (not (= leaf_2
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 leaf_1)))))
(let ((a!3 (bvand (ite (or a!1 (not a!2)) #x0000 leaf_0) #xffff)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not (= a!3 #x0000))))))))
; instance: mask of leaf 30165
(assert (let ((leaf_0 drdoom_leaf_34359) (leaf_1 drdoom_leaf_3868) (leaf_2 drdoom_leaf_3522) (leaf_3 drdoom_leaf_6139)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 30189
(assert (let ((leaf_0 drdoom_leaf_30190) (leaf_1 drdoom_leaf_13930) (leaf_2 drdoom_leaf_3868) (leaf_3 drdoom_leaf_4979)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 30190
(assert (let ((leaf_0 drdoom_leaf_30220) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_6318) (leaf_3 drdoom_leaf_9081) (leaf_4 drdoom_leaf_14678) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14685) (leaf_7 drdoom_leaf_7128) (leaf_8 drdoom_leaf_7130) (leaf_9 drdoom_leaf_11384) (leaf_10 drdoom_leaf_5153)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_2)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_1)))))
      (a!7 (bvadd (bvadd ((_ zero_extend 9) leaf_2)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_1)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_9))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_1)))
                  #xbff8)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8))))
      (a!6 (or (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!5))
      (a!9 (or (not (and (= leaf_10 #b0000000)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               (bvule #b10000000000000000 a!7)
               (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  #xfffffffffffffff8)))
(let ((a!10 (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 30219
(assert (let ((leaf_0 drdoom_leaf_915) (leaf_1 drdoom_leaf_4542) (leaf_2 drdoom_leaf_3868) (leaf_3 drdoom_leaf_39716)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 30220
(assert (let ((leaf_0 drdoom_leaf_31947) (leaf_1 drdoom_leaf_3868) (leaf_2 drdoom_leaf_3522) (leaf_3 drdoom_leaf_6139)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 30223
(assert (let ((leaf_0 drdoom_leaf_30219) (leaf_1 drdoom_leaf_121194) (leaf_2 drdoom_leaf_121196) (leaf_3 drdoom_leaf_4163) (leaf_4 drdoom_leaf_3745) (leaf_5 drdoom_leaf_56554)) (let ((a!1 (and (bvule leaf_5 #xfffffffffffffff8)
                (or (not (= leaf_4 #x000000000000)) (bvule #x8000 leaf_3))))
      (a!2 (not (or (and (= leaf_4 #x000000000000) (bvule leaf_3 #xbff8))
                    (bvule #b10000000000000000 leaf_2)
                    (not (= leaf_1
                            #b00000000000000000000000000000000000000000000000))))))
(let ((a!3 (bvand (ite (or (not a!1) a!2) #x0000 leaf_0) #xffff)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not (= a!3 #x0000))))))))
; instance: mask of leaf 30306
(assert (let ((leaf_0 drdoom_leaf_24610) (leaf_1 drdoom_leaf_3868) (leaf_2 drdoom_leaf_3525) (leaf_3 drdoom_leaf_44625)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b0010111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 31947
(assert (let ((leaf_0 drdoom_leaf_9124) (leaf_1 drdoom_leaf_11210) (leaf_2 drdoom_leaf_5722) (leaf_3 drdoom_leaf_5712) (leaf_4 drdoom_leaf_14138) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_13878) (leaf_7 drdoom_leaf_14062) (leaf_8 drdoom_leaf_13896) (leaf_9 drdoom_leaf_6118) (leaf_10 drdoom_leaf_6268)) (let ((a!1 (bvule #xfff8
                  (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_10))
                         ((_ zero_extend 8) leaf_1))))
      (a!2 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_10))
                         ((_ zero_extend 8) leaf_1))
                  #xbff0))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_10)))
                  ((_ zero_extend 56) leaf_1)))
      (a!8 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_2))
                         ((_ zero_extend 7) leaf_1)))))
(let ((a!3 (or a!1
               (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!2)
               (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))))
      (a!9 (or (not (and (= leaf_9 #b0)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))
                  #xfffffffffffffff0)))
(let ((a!10 (ite (or (not a!3) (not (and a!7 a!9))) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 34359
(assert (let ((leaf_0 drdoom_leaf_30306) (leaf_1 drdoom_leaf_11210) (leaf_2 drdoom_leaf_5722) (leaf_3 drdoom_leaf_5712) (leaf_4 drdoom_leaf_14138) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_13878) (leaf_7 drdoom_leaf_14062) (leaf_8 drdoom_leaf_13896) (leaf_9 drdoom_leaf_6118) (leaf_10 drdoom_leaf_6268)) (let ((a!1 (bvule #xfff8
                  (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_10))
                         ((_ zero_extend 8) leaf_1))))
      (a!2 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_10))
                         ((_ zero_extend 8) leaf_1))
                  #xbff0))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_10)))
                  ((_ zero_extend 56) leaf_1)))
      (a!8 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_2))
                         ((_ zero_extend 7) leaf_1)))))
(let ((a!3 (or a!1
               (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!2)
               (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5))))
      (a!9 (or (not (and (= leaf_9 #b0)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!8)))
(let ((a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!7 (bvule (bvadd a!6
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))
                  #xfffffffffffffff0)))
(let ((a!10 (ite (or (not a!3) (not (and a!7 a!9))) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 40760
(assert (let ((leaf_0 drdoom_leaf_40911) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_6318) (leaf_3 drdoom_leaf_9081) (leaf_4 drdoom_leaf_14678) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14685) (leaf_7 drdoom_leaf_7128) (leaf_8 drdoom_leaf_7130) (leaf_9 drdoom_leaf_11384) (leaf_10 drdoom_leaf_5153)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_2)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1))))
      (a!5 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_1)))))
      (a!7 (bvadd (bvadd ((_ zero_extend 9) leaf_2)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_1)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_9))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) leaf_2)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_1)))
                  #xbff8)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_8))))
      (a!6 (or (not (and (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               a!5))
      (a!9 (or (not (and (= leaf_10 #b0000000)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)))
               (bvule #b10000000000000000 a!7)
               (and (= leaf_8 #x00)
                    (= leaf_7 #x00)
                    (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    a!8))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_6)))
                  #xfffffffffffffff8)))
(let ((a!10 (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 40792
(assert (let ((leaf_0 drdoom_leaf_40760) (leaf_1 drdoom_leaf_13930) (leaf_2 drdoom_leaf_3868) (leaf_3 drdoom_leaf_4979)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 40862
(assert (let ((leaf_0 drdoom_leaf_9124) (leaf_1 drdoom_leaf_44562) (leaf_2 drdoom_leaf_42726) (leaf_3 drdoom_leaf_42724) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42720) (leaf_6 drdoom_leaf_42718) (leaf_7 drdoom_leaf_42716) (leaf_8 drdoom_leaf_42714) (leaf_9 drdoom_leaf_40859) (leaf_10 drdoom_leaf_30154)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_8)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_6))))
      (a!5 (bvule #b111111111111000
                  (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_9))
                         ((_ zero_extend 7) leaf_8))))
      (a!7 (bvule #xfff8
                  (bvadd ((_ zero_extend 8) leaf_8)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_7)))))
      (a!8 (bvule (bvadd ((_ zero_extend 8) leaf_8)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_7)))
                  #xbff0)))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!6 (or (not (and (= leaf_10 #b0)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)))
               a!5))
      (a!9 (or a!7
               (and (= leaf_6 #x00)
                    (= leaf_5 #x00)
                    (= leaf_4 #x00)
                    (= leaf_3 #x00)
                    (= leaf_2 #x00)
                    (= leaf_1 #x00)
                    a!8)
               (not (and (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00))))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (bvule (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_1)))
                  #xfffffffffffffff0)))
(let ((a!10 (ite (or (not (and a!4 a!6)) (not a!9)) #x0000 leaf_0)))
(let ((a!11 (and (= (bvand leaf_0 #xffff) #x0000)
                 (not (= (bvand a!10 #xffff) #x0000)))))
  (not a!11)))))))))
; instance: mask of leaf 40911
(assert (let ((leaf_0 drdoom_leaf_40862) (leaf_1 drdoom_leaf_87623) (leaf_2 drdoom_leaf_3868) (leaf_3 drdoom_leaf_30200)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: node 69 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 131 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 230 (distinct)
(assert (let ((leaf_0 drdoom_leaf_120553)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 306 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_125908) (leaf_1 drdoom_leaf_6318) (leaf_2 drdoom_leaf_7126) (leaf_3 drdoom_leaf_7130) (leaf_4 drdoom_leaf_7128) (leaf_5 drdoom_leaf_14685) (leaf_6 drdoom_leaf_7125) (leaf_7 drdoom_leaf_14678) (leaf_8 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #xffffffffffef0007
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvneg leaf_0))))
  (= a!4 (bvadd a!5 #xffffffffffef0007))))))))
; instance: node 383 (distinct)
(assert (let ((leaf_0 drdoom_leaf_7889)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 482 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000b
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000b)))
  (= a!4 a!5)))))))
; instance: node 512 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 554 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40335)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 557 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554) (leaf_1 drdoom_leaf_125908)) (= (bvadd #xffffffffffef000f leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #xffffffffffef000f))))
; instance: node 651 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554) (leaf_1 drdoom_leaf_125908)) (= (bvadd #xffffffffffef0007 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #xffffffffffef0007))))
; instance: node 795 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 1161 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_4542) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0000111))))
; instance: node 1618 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133566)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 1819 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30323)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 2062 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552) (leaf_1 drdoom_leaf_125908)) (= (bvadd #xffffffffffef0017 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #xffffffffffef0017))))
; instance: node 2134 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 2326 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_3868)) (= (bvmul #b1111111 leaf_0) (bvneg leaf_0))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_42716) (x1 drdoom_leaf_42714) (y0 ((_ zero_extend 8) drdoom_leaf_42716)) (y1 ((_ zero_extend 8) drdoom_leaf_42714))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 2374 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_42716)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 2374 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_42714)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 2374 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_42714)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 2374 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_42716) (leaf_1 drdoom_leaf_42714)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd ((_ zero_extend 8) leaf_1) (bvmul #x0100 ((_ zero_extend 8) leaf_0))))))
; instance: node 2443 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712) (leaf_8 drdoom_leaf_114668)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x0000000000000008))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  (bvneg leaf_8))))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9))
     (bvadd a!5 #x000000000001000f))))))))
; instance: node 2488 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30218)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 2638 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40334)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 2659 (distinct)
(assert (let ((leaf_0 drdoom_leaf_1697)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 2710 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: node 3332 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 3552 (distinct)
(assert (let ((leaf_0 drdoom_leaf_3235)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 3573 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_4542) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 3916 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 3944 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 3947 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000a
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000a)))
  (= a!4 a!5)))))))
; instance: node 4064 (distinct)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4133 (distinct)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4253 (distinct)
(assert (let ((leaf_0 drdoom_leaf_125829)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4280 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40351)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 4376 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081) (leaf_8 drdoom_leaf_114668)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvsub (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvadd leaf_8 #xfffffffffffefff9)))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvneg leaf_8))))
  (= a!4 (bvadd a!5 #x0000000000010007))))))))
; instance: node 4423 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000014 leaf_0) (bvadd leaf_0 #x0000000000000014))))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_5722) (x1 drdoom_leaf_11210) (y0 ((_ zero_extend 8) drdoom_leaf_5722)) (y1 ((_ zero_extend 7) drdoom_leaf_11210))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #b000000100000000) y1)))))
  (not (and (= x0 ((_ extract 6 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #b000000100000000)
            a!1)))))
; instance: node 4480 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_5722)) (= leaf_0 ((_ extract 6 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 4480 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_11210)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 7) leaf_1)))))
; instance: node 4480 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_11210)) (bvult ((_ zero_extend 7) leaf_1) #b000000100000000)))
; instance: node 4480 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_5722) (leaf_1 drdoom_leaf_11210)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #b000000100000000)
          ((_ zero_extend 7) leaf_1))
   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_0))
          ((_ zero_extend 7) leaf_1)))))
; instance: node 4536 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x0000000000000008
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x0000000000000008)))
  (= a!4 a!5)))))))
; instance: node 4566 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000d
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000d)))
  (= a!4 a!5)))))))
; instance: node 4602 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30252)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 6004 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_8552) (leaf_1 drdoom_leaf_114668)) (= (bvsub (bvadd leaf_0 #x0000000000000010) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010017))))
; instance: node 6156 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30306)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 6168 (distinct)
(assert (let ((leaf_0 drdoom_leaf_3745) (leaf_1 drdoom_leaf_4163) (leaf_2 drdoom_leaf_3650) (leaf_3 drdoom_leaf_121185) (leaf_4 drdoom_leaf_56554) (leaf_5 drdoom_leaf_4542) (leaf_6 drdoom_leaf_3868) (leaf_7 drdoom_leaf_39716) (leaf_8 drdoom_leaf_121194) (leaf_9 drdoom_leaf_121196) (leaf_10 drdoom_leaf_44575) (leaf_11 drdoom_leaf_133695) (leaf_12 drdoom_leaf_2344) (leaf_13 drdoom_leaf_8552) (leaf_14 drdoom_leaf_4283) (leaf_15 drdoom_leaf_133708) (leaf_16 drdoom_leaf_3525) (leaf_17 drdoom_leaf_44625)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd leaf_16 (bvneg leaf_6)) #b0010111)))
      (a!3 (not (or (bvule #xfff0 leaf_15)
                    (and (= leaf_14 #x000000000000) (bvule leaf_15 #xbfe8))
                    (not (= leaf_14 #x000000000000)))))
      (a!4 (and (bvule leaf_13 #xffffffffffffffe8)
                (or (not (= leaf_12
                            #b0000000000000000000000000000000000000000000000000))
                    (bvule #b111111111110000 leaf_11))))
      (a!5 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!7 (and (bvule leaf_4 #xfffffffffffffff8)
                (or (not (= leaf_0 #x000000000000)) (bvule #x8000 leaf_1))))
      (a!8 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff8))
                    (bvule #b10000000000000000 leaf_9)
                    (not (= leaf_8
                            #b00000000000000000000000000000000000000000000000)))))
      (a!9 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!11 (and (bvule leaf_4 #xfffffffffffffff0)
                 (or (not (= leaf_3
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_2))))
      (a!12 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff0))
                     (bvule #xfff8 leaf_1)
                     (not (= leaf_0 #x000000000000))))))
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
                (or a!3 (not a!4))
                a!6
                (or (not a!7) a!8)
                a!10
                (or (not a!11) a!12))))
  (= (distinct a!13 a!13) false))))))
; instance: node 10821 (distinct)
(assert (let ((leaf_0 drdoom_leaf_3745) (leaf_1 drdoom_leaf_4163) (leaf_2 drdoom_leaf_3650) (leaf_3 drdoom_leaf_121185) (leaf_4 drdoom_leaf_56554) (leaf_5 drdoom_leaf_4542) (leaf_6 drdoom_leaf_3868) (leaf_7 drdoom_leaf_39716) (leaf_8 drdoom_leaf_121194) (leaf_9 drdoom_leaf_121196) (leaf_10 drdoom_leaf_44575) (leaf_11 drdoom_leaf_133695) (leaf_12 drdoom_leaf_2344) (leaf_13 drdoom_leaf_8552) (leaf_14 drdoom_leaf_4283) (leaf_15 drdoom_leaf_133708) (leaf_16 drdoom_leaf_3525) (leaf_17 drdoom_leaf_44625) (leaf_18 drdoom_leaf_11210) (leaf_19 drdoom_leaf_5722) (leaf_20 drdoom_leaf_5712) (leaf_21 drdoom_leaf_14138) (leaf_22 drdoom_leaf_13884) (leaf_23 drdoom_leaf_13878) (leaf_24 drdoom_leaf_14062) (leaf_25 drdoom_leaf_13896) (leaf_26 drdoom_leaf_6118) (leaf_27 drdoom_leaf_6268) (leaf_28 drdoom_leaf_3522) (leaf_29 drdoom_leaf_6139)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd leaf_28 (bvneg leaf_6)) #b0001111)))
      (a!3 (bvule #xfff8
                  (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_27))
                         ((_ zero_extend 8) leaf_18))))
      (a!4 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_27))
                         ((_ zero_extend 8) leaf_18))
                  #xbff0))
      (a!6 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_20))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_27)))
                  ((_ zero_extend 56) leaf_18)))
      (a!10 (bvule #b111111111111000
                   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_19))
                          ((_ zero_extend 7) leaf_18))))
      (a!12 (bvule #b1011111 (bvadd (bvadd leaf_16 (bvneg leaf_6)) #b0010111)))
      (a!14 (not (or (bvule #xfff0 leaf_15)
                     (and (= leaf_14 #x000000000000) (bvule leaf_15 #xbfe8))
                     (not (= leaf_14 #x000000000000)))))
      (a!15 (and (bvule leaf_13 #xffffffffffffffe8)
                 (or (not (= leaf_12
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111110000 leaf_11))))
      (a!16 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!18 (and (bvule leaf_4 #xfffffffffffffff8)
                 (or (not (= leaf_0 #x000000000000)) (bvule #x8000 leaf_1))))
      (a!19 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!20 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!22 (and (bvule leaf_4 #xfffffffffffffff0)
                 (or (not (= leaf_3
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_2))))
      (a!23 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff0))
                     (bvule #xfff8 leaf_1)
                     (not (= leaf_0 #x000000000000))))))
(let ((a!2 (not (or (not (= leaf_29
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!5 (or a!3
               (and (= leaf_25 #x00)
                    (= leaf_24 #x00)
                    (= leaf_23 #x00)
                    (= leaf_22 #x00)
                    (= leaf_21 #x00)
                    (= leaf_20 #x00)
                    a!4)
               (not (and (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (= leaf_22 #x00)
                         (= leaf_21 #x00)
                         (= leaf_20 #x00)))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_23)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_22))))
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
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_25)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_24)))))
(let ((a!9 (bvule (bvadd a!8
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_21)))
                  #xfffffffffffffff0)))
(let ((a!24 (or a!2
                (or (not a!5) (not (and a!9 a!11)))
                a!13
                (or a!14 (not a!15))
                a!17
                (or (not a!18) a!19)
                a!21
                (or (not a!22) a!23))))
  (= (distinct a!24 a!24) false))))))))
; instance: node 11218 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000013 leaf_0) (bvadd leaf_0 #x0000000000000013))))
; instance: node 11303 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_125908)) (= (bvadd (bvadd leaf_0 #x0000000000110000) #x0000000000000058)
   (bvadd leaf_0 #x0000000000110058))))
; instance: node 11450 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_114668)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 12365 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_125908)) (= (bvadd #x0000000000110000 leaf_0) (bvadd leaf_0 #x0000000000110000))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_5712) (x1 drdoom_leaf_14138) (x2 drdoom_leaf_13884) (x3 drdoom_leaf_13878) (x4 drdoom_leaf_14062) (x5 drdoom_leaf_13896) (x6 drdoom_leaf_6268) (x7 drdoom_leaf_11210) (y0 ((_ zero_extend 56) drdoom_leaf_5712)) (y1 ((_ zero_extend 56) drdoom_leaf_14138)) (y2 ((_ zero_extend 56) drdoom_leaf_13884)) (y3 ((_ zero_extend 56) drdoom_leaf_13878)) (y4 ((_ zero_extend 56) drdoom_leaf_14062)) (y5 ((_ zero_extend 56) drdoom_leaf_13896)) (y6 ((_ zero_extend 56) drdoom_leaf_6268)) (y7 ((_ zero_extend 56) drdoom_leaf_11210))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 21305 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_5712)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 21305 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_14138)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 21305 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_14138)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_13884)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 21305 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_13884)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 3
(assert (let ((leaf_3 drdoom_leaf_13878)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 21305 (concat, rule 2) bound 3
(assert (let ((leaf_3 drdoom_leaf_13878)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 4
(assert (let ((leaf_4 drdoom_leaf_14062)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 21305 (concat, rule 2) bound 4
(assert (let ((leaf_4 drdoom_leaf_14062)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 5
(assert (let ((leaf_5 drdoom_leaf_13896)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 21305 (concat, rule 2) bound 5
(assert (let ((leaf_5 drdoom_leaf_13896)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 6
(assert (let ((leaf_6 drdoom_leaf_6268)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 21305 (concat, rule 2) bound 6
(assert (let ((leaf_6 drdoom_leaf_6268)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) link 7
(assert (let ((leaf_7 drdoom_leaf_11210)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 21305 (concat, rule 2) bound 7
(assert (let ((leaf_7 drdoom_leaf_11210)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 21305 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_5712) (leaf_1 drdoom_leaf_14138) (leaf_2 drdoom_leaf_13884) (leaf_3 drdoom_leaf_13878) (leaf_4 drdoom_leaf_14062) (leaf_5 drdoom_leaf_13896) (leaf_6 drdoom_leaf_6268) (leaf_7 drdoom_leaf_11210)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  ((_ zero_extend 56) leaf_7))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))))))
; instance: node 36105 (distinct)
(assert (let ((leaf_0 drdoom_leaf_23971)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 40445 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: rule 3 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000001000000)
                (not (= ((_ extract 31 24) x0) #x00)))))
  (not a!1))))
; instance: node 46905 (extract, rule 3) bound 0
(assert (bvult #x0000000000000000 #x0000000001000000))
; instance: node 46908 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 62141 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133720)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 62142 (distinct)
(assert (= (distinct #x0000000000000000 #x0000000000000000) false))
; instance: rule 4 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000000000100)
                (not (= ((_ extract 15 8) x0) #x00)))))
  (not a!1))))
; instance: node 67177 (extract, rule 4) bound 0
(assert (bvult #x0000000000000000 #x0000000000000100))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_44562) (x1 drdoom_leaf_42726) (x2 drdoom_leaf_42724) (x3 drdoom_leaf_42722) (x4 drdoom_leaf_42720) (x5 drdoom_leaf_42718) (x6 drdoom_leaf_42716) (x7 drdoom_leaf_42714) (y0 ((_ zero_extend 56) drdoom_leaf_44562)) (y1 ((_ zero_extend 56) drdoom_leaf_42726)) (y2 ((_ zero_extend 56) drdoom_leaf_42724)) (y3 ((_ zero_extend 56) drdoom_leaf_42722)) (y4 ((_ zero_extend 56) drdoom_leaf_42720)) (y5 ((_ zero_extend 56) drdoom_leaf_42718)) (y6 ((_ zero_extend 56) drdoom_leaf_42716)) (y7 ((_ zero_extend 56) drdoom_leaf_42714))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 115490 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_44562)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 115490 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_42726)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 115490 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_42726)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_42724)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 115490 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_42724)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 3
(assert (let ((leaf_3 drdoom_leaf_42722)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 115490 (concat, rule 2) bound 3
(assert (let ((leaf_3 drdoom_leaf_42722)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 4
(assert (let ((leaf_4 drdoom_leaf_42720)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 115490 (concat, rule 2) bound 4
(assert (let ((leaf_4 drdoom_leaf_42720)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 5
(assert (let ((leaf_5 drdoom_leaf_42718)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 115490 (concat, rule 2) bound 5
(assert (let ((leaf_5 drdoom_leaf_42718)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 6
(assert (let ((leaf_6 drdoom_leaf_42716)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 115490 (concat, rule 2) bound 6
(assert (let ((leaf_6 drdoom_leaf_42716)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) link 7
(assert (let ((leaf_7 drdoom_leaf_42714)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 115490 (concat, rule 2) bound 7
(assert (let ((leaf_7 drdoom_leaf_42714)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 115490 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_44562) (leaf_1 drdoom_leaf_42726) (leaf_2 drdoom_leaf_42724) (leaf_3 drdoom_leaf_42722) (leaf_4 drdoom_leaf_42720) (leaf_5 drdoom_leaf_42718) (leaf_6 drdoom_leaf_42716) (leaf_7 drdoom_leaf_42714)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_7)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))))))
; instance: node 115499 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000016 leaf_0) (bvadd leaf_0 #x0000000000000016))))
; instance: node 115502 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 115529 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: rule 5 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0100000000000000)
                (not (= ((_ extract 63 56) x0) #x00)))))
  (not a!1))))
; instance: node 115624 (extract, rule 5) bound 0
(assert (bvult #x0000000000000000 #x0100000000000000))
; instance: node 115630 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: rule 6 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000100000000)
                (not (= ((_ extract 39 32) x0) #x00)))))
  (not a!1))))
; instance: node 115631 (extract, rule 6) bound 0
(assert (bvult #x0000000000000000 #x0000000100000000))
; instance: node 120545 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 120549 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000017 leaf_0) (bvadd leaf_0 #x0000000000000017))))
; instance: node 121080 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30165)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 121113 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: node 121119 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_13930) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0000111))))
; instance: node 121129 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_125908)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 121134 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: node 121136 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000c
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000c)))
  (= a!4 a!5)))))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_9081) (x1 drdoom_leaf_14678) (x2 drdoom_leaf_7125) (x3 drdoom_leaf_14685) (x4 drdoom_leaf_7128) (x5 drdoom_leaf_7130) (x6 drdoom_leaf_7126) (x7 drdoom_leaf_6318) (y0 ((_ zero_extend 56) drdoom_leaf_9081)) (y1 ((_ zero_extend 56) drdoom_leaf_14678)) (y2 ((_ zero_extend 56) drdoom_leaf_7125)) (y3 ((_ zero_extend 56) drdoom_leaf_14685)) (y4 ((_ zero_extend 56) drdoom_leaf_7128)) (y5 ((_ zero_extend 56) drdoom_leaf_7130)) (y6 ((_ zero_extend 56) drdoom_leaf_7126)) (y7 ((_ zero_extend 56) drdoom_leaf_6318))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 121145 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_9081)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 121145 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_14678)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 121145 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_14678)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_7125)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 121145 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_7125)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 3
(assert (let ((leaf_3 drdoom_leaf_14685)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 121145 (concat, rule 2) bound 3
(assert (let ((leaf_3 drdoom_leaf_14685)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 4
(assert (let ((leaf_4 drdoom_leaf_7128)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 121145 (concat, rule 2) bound 4
(assert (let ((leaf_4 drdoom_leaf_7128)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 5
(assert (let ((leaf_5 drdoom_leaf_7130)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 121145 (concat, rule 2) bound 5
(assert (let ((leaf_5 drdoom_leaf_7130)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 6
(assert (let ((leaf_6 drdoom_leaf_7126)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 121145 (concat, rule 2) bound 6
(assert (let ((leaf_6 drdoom_leaf_7126)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) link 7
(assert (let ((leaf_7 drdoom_leaf_6318)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 121145 (concat, rule 2) bound 7
(assert (let ((leaf_7 drdoom_leaf_6318)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 121145 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_9081) (leaf_1 drdoom_leaf_14678) (leaf_2 drdoom_leaf_7125) (leaf_3 drdoom_leaf_14685) (leaf_4 drdoom_leaf_7128) (leaf_5 drdoom_leaf_7130) (leaf_6 drdoom_leaf_7126) (leaf_7 drdoom_leaf_6318)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_7)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))))))
; instance: node 121147 (extract)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))))
  (= a!4 leaf_0)))))))
; instance: node 121155 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000e
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000e)))
  (= a!4 a!5)))))))
; instance: node 121166 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6318) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_7130) (leaf_3 drdoom_leaf_7128) (leaf_4 drdoom_leaf_14685) (leaf_5 drdoom_leaf_7125) (leaf_6 drdoom_leaf_14678) (leaf_7 drdoom_leaf_9081)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 121172 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000b
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000b)))
  (= a!4 a!5)))))))
; instance: node 121173 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000a
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000a)))
  (= a!4 a!5)))))))
; instance: node 121179 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x0000000000000009
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x0000000000000009)))
  (= a!4 a!5)))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_6268) (x1 drdoom_leaf_11210) (y0 ((_ zero_extend 8) drdoom_leaf_6268)) (y1 ((_ zero_extend 8) drdoom_leaf_11210))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 121187 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_6268)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 121187 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_11210)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 121187 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_11210)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 121187 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_6268) (leaf_1 drdoom_leaf_11210)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_0)) ((_ zero_extend 8) leaf_1)))))
; instance: node 121200 (extract)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))))
  (= a!4 leaf_0)))))))
; instance: node 121304 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_56554) (leaf_1 drdoom_leaf_114668)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010007))))
; instance: rule 7 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0001000000000000)
                (not (= ((_ extract 55 48) x0) #x00)))))
  (not a!1))))
; instance: node 121322 (extract, rule 7) bound 0
(assert (bvult #x0000000000000000 #x0001000000000000))
; instance: node 132898 (extract)
(assert (= #x00 ((_ extract 7 0) #x0000000000000000)))
; instance: node 133522 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11210) (leaf_1 drdoom_leaf_6268) (leaf_2 drdoom_leaf_13896) (leaf_3 drdoom_leaf_14062) (leaf_4 drdoom_leaf_13878) (leaf_5 drdoom_leaf_13884) (leaf_6 drdoom_leaf_14138) (leaf_7 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  ((_ zero_extend 56) leaf_0))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!4 (bvadd #x000000000000000f
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))
                  #x000000000000000f)))
  (= a!4 a!5)))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_7126) (x1 drdoom_leaf_6318) (y0 ((_ zero_extend 8) drdoom_leaf_7126)) (y1 ((_ zero_extend 8) drdoom_leaf_6318))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x0100) y1)))))
  (not (and (= x0 ((_ extract 7 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x0100)
            a!1)))))
; instance: node 133537 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_7126)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 133537 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_6318)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 8) leaf_1)))))
; instance: node 133537 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_6318)) (bvult ((_ zero_extend 8) leaf_1) #x0100)))
; instance: node 133537 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_7126) (leaf_1 drdoom_leaf_6318)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #x0100) ((_ zero_extend 8) leaf_1))
   (bvadd ((_ zero_extend 8) leaf_1) (bvmul #x0100 ((_ zero_extend 8) leaf_0))))))
; instance: node 133538 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_125908) (leaf_1 drdoom_leaf_11210) (leaf_2 drdoom_leaf_6268) (leaf_3 drdoom_leaf_13896) (leaf_4 drdoom_leaf_14062) (leaf_5 drdoom_leaf_13878) (leaf_6 drdoom_leaf_13884) (leaf_7 drdoom_leaf_14138) (leaf_8 drdoom_leaf_5712)) (let ((a!1 (bvadd (bvadd (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  ((_ zero_extend 56) leaf_1))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!4 (bvadd #xffffffffffef000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvneg leaf_0))))
  (= a!4 (bvadd a!5 #xffffffffffef000f))))))))
; instance: node 133543 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 133547 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_3522) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0001111))))
; instance: rule 8 (concat)
(assert (let ((x0 drdoom_leaf_11384) (x1 drdoom_leaf_7126) (x2 drdoom_leaf_6318) (y0 ((_ zero_extend 16) drdoom_leaf_11384)) (y1 ((_ zero_extend 9) drdoom_leaf_7126)) (y2 ((_ zero_extend 9) drdoom_leaf_6318))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b10000000000000000)
                            (bvmul y1 #b00000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b00000000100000000)
            (bvult y2 #b00000000100000000)
            (not a!1))))))
; instance: node 133594 (concat, rule 8) link 0
(assert (let ((leaf_0 drdoom_leaf_11384)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 133594 (concat, rule 8) link 1
(assert (let ((leaf_1 drdoom_leaf_7126)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 9) leaf_1)))))
; instance: node 133594 (concat, rule 8) bound 1
(assert (let ((leaf_1 drdoom_leaf_7126)) (bvult ((_ zero_extend 9) leaf_1) #b00000000100000000)))
; instance: node 133594 (concat, rule 8) link 2
(assert (let ((leaf_2 drdoom_leaf_6318)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 9) leaf_2)))))
; instance: node 133594 (concat, rule 8) bound 2
(assert (let ((leaf_2 drdoom_leaf_6318)) (bvult ((_ zero_extend 9) leaf_2) #b00000000100000000)))
; instance: node 133594 (concat, rule 8) recombine
(assert (let ((leaf_0 drdoom_leaf_11384) (leaf_1 drdoom_leaf_7126) (leaf_2 drdoom_leaf_6318)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0) #b10000000000000000)
                         (bvmul ((_ zero_extend 9) leaf_1) #b00000000100000000))
                  ((_ zero_extend 9) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 9) leaf_2)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_1)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 133647 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000008
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008)))
  (= a!4 a!5)))))))
; instance: node 133652 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562) (leaf_8 drdoom_leaf_114668)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvneg leaf_8))))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9))
     (bvadd a!5 #x000000000001000f))))))))
; instance: node 133658 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000009
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000009)))
  (= a!4 a!5)))))))
; instance: node 133659 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133576)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133660 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_125908) (leaf_1 drdoom_leaf_42714) (leaf_2 drdoom_leaf_42716) (leaf_3 drdoom_leaf_42718) (leaf_4 drdoom_leaf_42720) (leaf_5 drdoom_leaf_42722) (leaf_6 drdoom_leaf_42724) (leaf_7 drdoom_leaf_42726) (leaf_8 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #xffffffffffef000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  (bvneg leaf_0))))
  (= a!4 (bvadd a!5 #xffffffffffef000f))))))))
; instance: node 133668 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_87623) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 133671 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000c
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000c)))
  (= a!4 a!5)))))))
; instance: node 133672 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000d
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000d)))
  (= a!4 a!5)))))))
; instance: node 133673 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000e
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000e)))
  (= a!4 a!5)))))))
; instance: node 133674 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_42714) (leaf_1 drdoom_leaf_42716) (leaf_2 drdoom_leaf_42718) (leaf_3 drdoom_leaf_42720) (leaf_4 drdoom_leaf_42722) (leaf_5 drdoom_leaf_42724) (leaf_6 drdoom_leaf_42726) (leaf_7 drdoom_leaf_44562)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x000000000000000f
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000000000f)))
  (= a!4 a!5)))))))
; instance: node 133676 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40333)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_40859) (x1 drdoom_leaf_42714) (y0 ((_ zero_extend 8) drdoom_leaf_40859)) (y1 ((_ zero_extend 7) drdoom_leaf_42714))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #b000000100000000) y1)))))
  (not (and (= x0 ((_ extract 6 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #b000000100000000)
            a!1)))))
; instance: node 133682 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_40859)) (= leaf_0 ((_ extract 6 0) ((_ zero_extend 8) leaf_0)))))
; instance: node 133682 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_42714)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 7) leaf_1)))))
; instance: node 133682 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_42714)) (bvult ((_ zero_extend 7) leaf_1) #b000000100000000)))
; instance: node 133682 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_40859) (leaf_1 drdoom_leaf_42714)) (= (bvadd (bvmul ((_ zero_extend 8) leaf_0) #b000000100000000)
          ((_ zero_extend 7) leaf_1))
   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_0))
          ((_ zero_extend 7) leaf_1)))))
; instance: node 133686 (distinct)
(assert (let ((leaf_0 drdoom_leaf_121325)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133688 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_3525) (leaf_1 drdoom_leaf_3868)) (= (bvadd #b0010111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b0010111))))
; instance: node 133691 (distinct)
(assert (let ((leaf_0 drdoom_leaf_121324)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133694 (distinct)
(assert (let ((leaf_0 drdoom_leaf_114668)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133697 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40338)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133707 (distinct)
(assert (let ((leaf_0 drdoom_leaf_120556)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133709 (distinct)
(assert (let ((leaf_0 drdoom_leaf_125849)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133710 (distinct)
(assert (let ((leaf_0 drdoom_leaf_125828)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133716 (distinct)
(assert (let ((leaf_0 drdoom_leaf_4509)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133717 (distinct)
(assert (let ((leaf_0 drdoom_leaf_133562)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 133767 (distinct)
(assert (let ((leaf_0 drdoom_leaf_3745) (leaf_1 drdoom_leaf_4163) (leaf_2 drdoom_leaf_3650) (leaf_3 drdoom_leaf_121185) (leaf_4 drdoom_leaf_56554) (leaf_5 drdoom_leaf_4542) (leaf_6 drdoom_leaf_3868) (leaf_7 drdoom_leaf_39716) (leaf_8 drdoom_leaf_121194) (leaf_9 drdoom_leaf_121196) (leaf_10 drdoom_leaf_44575) (leaf_11 drdoom_leaf_11210) (leaf_12 drdoom_leaf_5722) (leaf_13 drdoom_leaf_5712) (leaf_14 drdoom_leaf_14138) (leaf_15 drdoom_leaf_13884) (leaf_16 drdoom_leaf_13878) (leaf_17 drdoom_leaf_14062) (leaf_18 drdoom_leaf_13896) (leaf_19 drdoom_leaf_6118) (leaf_20 drdoom_leaf_6268) (leaf_21 drdoom_leaf_3522) (leaf_22 drdoom_leaf_6139) (leaf_23 drdoom_leaf_7126) (leaf_24 drdoom_leaf_6318) (leaf_25 drdoom_leaf_9081) (leaf_26 drdoom_leaf_14678) (leaf_27 drdoom_leaf_7125) (leaf_28 drdoom_leaf_14685) (leaf_29 drdoom_leaf_7128) (leaf_30 drdoom_leaf_7130) (leaf_31 drdoom_leaf_11384) (leaf_32 drdoom_leaf_5153) (leaf_33 drdoom_leaf_13930) (leaf_34 drdoom_leaf_4979)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_33) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 56) leaf_24)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_27)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_23))))
      (a!7 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_24)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_23)))))
      (a!9 (bvadd (bvadd ((_ zero_extend 9) leaf_24)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_23)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_31))))
      (a!10 (bvule (bvadd ((_ zero_extend 8) leaf_24)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_23)))
                   #xbff8))
      (a!12 (bvule #b1011111 (bvadd (bvadd leaf_21 (bvneg leaf_6)) #b0001111)))
      (a!14 (bvule #xfff8
                   (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_20))
                          ((_ zero_extend 8) leaf_11))))
      (a!15 (bvule (bvadd (bvmul #x0100 ((_ zero_extend 8) leaf_20))
                          ((_ zero_extend 8) leaf_11))
                   #xbff0))
      (a!17 (bvadd (bvadd (bvmul #x0100000000000000
                                 ((_ zero_extend 56) leaf_13))
                          (bvmul #x0000000000000100
                                 ((_ zero_extend 56) leaf_20)))
                   ((_ zero_extend 56) leaf_11)))
      (a!21 (bvule #b111111111111000
                   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_12))
                          ((_ zero_extend 7) leaf_11))))
      (a!23 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!25 (and (bvule leaf_4 #xfffffffffffffff8)
                 (or (not (= leaf_0 #x000000000000)) (bvule #x8000 leaf_1))))
      (a!26 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!27 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!29 (and (bvule leaf_4 #xfffffffffffffff0)
                 (or (not (= leaf_3
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_2))))
      (a!30 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff0))
                     (bvule #xfff8 leaf_1)
                     (not (= leaf_0 #x000000000000))))))
(let ((a!2 (not (or (not (= leaf_34
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_29)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_30))))
      (a!8 (or (not (and (= leaf_30 #x00)
                         (= leaf_29 #x00)
                         (= leaf_28 #x00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)))
               a!7))
      (a!11 (or (not (and (= leaf_32 #b0000000)
                          (= leaf_29 #x00)
                          (= leaf_28 #x00)
                          (= leaf_27 #x00)
                          (= leaf_26 #x00)
                          (= leaf_25 #x00)))
                (bvule #b10000000000000000 a!9)
                (and (= leaf_30 #x00)
                     (= leaf_29 #x00)
                     (= leaf_28 #x00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     (= leaf_25 #x00)
                     a!10)))
      (a!13 (not (or (not (= leaf_22
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12)))
      (a!16 (or a!14
                (and (= leaf_18 #x00)
                     (= leaf_17 #x00)
                     (= leaf_16 #x00)
                     (= leaf_15 #x00)
                     (= leaf_14 #x00)
                     (= leaf_13 #x00)
                     a!15)
                (not (and (= leaf_18 #x00)
                          (= leaf_17 #x00)
                          (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)))))
      (a!18 (bvadd (bvadd a!17
                          (bvmul #x0000000100000000
                                 ((_ zero_extend 56) leaf_16)))
                   (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_15))))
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
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_25)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_26))))
      (a!19 (bvadd (bvadd a!18
                          (bvmul #x0000000000010000
                                 ((_ zero_extend 56) leaf_18)))
                   (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_17)))))
(let ((a!6 (bvule (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_28)))
                  #xfffffffffffffff8))
      (a!20 (bvule (bvadd a!19
                          (bvmul #x0001000000000000
                                 ((_ zero_extend 56) leaf_14)))
                   #xfffffffffffffff0)))
(let ((a!31 (or a!2
                (or (not (and a!6 a!8)) (not a!11))
                a!13
                (or (not a!16) (not (and a!20 a!22)))
                a!24
                (or (not a!25) a!26)
                a!28
                (or (not a!29) a!30))))
  (= (distinct a!31 a!31) false))))))))
; instance: node 133773 (distinct)
(assert (let ((leaf_0 drdoom_leaf_30189)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 133926 (distinct)
(assert (let ((leaf_0 drdoom_leaf_3745) (leaf_1 drdoom_leaf_4163) (leaf_2 drdoom_leaf_3650) (leaf_3 drdoom_leaf_121185) (leaf_4 drdoom_leaf_56554) (leaf_5 drdoom_leaf_4542) (leaf_6 drdoom_leaf_3868) (leaf_7 drdoom_leaf_39716) (leaf_8 drdoom_leaf_121194) (leaf_9 drdoom_leaf_121196) (leaf_10 drdoom_leaf_44575) (leaf_11 drdoom_leaf_44562) (leaf_12 drdoom_leaf_42726) (leaf_13 drdoom_leaf_42724) (leaf_14 drdoom_leaf_42722) (leaf_15 drdoom_leaf_42720) (leaf_16 drdoom_leaf_42718) (leaf_17 drdoom_leaf_42716) (leaf_18 drdoom_leaf_42714) (leaf_19 drdoom_leaf_40859) (leaf_20 drdoom_leaf_30154) (leaf_21 drdoom_leaf_87623) (leaf_22 drdoom_leaf_30200) (leaf_23 drdoom_leaf_7126) (leaf_24 drdoom_leaf_6318) (leaf_25 drdoom_leaf_9081) (leaf_26 drdoom_leaf_14678) (leaf_27 drdoom_leaf_7125) (leaf_28 drdoom_leaf_14685) (leaf_29 drdoom_leaf_7128) (leaf_30 drdoom_leaf_7130) (leaf_31 drdoom_leaf_11384) (leaf_32 drdoom_leaf_5153) (leaf_33 drdoom_leaf_13930) (leaf_34 drdoom_leaf_4979)) (let ((a!1 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_33) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 56) leaf_24)
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_27)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_23))))
      (a!7 (bvule #x8000
                  (bvadd ((_ zero_extend 8) leaf_24)
                         (bvmul #x0100 ((_ zero_extend 8) leaf_23)))))
      (a!9 (bvadd (bvadd ((_ zero_extend 9) leaf_24)
                         (bvmul #b00000000100000000 ((_ zero_extend 9) leaf_23)))
                  (bvmul #b10000000000000000 ((_ zero_extend 16) leaf_31))))
      (a!10 (bvule (bvadd ((_ zero_extend 8) leaf_24)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_23)))
                   #xbff8))
      (a!12 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_21) #b0001111)))
      (a!14 (bvadd (bvadd ((_ zero_extend 56) leaf_18)
                          (bvmul #x0000000000000100
                                 ((_ zero_extend 56) leaf_17)))
                   (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_16))))
      (a!18 (bvule #b111111111111000
                   (bvadd (bvmul #b000000100000000 ((_ zero_extend 8) leaf_19))
                          ((_ zero_extend 7) leaf_18))))
      (a!20 (bvule #xfff8
                   (bvadd ((_ zero_extend 8) leaf_18)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_17)))))
      (a!21 (bvule (bvadd ((_ zero_extend 8) leaf_18)
                          (bvmul #x0100 ((_ zero_extend 8) leaf_17)))
                   #xbff0))
      (a!23 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0000111)))
      (a!25 (and (bvule leaf_4 #xfffffffffffffff8)
                 (or (not (= leaf_0 #x000000000000)) (bvule #x8000 leaf_1))))
      (a!26 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff8))
                     (bvule #b10000000000000000 leaf_9)
                     (not (= leaf_8
                             #b00000000000000000000000000000000000000000000000)))))
      (a!27 (bvule #b1011111 (bvadd (bvadd (bvneg leaf_6) leaf_5) #b0001111)))
      (a!29 (and (bvule leaf_4 #xfffffffffffffff0)
                 (or (not (= leaf_3
                             #b0000000000000000000000000000000000000000000000000))
                     (bvule #b111111111111000 leaf_2))))
      (a!30 (not (or (and (= leaf_0 #x000000000000) (bvule leaf_1 #xbff0))
                     (bvule #xfff8 leaf_1)
                     (not (= leaf_0 #x000000000000))))))
(let ((a!2 (not (or (not (= leaf_34
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (bvadd (bvadd a!3
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_29)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_30))))
      (a!8 (or (not (and (= leaf_30 #x00)
                         (= leaf_29 #x00)
                         (= leaf_28 #x00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)))
               a!7))
      (a!11 (or (not (and (= leaf_32 #b0000000)
                          (= leaf_29 #x00)
                          (= leaf_28 #x00)
                          (= leaf_27 #x00)
                          (= leaf_26 #x00)
                          (= leaf_25 #x00)))
                (bvule #b10000000000000000 a!9)
                (and (= leaf_30 #x00)
                     (= leaf_29 #x00)
                     (= leaf_28 #x00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     (= leaf_25 #x00)
                     a!10)))
      (a!13 (not (or (not (= leaf_22
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12)))
      (a!15 (bvadd (bvadd a!14
                          (bvmul #x0000000001000000
                                 ((_ zero_extend 56) leaf_15)))
                   (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_14))))
      (a!19 (or (not (and (= leaf_20 #b0)
                          (= leaf_16 #x00)
                          (= leaf_15 #x00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)))
                a!18))
      (a!22 (or a!20
                (and (= leaf_16 #x00)
                     (= leaf_15 #x00)
                     (= leaf_14 #x00)
                     (= leaf_13 #x00)
                     (= leaf_12 #x00)
                     (= leaf_11 #x00)
                     a!21)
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
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_25)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_26))))
      (a!16 (bvadd (bvadd a!15
                          (bvmul #x0000010000000000
                                 ((_ zero_extend 56) leaf_13)))
                   (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_12)))))
(let ((a!6 (bvule (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_28)))
                  #xfffffffffffffff8))
      (a!17 (bvule (bvadd a!16
                          (bvmul #x0100000000000000
                                 ((_ zero_extend 56) leaf_11)))
                   #xfffffffffffffff0)))
(let ((a!31 (or a!2
                (or (not (and a!6 a!8)) (not a!11))
                a!13
                (or (not (and a!17 a!19)) (not a!22))
                a!24
                (or (not a!25) a!26)
                a!28
                (or (not a!29) a!30))))
  (= (distinct a!31 a!31) false))))))))
; instance: node 133927 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40792)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 134020 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_56554) (leaf_1 drdoom_leaf_114668)) (= (bvsub (bvadd leaf_0 #x0000000000000008) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001000f))))
; instance: node 134027 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 134051 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000012 leaf_0) (bvadd leaf_0 #x0000000000000012))))
; instance: node 134052 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 134057 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000011 leaf_0) (bvadd leaf_0 #x0000000000000011))))
; instance: node 134059 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_56554)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 134068 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000010 leaf_0) (bvadd leaf_0 #x0000000000000010))))
; instance: node 134087 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_8552)) (= (bvadd #x0000000000000015 leaf_0) (bvadd leaf_0 #x0000000000000015))))
; instance: rule 9 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000010000000000)
                (not (= ((_ extract 47 40) x0) #x00)))))
  (not a!1))))
; instance: node 134090 (extract, rule 9) bound 0
(assert (bvult #x0000000000000000 #x0000010000000000))
; instance: rule 10 (extract)
(assert (let ((x0 #x0000000000000000)) (let ((a!1 (and (bvult x0 #x0000000000010000)
                (not (= ((_ extract 23 16) x0) #x00)))))
  (not a!1))))
; instance: node 134091 (extract, rule 10) bound 0
(assert (bvult #x0000000000000000 #x0000000000010000))
; instance: node 134098 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_114668)) (= (bvsub leaf_0 #x0000000000010007) (bvadd leaf_0 #xfffffffffffefff9))))
