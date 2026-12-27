; drdoom normalisation link for the certificate of original cJSON_SetNumberHelper vs recovered cJSON_SetNumberHelper (x86_64)
; 262 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (recheck/recheck.py: link_check).
; sha256 recovered C: e9fdcad6b631789989fa236987f323bba0193ccbdf741d5ebd1efab86ad1211b
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun own1_rodata_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun in_XMM0 () (_ BitVec 128))
(declare-fun in_R15 () (_ BitVec 64))
(declare-fun in_R14 () (_ BitVec 64))
(declare-fun in_R13 () (_ BitVec 64))
(declare-fun in_R12 () (_ BitVec 64))
(declare-fun in_RBP () (_ BitVec 64))
(declare-fun in_RBX () (_ BitVec 64))
(declare-fun B_undefined1_310022 () (_ BitVec 32))
(declare-fun A_undefined1_201c82 () (_ BitVec 32))
(define-fun drdoom_leaf_130000 () (_ BitVec 128) in_XMM0)
(define-fun drdoom_leaf_8515 () (_ BitVec 1) ((_ extract 63 63) drdoom_leaf_130000))
(define-fun drdoom_leaf_16188 () (_ BitVec 52) ((_ extract 51 0) drdoom_leaf_130000))
(define-fun drdoom_leaf_23130 () (_ BitVec 11) ((_ extract 62 52) drdoom_leaf_130000))
(define-fun drdoom_leaf_126479 () (_ BitVec 51) ((_ extract 50 0) drdoom_leaf_130000))
(define-fun drdoom_leaf_112729 () (_ BitVec 63) ((_ extract 62 0) drdoom_leaf_130000))
(define-fun drdoom_leaf_30814 () (_ BitVec 64) (fp.to_ieee_bv (fp.roundToIntegral
                 roundTowardNegative
                 ((_ to_fp 11 53) ((_ zero_extend 1) drdoom_leaf_112729)))))
(define-fun drdoom_leaf_139417 () (_ BitVec 63) ((_ extract 62 0) drdoom_leaf_30814))
(define-fun drdoom_leaf_9826 () (_ BitVec 63) (let ((a!1 (bvadd (bvadd (bvmul #b000000000010000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 52) drdoom_leaf_23130))
                         ((_ zero_extend 12) drdoom_leaf_126479))
                  #b000000000001000000000000000000000000000000000000000000000000000)))
  (ite (and (= drdoom_leaf_23130 #b11111111111)
            (not (= drdoom_leaf_16188 #x0000000000000)))
       a!1
       drdoom_leaf_139417)))
(define-fun drdoom_leaf_67135 () (_ BitVec 32) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  ((_ fp.to_sbv 32) roundTowardZero a!1)))
(define-fun drdoom_leaf_9342 () (_ BitVec 31) ((_ extract 30 0) drdoom_leaf_67135))
(define-fun drdoom_leaf_68742 () (_ BitVec 32) B_undefined1_310022)
(define-fun drdoom_leaf_89267 () (_ BitVec 31) ((_ extract 30 0) drdoom_leaf_68742))
(define-fun drdoom_leaf_21344 () (_ BitVec 31) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_9342
       drdoom_leaf_89267)))
(define-fun drdoom_leaf_103948 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
(let ((a!2 (or (fp.leq (fp #b0 #b10000011110 #x0000000000000) a!1)
               (and (= drdoom_leaf_23130 #b11111111111)
                    (not (= drdoom_leaf_16188 #x0000000000000)))
               (fp.lt a!1 (fp #b1 #b10000011110 #x0000000000000)))))
  (ite a!2 #x01 #x00))))
(define-fun drdoom_leaf_792 () (_ BitVec 31) (bvor (bvadd (bvneg drdoom_leaf_21344) #b1111111111111111111111111111111)
      (bvadd ((_ zero_extend 23) drdoom_leaf_103948)
             #b1111111111111111111111111111111)))
(define-fun drdoom_leaf_70083 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_38653 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_97442 () (_ BitVec 31) (bvxor (bvadd (bvneg drdoom_leaf_792) #b1111111111111111111111111111111)
       drdoom_leaf_21344))
(define-fun drdoom_leaf_67565 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_97442))
(define-fun drdoom_leaf_151489 () (_ BitVec 8) (select mem0 drdoom_leaf_70083))
(define-fun drdoom_leaf_1373 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_67565
     drdoom_leaf_151489))
(define-fun drdoom_leaf_72233 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_76997 () (_ BitVec 8) ((_ extract 63 56) drdoom_leaf_130000))
(define-fun drdoom_leaf_30666 () (_ BitVec 8) ((_ extract 55 48) drdoom_leaf_130000))
(define-fun drdoom_leaf_73907 () (_ BitVec 8) ((_ extract 47 40) drdoom_leaf_130000))
(define-fun drdoom_leaf_131610 () (_ BitVec 8) ((_ extract 39 32) drdoom_leaf_130000))
(define-fun drdoom_leaf_106085 () (_ BitVec 8) ((_ extract 31 24) drdoom_leaf_130000))
(define-fun drdoom_leaf_28190 () (_ BitVec 8) ((_ extract 23 16) drdoom_leaf_130000))
(define-fun drdoom_leaf_35745 () (_ BitVec 8) ((_ extract 15 8) drdoom_leaf_130000))
(define-fun drdoom_leaf_152875 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_130000))
(define-fun drdoom_leaf_151405 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000006)))
(define-fun drdoom_leaf_150945 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #x00
     drdoom_leaf_151405))
(define-fun drdoom_leaf_65121 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     #x80
     drdoom_leaf_150945))
(define-fun drdoom_leaf_103918 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_152875
     drdoom_leaf_65121))
(define-fun drdoom_leaf_39416 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_35745
     drdoom_leaf_103918))
(define-fun drdoom_leaf_62102 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_28190
     drdoom_leaf_39416))
(define-fun drdoom_leaf_35564 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_106085
     drdoom_leaf_62102))
(define-fun drdoom_leaf_76018 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_131610
     drdoom_leaf_35564))
(define-fun drdoom_leaf_34162 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_73907
     drdoom_leaf_76018))
(define-fun drdoom_leaf_53290 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_30666
     drdoom_leaf_34162))
(define-fun drdoom_leaf_1677 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_76997
     drdoom_leaf_53290))
(define-fun drdoom_leaf_2067 () (_ BitVec 64) own1_rodata_shift)
(define-fun drdoom_leaf_61356 () (_ BitVec 1) ((_ extract 31 31) (bvneg ((_ zero_extend 24) drdoom_leaf_103948))))
(define-fun drdoom_leaf_136956 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_67135))
(define-fun drdoom_leaf_54834 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_68742))
(define-fun drdoom_leaf_82541 () (_ BitVec 1) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_136956
       drdoom_leaf_54834)))
(define-fun drdoom_leaf_74235 () (_ BitVec 1) (bvor (bvadd drdoom_leaf_61356 #b1) drdoom_leaf_82541))
(define-fun drdoom_leaf_64646 () (_ BitVec 1) (bvxor (bvadd drdoom_leaf_74235 #b1) drdoom_leaf_82541))
(define-fun drdoom_leaf_119703 () (_ BitVec 7) ((_ extract 30 24) drdoom_leaf_67135))
(define-fun drdoom_leaf_75750 () (_ BitVec 7) ((_ extract 30 24) drdoom_leaf_68742))
(define-fun drdoom_leaf_140684 () (_ BitVec 7) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_119703
       drdoom_leaf_75750)))
(define-fun drdoom_leaf_42237 () (_ BitVec 7) ((_ extract 30 24) (bvneg ((_ zero_extend 23) drdoom_leaf_103948))))
(define-fun drdoom_leaf_4256 () (_ BitVec 7) (bvor (bvadd (bvneg drdoom_leaf_140684) #b1111111)
      (bvadd (bvneg drdoom_leaf_42237) #b1111111)))
(define-fun drdoom_leaf_89224 () (_ BitVec 7) (bvxor (bvadd (bvneg drdoom_leaf_4256) #b1111111) drdoom_leaf_140684))
(define-fun drdoom_leaf_60811 () (_ BitVec 8) ((_ extract 23 16) drdoom_leaf_67135))
(define-fun drdoom_leaf_51265 () (_ BitVec 8) ((_ extract 23 16) drdoom_leaf_68742))
(define-fun drdoom_leaf_3905 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_60811
       drdoom_leaf_51265)))
(define-fun drdoom_leaf_47706 () (_ BitVec 8) ((_ extract 23 16) (bvneg ((_ zero_extend 23) drdoom_leaf_103948))))
(define-fun drdoom_leaf_94565 () (_ BitVec 8) (bvor (bvadd (bvneg drdoom_leaf_3905) #xff)
      (bvadd (bvneg drdoom_leaf_47706) #xff)))
(define-fun drdoom_leaf_89589 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_94565) #xff) drdoom_leaf_3905))
(define-fun drdoom_leaf_75646 () (_ BitVec 8) ((_ extract 15 8) drdoom_leaf_67135))
(define-fun drdoom_leaf_71591 () (_ BitVec 8) ((_ extract 15 8) drdoom_leaf_68742))
(define-fun drdoom_leaf_17267 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_75646
       drdoom_leaf_71591)))
(define-fun drdoom_leaf_43075 () (_ BitVec 8) ((_ extract 15 8) (bvneg ((_ zero_extend 23) drdoom_leaf_103948))))
(define-fun drdoom_leaf_147310 () (_ BitVec 8) (bvor (bvadd (bvneg drdoom_leaf_17267) #xff)
      (bvadd (bvneg drdoom_leaf_43075) #xff)))
(define-fun drdoom_leaf_4961 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_147310) #xff) drdoom_leaf_17267))
(define-fun drdoom_leaf_128729 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_67135))
(define-fun drdoom_leaf_95240 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_68742))
(define-fun drdoom_leaf_69450 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_128729
       drdoom_leaf_95240)))
(define-fun drdoom_leaf_125297 () (_ BitVec 8) (bvor (bvadd drdoom_leaf_103948 #xff) (bvadd (bvneg drdoom_leaf_69450) #xff)))
(define-fun drdoom_leaf_14174 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_125297) #xff) drdoom_leaf_69450))
(define-fun drdoom_leaf_26030 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000007)))
(define-fun drdoom_leaf_102178 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000021))
     drdoom_leaf_14174
     drdoom_leaf_26030))
(define-fun drdoom_leaf_121949 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
     drdoom_leaf_4961
     drdoom_leaf_102178))
(define-fun drdoom_leaf_154112 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_89589
     drdoom_leaf_121949))
(define-fun drdoom_leaf_45479 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_154112))
(define-fun drdoom_leaf_76657 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_152875
     drdoom_leaf_45479))
(define-fun drdoom_leaf_8230 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_35745
     drdoom_leaf_76657))
(define-fun drdoom_leaf_112539 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_28190
     drdoom_leaf_8230))
(define-fun drdoom_leaf_92388 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_106085
     drdoom_leaf_112539))
(define-fun drdoom_leaf_2112 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_131610
     drdoom_leaf_92388))
(define-fun drdoom_leaf_132752 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
     drdoom_leaf_14174
     drdoom_leaf_151405))
(define-fun drdoom_leaf_12229 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_4961
     drdoom_leaf_132752))
(define-fun drdoom_leaf_13044 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_89589
     drdoom_leaf_12229))
(define-fun drdoom_leaf_71035 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_13044))
(define-fun drdoom_leaf_111422 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_152875
     drdoom_leaf_71035))
(define-fun drdoom_leaf_2211 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_35745
     drdoom_leaf_111422))
(define-fun drdoom_leaf_154408 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_28190
     drdoom_leaf_2211))
(define-fun drdoom_leaf_2128 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_106085
     drdoom_leaf_154408))
(define-fun drdoom_leaf_53622 () (_ BitVec 32) A_undefined1_201c82)
(define-fun drdoom_leaf_20599 () (_ BitVec 7) ((_ extract 30 24) drdoom_leaf_53622))
(define-fun drdoom_leaf_2459 () (_ BitVec 7) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_119703
       drdoom_leaf_20599)))
(define-fun drdoom_leaf_129912 () (_ BitVec 64) ((_ extract 63 0) drdoom_leaf_130000))
(define-fun drdoom_leaf_4913 () (_ BitVec 8) ((_ extract 31 24) drdoom_leaf_129912))
(define-fun drdoom_leaf_92582 () (_ BitVec 8) ((_ extract 23 16) drdoom_leaf_129912))
(define-fun drdoom_leaf_51359 () (_ BitVec 8) ((_ extract 15 8) drdoom_leaf_129912))
(define-fun drdoom_leaf_19195 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_129912))
(define-fun drdoom_leaf_85867 () (_ BitVec 1) ((_ extract 31 31) drdoom_leaf_53622))
(define-fun drdoom_leaf_34626 () (_ BitVec 1) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_136956
       drdoom_leaf_85867)))
(define-fun drdoom_leaf_59663 () (_ BitVec 1) (bvor (bvadd drdoom_leaf_61356 #b1) drdoom_leaf_34626))
(define-fun drdoom_leaf_80455 () (_ BitVec 1) (bvxor (bvadd drdoom_leaf_59663 #b1) drdoom_leaf_34626))
(define-fun drdoom_leaf_32210 () (_ BitVec 31) ((_ extract 30 0) drdoom_leaf_53622))
(define-fun drdoom_leaf_56319 () (_ BitVec 31) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_9342
       drdoom_leaf_32210)))
(define-fun drdoom_leaf_15004 () (_ BitVec 31) (bvor (bvadd (bvneg drdoom_leaf_56319) #b1111111111111111111111111111111)
      (bvadd ((_ zero_extend 23) drdoom_leaf_103948)
             #b1111111111111111111111111111111)))
(define-fun drdoom_leaf_140264 () (_ BitVec 31) (bvxor (bvadd (bvneg drdoom_leaf_15004) #b1111111111111111111111111111111)
       drdoom_leaf_56319))
(define-fun drdoom_leaf_143588 () (_ BitVec 8) ((_ extract 31 24)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_80455))
         ((_ zero_extend 1) drdoom_leaf_140264))))
(define-fun drdoom_leaf_15721 () (_ BitVec 8) ((_ extract 23 16)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_80455))
         ((_ zero_extend 1) drdoom_leaf_140264))))
(define-fun drdoom_leaf_29325 () (_ BitVec 8) ((_ extract 15 8)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_80455))
         ((_ zero_extend 1) drdoom_leaf_140264))))
(define-fun drdoom_leaf_128851 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_140264))
(define-fun drdoom_leaf_66656 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_128851
     drdoom_leaf_151489))
(define-fun drdoom_leaf_94829 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_29325
     drdoom_leaf_66656))
(define-fun drdoom_leaf_124940 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_15721
     drdoom_leaf_94829))
(define-fun drdoom_leaf_92675 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_143588
     drdoom_leaf_124940))
(define-fun drdoom_leaf_3343 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_19195
     drdoom_leaf_92675))
(define-fun drdoom_leaf_94315 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_51359
     drdoom_leaf_3343))
(define-fun drdoom_leaf_15455 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_92582
     drdoom_leaf_94315))
(define-fun drdoom_leaf_2654 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_4913
     drdoom_leaf_15455))
(define-fun drdoom_leaf_96561 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000005)))
(define-fun drdoom_leaf_93643 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #xff
     drdoom_leaf_96561))
(define-fun drdoom_leaf_33910 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     #x7f
     drdoom_leaf_93643))
(define-fun drdoom_leaf_22639 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_152875
     drdoom_leaf_33910))
(define-fun drdoom_leaf_2774 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_35745
     drdoom_leaf_22639))
(define-fun drdoom_leaf_120379 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_73907
     drdoom_leaf_2112))
(define-fun drdoom_leaf_3902 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_30666
     drdoom_leaf_120379))
(define-fun drdoom_leaf_103213 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000021)))
     #x00
     drdoom_leaf_26030))
(define-fun drdoom_leaf_114277 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     #x80
     drdoom_leaf_103213))
(define-fun drdoom_leaf_111418 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_152875
     drdoom_leaf_114277))
(define-fun drdoom_leaf_143713 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_35745
     drdoom_leaf_111418))
(define-fun drdoom_leaf_120549 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_28190
     drdoom_leaf_143713))
(define-fun drdoom_leaf_85879 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_106085
     drdoom_leaf_120549))
(define-fun drdoom_leaf_39482 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_131610
     drdoom_leaf_85879))
(define-fun drdoom_leaf_4076 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_73907
     drdoom_leaf_39482))
(define-fun drdoom_leaf_25648 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #x00
     drdoom_leaf_96561))
(define-fun drdoom_leaf_18692 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     #x80
     drdoom_leaf_25648))
(define-fun drdoom_leaf_4786 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_152875
     drdoom_leaf_18692))
(define-fun drdoom_leaf_111170 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_35745
     drdoom_leaf_4786))
(define-fun drdoom_leaf_4495 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_28190
     drdoom_leaf_111170))
(define-fun drdoom_leaf_93562 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000003)))
(define-fun drdoom_leaf_118768 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025)))
     #xff
     drdoom_leaf_93562))
(define-fun drdoom_leaf_18552 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     #x7f
     drdoom_leaf_118768))
(define-fun drdoom_leaf_25929 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_152875
     drdoom_leaf_18552))
(define-fun drdoom_leaf_12570 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_35745
     drdoom_leaf_25929))
(define-fun drdoom_leaf_61797 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_28190
     drdoom_leaf_12570))
(define-fun drdoom_leaf_79622 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_106085
     drdoom_leaf_61797))
(define-fun drdoom_leaf_4616 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_131610
     drdoom_leaf_79622))
(define-fun drdoom_leaf_78826 () (_ BitVec 8) ((_ extract 15 8)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_64646))
         ((_ zero_extend 1) drdoom_leaf_97442))))
(define-fun drdoom_leaf_4911 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_78826
     drdoom_leaf_1373))
(define-fun drdoom_leaf_34543 () (_ BitVec 8) ((_ extract 15 8) drdoom_leaf_53622))
(define-fun drdoom_leaf_115403 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_75646
       drdoom_leaf_34543)))
(define-fun drdoom_leaf_154873 () (_ BitVec 8) (bvor (bvadd (bvneg drdoom_leaf_115403) #xff)
      (bvadd (bvneg drdoom_leaf_43075) #xff)))
(define-fun drdoom_leaf_135015 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_154873) #xff) drdoom_leaf_115403))
(define-fun drdoom_leaf_76958 () (_ BitVec 8) ((_ extract 7 0) drdoom_leaf_53622))
(define-fun drdoom_leaf_55956 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_128729
       drdoom_leaf_76958)))
(define-fun drdoom_leaf_6477 () (_ BitVec 8) (bvor (bvadd drdoom_leaf_103948 #xff) (bvadd (bvneg drdoom_leaf_55956) #xff)))
(define-fun drdoom_leaf_83040 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_6477) #xff) drdoom_leaf_55956))
(define-fun drdoom_leaf_138890 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000001)))
(define-fun drdoom_leaf_34324 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_83040
     drdoom_leaf_138890))
(define-fun drdoom_leaf_5910 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_135015
     drdoom_leaf_34324))
(define-fun drdoom_leaf_45424 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_73907
     drdoom_leaf_4616))
(define-fun drdoom_leaf_122278 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_30666
     drdoom_leaf_45424))
(define-fun drdoom_leaf_6263 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_76997
     drdoom_leaf_122278))
(define-fun drdoom_leaf_132521 () (_ BitVec 8) ((_ extract 39 32) drdoom_leaf_129912))
(define-fun drdoom_leaf_107456 () (_ BitVec 8) ((_ extract 31 24) #x7fffffff))
(define-fun drdoom_leaf_141817 () (_ BitVec 8) ((_ extract 23 16) #x7fffffff))
(define-fun drdoom_leaf_156041 () (_ BitVec 8) ((_ extract 15 8) #x7fffffff))
(define-fun drdoom_leaf_151547 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000028))
     #xff
     drdoom_leaf_151489))
(define-fun drdoom_leaf_62003 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_156041
     drdoom_leaf_151547))
(define-fun drdoom_leaf_59595 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_141817
     drdoom_leaf_62003))
(define-fun drdoom_leaf_141150 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_107456
     drdoom_leaf_59595))
(define-fun drdoom_leaf_78303 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_19195
     drdoom_leaf_141150))
(define-fun drdoom_leaf_93411 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_51359
     drdoom_leaf_78303))
(define-fun drdoom_leaf_43318 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_92582
     drdoom_leaf_93411))
(define-fun drdoom_leaf_114543 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_4913
     drdoom_leaf_43318))
(define-fun drdoom_leaf_6459 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_132521
     drdoom_leaf_114543))
(define-fun drdoom_leaf_7204 () (_ BitVec 22) ((_ extract 21 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_75794 () (_ BitVec 8) (select mem0 drdoom_leaf_72233))
(define-fun drdoom_leaf_53670 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_14174
     drdoom_leaf_75794))
(define-fun drdoom_leaf_84313 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_4961
     drdoom_leaf_53670))
(define-fun drdoom_leaf_109886 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_89589
     drdoom_leaf_84313))
(define-fun drdoom_leaf_14017 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_109886))
(define-fun drdoom_leaf_80247 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_152875
     drdoom_leaf_14017))
(define-fun drdoom_leaf_132615 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_35745
     drdoom_leaf_80247))
(define-fun drdoom_leaf_107598 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_28190
     drdoom_leaf_132615))
(define-fun drdoom_leaf_129485 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_106085
     drdoom_leaf_107598))
(define-fun drdoom_leaf_7657 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_131610
     drdoom_leaf_129485))
(define-fun drdoom_leaf_119452 () (_ BitVec 8) ((_ extract 23 16) drdoom_leaf_53622))
(define-fun drdoom_leaf_125474 () (_ BitVec 8) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000
                           ((_ zero_extend 63) drdoom_leaf_8515))
                    ((_ zero_extend 1) drdoom_leaf_9826)))))
  (ite (and (not (fp.isNaN a!1))
            (fp.leq (fp #b1 #b10000011110 #x0000000000000)
                    (fp.roundToIntegral roundTowardZero a!1))
            (fp.lt (fp.roundToIntegral roundTowardZero a!1)
                   (fp #b0 #b10000011110 #x0000000000000)))
       drdoom_leaf_60811
       drdoom_leaf_119452)))
(define-fun drdoom_leaf_8096 () (_ BitVec 8) (bvor (bvadd (bvneg drdoom_leaf_125474) #xff)
      (bvadd (bvneg drdoom_leaf_47706) #xff)))
(define-fun drdoom_leaf_84920 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_73907
     drdoom_leaf_7657))
(define-fun drdoom_leaf_69297 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_30666
     drdoom_leaf_84920))
(define-fun drdoom_leaf_8497 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_76997
     drdoom_leaf_69297))
(define-fun drdoom_leaf_67366 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000028))
     #x00
     drdoom_leaf_151489))
(define-fun drdoom_leaf_8532 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000029))
     #x00
     drdoom_leaf_67366))
(define-fun drdoom_leaf_12157 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_158869 () (_ BitVec 58) ((_ extract 63 6)
  (bvadd (bvadd (bvneg drdoom_leaf_12157) drdoom_leaf_38653) #xffffffffffcf002b)))
(define-fun drdoom_leaf_27961 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_130008 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_12157))
(define-fun drdoom_leaf_128188 () (_ BitVec 59) ((_ extract 63 5)
  (bvadd (bvadd (bvneg drdoom_leaf_2067) drdoom_leaf_38653) #xffffffffffceeffb)))
(define-fun drdoom_leaf_45992 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_109885 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_2067))
(define-fun drdoom_leaf_123680 () (_ BitVec 43) ((_ extract 63 21) drdoom_leaf_38653))
(define-fun drdoom_leaf_47309 () (_ BitVec 21) ((_ extract 20 0) drdoom_leaf_38653))
(define-fun drdoom_leaf_53895 () (_ BitVec 42) ((_ extract 63 22) drdoom_leaf_38653))
(define-fun drdoom_leaf_118215 () (_ BitVec 58) ((_ extract 63 6)
  (bvadd (bvadd (bvneg drdoom_leaf_12157) drdoom_leaf_38653) #xffffffffffcf0037)))
(define-fun drdoom_leaf_157777 () (_ BitVec 59) ((_ extract 63 5)
  (bvadd (bvadd (bvneg drdoom_leaf_2067) drdoom_leaf_38653) #xffffffffffcef007)))
(define-fun drdoom_leaf_48177 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_123680
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_47309 #b111111111111111001000))
                    (not (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000))
                    (bvule #b1000000000011100010111 drdoom_leaf_7204))))
      (a!2 (not (or (bvule #b1000000101101110110101 drdoom_leaf_7204)
                    (not (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_7204 #b1000000001011100011000))))))
  (ite (or a!1 a!2) #x0000 #x0000)))
(define-fun drdoom_leaf_44670 () (_ BitVec 16) (let ((a!1 (bvule #b110110
                  (bvadd (bvadd drdoom_leaf_27961 (bvneg drdoom_leaf_130008))
                         #b110111)))
      (a!3 (bvule #b10111
                  (bvadd (bvadd drdoom_leaf_45992 (bvneg drdoom_leaf_109885))
                         #b00111))))
(let ((a!2 (not (or (not (= drdoom_leaf_118215
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (not (or (not (= drdoom_leaf_157777
                            #b00000000000000000000000000000000000000000000000000000000000))
                    a!3))))
  (ite (or a!2 a!4) #x0000 drdoom_leaf_48177))))
(define-fun drdoom_leaf_150616 () (_ BitVec 16) (let ((a!1 (not (or (not (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000))
                    (bvule #b1000000000011100011111 drdoom_leaf_7204)
                    (and (= drdoom_leaf_123680
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_47309 #b111111111111111010100)))))
      (a!2 (not (or (not (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_53895
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_7204 #b1000000001011100100100))
                    (bvule #b1000000101101110111101 drdoom_leaf_7204)))))
  (ite (or a!1 a!2) #x0000 drdoom_leaf_44670)))
(define-fun drdoom_leaf_8762 () (_ BitVec 16) (let ((a!1 (bvule #b110010
                  (bvadd (bvadd drdoom_leaf_27961 (bvneg drdoom_leaf_130008))
                         #b101011)))
      (a!3 (bvule #b10011
                  (bvadd (bvadd drdoom_leaf_45992 (bvneg drdoom_leaf_109885))
                         #b11011))))
(let ((a!2 (not (or (not (= drdoom_leaf_158869
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (not (or (not (= drdoom_leaf_128188
                            #b00000000000000000000000000000000000000000000000000000000000))
                    a!3))))
  (ite (or a!2 a!4) #x0000 drdoom_leaf_150616))))
(define-fun drdoom_leaf_43307 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #xff
     drdoom_leaf_151405))
(define-fun drdoom_leaf_10183 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     #x7f
     drdoom_leaf_43307))
(define-fun drdoom_leaf_50797 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_28190
     drdoom_leaf_2774))
(define-fun drdoom_leaf_56175 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_106085
     drdoom_leaf_50797))
(define-fun drdoom_leaf_149914 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_131610
     drdoom_leaf_56175))
(define-fun drdoom_leaf_93240 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_73907
     drdoom_leaf_149914))
(define-fun drdoom_leaf_10753 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_30666
     drdoom_leaf_93240))
(define-fun drdoom_leaf_38216 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000002)))
(define-fun drdoom_leaf_136972 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027)))
     #x00
     drdoom_leaf_38216))
(define-fun drdoom_leaf_26456 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     #x80
     drdoom_leaf_136972))
(define-fun drdoom_leaf_43436 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_152875
     drdoom_leaf_26456))
(define-fun drdoom_leaf_58818 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_35745
     drdoom_leaf_43436))
(define-fun drdoom_leaf_11541 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_28190
     drdoom_leaf_58818))
(define-fun drdoom_leaf_51524 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_14174
     drdoom_leaf_138890))
(define-fun drdoom_leaf_121110 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_4961
     drdoom_leaf_51524))
(define-fun drdoom_leaf_42712 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_89589
     drdoom_leaf_121110))
(define-fun drdoom_leaf_140637 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_42712))
(define-fun drdoom_leaf_159117 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_152875
     drdoom_leaf_140637))
(define-fun drdoom_leaf_89503 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_35745
     drdoom_leaf_159117))
(define-fun drdoom_leaf_73253 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_28190
     drdoom_leaf_89503))
(define-fun drdoom_leaf_89853 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_106085
     drdoom_leaf_73253))
(define-fun drdoom_leaf_58140 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_131610
     drdoom_leaf_89853))
(define-fun drdoom_leaf_76752 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_73907
     drdoom_leaf_58140))
(define-fun drdoom_leaf_137023 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_30666
     drdoom_leaf_76752))
(define-fun drdoom_leaf_11720 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_76997
     drdoom_leaf_137023))
(define-fun drdoom_leaf_60732 () (_ BitVec 7) (bvor (bvadd (bvneg drdoom_leaf_2459) #b1111111)
      (bvadd (bvneg drdoom_leaf_42237) #b1111111)))
(define-fun drdoom_leaf_59596 () (_ BitVec 7) (bvxor (bvadd (bvneg drdoom_leaf_60732) #b1111111) drdoom_leaf_2459))
(define-fun drdoom_leaf_29489 () (_ BitVec 8) (bvxor (bvadd (bvneg drdoom_leaf_8096) #xff) drdoom_leaf_125474))
(define-fun drdoom_leaf_34200 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_83040
     drdoom_leaf_93562))
(define-fun drdoom_leaf_49265 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_135015
     drdoom_leaf_34200))
(define-fun drdoom_leaf_30170 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_29489
     drdoom_leaf_49265))
(define-fun drdoom_leaf_112781 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_30170))
(define-fun drdoom_leaf_76339 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_152875
     drdoom_leaf_112781))
(define-fun drdoom_leaf_83406 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_35745
     drdoom_leaf_76339))
(define-fun drdoom_leaf_13832 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_28190
     drdoom_leaf_83406))
(define-fun drdoom_leaf_105991 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000021))
     drdoom_leaf_83040
     drdoom_leaf_26030))
(define-fun drdoom_leaf_88970 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
     drdoom_leaf_135015
     drdoom_leaf_105991))
(define-fun drdoom_leaf_128752 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_29489
     drdoom_leaf_88970))
(define-fun drdoom_leaf_140670 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_128752))
(define-fun drdoom_leaf_14576 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_152875
     drdoom_leaf_140670))
(define-fun drdoom_leaf_87987 () (_ BitVec 8) ((_ extract 63 56) drdoom_leaf_129912))
(define-fun drdoom_leaf_123971 () (_ BitVec 8) ((_ extract 55 48) drdoom_leaf_129912))
(define-fun drdoom_leaf_65845 () (_ BitVec 8) ((_ extract 47 40) drdoom_leaf_129912))
(define-fun drdoom_leaf_139956 () (_ BitVec 8) ((_ extract 31 24)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_64646))
         ((_ zero_extend 1) drdoom_leaf_97442))))
(define-fun drdoom_leaf_26912 () (_ BitVec 8) ((_ extract 23 16)
  (bvadd (bvmul #x80000000 ((_ zero_extend 31) drdoom_leaf_64646))
         ((_ zero_extend 1) drdoom_leaf_97442))))
(define-fun drdoom_leaf_82600 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_26912
     drdoom_leaf_4911))
(define-fun drdoom_leaf_31126 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_139956
     drdoom_leaf_82600))
(define-fun drdoom_leaf_49989 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_19195
     drdoom_leaf_31126))
(define-fun drdoom_leaf_139366 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_51359
     drdoom_leaf_49989))
(define-fun drdoom_leaf_17857 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_92582
     drdoom_leaf_139366))
(define-fun drdoom_leaf_139984 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_4913
     drdoom_leaf_17857))
(define-fun drdoom_leaf_48536 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_132521
     drdoom_leaf_139984))
(define-fun drdoom_leaf_139412 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_65845
     drdoom_leaf_48536))
(define-fun drdoom_leaf_83223 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_123971
     drdoom_leaf_139412))
(define-fun drdoom_leaf_14739 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_87987
     drdoom_leaf_83223))
(define-fun drdoom_leaf_153646 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_14174
     drdoom_leaf_96561))
(define-fun drdoom_leaf_14870 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_4961
     drdoom_leaf_153646))
(define-fun drdoom_leaf_50040 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_72233 #x0000000000000004)))
(define-fun drdoom_leaf_80839 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #xff
     drdoom_leaf_50040))
(define-fun drdoom_leaf_15620 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     #x7f
     drdoom_leaf_80839))
(define-fun drdoom_leaf_15663 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_65845
     drdoom_leaf_6459))
(define-fun drdoom_leaf_34929 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_83040
     drdoom_leaf_75794))
(define-fun drdoom_leaf_155246 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_135015
     drdoom_leaf_34929))
(define-fun drdoom_leaf_80783 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_29489
     drdoom_leaf_155246))
(define-fun drdoom_leaf_19066 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_80783))
(define-fun drdoom_leaf_15766 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_152875
     drdoom_leaf_19066))
(define-fun drdoom_leaf_16835 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_30666
     drdoom_leaf_4076))
(define-fun drdoom_leaf_70636 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
     drdoom_leaf_83040
     drdoom_leaf_151405))
(define-fun drdoom_leaf_55967 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_135015
     drdoom_leaf_70636))
(define-fun drdoom_leaf_122139 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_29489
     drdoom_leaf_55967))
(define-fun drdoom_leaf_80169 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_122139))
(define-fun drdoom_leaf_114765 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_152875
     drdoom_leaf_80169))
(define-fun drdoom_leaf_136628 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_35745
     drdoom_leaf_114765))
(define-fun drdoom_leaf_17473 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_28190
     drdoom_leaf_136628))
(define-fun drdoom_leaf_116033 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a)))
     #x00
     drdoom_leaf_75794))
(define-fun drdoom_leaf_48480 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     #x80
     drdoom_leaf_116033))
(define-fun drdoom_leaf_84062 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_152875
     drdoom_leaf_48480))
(define-fun drdoom_leaf_46964 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_35745
     drdoom_leaf_84062))
(define-fun drdoom_leaf_17662 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_28190
     drdoom_leaf_46964))
(define-fun drdoom_leaf_17754 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027)))
     #xff
     drdoom_leaf_138890))
(define-fun drdoom_leaf_114780 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002a))
     #x00
     drdoom_leaf_8532))
(define-fun drdoom_leaf_75044 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x000000000000002b))
     #x80
     drdoom_leaf_114780))
(define-fun drdoom_leaf_158670 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_19195
     drdoom_leaf_75044))
(define-fun drdoom_leaf_142685 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_51359
     drdoom_leaf_158670))
(define-fun drdoom_leaf_132674 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_92582
     drdoom_leaf_142685))
(define-fun drdoom_leaf_44553 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_4913
     drdoom_leaf_132674))
(define-fun drdoom_leaf_79244 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_132521
     drdoom_leaf_44553))
(define-fun drdoom_leaf_18391 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_65845
     drdoom_leaf_79244))
(define-fun drdoom_leaf_40562 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_89589
     drdoom_leaf_14870))
(define-fun drdoom_leaf_69559 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_40562))
(define-fun drdoom_leaf_18433 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_152875
     drdoom_leaf_69559))
(define-fun drdoom_leaf_102962 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_14174
     drdoom_leaf_93562))
(define-fun drdoom_leaf_33728 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_4961
     drdoom_leaf_102962))
(define-fun drdoom_leaf_115939 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_89589
     drdoom_leaf_33728))
(define-fun drdoom_leaf_18821 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_115939))
(define-fun drdoom_leaf_56539 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_83040
     drdoom_leaf_50040))
(define-fun drdoom_leaf_103845 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_135015
     drdoom_leaf_56539))
(define-fun drdoom_leaf_144465 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_29489
     drdoom_leaf_103845))
(define-fun drdoom_leaf_148379 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_144465))
(define-fun drdoom_leaf_151161 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_152875
     drdoom_leaf_148379))
(define-fun drdoom_leaf_41705 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_35745
     drdoom_leaf_151161))
(define-fun drdoom_leaf_75648 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_28190
     drdoom_leaf_41705))
(define-fun drdoom_leaf_20152 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_106085
     drdoom_leaf_75648))
(define-fun drdoom_leaf_57323 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_35745
     drdoom_leaf_14576))
(define-fun drdoom_leaf_138443 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_28190
     drdoom_leaf_57323))
(define-fun drdoom_leaf_57306 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_106085
     drdoom_leaf_138443))
(define-fun drdoom_leaf_43717 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_131610
     drdoom_leaf_57306))
(define-fun drdoom_leaf_20183 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_73907
     drdoom_leaf_43717))
(define-fun drdoom_leaf_139689 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_106085
     drdoom_leaf_4495))
(define-fun drdoom_leaf_20359 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_131610
     drdoom_leaf_139689))
(define-fun drdoom_leaf_26224 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024)))
     #x00
     drdoom_leaf_50040))
(define-fun drdoom_leaf_135621 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     #x80
     drdoom_leaf_26224))
(define-fun drdoom_leaf_48430 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_152875
     drdoom_leaf_135621))
(define-fun drdoom_leaf_20861 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_35745
     drdoom_leaf_48430))
(define-fun drdoom_leaf_138389 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_152875
     drdoom_leaf_15620))
(define-fun drdoom_leaf_114604 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_35745
     drdoom_leaf_138389))
(define-fun drdoom_leaf_125702 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_28190
     drdoom_leaf_114604))
(define-fun drdoom_leaf_137835 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_106085
     drdoom_leaf_125702))
(define-fun drdoom_leaf_21547 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_131610
     drdoom_leaf_137835))
(define-fun drdoom_leaf_115247 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027)))
     #xff
     drdoom_leaf_38216))
(define-fun drdoom_leaf_21618 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     #x7f
     drdoom_leaf_115247))
(define-fun drdoom_leaf_23270 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_76997
     drdoom_leaf_16835))
(define-fun drdoom_leaf_86203 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027)))
     #x00
     drdoom_leaf_138890))
(define-fun drdoom_leaf_149420 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     #x80
     drdoom_leaf_86203))
(define-fun drdoom_leaf_34732 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_152875
     drdoom_leaf_149420))
(define-fun drdoom_leaf_66012 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_35745
     drdoom_leaf_34732))
(define-fun drdoom_leaf_108567 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_28190
     drdoom_leaf_66012))
(define-fun drdoom_leaf_84077 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_106085
     drdoom_leaf_108567))
(define-fun drdoom_leaf_23600 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_131610
     drdoom_leaf_84077))
(define-fun drdoom_leaf_58906 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_152875
     drdoom_leaf_21618))
(define-fun drdoom_leaf_81688 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_35745
     drdoom_leaf_58906))
(define-fun drdoom_leaf_24360 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_28190
     drdoom_leaf_81688))
(define-fun drdoom_leaf_87706 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_35745
     drdoom_leaf_15766))
(define-fun drdoom_leaf_151667 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_28190
     drdoom_leaf_87706))
(define-fun drdoom_leaf_154954 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_106085
     drdoom_leaf_151667))
(define-fun drdoom_leaf_144157 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_131610
     drdoom_leaf_154954))
(define-fun drdoom_leaf_66736 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_73907
     drdoom_leaf_144157))
(define-fun drdoom_leaf_131657 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_30666
     drdoom_leaf_66736))
(define-fun drdoom_leaf_24670 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_76997
     drdoom_leaf_131657))
(define-fun drdoom_leaf_32993 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
     drdoom_leaf_83040
     drdoom_leaf_96561))
(define-fun drdoom_leaf_106358 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_135015
     drdoom_leaf_32993))
(define-fun drdoom_leaf_115645 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_29489
     drdoom_leaf_106358))
(define-fun drdoom_leaf_30048 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_115645))
(define-fun drdoom_leaf_70178 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_152875
     drdoom_leaf_30048))
(define-fun drdoom_leaf_78007 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_35745
     drdoom_leaf_70178))
(define-fun drdoom_leaf_56510 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_28190
     drdoom_leaf_78007))
(define-fun drdoom_leaf_86130 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_106085
     drdoom_leaf_56510))
(define-fun drdoom_leaf_58272 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_131610
     drdoom_leaf_86130))
(define-fun drdoom_leaf_27125 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_73907
     drdoom_leaf_58272))
(define-fun drdoom_leaf_28384 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_28190
     drdoom_leaf_20861))
(define-fun drdoom_leaf_152076 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_83040
     drdoom_leaf_38216))
(define-fun drdoom_leaf_74004 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_135015
     drdoom_leaf_152076))
(define-fun drdoom_leaf_136263 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_29489
     drdoom_leaf_74004))
(define-fun drdoom_leaf_43770 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_136263))
(define-fun drdoom_leaf_74003 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_152875
     drdoom_leaf_43770))
(define-fun drdoom_leaf_34807 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_35745
     drdoom_leaf_74003))
(define-fun drdoom_leaf_49782 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_28190
     drdoom_leaf_34807))
(define-fun drdoom_leaf_57531 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_106085
     drdoom_leaf_49782))
(define-fun drdoom_leaf_28764 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_131610
     drdoom_leaf_57531))
(define-fun drdoom_leaf_125390 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000022))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000023))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000021)))
     #xff
     drdoom_leaf_26030))
(define-fun drdoom_leaf_62445 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     #x7f
     drdoom_leaf_125390))
(define-fun drdoom_leaf_132840 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_152875
     drdoom_leaf_62445))
(define-fun drdoom_leaf_116580 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_35745
     drdoom_leaf_132840))
(define-fun drdoom_leaf_71595 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_28190
     drdoom_leaf_116580))
(define-fun drdoom_leaf_136645 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_106085
     drdoom_leaf_71595))
(define-fun drdoom_leaf_29235 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_131610
     drdoom_leaf_136645))
(define-fun drdoom_leaf_123185 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     drdoom_leaf_29489
     drdoom_leaf_5910))
(define-fun drdoom_leaf_145264 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     (bvadd ((_ zero_extend 1) drdoom_leaf_59596)
            (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_80455)))
     drdoom_leaf_123185))
(define-fun drdoom_leaf_71625 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_152875
     drdoom_leaf_145264))
(define-fun drdoom_leaf_69470 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_35745
     drdoom_leaf_71625))
(define-fun drdoom_leaf_87853 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_28190
     drdoom_leaf_69470))
(define-fun drdoom_leaf_111203 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_106085
     drdoom_leaf_87853))
(define-fun drdoom_leaf_141984 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_131610
     drdoom_leaf_111203))
(define-fun drdoom_leaf_29595 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_73907
     drdoom_leaf_141984))
(define-fun drdoom_leaf_135974 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_14174
     drdoom_leaf_38216))
(define-fun drdoom_leaf_137234 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     drdoom_leaf_4961
     drdoom_leaf_135974))
(define-fun drdoom_leaf_144986 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     drdoom_leaf_89589
     drdoom_leaf_137234))
(define-fun drdoom_leaf_127644 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_144986))
(define-fun drdoom_leaf_94196 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_152875
     drdoom_leaf_127644))
(define-fun drdoom_leaf_29669 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_35745
     drdoom_leaf_94196))
(define-fun drdoom_leaf_123920 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_73907
     drdoom_leaf_28764))
(define-fun drdoom_leaf_29984 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_30666
     drdoom_leaf_123920))
(define-fun drdoom_leaf_47096 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_106085
     drdoom_leaf_24360))
(define-fun drdoom_leaf_69827 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_131610
     drdoom_leaf_47096))
(define-fun drdoom_leaf_113026 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_73907
     drdoom_leaf_69827))
(define-fun drdoom_leaf_31542 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_30666
     drdoom_leaf_113026))
(define-fun drdoom_leaf_39621 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_106085
     drdoom_leaf_28384))
(define-fun drdoom_leaf_31865 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_131610
     drdoom_leaf_39621))
(define-fun drdoom_leaf_32540 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_35745
     drdoom_leaf_18433))
(define-fun drdoom_leaf_53387 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000029))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a)))
     #xff
     drdoom_leaf_75794))
(define-fun drdoom_leaf_135911 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     #x7f
     drdoom_leaf_53387))
(define-fun drdoom_leaf_157693 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_152875
     drdoom_leaf_135911))
(define-fun drdoom_leaf_153378 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_35745
     drdoom_leaf_157693))
(define-fun drdoom_leaf_34232 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_28190
     drdoom_leaf_153378))
(define-fun drdoom_leaf_111276 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_152875
     drdoom_leaf_18821))
(define-fun drdoom_leaf_34422 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_35745
     drdoom_leaf_111276))
(define-fun drdoom_leaf_42453 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     drdoom_leaf_152875
     drdoom_leaf_10183))
(define-fun drdoom_leaf_145516 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002b))
     drdoom_leaf_35745
     drdoom_leaf_42453))
(define-fun drdoom_leaf_60608 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_28190
     drdoom_leaf_145516))
(define-fun drdoom_leaf_129056 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_106085
     drdoom_leaf_60608))
(define-fun drdoom_leaf_150605 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_131610
     drdoom_leaf_129056))
(define-fun drdoom_leaf_35040 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_73907
     drdoom_leaf_150605))
(define-fun drdoom_leaf_36338 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_73907
     drdoom_leaf_20359))
(define-fun drdoom_leaf_43240 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002a))
     #x7f
     drdoom_leaf_17754))
(define-fun drdoom_leaf_36510 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_152875
     drdoom_leaf_43240))
(define-fun drdoom_leaf_40854 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_131610
     drdoom_leaf_2128))
(define-fun drdoom_leaf_38944 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_73907
     drdoom_leaf_40854))
(define-fun drdoom_leaf_36595 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_30666
     drdoom_leaf_38944))
(define-fun drdoom_leaf_36730 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_106085
     drdoom_leaf_17662))
(define-fun drdoom_leaf_146878 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_106085
     drdoom_leaf_34232))
(define-fun drdoom_leaf_144257 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_131610
     drdoom_leaf_146878))
(define-fun drdoom_leaf_125088 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_73907
     drdoom_leaf_144257))
(define-fun drdoom_leaf_127581 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_30666
     drdoom_leaf_125088))
(define-fun drdoom_leaf_40643 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_76997
     drdoom_leaf_127581))
(define-fun drdoom_leaf_156762 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_28190
     drdoom_leaf_29669))
(define-fun drdoom_leaf_87121 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_106085
     drdoom_leaf_156762))
(define-fun drdoom_leaf_141595 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_131610
     drdoom_leaf_87121))
(define-fun drdoom_leaf_41326 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_73907
     drdoom_leaf_141595))
(define-fun drdoom_leaf_86759 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_28190
     drdoom_leaf_34422))
(define-fun drdoom_leaf_104493 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_106085
     drdoom_leaf_86759))
(define-fun drdoom_leaf_120702 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_131610
     drdoom_leaf_104493))
(define-fun drdoom_leaf_92610 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_73907
     drdoom_leaf_120702))
(define-fun drdoom_leaf_43568 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_30666
     drdoom_leaf_92610))
(define-fun drdoom_leaf_43630 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_30666
     drdoom_leaf_29595))
(define-fun drdoom_leaf_147063 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000024))
     drdoom_leaf_14174
     drdoom_leaf_50040))
(define-fun drdoom_leaf_105189 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025))
     drdoom_leaf_4961
     drdoom_leaf_147063))
(define-fun drdoom_leaf_110870 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
     drdoom_leaf_89589
     drdoom_leaf_105189))
(define-fun drdoom_leaf_89662 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
     (bvadd (bvmul #x80 ((_ zero_extend 7) drdoom_leaf_64646))
            ((_ zero_extend 1) drdoom_leaf_89224))
     drdoom_leaf_110870))
(define-fun drdoom_leaf_52079 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002c))
     drdoom_leaf_152875
     drdoom_leaf_89662))
(define-fun drdoom_leaf_99395 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_35745
     drdoom_leaf_52079))
(define-fun drdoom_leaf_146097 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_28190
     drdoom_leaf_99395))
(define-fun drdoom_leaf_120077 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_106085
     drdoom_leaf_146097))
(define-fun drdoom_leaf_157631 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_131610
     drdoom_leaf_120077))
(define-fun drdoom_leaf_43928 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_73907
     drdoom_leaf_157631))
(define-fun drdoom_leaf_44409 () (_ BitVec 8) (ite (and (= drdoom_leaf_23130 #b11111111111)
          (not (= drdoom_leaf_16188 #x0000000000000)))
     #x01
     #x00))
(define-fun drdoom_leaf_44426 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_131610
     drdoom_leaf_36730))
(define-fun drdoom_leaf_45029 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_123971
     drdoom_leaf_15663))
(define-fun drdoom_leaf_155038 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_73907
     drdoom_leaf_29235))
(define-fun drdoom_leaf_45315 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_30666
     drdoom_leaf_155038))
(define-fun drdoom_leaf_45487 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_76997
     drdoom_leaf_43630))
(define-fun drdoom_leaf_45673 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_73907
     drdoom_leaf_21547))
(define-fun drdoom_leaf_45707 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_73907
     drdoom_leaf_44426))
(define-fun drdoom_leaf_116735 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_73907
     drdoom_leaf_31865))
(define-fun drdoom_leaf_129780 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_30666
     drdoom_leaf_116735))
(define-fun drdoom_leaf_45860 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_76997
     drdoom_leaf_129780))
(define-fun drdoom_leaf_98214 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_30666
     drdoom_leaf_36338))
(define-fun drdoom_leaf_45949 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_76997
     drdoom_leaf_98214))
(define-fun drdoom_leaf_46113 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_30666
     drdoom_leaf_45673))
(define-fun drdoom_leaf_63500 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_132521
     drdoom_leaf_2654))
(define-fun drdoom_leaf_95457 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_65845
     drdoom_leaf_63500))
(define-fun drdoom_leaf_91940 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_123971
     drdoom_leaf_95457))
(define-fun drdoom_leaf_49898 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_87987
     drdoom_leaf_91940))
(define-fun drdoom_leaf_89173 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_30666
     drdoom_leaf_35040))
(define-fun drdoom_leaf_51532 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_76997
     drdoom_leaf_89173))
(define-fun drdoom_leaf_139300 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_35745
     drdoom_leaf_36510))
(define-fun drdoom_leaf_158198 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_28190
     drdoom_leaf_139300))
(define-fun drdoom_leaf_52958 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_106085
     drdoom_leaf_158198))
(define-fun drdoom_leaf_69071 () (_ BitVec 8) (ite (fp.lt (fp #b1 #b10000011110 #x0000000000000)
            ((_ to_fp 11 53) drdoom_leaf_129912))
     #x01
     #x00))
(define-fun drdoom_leaf_53157 () (_ BitVec 8) (bvor drdoom_leaf_69071 drdoom_leaf_44409))
(define-fun drdoom_leaf_53365 () (_ BitVec 8) (ite (fp.lt ((_ to_fp 11 53) drdoom_leaf_129912)
            (fp #b0 #b10000011101 #xfffffffc00000))
     #x01
     #x00))
(define-fun drdoom_leaf_132606 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_30666
     drdoom_leaf_27125))
(define-fun drdoom_leaf_54865 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_76997
     drdoom_leaf_132606))
(define-fun drdoom_leaf_55383 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_55464 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_87987
     drdoom_leaf_45029))
(define-fun drdoom_leaf_107439 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_30666
     drdoom_leaf_20183))
(define-fun drdoom_leaf_56025 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_76997
     drdoom_leaf_107439))
(define-fun drdoom_leaf_57624 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_73907
     drdoom_leaf_23600))
(define-fun drdoom_leaf_58042 () (_ BitVec 64) (bvand drdoom_leaf_2067 #x0000000000000007))
(define-fun drdoom_leaf_59621 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_131610
     drdoom_leaf_20152))
(define-fun drdoom_leaf_151607 () (_ BitVec 8) (ite (or (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000026))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000027))
         (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000025)))
     #x00
     drdoom_leaf_93562))
(define-fun drdoom_leaf_108967 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000028))
     #x80
     drdoom_leaf_151607))
(define-fun drdoom_leaf_138112 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_152875
     drdoom_leaf_108967))
(define-fun drdoom_leaf_78418 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_35745
     drdoom_leaf_138112))
(define-fun drdoom_leaf_156507 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_28190
     drdoom_leaf_78418))
(define-fun drdoom_leaf_62158 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_106085
     drdoom_leaf_156507))
(define-fun drdoom_leaf_63103 () (_ BitVec 64) (bvand drdoom_leaf_12157 #x000000000000000f))
(define-fun drdoom_leaf_82761 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_30666
     drdoom_leaf_41326))
(define-fun drdoom_leaf_63588 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_76997
     drdoom_leaf_82761))
(define-fun drdoom_leaf_80670 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_131610
     drdoom_leaf_62158))
(define-fun drdoom_leaf_63761 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_73907
     drdoom_leaf_80670))
(define-fun drdoom_leaf_84429 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_106085
     drdoom_leaf_13832))
(define-fun drdoom_leaf_81316 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_131610
     drdoom_leaf_84429))
(define-fun drdoom_leaf_103567 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_73907
     drdoom_leaf_81316))
(define-fun drdoom_leaf_65703 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_30666
     drdoom_leaf_103567))
(define-fun drdoom_leaf_67032 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_76997
     drdoom_leaf_36595))
(define-fun drdoom_leaf_70265 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_153919 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_106085
     drdoom_leaf_17473))
(define-fun drdoom_leaf_108900 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_131610
     drdoom_leaf_153919))
(define-fun drdoom_leaf_103821 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_73907
     drdoom_leaf_108900))
(define-fun drdoom_leaf_70927 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_30666
     drdoom_leaf_103821))
(define-fun drdoom_leaf_155248 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_106085
     drdoom_leaf_11541))
(define-fun drdoom_leaf_118411 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_131610
     drdoom_leaf_155248))
(define-fun drdoom_leaf_124662 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_73907
     drdoom_leaf_118411))
(define-fun drdoom_leaf_87384 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_30666
     drdoom_leaf_124662))
(define-fun drdoom_leaf_73017 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_76997
     drdoom_leaf_87384))
(define-fun drdoom_leaf_73221 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002d))
     drdoom_leaf_28190
     drdoom_leaf_32540))
(define-fun drdoom_leaf_75453 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_30666
     drdoom_leaf_43928))
(define-fun drdoom_leaf_73946 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_76997
     drdoom_leaf_75453))
(define-fun drdoom_leaf_76658 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_134794 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_131610
     drdoom_leaf_52958))
(define-fun drdoom_leaf_143583 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_73907
     drdoom_leaf_134794))
(define-fun drdoom_leaf_136174 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_30666
     drdoom_leaf_143583))
(define-fun drdoom_leaf_77992 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_76997
     drdoom_leaf_136174))
(define-fun drdoom_leaf_115456 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_30666
     drdoom_leaf_45707))
(define-fun drdoom_leaf_78755 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_76997
     drdoom_leaf_115456))
(define-fun drdoom_leaf_87500 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_76997
     drdoom_leaf_43568))
(define-fun drdoom_leaf_91800 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_73907
     drdoom_leaf_59621))
(define-fun drdoom_leaf_93141 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_30666
     drdoom_leaf_91800))
(define-fun drdoom_leaf_108804 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002e))
     drdoom_leaf_106085
     drdoom_leaf_73221))
(define-fun drdoom_leaf_120380 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x000000000000002f))
     drdoom_leaf_131610
     drdoom_leaf_108804))
(define-fun drdoom_leaf_121953 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_73907
     drdoom_leaf_120380))
(define-fun drdoom_leaf_93349 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_30666
     drdoom_leaf_121953))
(define-fun drdoom_leaf_96802 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_100712 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_30666
     drdoom_leaf_63761))
(define-fun drdoom_leaf_100750 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_102628 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_76997
     drdoom_leaf_100712))
(define-fun drdoom_leaf_105725 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000031))
     drdoom_leaf_76997
     drdoom_leaf_70927))
(define-fun drdoom_leaf_107011 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_76997
     drdoom_leaf_46113))
(define-fun drdoom_leaf_108772 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_76997
     drdoom_leaf_93349))
(define-fun drdoom_leaf_110167 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_123971
     drdoom_leaf_18391))
(define-fun drdoom_leaf_110439 () (_ BitVec 8) (ite (= drdoom_leaf_70083 (bvadd drdoom_leaf_38653 #x0000000000000037))
     drdoom_leaf_87987
     drdoom_leaf_110167))
(define-fun drdoom_leaf_111157 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000033))
     drdoom_leaf_76997
     drdoom_leaf_93141))
(define-fun drdoom_leaf_116202 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000032))
     drdoom_leaf_76997
     drdoom_leaf_10753))
(define-fun drdoom_leaf_120414 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_76997
     drdoom_leaf_3902))
(define-fun drdoom_leaf_120635 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_76997
     drdoom_leaf_31542))
(define-fun drdoom_leaf_133087 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_30666
     drdoom_leaf_57624))
(define-fun drdoom_leaf_127792 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000036))
     drdoom_leaf_76997
     drdoom_leaf_133087))
(define-fun drdoom_leaf_132545 () (_ BitVec 8) (bvor drdoom_leaf_53365 drdoom_leaf_44409))
(define-fun drdoom_leaf_138088 () (_ BitVec 64) (bvand drdoom_leaf_72233 #x000000000000000f))
(define-fun drdoom_leaf_139093 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000035))
     drdoom_leaf_76997
     drdoom_leaf_29984))
(define-fun drdoom_leaf_140923 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000030))
     drdoom_leaf_76997
     drdoom_leaf_45315))
(define-fun drdoom_leaf_145684 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_145716 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_155110 () (_ BitVec 8) (ite (= drdoom_leaf_72233 (bvadd drdoom_leaf_38653 #x0000000000000034))
     drdoom_leaf_76997
     drdoom_leaf_65703))
; instance: mask of leaf 8762
(assert (let ((leaf_0 drdoom_leaf_150616) (leaf_1 drdoom_leaf_109885) (leaf_2 drdoom_leaf_45992) (leaf_3 drdoom_leaf_128188) (leaf_4 drdoom_leaf_130008) (leaf_5 drdoom_leaf_27961) (leaf_6 drdoom_leaf_158869)) (let ((a!1 (bvule #b110010 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b101011)))
      (a!3 (bvule #b10011 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b11011))))
(let ((a!2 (not (or (not (= leaf_6
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (not (or (not (= leaf_3
                            #b00000000000000000000000000000000000000000000000000000000000))
                    a!3))))
(let ((a!5 (= (bvand (ite (or a!2 a!4) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!5))))))))
; instance: mask of leaf 44409
(assert (let ((leaf_0 drdoom_leaf_16188) (leaf_1 drdoom_leaf_23130)) (let ((a!1 (ite (and (= leaf_1 #b11111111111) (not (= leaf_0 #x0000000000000)))
                #x01
                #x00)))
  (= (bvand a!1 #xfe) #x00))))
; instance: mask of leaf 44670
(assert (let ((leaf_0 drdoom_leaf_48177) (leaf_1 drdoom_leaf_109885) (leaf_2 drdoom_leaf_45992) (leaf_3 drdoom_leaf_157777) (leaf_4 drdoom_leaf_130008) (leaf_5 drdoom_leaf_27961) (leaf_6 drdoom_leaf_118215)) (let ((a!1 (bvule #b110110 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b110111)))
      (a!3 (bvule #b10111 (bvadd (bvadd leaf_2 (bvneg leaf_1)) #b00111))))
(let ((a!2 (not (or (not (= leaf_6
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (not (or (not (= leaf_3
                            #b00000000000000000000000000000000000000000000000000000000000))
                    a!3))))
(let ((a!5 (= (bvand (ite (or a!2 a!4) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!5))))))))
; instance: mask of leaf 48177
(assert (let ((leaf_0 drdoom_leaf_7204) (leaf_1 drdoom_leaf_53895) (leaf_2 drdoom_leaf_47309) (leaf_3 drdoom_leaf_123680)) (let ((a!1 (not (or (and (= leaf_3
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_2 #b111111111111111001000))
                    (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (bvule #b1000000000011100010111 leaf_0))))
      (a!2 (not (or (bvule #b1000000101101110110101 leaf_0)
                    (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (and (= leaf_1 #b000000000000000000000000000000000000000000)
                         (bvule leaf_0 #b1000000001011100011000))))))
  (= (bvand (ite (or a!1 a!2) #x0000 #x0000) #xffff) #x0000))))
; instance: mask of leaf 53157
(assert (let ((leaf_0 drdoom_leaf_44409) (leaf_1 drdoom_leaf_69071)) (let ((a!1 (not (= (bvand (bvor leaf_1 leaf_0) #xfe) #x00))))
  (not (and (= (bvand leaf_0 #xfe) #x00) (= (bvand leaf_1 #xfe) #x00) a!1)))))
; instance: mask of leaf 53365
(assert (let ((leaf_0 drdoom_leaf_129912)) (let ((a!1 (bvand (ite (fp.lt ((_ to_fp 11 53) leaf_0)
                              (fp #b0 #b10000011101 #xfffffffc00000))
                       #x01
                       #x00)
                  #xfe)))
  (= a!1 #x00))))
; instance: mask of leaf 58042
(assert (let ((leaf_0 drdoom_leaf_2067)) (= (bvand (bvand leaf_0 #x0000000000000007) #xfffffffffffffff8)
   #x0000000000000000)))
; instance: mask of leaf 63103
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 69071
(assert (let ((leaf_0 drdoom_leaf_129912)) (let ((a!1 (bvand (ite (fp.lt (fp #b1 #b10000011110 #x0000000000000)
                              ((_ to_fp 11 53) leaf_0))
                       #x01
                       #x00)
                  #xfe)))
  (= a!1 #x00))))
; instance: mask of leaf 103948
(assert (let ((leaf_0 drdoom_leaf_9826) (leaf_1 drdoom_leaf_8515) (leaf_2 drdoom_leaf_16188) (leaf_3 drdoom_leaf_23130)) (let ((a!1 ((_ to_fp 11 53)
             (bvadd (bvmul #x8000000000000000 ((_ zero_extend 63) leaf_1))
                    ((_ zero_extend 1) leaf_0)))))
(let ((a!2 (or (fp.leq (fp #b0 #b10000011110 #x0000000000000) a!1)
               (and (= leaf_3 #b11111111111) (not (= leaf_2 #x0000000000000)))
               (fp.lt a!1 (fp #b1 #b10000011110 #x0000000000000)))))
  (= (bvand (ite a!2 #x01 #x00) #xfe) #x00)))))
; instance: mask of leaf 107456
(assert (= (bvand ((_ extract 31 24) #x7fffffff) #x80) #x00))
; instance: mask of leaf 132545
(assert (let ((leaf_0 drdoom_leaf_44409) (leaf_1 drdoom_leaf_53365)) (let ((a!1 (not (= (bvand (bvor leaf_1 leaf_0) #xfe) #x00))))
  (not (and (= (bvand leaf_0 #xfe) #x00) (= (bvand leaf_1 #xfe) #x00) a!1)))))
; instance: mask of leaf 138088
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 150616
(assert (let ((leaf_0 drdoom_leaf_44670) (leaf_1 drdoom_leaf_7204) (leaf_2 drdoom_leaf_53895) (leaf_3 drdoom_leaf_47309) (leaf_4 drdoom_leaf_123680)) (let ((a!1 (not (or (not (= leaf_2 #b000000000000000000000000000000000000000000))
                    (bvule #b1000000000011100011111 leaf_1)
                    (and (= leaf_4
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_3 #b111111111111111010100)))))
      (a!2 (not (or (not (= leaf_2 #b000000000000000000000000000000000000000000))
                    (and (= leaf_2 #b000000000000000000000000000000000000000000)
                         (bvule leaf_1 #b1000000001011100100100))
                    (bvule #b1000000101101110111101 leaf_1)))))
(let ((a!3 (= (bvand (ite (or a!1 a!2) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!3)))))))
; instance: node 84 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_42237)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111))))
; instance: node 1789 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= (bvmul #b1111111111111111111111111111111
                          ((_ zero_extend 23) leaf_0))
                   (bvneg ((_ zero_extend 23) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 4611 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 5242 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_21344)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111111111111111111111111111))))
; instance: node 7228 (extract)
(assert (let ((leaf_0 drdoom_leaf_140264) (leaf_1 drdoom_leaf_80455)) (let ((a!1 ((_ extract 7 0)
             (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_1))
                    ((_ zero_extend 1) leaf_0)))))
  (= a!1 ((_ extract 7 0) leaf_0)))))
; instance: node 8260 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_792)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111111111111111111111111111))))
; instance: node 9106 (extract)
(assert (= #xff ((_ extract 7 0) #x7fffffff)))
; instance: node 9430 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_6477)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 9861 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 9998 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_2067)) (= (bvadd #xffffffffffcef007 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcef007))))
; instance: node 11317 (distinct)
(assert (let ((leaf_0 drdoom_leaf_78755) (leaf_1 drdoom_leaf_127792) (leaf_2 drdoom_leaf_73017) (leaf_3 drdoom_leaf_102628) (leaf_4 drdoom_leaf_45860) (leaf_5 drdoom_leaf_45949) (leaf_6 drdoom_leaf_1677) (leaf_7 drdoom_leaf_23270)) (let ((a!1 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!3 (bvadd (bvadd (bvadd a!2 ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))))
  (= (distinct a!3 a!3) false))))))
; instance: node 12392 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_27961) (leaf_1 drdoom_leaf_130008)) (= (bvadd #b110111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b110111))))
; instance: node 13669 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002f leaf_0) (bvadd leaf_0 #x000000000000002f))))
; instance: node 13770 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002b leaf_0) (bvadd leaf_0 #x000000000000002b))))
; instance: node 16052 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_59663)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 17719 (distinct)
(assert (let ((leaf_0 drdoom_leaf_96802)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 18034 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000031 leaf_0) (bvadd leaf_0 #x0000000000000031))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_8515) (x1 drdoom_leaf_9826) (y0 ((_ zero_extend 63) drdoom_leaf_8515)) (y1 ((_ zero_extend 1) drdoom_leaf_9826))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x8000000000000000) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 62 0) y1))
            (bvult y1 #x8000000000000000)
            a!1)))))
; instance: node 18443 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_8515)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
; instance: node 18443 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9826)) (= leaf_1 ((_ extract 62 0) ((_ zero_extend 1) leaf_1)))))
; instance: node 18443 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9826)) (bvult ((_ zero_extend 1) leaf_1) #x8000000000000000)))
; instance: node 18443 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_8515) (leaf_1 drdoom_leaf_9826)) (= (bvadd (bvmul ((_ zero_extend 63) leaf_0) #x8000000000000000)
          ((_ zero_extend 1) leaf_1))
   (bvadd (bvmul #x8000000000000000 ((_ zero_extend 63) leaf_0))
          ((_ zero_extend 1) leaf_1)))))
; instance: rule 0 (concat)
(assert (let ((x0 #b0) (x1 drdoom_leaf_112729) (y0 #x0000000000000000) (y1 ((_ zero_extend 1) drdoom_leaf_112729))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x8000000000000000) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 62 0) y1))
            (bvult y1 #x8000000000000000)
            a!1)))))
; instance: node 18447 (concat, rule 0) link 0
(assert (let () (= #b0 ((_ extract 0 0) #x0000000000000000))))
; instance: node 18447 (concat, rule 0) link 1
(assert (let ((leaf_0 drdoom_leaf_112729)) (= leaf_0 ((_ extract 62 0) ((_ zero_extend 1) leaf_0)))))
; instance: node 18447 (concat, rule 0) bound 1
(assert (let ((leaf_0 drdoom_leaf_112729)) (bvult ((_ zero_extend 1) leaf_0) #x8000000000000000)))
; instance: node 18447 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_112729)) (= (bvadd (bvmul #x0000000000000000 #x8000000000000000)
          ((_ zero_extend 1) leaf_0))
   ((_ zero_extend 1) leaf_0))))
; instance: node 18706 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 20150 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000021 leaf_0) (bvadd leaf_0 #x0000000000000021))))
; instance: node 20181 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002a leaf_0) (bvadd leaf_0 #x000000000000002a))))
; instance: node 20269 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_69450)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 25078 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (= (bvnot (bvneg ((_ zero_extend 23) leaf_0)))
              (bvadd ((_ zero_extend 23) leaf_0)
                     #b1111111111111111111111111111111))))
  (not (and (= (bvand leaf_0 #xfe) #x00) (not a!1))))))
; instance: node 27972 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_130008)) (= (bvmul #b111111 leaf_0) (bvneg leaf_0))))
; instance: node 28778 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_72233)) (= (bvsub (bvadd leaf_0 #x0000000000000030) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010037))))
; instance: node 29055 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_17267)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 29157 (distinct)
(assert (let ((leaf_0 drdoom_leaf_100750)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 29248 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_27961) (leaf_1 drdoom_leaf_130008)) (= (bvadd #b101011 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b101011))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000) (x1 drdoom_leaf_64646) (x2 drdoom_leaf_97442) (y0 #x0000000000000000) (y1 ((_ zero_extend 63) drdoom_leaf_64646)) (y2 ((_ zero_extend 33) drdoom_leaf_97442))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #x0000000100000000)
                            (bvmul y1 #x0000000080000000))
                     y2))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 0 0) y1))
            (= x2 ((_ extract 30 0) y2))
            (bvult y1 #x0000000000000002)
            (bvult y2 #x0000000080000000)
            (not a!1))))))
; instance: node 29563 (concat, rule 1) link 0
(assert (let () (= #x00000000 ((_ extract 31 0) #x0000000000000000))))
; instance: node 29563 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_64646)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
; instance: node 29563 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_64646)) (bvult ((_ zero_extend 63) leaf_0) #x0000000000000002)))
; instance: node 29563 (concat, rule 1) link 2
(assert (let ((leaf_1 drdoom_leaf_97442)) (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
; instance: node 29563 (concat, rule 1) bound 2
(assert (let ((leaf_1 drdoom_leaf_97442)) (bvult ((_ zero_extend 33) leaf_1) #x0000000080000000)))
; instance: node 29563 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_64646) (leaf_1 drdoom_leaf_97442)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000000 #x0000000100000000)
                         (bvmul ((_ zero_extend 63) leaf_0) #x0000000080000000))
                  ((_ zero_extend 33) leaf_1))))
  (= a!1
     (bvadd (bvmul #x0000000080000000 ((_ zero_extend 63) leaf_0))
            ((_ zero_extend 33) leaf_1))))))
; instance: node 29615 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_2067)) (= (bvadd #xffffffffffceeffb leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffceeffb))))
; instance: node 33340 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000002f)
   (bvadd leaf_0 #x000000000031002f))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_64646) (x1 drdoom_leaf_89224) (y0 ((_ zero_extend 7) drdoom_leaf_64646)) (y1 ((_ zero_extend 1) drdoom_leaf_89224))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x80) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 6 0) y1))
            (bvult y1 #x80)
            a!1)))))
; instance: node 33586 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_64646)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
; instance: node 33586 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_89224)) (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
; instance: node 33586 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_89224)) (bvult ((_ zero_extend 1) leaf_1) #x80)))
; instance: node 33586 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_64646) (leaf_1 drdoom_leaf_89224)) (= (bvadd (bvmul ((_ zero_extend 7) leaf_0) #x80) ((_ zero_extend 1) leaf_1))
   (bvadd (bvmul #x80 ((_ zero_extend 7) leaf_0)) ((_ zero_extend 1) leaf_1)))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_23270) (x1 drdoom_leaf_1677) (x2 drdoom_leaf_45949) (x3 drdoom_leaf_45860) (x4 drdoom_leaf_102628) (x5 drdoom_leaf_73017) (x6 drdoom_leaf_127792) (x7 drdoom_leaf_78755) (y0 ((_ zero_extend 56) drdoom_leaf_23270)) (y1 ((_ zero_extend 56) drdoom_leaf_1677)) (y2 ((_ zero_extend 56) drdoom_leaf_45949)) (y3 ((_ zero_extend 56) drdoom_leaf_45860)) (y4 ((_ zero_extend 56) drdoom_leaf_102628)) (y5 ((_ zero_extend 56) drdoom_leaf_73017)) (y6 ((_ zero_extend 56) drdoom_leaf_127792)) (y7 ((_ zero_extend 56) drdoom_leaf_78755))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 34569 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_23270)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 34569 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_1677)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 34569 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_1677)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_45949)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 34569 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_45949)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_45860)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 34569 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_45860)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_102628)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 34569 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_102628)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_73017)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 34569 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_73017)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_127792)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 34569 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_127792)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_78755)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 34569 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_78755)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 34569 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_23270) (leaf_1 drdoom_leaf_1677) (leaf_2 drdoom_leaf_45949) (leaf_3 drdoom_leaf_45860) (leaf_4 drdoom_leaf_102628) (leaf_5 drdoom_leaf_73017) (leaf_6 drdoom_leaf_127792) (leaf_7 drdoom_leaf_78755)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1))
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd (bvadd a!5 ((_ zero_extend 56) leaf_7))
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7)) a!6))))))
; instance: node 39560 (distinct)
(assert (let ((leaf_0 drdoom_leaf_7204) (leaf_1 drdoom_leaf_53895) (leaf_2 drdoom_leaf_47309) (leaf_3 drdoom_leaf_123680) (leaf_4 drdoom_leaf_109885) (leaf_5 drdoom_leaf_45992) (leaf_6 drdoom_leaf_157777) (leaf_7 drdoom_leaf_130008) (leaf_8 drdoom_leaf_27961) (leaf_9 drdoom_leaf_118215) (leaf_10 drdoom_leaf_128188) (leaf_11 drdoom_leaf_158869)) (let ((a!1 (bvule #b110010 (bvadd (bvadd leaf_8 (bvneg leaf_7)) #b101011)))
      (a!3 (bvule #b10011 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b11011)))
      (a!5 (not (or (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (bvule #b1000000000011100011111 leaf_0)
                    (and (= leaf_3
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_2 #b111111111111111010100)))))
      (a!6 (not (or (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (and (= leaf_1 #b000000000000000000000000000000000000000000)
                         (bvule leaf_0 #b1000000001011100100100))
                    (bvule #b1000000101101110111101 leaf_0))))
      (a!7 (bvule #b110110 (bvadd (bvadd leaf_8 (bvneg leaf_7)) #b110111)))
      (a!9 (bvule #b10111 (bvadd (bvadd leaf_5 (bvneg leaf_4)) #b00111)))
      (a!11 (not (or (and (= leaf_3
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_2 #b111111111111111001000))
                     (not (= leaf_1
                             #b000000000000000000000000000000000000000000))
                     (bvule #b1000000000011100010111 leaf_0))))
      (a!12 (not (or (bvule #b1000000101101110110101 leaf_0)
                     (not (= leaf_1
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_1
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_0 #b1000000001011100011000))))))
(let ((a!2 (not (or (not (= leaf_11
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!1)))
      (a!4 (not (or (not (= leaf_10
                            #b00000000000000000000000000000000000000000000000000000000000))
                    a!3)))
      (a!8 (not (or (not (= leaf_9
                            #b0000000000000000000000000000000000000000000000000000000000))
                    a!7)))
      (a!10 (not (or (not (= leaf_6
                             #b00000000000000000000000000000000000000000000000000000000000))
                     a!9))))
(let ((a!13 (or (or a!2 a!4) (or a!5 a!6) (or a!8 a!10) (or a!11 a!12))))
  (= (distinct a!13 a!13) false))))))
; instance: node 39653 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002c leaf_0) (bvadd leaf_0 #x000000000000002c))))
; instance: node 40411 (distinct)
(assert (let ((leaf_0 drdoom_leaf_8762)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 41686 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000026 leaf_0) (bvadd leaf_0 #x0000000000000026))))
; instance: rule 4 (concat)
(assert (let ((x0 #x000000) (x1 drdoom_leaf_103948) (y0 #x00000000) (y1 ((_ zero_extend 24) drdoom_leaf_103948))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x00000100) y1)))))
  (not (and (= x0 ((_ extract 23 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #x00000100)
            a!1)))))
; instance: node 43773 (concat, rule 4) link 0
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #x000000 ((_ extract 23 0) #x00000000))))))
  (not a!1))))
; instance: node 43773 (concat, rule 4) link 1
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 24) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 43773 (concat, rule 4) bound 1
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 24) leaf_0) #x00000100)))))
  (not a!1))))
; instance: node 43773 (concat, rule 4) recombine
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= (bvadd (bvmul #x00000000 #x00000100)
                          ((_ zero_extend 24) leaf_0))
                   ((_ zero_extend 24) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 45366 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_45992) (leaf_1 drdoom_leaf_109885)) (= (bvadd #b11011 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b11011))))
; instance: node 48391 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: rule 5 (concat)
(assert (let ((x0 drdoom_leaf_23130) (x1 #b1) (x2 drdoom_leaf_126479) (y0 ((_ zero_extend 52) drdoom_leaf_23130)) (y1 #b000000000000000000000000000000000000000000000000000000000000001) (y2 ((_ zero_extend 12) drdoom_leaf_126479))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0
                                   #b000000000010000000000000000000000000000000000000000000000000000)
                            (bvmul y1
                                   #b000000000001000000000000000000000000000000000000000000000000000))
                     y2))))
  (not (and (= x0 ((_ extract 10 0) y0))
            (= x1 ((_ extract 0 0) y1))
            (= x2 ((_ extract 50 0) y2))
            (bvult y1
                   #b000000000000000000000000000000000000000000000000000000000000010)
            (bvult y2
                   #b000000000001000000000000000000000000000000000000000000000000000)
            (not a!1))))))
; instance: node 52045 (concat, rule 5) link 0
(assert (let ((leaf_0 drdoom_leaf_23130)) (= leaf_0 ((_ extract 10 0) ((_ zero_extend 52) leaf_0)))))
; instance: node 52045 (concat, rule 5) link 1
(assert (let () (= #b1
   ((_ extract 0 0)
     #b000000000000000000000000000000000000000000000000000000000000001))))
; instance: node 52045 (concat, rule 5) bound 1
(assert (let () (bvult #b000000000000000000000000000000000000000000000000000000000000001
       #b000000000000000000000000000000000000000000000000000000000000010)))
; instance: node 52045 (concat, rule 5) link 2
(assert (let ((leaf_1 drdoom_leaf_126479)) (= leaf_1 ((_ extract 50 0) ((_ zero_extend 12) leaf_1)))))
; instance: node 52045 (concat, rule 5) bound 2
(assert (let ((leaf_1 drdoom_leaf_126479)) (bvult ((_ zero_extend 12) leaf_1)
       #b000000000001000000000000000000000000000000000000000000000000000)))
; instance: node 52045 (concat, rule 5) recombine
(assert (let ((leaf_0 drdoom_leaf_23130) (leaf_1 drdoom_leaf_126479)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 52) leaf_0)
                                #b000000000010000000000000000000000000000000000000000000000000000)
                         (bvmul #b000000000000000000000000000000000000000000000000000000000000001
                                #b000000000001000000000000000000000000000000000000000000000000000))
                  ((_ zero_extend 12) leaf_1)))
      (a!2 (bvadd (bvadd (bvmul #b000000000010000000000000000000000000000000000000000000000000000
                                ((_ zero_extend 52) leaf_0))
                         ((_ zero_extend 12) leaf_1))
                  #b000000000001000000000000000000000000000000000000000000000000000)))
  (= a!1 a!2))))
; instance: rule 6 (concat)
(assert (let ((x0 drdoom_leaf_64646) (x1 drdoom_leaf_97442) (y0 ((_ zero_extend 31) drdoom_leaf_64646)) (y1 ((_ zero_extend 1) drdoom_leaf_97442))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x80000000) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 30 0) y1))
            (bvult y1 #x80000000)
            a!1)))))
; instance: node 53184 (concat, rule 6) link 0
(assert (let ((leaf_0 drdoom_leaf_64646)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
; instance: node 53184 (concat, rule 6) link 1
(assert (let ((leaf_1 drdoom_leaf_97442)) (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
; instance: node 53184 (concat, rule 6) bound 1
(assert (let ((leaf_1 drdoom_leaf_97442)) (bvult ((_ zero_extend 1) leaf_1) #x80000000)))
; instance: node 53184 (concat, rule 6) recombine
(assert (let ((leaf_0 drdoom_leaf_64646) (leaf_1 drdoom_leaf_97442)) (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) #x80000000)
          ((_ zero_extend 1) leaf_1))
   (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_0))
          ((_ zero_extend 1) leaf_1)))))
; instance: node 53891 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_12157)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 54852 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_45992) (leaf_1 drdoom_leaf_109885)) (= (bvadd #b00111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #b00111))))
; instance: node 55478 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_12157)) (= (bvadd #xffffffffffcf002b leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcf002b))))
; instance: node 56184 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_140684)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111))))
; instance: node 56596 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002d leaf_0) (bvadd leaf_0 #x000000000000002d))))
; instance: node 57244 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000032 leaf_0) (bvadd leaf_0 #x0000000000000032))))
; instance: node 57822 (distinct)
(assert (let ((leaf_0 drdoom_leaf_40643) (leaf_1 drdoom_leaf_77992) (leaf_2 drdoom_leaf_120635) (leaf_3 drdoom_leaf_6263) (leaf_4 drdoom_leaf_107011) (leaf_5 drdoom_leaf_116202) (leaf_6 drdoom_leaf_51532) (leaf_7 drdoom_leaf_140923)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3))
                         ((_ zero_extend 56) leaf_0))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 59113 (distinct)
(assert (= (distinct #x000000007fffffff #x000000007fffffff) false))
; instance: node 59578 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000023 leaf_0) (bvadd leaf_0 #x0000000000000023))))
; instance: node 60124 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x000000000000002e leaf_0) (bvadd leaf_0 #x000000000000002e))))
; instance: node 62334 (distinct)
(assert (let ((leaf_0 drdoom_leaf_55383)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_120414) (x1 drdoom_leaf_67032) (x2 drdoom_leaf_108772) (x3 drdoom_leaf_73946) (x4 drdoom_leaf_87500) (x5 drdoom_leaf_63588) (x6 drdoom_leaf_11720) (x7 drdoom_leaf_8497) (y0 ((_ zero_extend 56) drdoom_leaf_120414)) (y1 ((_ zero_extend 56) drdoom_leaf_67032)) (y2 ((_ zero_extend 56) drdoom_leaf_108772)) (y3 ((_ zero_extend 56) drdoom_leaf_73946)) (y4 ((_ zero_extend 56) drdoom_leaf_87500)) (y5 ((_ zero_extend 56) drdoom_leaf_63588)) (y6 ((_ zero_extend 56) drdoom_leaf_11720)) (y7 ((_ zero_extend 56) drdoom_leaf_8497))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 63458 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_120414)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 63458 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_67032)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 63458 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_67032)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_108772)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 63458 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_108772)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_73946)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 63458 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_73946)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_87500)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 63458 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_87500)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_63588)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 63458 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_63588)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_11720)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 63458 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_11720)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_8497)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 63458 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_8497)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 63458 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_120414) (leaf_1 drdoom_leaf_67032) (leaf_2 drdoom_leaf_108772) (leaf_3 drdoom_leaf_73946) (leaf_4 drdoom_leaf_87500) (leaf_5 drdoom_leaf_63588) (leaf_6 drdoom_leaf_11720) (leaf_7 drdoom_leaf_8497)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))))))
; instance: node 65986 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 66474 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_115403)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 68523 (distinct)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 69818 (distinct)
(assert (let ((leaf_0 drdoom_leaf_145684)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 70558 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_3905)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: rule 7 (extract)
(assert (let ((x0 #x80000000) (y0 #x00000080)) (let ((a!1 (and (= x0 (bvmul y0 #x01000000))
                (not (= ((_ extract 31 24) x0) ((_ extract 7 0) y0))))))
  (not a!1))))
; instance: node 76731 (extract, rule 7) link 0
(assert (= #x80000000 (bvmul #x00000080 #x01000000)))
; instance: node 76731 (extract, rule 7) recombine
(assert (= #x80 ((_ extract 7 0) #x00000080)))
; instance: node 77812 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_56319)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111111111111111111111111111))))
; instance: node 78726 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000028 leaf_0) (bvadd leaf_0 #x0000000000000028))))
; instance: node 79673 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000024 leaf_0) (bvadd leaf_0 #x0000000000000024))))
; instance: node 80453 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000025 leaf_0) (bvadd leaf_0 #x0000000000000025))))
; instance: node 80786 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_2067)) (= (bvadd (bvadd leaf_0 #x0000000000311030) #x0000000000000010)
   (bvadd leaf_0 #x0000000000311040))))
; instance: node 81312 (distinct)
(assert (let ((leaf_0 drdoom_leaf_145716)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 81512 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x0000000000010003) (bvadd leaf_0 #xfffffffffffefffd))))
; instance: node 83232 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_61356)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: rule 6 (concat)
(assert (let ((x0 drdoom_leaf_80455) (x1 drdoom_leaf_140264) (y0 ((_ zero_extend 31) drdoom_leaf_80455)) (y1 ((_ zero_extend 1) drdoom_leaf_140264))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x80000000) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 30 0) y1))
            (bvult y1 #x80000000)
            a!1)))))
; instance: node 85609 (concat, rule 6) link 0
(assert (let ((leaf_0 drdoom_leaf_80455)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 31) leaf_0)))))
; instance: node 85609 (concat, rule 6) link 1
(assert (let ((leaf_1 drdoom_leaf_140264)) (= leaf_1 ((_ extract 30 0) ((_ zero_extend 1) leaf_1)))))
; instance: node 85609 (concat, rule 6) bound 1
(assert (let ((leaf_1 drdoom_leaf_140264)) (bvult ((_ zero_extend 1) leaf_1) #x80000000)))
; instance: node 85609 (concat, rule 6) recombine
(assert (let ((leaf_0 drdoom_leaf_80455) (leaf_1 drdoom_leaf_140264)) (= (bvadd (bvmul ((_ zero_extend 31) leaf_0) #x80000000)
          ((_ zero_extend 1) leaf_1))
   (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_0))
          ((_ zero_extend 1) leaf_1)))))
; instance: node 87594 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 87829 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000030 leaf_0) (bvadd leaf_0 #x0000000000000030))))
; instance: rule 1 (concat)
(assert (let ((x0 #x00000000) (x1 drdoom_leaf_80455) (x2 drdoom_leaf_140264) (y0 #x0000000000000000) (y1 ((_ zero_extend 63) drdoom_leaf_80455)) (y2 ((_ zero_extend 33) drdoom_leaf_140264))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #x0000000100000000)
                            (bvmul y1 #x0000000080000000))
                     y2))))
  (not (and (= x0 ((_ extract 31 0) y0))
            (= x1 ((_ extract 0 0) y1))
            (= x2 ((_ extract 30 0) y2))
            (bvult y1 #x0000000000000002)
            (bvult y2 #x0000000080000000)
            (not a!1))))))
; instance: node 88903 (concat, rule 1) link 0
(assert (let () (= #x00000000 ((_ extract 31 0) #x0000000000000000))))
; instance: node 88903 (concat, rule 1) link 1
(assert (let ((leaf_0 drdoom_leaf_80455)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 63) leaf_0)))))
; instance: node 88903 (concat, rule 1) bound 1
(assert (let ((leaf_0 drdoom_leaf_80455)) (bvult ((_ zero_extend 63) leaf_0) #x0000000000000002)))
; instance: node 88903 (concat, rule 1) link 2
(assert (let ((leaf_1 drdoom_leaf_140264)) (= leaf_1 ((_ extract 30 0) ((_ zero_extend 33) leaf_1)))))
; instance: node 88903 (concat, rule 1) bound 2
(assert (let ((leaf_1 drdoom_leaf_140264)) (bvult ((_ zero_extend 33) leaf_1) #x0000000080000000)))
; instance: node 88903 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_80455) (leaf_1 drdoom_leaf_140264)) (let ((a!1 (bvadd (bvadd (bvmul #x0000000000000000 #x0000000100000000)
                         (bvmul ((_ zero_extend 63) leaf_0) #x0000000080000000))
                  ((_ zero_extend 33) leaf_1))))
  (= a!1
     (bvadd (bvmul #x0000000080000000 ((_ zero_extend 63) leaf_0))
            ((_ zero_extend 33) leaf_1))))))
; instance: node 89635 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000029 leaf_0) (bvadd leaf_0 #x0000000000000029))))
; instance: node 89650 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_47706)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 92034 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvsub leaf_0 #x0000000000010007) (bvadd leaf_0 #xfffffffffffefff9))))
; instance: node 92586 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_2067)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 93175 (distinct)
(assert (let ((leaf_0 drdoom_leaf_110439)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 93656 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_60732)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111))))
; instance: rule 8 (concat)
(assert (let ((x0 #b00000000000000000000000) (x1 drdoom_leaf_103948) (y0 #b0000000000000000000000000000000) (y1 ((_ zero_extend 23) drdoom_leaf_103948))) (let ((a!1 (not (= (concat x0 x1)
                   (bvadd (bvmul y0 #b0000000000000000000000100000000) y1)))))
  (not (and (= x0 ((_ extract 22 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (bvult y1 #b0000000000000000000000100000000)
            a!1)))))
; instance: node 93760 (concat, rule 8) link 0
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= #b00000000000000000000000
                        ((_ extract 22 0) #b0000000000000000000000000000000))))))
  (not a!1))))
; instance: node 93760 (concat, rule 8) link 1
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= leaf_0 ((_ extract 7 0) ((_ zero_extend 23) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 93760 (concat, rule 8) bound 1
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (bvult ((_ zero_extend 23) leaf_0)
                            #b0000000000000000000000100000000)))))
  (not a!1))))
; instance: node 93760 (concat, rule 8) recombine
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= (bvadd (bvmul #b0000000000000000000000000000000
                                 #b0000000000000000000000100000000)
                          ((_ zero_extend 23) leaf_0))
                   ((_ zero_extend 23) leaf_0)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 95206 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= (bvmul #xffffffff ((_ zero_extend 24) leaf_0))
                   (bvneg ((_ zero_extend 24) leaf_0))))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 97651 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_74235)) (= (bvnot leaf_0) (bvadd leaf_0 #b1))))
; instance: node 97853 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_43075)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_56025) (x1 drdoom_leaf_105725) (x2 drdoom_leaf_54865) (x3 drdoom_leaf_111157) (x4 drdoom_leaf_155110) (x5 drdoom_leaf_139093) (x6 drdoom_leaf_45487) (x7 drdoom_leaf_24670) (y0 ((_ zero_extend 56) drdoom_leaf_56025)) (y1 ((_ zero_extend 56) drdoom_leaf_105725)) (y2 ((_ zero_extend 56) drdoom_leaf_54865)) (y3 ((_ zero_extend 56) drdoom_leaf_111157)) (y4 ((_ zero_extend 56) drdoom_leaf_155110)) (y5 ((_ zero_extend 56) drdoom_leaf_139093)) (y6 ((_ zero_extend 56) drdoom_leaf_45487)) (y7 ((_ zero_extend 56) drdoom_leaf_24670))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 100036 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_56025)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 100036 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_105725)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 100036 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_105725)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_54865)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 100036 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_54865)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_111157)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 100036 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_111157)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_155110)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 100036 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_155110)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_139093)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 100036 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_139093)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_45487)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 100036 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_45487)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_24670)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 100036 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_24670)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 100036 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_56025) (leaf_1 drdoom_leaf_105725) (leaf_2 drdoom_leaf_54865) (leaf_3 drdoom_leaf_111157) (leaf_4 drdoom_leaf_155110) (leaf_5 drdoom_leaf_139093) (leaf_6 drdoom_leaf_45487) (leaf_7 drdoom_leaf_24670)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd ((_ zero_extend 56) leaf_7)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))))))))
; instance: node 101117 (distinct)
(assert (= (distinct #x0000000080000000 #x000000007fffffff) true))
; instance: node 101289 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000035 leaf_0) (bvadd leaf_0 #x0000000000000035))))
; instance: node 102997 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000027 leaf_0) (bvadd leaf_0 #x0000000000000027))))
; instance: node 103499 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000033 leaf_0) (bvadd leaf_0 #x0000000000000033))))
; instance: node 104417 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_55956)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 108895 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_109885)) (= (bvmul #b11111 leaf_0) (bvneg leaf_0))))
; instance: node 110895 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_2067) (leaf_1 drdoom_leaf_12157)) (let ((a!1 (bvadd (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000001030)
                  #xfffffffffffffff3)))
  (= a!1 (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000001023)))))
; instance: node 111299 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 112719 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_125474)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 114474 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000034 leaf_0) (bvadd leaf_0 #x0000000000000034))))
; instance: node 114574 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_125297)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_80455) (x1 drdoom_leaf_59596) (y0 ((_ zero_extend 7) drdoom_leaf_80455)) (y1 ((_ zero_extend 1) drdoom_leaf_59596))) (let ((a!1 (not (= (concat x0 x1) (bvadd (bvmul y0 #x80) y1)))))
  (not (and (= x0 ((_ extract 0 0) y0))
            (= x1 ((_ extract 6 0) y1))
            (bvult y1 #x80)
            a!1)))))
; instance: node 115008 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_80455)) (= leaf_0 ((_ extract 0 0) ((_ zero_extend 7) leaf_0)))))
; instance: node 115008 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_59596)) (= leaf_1 ((_ extract 6 0) ((_ zero_extend 1) leaf_1)))))
; instance: node 115008 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_59596)) (bvult ((_ zero_extend 1) leaf_1) #x80)))
; instance: node 115008 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_80455) (leaf_1 drdoom_leaf_59596)) (= (bvadd (bvmul ((_ zero_extend 7) leaf_0) #x80) ((_ zero_extend 1) leaf_1))
   (bvadd ((_ zero_extend 1) leaf_1) (bvmul #x80 ((_ zero_extend 7) leaf_0))))))
; instance: node 115077 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_15004)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111111111111111111111111111))))
; instance: node 117355 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_2067)) (= (bvadd #x0000000000311030 leaf_0) (bvadd leaf_0 #x0000000000311030))))
; instance: node 119171 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_2067) (leaf_1 drdoom_leaf_12157)) (let ((a!1 (bvadd (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000001030)
                  #xffffffffffffffec)))
  (= a!1 (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000000101c)))))
; instance: node 120087 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_94565)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: rule 3 (concat)
(assert (let ((x0 drdoom_leaf_140923) (x1 drdoom_leaf_51532) (x2 drdoom_leaf_116202) (x3 drdoom_leaf_107011) (x4 drdoom_leaf_6263) (x5 drdoom_leaf_120635) (x6 drdoom_leaf_77992) (x7 drdoom_leaf_40643) (y0 ((_ zero_extend 56) drdoom_leaf_140923)) (y1 ((_ zero_extend 56) drdoom_leaf_51532)) (y2 ((_ zero_extend 56) drdoom_leaf_116202)) (y3 ((_ zero_extend 56) drdoom_leaf_107011)) (y4 ((_ zero_extend 56) drdoom_leaf_6263)) (y5 ((_ zero_extend 56) drdoom_leaf_120635)) (y6 ((_ zero_extend 56) drdoom_leaf_77992)) (y7 ((_ zero_extend 56) drdoom_leaf_40643))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 120563 (concat, rule 3) link 0
(assert (let ((leaf_0 drdoom_leaf_140923)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 120563 (concat, rule 3) link 1
(assert (let ((leaf_1 drdoom_leaf_51532)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 120563 (concat, rule 3) bound 1
(assert (let ((leaf_1 drdoom_leaf_51532)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 2
(assert (let ((leaf_2 drdoom_leaf_116202)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 120563 (concat, rule 3) bound 2
(assert (let ((leaf_2 drdoom_leaf_116202)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 3
(assert (let ((leaf_3 drdoom_leaf_107011)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 120563 (concat, rule 3) bound 3
(assert (let ((leaf_3 drdoom_leaf_107011)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 4
(assert (let ((leaf_4 drdoom_leaf_6263)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 120563 (concat, rule 3) bound 4
(assert (let ((leaf_4 drdoom_leaf_6263)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 5
(assert (let ((leaf_5 drdoom_leaf_120635)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 120563 (concat, rule 3) bound 5
(assert (let ((leaf_5 drdoom_leaf_120635)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 6
(assert (let ((leaf_6 drdoom_leaf_77992)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 120563 (concat, rule 3) bound 6
(assert (let ((leaf_6 drdoom_leaf_77992)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) link 7
(assert (let ((leaf_7 drdoom_leaf_40643)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 120563 (concat, rule 3) bound 7
(assert (let ((leaf_7 drdoom_leaf_40643)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 120563 (concat, rule 3) recombine
(assert (let ((leaf_0 drdoom_leaf_140923) (leaf_1 drdoom_leaf_51532) (leaf_2 drdoom_leaf_116202) (leaf_3 drdoom_leaf_107011) (leaf_4 drdoom_leaf_6263) (leaf_5 drdoom_leaf_120635) (leaf_6 drdoom_leaf_77992) (leaf_7 drdoom_leaf_40643)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
                         (bvmul ((_ zero_extend 56) leaf_1) #x0001000000000000))
                  (bvmul ((_ zero_extend 56) leaf_2) #x0000010000000000)))
      (a!4 (bvadd (bvadd (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4))
                         ((_ zero_extend 56) leaf_7))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_1)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul ((_ zero_extend 56) leaf_3) #x0000000100000000))
                  (bvmul ((_ zero_extend 56) leaf_4) #x0000000001000000)))
      (a!5 (bvadd (bvadd a!4
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_3)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul ((_ zero_extend 56) leaf_5) #x0000000000010000))
                  (bvmul ((_ zero_extend 56) leaf_6) #x0000000000000100)))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_5)))))
  (= (bvadd a!3 ((_ zero_extend 56) leaf_7))
     (bvadd a!6 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_0)))))))))
; instance: node 120653 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000037 leaf_0) (bvadd leaf_0 #x0000000000000037))))
; instance: node 122907 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_4256)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111))))
; instance: node 122971 (distinct)
(assert (let ((leaf_0 drdoom_leaf_130000)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 123337 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 123388 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_2067)) (= (bvadd #x0000000000000000 (bvadd leaf_0 #x0000000000311030))
   (bvadd leaf_0 #x0000000000311030))))
; instance: node 126786 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: rule 9 (extract)
(assert (let ((x0 #x80000000) (y0 #x00008000)) (let ((a!1 (and (= x0 (bvmul y0 #x00010000))
                (not (= ((_ extract 23 16) x0) ((_ extract 7 0) y0))))))
  (not a!1))))
; instance: node 131212 (extract, rule 9) link 0
(assert (= #x80000000 (bvmul #x00008000 #x00010000)))
; instance: node 131212 (extract, rule 9) recombine
(assert (= #x00 ((_ extract 7 0) #x00008000)))
; instance: node 134133 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_12157)) (= (bvadd #xffffffffffcf0037 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcf0037))))
; instance: node 137198 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000022 leaf_0) (bvadd leaf_0 #x0000000000000022))))
; instance: node 138393 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_147310)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 138465 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_8096)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
; instance: node 138657 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_2067) (leaf_1 drdoom_leaf_12157)) (= (bvsub (bvadd leaf_0 #x0000000000311030) (bvadd leaf_1 #x0000000000310000))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000001030))))
; instance: node 139897 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_38653)) (= (bvadd #x0000000000000036 leaf_0) (bvadd leaf_0 #x0000000000000036))))
; instance: node 140691 (distinct)
(assert (let ((leaf_0 drdoom_leaf_76658)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 141184 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_2459)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #b1111111))))
; instance: node 142490 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_38653) (leaf_1 drdoom_leaf_72233)) (= (bvsub (bvadd leaf_0 #x0000000000000028) (bvadd leaf_1 #xfffffffffffefffd))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001002b))))
; instance: node 143602 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_72233)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 146339 (distinct)
(assert (= (distinct #x0000000080000000 #x0000000080000000) false))
; instance: node 150402 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (not (= (bvnot (bvneg leaf_0)) (bvadd leaf_0 #xff)))))
  (not (and (= (bvand leaf_0 #xfe) #x00) a!1)))))
; instance: node 152870 (extract)
(assert (let ((leaf_0 drdoom_leaf_97442) (leaf_1 drdoom_leaf_64646)) (let ((a!1 ((_ extract 7 0)
             (bvadd (bvmul #x80000000 ((_ zero_extend 31) leaf_1))
                    ((_ zero_extend 1) leaf_0)))))
  (= a!1 ((_ extract 7 0) leaf_0)))))
; instance: node 154322 (distinct)
(assert (let ((leaf_0 drdoom_leaf_70265)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 154983 (extract)
(assert (= #x00 ((_ extract 7 0) #x80000000)))
; instance: node 155924 (distinct)
(assert (= (distinct #x000000007fffffff #x0000000080000000) true))
; instance: node 157437 (distinct)
(assert (let ((leaf_0 drdoom_leaf_55464)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 157908 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_103948)) (let ((a!1 (and (= (bvand leaf_0 #xfe) #x00)
                (not (= (bvmul #xff leaf_0) (bvneg leaf_0))))))
  (not a!1))))
; instance: rule 10 (extract)
(assert (let ((x0 #x80000000) (y0 #x00800000)) (let ((a!1 (and (= x0 (bvmul y0 #x00000100))
                (not (= ((_ extract 15 8) x0) ((_ extract 7 0) y0))))))
  (not a!1))))
; instance: node 158844 (extract, rule 10) link 0
(assert (= #x80000000 (bvmul #x00800000 #x00000100)))
; instance: node 158844 (extract, rule 10) recombine
(assert (= #x00 ((_ extract 7 0) #x00800000)))
; instance: node 158915 (bvnot)
(assert (let ((leaf_0 drdoom_leaf_154873)) (= (bvnot leaf_0) (bvadd (bvneg leaf_0) #xff))))
