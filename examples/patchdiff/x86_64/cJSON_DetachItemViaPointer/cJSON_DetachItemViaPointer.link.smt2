; drdoom normalisation link for the certificate of original cJSON_DetachItemViaPointer vs recovered cJSON_DetachItemViaPointer (x86_64)
; 368 instances of the lemmas in <name>.lemmas.smt2: each binds a lemma's variables (let) to
; terms of the query (the define-funs name the normaliser's leaves). With them every assertion of the
; normalised query (<name>.smt2) follows from those of the original (<name>.original.smt2) by congruence
; alone. Not a query: a re-checker takes the lemma bodies from <name>.lemmas.smt2 (each checked unsat
; there), not from here (spike/recheck: link_check).
; sha256 recovered C: e1597d323313b7aaa8fd22ccf97a2ac58150183b1f497c2b343a927499873967
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_RSI () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(declare-fun in_R15 () (_ BitVec 64))
(declare-fun in_R14 () (_ BitVec 64))
(declare-fun in_R13 () (_ BitVec 64))
(declare-fun in_R12 () (_ BitVec 64))
(declare-fun in_RBP () (_ BitVec 64))
(declare-fun in_RBX () (_ BitVec 64))
(define-fun drdoom_leaf_6 () (_ BitVec 64) own0_text_shift)
(define-fun drdoom_leaf_8 () (_ BitVec 64) in_RBX)
(define-fun drdoom_leaf_11 () (_ BitVec 64) in_RSI)
(define-fun drdoom_leaf_12 () (_ BitVec 64) in_RDI)
(define-fun drdoom_leaf_13 () (_ BitVec 64) in_RBP)
(define-fun drdoom_leaf_14 () (_ BitVec 64) in_RSP)
(define-fun drdoom_leaf_19 () (_ BitVec 64) in_R12)
(define-fun drdoom_leaf_20 () (_ BitVec 64) in_R13)
(define-fun drdoom_leaf_21 () (_ BitVec 64) in_R14)
(define-fun drdoom_leaf_22 () (_ BitVec 64) in_R15)
(define-fun drdoom_leaf_29 () (_ BitVec 8) in_DF)
(define-fun drdoom_leaf_48 () (_ BitVec 8) (select mem0 #x0000000000200160))
(define-fun drdoom_leaf_52 () (_ BitVec 8) (select mem0 #x0000000000200161))
(define-fun drdoom_leaf_55 () (_ BitVec 8) (select mem0 #x0000000000200162))
(define-fun drdoom_leaf_58 () (_ BitVec 8) (select mem0 #x0000000000200163))
(define-fun drdoom_leaf_61 () (_ BitVec 8) (select mem0 #x0000000000200164))
(define-fun drdoom_leaf_64 () (_ BitVec 8) (select mem0 #x0000000000200165))
(define-fun drdoom_leaf_67 () (_ BitVec 8) (select mem0 #x0000000000200166))
(define-fun drdoom_leaf_70 () (_ BitVec 8) (select mem0 #x0000000000200167))
(define-fun drdoom_leaf_74 () (_ BitVec 8) (select mem0 #x0000000000200168))
(define-fun drdoom_leaf_77 () (_ BitVec 8) (select mem0 #x0000000000200169))
(define-fun drdoom_leaf_80 () (_ BitVec 8) (select mem0 #x000000000020016a))
(define-fun drdoom_leaf_83 () (_ BitVec 8) (select mem0 #x000000000020016b))
(define-fun drdoom_leaf_86 () (_ BitVec 8) (select mem0 #x000000000020016c))
(define-fun drdoom_leaf_89 () (_ BitVec 8) (select mem0 #x000000000020016d))
(define-fun drdoom_leaf_92 () (_ BitVec 8) (select mem0 #x000000000020016e))
(define-fun drdoom_leaf_95 () (_ BitVec 8) (select mem0 #x000000000020016f))
(define-fun drdoom_leaf_98 () (_ BitVec 8) (select mem0 #x0000000000200170))
(define-fun drdoom_leaf_101 () (_ BitVec 8) (select mem0 #x0000000000200171))
(define-fun drdoom_leaf_104 () (_ BitVec 8) (select mem0 #x0000000000200172))
(define-fun drdoom_leaf_107 () (_ BitVec 8) (select mem0 #x0000000000200173))
(define-fun drdoom_leaf_110 () (_ BitVec 8) (select mem0 #x0000000000200174))
(define-fun drdoom_leaf_113 () (_ BitVec 8) (select mem0 #x0000000000200175))
(define-fun drdoom_leaf_116 () (_ BitVec 8) (select mem0 #x0000000000200176))
(define-fun drdoom_leaf_120 () (_ BitVec 8) (select mem0 #x0000000000200177))
(define-fun drdoom_leaf_124 () (_ BitVec 8) (select mem0 #x0000000000200178))
(define-fun drdoom_leaf_127 () (_ BitVec 8) (select mem0 #x0000000000200179))
(define-fun drdoom_leaf_130 () (_ BitVec 8) (select mem0 #x000000000020017a))
(define-fun drdoom_leaf_134 () (_ BitVec 8) (select mem0 #x000000000020017b))
(define-fun drdoom_leaf_138 () (_ BitVec 8) (select mem0 #x000000000020017c))
(define-fun drdoom_leaf_141 () (_ BitVec 8) (select mem0 #x000000000020017d))
(define-fun drdoom_leaf_144 () (_ BitVec 8) (select mem0 #x000000000020017e))
(define-fun drdoom_leaf_148 () (_ BitVec 8) (select mem0 #x000000000020017f))
(define-fun drdoom_leaf_152 () (_ BitVec 8) (select mem0 #x0000000000200180))
(define-fun drdoom_leaf_155 () (_ BitVec 8) (select mem0 #x0000000000200181))
(define-fun drdoom_leaf_158 () (_ BitVec 8) (select mem0 #x0000000000200182))
(define-fun drdoom_leaf_161 () (_ BitVec 8) (select mem0 #x0000000000200183))
(define-fun drdoom_leaf_164 () (_ BitVec 8) (select mem0 #x0000000000200184))
(define-fun drdoom_leaf_167 () (_ BitVec 8) (select mem0 #x0000000000200185))
(define-fun drdoom_leaf_170 () (_ BitVec 8) (select mem0 #x0000000000200186))
(define-fun drdoom_leaf_174 () (_ BitVec 8) (select mem0 #x0000000000200187))
(define-fun drdoom_leaf_178 () (_ BitVec 8) (select mem0 #x0000000000200188))
(define-fun drdoom_leaf_181 () (_ BitVec 8) (select mem0 #x0000000000200189))
(define-fun drdoom_leaf_184 () (_ BitVec 8) (select mem0 #x000000000020018a))
(define-fun drdoom_leaf_187 () (_ BitVec 8) (select mem0 #x000000000020018b))
(define-fun drdoom_leaf_190 () (_ BitVec 8) (select mem0 #x000000000020018c))
(define-fun drdoom_leaf_193 () (_ BitVec 8) (select mem0 #x000000000020018d))
(define-fun drdoom_leaf_196 () (_ BitVec 8) (select mem0 #x000000000020018e))
(define-fun drdoom_leaf_200 () (_ BitVec 8) (select mem0 #x000000000020018f))
(define-fun drdoom_leaf_204 () (_ BitVec 8) (select mem0 #x0000000000200190))
(define-fun drdoom_leaf_208 () (_ BitVec 8) (select mem0 #x0000000000200191))
(define-fun drdoom_leaf_212 () (_ BitVec 8) (select mem0 #x0000000000200192))
(define-fun drdoom_leaf_216 () (_ BitVec 8) (select mem0 #x0000000000200193))
(define-fun drdoom_leaf_219 () (_ BitVec 8) (select mem0 #x0000000000200194))
(define-fun drdoom_leaf_222 () (_ BitVec 8) (select mem0 #x0000000000200195))
(define-fun drdoom_leaf_225 () (_ BitVec 8) (select mem0 #x0000000000200196))
(define-fun drdoom_leaf_228 () (_ BitVec 8) (select mem0 #x0000000000200197))
(define-fun drdoom_leaf_231 () (_ BitVec 8) (select mem0 #x0000000000200198))
(define-fun drdoom_leaf_235 () (_ BitVec 8) (select mem0 #x0000000000200199))
(define-fun drdoom_leaf_239 () (_ BitVec 8) (select mem0 #x000000000020019a))
(define-fun drdoom_leaf_242 () (_ BitVec 8) (select mem0 #x000000000020019b))
(define-fun drdoom_leaf_245 () (_ BitVec 8) (select mem0 #x000000000020019c))
(define-fun drdoom_leaf_248 () (_ BitVec 8) (select mem0 #x000000000020019d))
(define-fun drdoom_leaf_251 () (_ BitVec 8) (select mem0 #x000000000020019e))
(define-fun drdoom_leaf_254 () (_ BitVec 8) (select mem0 #x000000000020019f))
(define-fun drdoom_leaf_257 () (_ BitVec 8) (select mem0 #x00000000002001a0))
(define-fun drdoom_leaf_261 () (_ BitVec 8) (select mem0 #x00000000002001a1))
(define-fun drdoom_leaf_264 () (_ BitVec 8) (select mem0 #x00000000002001a2))
(define-fun drdoom_leaf_267 () (_ BitVec 8) (select mem0 #x00000000002001a3))
(define-fun drdoom_leaf_270 () (_ BitVec 8) (select mem0 #x00000000002001a4))
(define-fun drdoom_leaf_273 () (_ BitVec 8) (select mem0 #x00000000002001a5))
(define-fun drdoom_leaf_276 () (_ BitVec 8) (select mem0 #x00000000002001a6))
(define-fun drdoom_leaf_279 () (_ BitVec 8) (select mem0 #x00000000002001a7))
(define-fun drdoom_leaf_282 () (_ BitVec 8) (select mem0 #x00000000002001a8))
(define-fun drdoom_leaf_286 () (_ BitVec 8) (select mem0 #x00000000002001a9))
(define-fun drdoom_leaf_289 () (_ BitVec 8) (select mem0 #x00000000002001aa))
(define-fun drdoom_leaf_292 () (_ BitVec 8) (select mem0 #x00000000002001ab))
(define-fun drdoom_leaf_295 () (_ BitVec 8) (select mem0 #x00000000002001ac))
(define-fun drdoom_leaf_298 () (_ BitVec 8) (select mem0 #x00000000002001ad))
(define-fun drdoom_leaf_301 () (_ BitVec 8) (select mem0 #x00000000002001ae))
(define-fun drdoom_leaf_304 () (_ BitVec 8) (select mem0 #x00000000002001af))
(define-fun drdoom_leaf_307 () (_ BitVec 8) (select mem0 #x00000000002001b0))
(define-fun drdoom_leaf_311 () (_ BitVec 8) (select mem0 #x00000000002001b1))
(define-fun drdoom_leaf_314 () (_ BitVec 8) (select mem0 #x00000000002001b2))
(define-fun drdoom_leaf_317 () (_ BitVec 8) (select mem0 #x00000000002001b3))
(define-fun drdoom_leaf_320 () (_ BitVec 8) (select mem0 #x00000000002001b4))
(define-fun drdoom_leaf_323 () (_ BitVec 8) (select mem0 #x00000000002001b5))
(define-fun drdoom_leaf_326 () (_ BitVec 8) (select mem0 #x00000000002001b6))
(define-fun drdoom_leaf_329 () (_ BitVec 8) (select mem0 #x00000000002001b7))
(define-fun drdoom_leaf_332 () (_ BitVec 8) (select mem0 #x00000000002001b8))
(define-fun drdoom_leaf_336 () (_ BitVec 8) (select mem0 #x00000000002001b9))
(define-fun drdoom_leaf_339 () (_ BitVec 8) (select mem0 #x00000000002001ba))
(define-fun drdoom_leaf_342 () (_ BitVec 8) (select mem0 #x00000000002001bb))
(define-fun drdoom_leaf_345 () (_ BitVec 8) (select mem0 #x00000000002001bc))
(define-fun drdoom_leaf_348 () (_ BitVec 8) (select mem0 #x00000000002001bd))
(define-fun drdoom_leaf_351 () (_ BitVec 8) (select mem0 #x00000000002001be))
(define-fun drdoom_leaf_354 () (_ BitVec 8) (select mem0 #x00000000002001bf))
(define-fun drdoom_leaf_357 () (_ BitVec 8) (select mem0 #x00000000002001c0))
(define-fun drdoom_leaf_360 () (_ BitVec 8) (select mem0 #x00000000002001c1))
(define-fun drdoom_leaf_364 () (_ BitVec 8) (select mem0 #x00000000002001c2))
(define-fun drdoom_leaf_367 () (_ BitVec 8) (select mem0 #x00000000002001c3))
(define-fun drdoom_leaf_370 () (_ BitVec 8) (select mem0 #x00000000002001c4))
(define-fun drdoom_leaf_373 () (_ BitVec 8) (select mem0 #x00000000002001c5))
(define-fun drdoom_leaf_376 () (_ BitVec 8) (select mem0 #x00000000002001c6))
(define-fun drdoom_leaf_379 () (_ BitVec 8) (select mem0 #x00000000002001c7))
(define-fun drdoom_leaf_382 () (_ BitVec 8) (select mem0 #x00000000002001c8))
(define-fun drdoom_leaf_386 () (_ BitVec 8) (select mem0 #x00000000002001c9))
(define-fun drdoom_leaf_389 () (_ BitVec 8) (select mem0 #x00000000002001ca))
(define-fun drdoom_leaf_392 () (_ BitVec 8) (select mem0 #x00000000002001cb))
(define-fun drdoom_leaf_395 () (_ BitVec 8) (select mem0 #x00000000002001cc))
(define-fun drdoom_leaf_398 () (_ BitVec 8) (select mem0 #x00000000002001cd))
(define-fun drdoom_leaf_401 () (_ BitVec 8) (select mem0 #x00000000002001ce))
(define-fun drdoom_leaf_404 () (_ BitVec 8) (select mem0 #x00000000002001cf))
(define-fun drdoom_leaf_407 () (_ BitVec 8) (select mem0 #x00000000002001d0))
(define-fun drdoom_leaf_411 () (_ BitVec 8) (select mem0 #x00000000002001d1))
(define-fun drdoom_leaf_415 () (_ BitVec 8) (select mem0 #x00000000002001d2))
(define-fun drdoom_leaf_418 () (_ BitVec 8) (select mem0 #x00000000002001d3))
(define-fun drdoom_leaf_421 () (_ BitVec 8) (select mem0 #x00000000002001d4))
(define-fun drdoom_leaf_424 () (_ BitVec 8) (select mem0 #x00000000002001d5))
(define-fun drdoom_leaf_427 () (_ BitVec 8) (select mem0 #x00000000002001d6))
(define-fun drdoom_leaf_430 () (_ BitVec 8) (select mem0 #x00000000002001d7))
(define-fun drdoom_leaf_433 () (_ BitVec 8) (select mem0 #x00000000002001d8))
(define-fun drdoom_leaf_437 () (_ BitVec 8) (select mem0 #x00000000002001d9))
(define-fun drdoom_leaf_441 () (_ BitVec 8) (select mem0 #x00000000002001da))
(define-fun drdoom_leaf_444 () (_ BitVec 8) (select mem0 #x00000000002001db))
(define-fun drdoom_leaf_447 () (_ BitVec 8) (select mem0 #x00000000002001dc))
(define-fun drdoom_leaf_450 () (_ BitVec 8) (select mem0 #x00000000002001dd))
(define-fun drdoom_leaf_453 () (_ BitVec 8) (select mem0 #x00000000002001de))
(define-fun drdoom_leaf_456 () (_ BitVec 8) (select mem0 #x00000000002001df))
(define-fun drdoom_leaf_459 () (_ BitVec 8) (select mem0 #x00000000002001e0))
(define-fun drdoom_leaf_462 () (_ BitVec 8) (select mem0 #x00000000002001e1))
(define-fun drdoom_leaf_465 () (_ BitVec 8) (select mem0 #x00000000002001e2))
(define-fun drdoom_leaf_468 () (_ BitVec 8) (select mem0 #x00000000002001e3))
(define-fun drdoom_leaf_471 () (_ BitVec 8) (select mem0 #x00000000002001e4))
(define-fun drdoom_leaf_474 () (_ BitVec 8) (select mem0 #x00000000002001e5))
(define-fun drdoom_leaf_477 () (_ BitVec 8) (select mem0 #x00000000002001e6))
(define-fun drdoom_leaf_480 () (_ BitVec 8) (select mem0 #x00000000002001e7))
(define-fun drdoom_leaf_483 () (_ BitVec 8) (select mem0 #x00000000002001e8))
(define-fun drdoom_leaf_486 () (_ BitVec 8) (select mem0 #x00000000002001e9))
(define-fun drdoom_leaf_489 () (_ BitVec 8) (select mem0 #x00000000002001ea))
(define-fun drdoom_leaf_492 () (_ BitVec 8) (select mem0 #x00000000002001eb))
(define-fun drdoom_leaf_495 () (_ BitVec 8) (select mem0 #x00000000002001ec))
(define-fun drdoom_leaf_498 () (_ BitVec 8) (select mem0 #x00000000002001ed))
(define-fun drdoom_leaf_501 () (_ BitVec 8) (select mem0 #x00000000002001ee))
(define-fun drdoom_leaf_504 () (_ BitVec 8) (select mem0 #x00000000002001ef))
(define-fun drdoom_leaf_507 () (_ BitVec 8) (select mem0 #x00000000002001f0))
(define-fun drdoom_leaf_510 () (_ BitVec 8) (select mem0 #x00000000002001f1))
(define-fun drdoom_leaf_513 () (_ BitVec 8) (select mem0 #x00000000002001f2))
(define-fun drdoom_leaf_516 () (_ BitVec 8) (select mem0 #x00000000002001f3))
(define-fun drdoom_leaf_519 () (_ BitVec 8) (select mem0 #x00000000002001f4))
(define-fun drdoom_leaf_522 () (_ BitVec 8) (select mem0 #x00000000002001f5))
(define-fun drdoom_leaf_525 () (_ BitVec 8) (select mem0 #x00000000002001f6))
(define-fun drdoom_leaf_528 () (_ BitVec 8) (select mem0 #x00000000002001f7))
(define-fun drdoom_leaf_531 () (_ BitVec 8) (select mem0 #x00000000002001f8))
(define-fun drdoom_leaf_534 () (_ BitVec 8) (select mem0 #x00000000002001f9))
(define-fun drdoom_leaf_537 () (_ BitVec 8) (select mem0 #x00000000002001fa))
(define-fun drdoom_leaf_540 () (_ BitVec 8) (select mem0 #x00000000002001fb))
(define-fun drdoom_leaf_543 () (_ BitVec 8) (select mem0 #x00000000002001fc))
(define-fun drdoom_leaf_546 () (_ BitVec 8) (select mem0 #x00000000002001fd))
(define-fun drdoom_leaf_549 () (_ BitVec 8) (select mem0 #x00000000002001fe))
(define-fun drdoom_leaf_552 () (_ BitVec 8) (select mem0 #x00000000002001ff))
(define-fun drdoom_leaf_555 () (_ BitVec 8) (select mem0 #x0000000000200200))
(define-fun drdoom_leaf_558 () (_ BitVec 8) (select mem0 #x0000000000200201))
(define-fun drdoom_leaf_561 () (_ BitVec 8) (select mem0 #x0000000000200202))
(define-fun drdoom_leaf_564 () (_ BitVec 8) (select mem0 #x0000000000200203))
(define-fun drdoom_leaf_567 () (_ BitVec 8) (select mem0 #x0000000000200204))
(define-fun drdoom_leaf_570 () (_ BitVec 8) (select mem0 #x0000000000200205))
(define-fun drdoom_leaf_573 () (_ BitVec 8) (select mem0 #x0000000000200206))
(define-fun drdoom_leaf_576 () (_ BitVec 8) (select mem0 #x0000000000200207))
(define-fun drdoom_leaf_579 () (_ BitVec 8) (select mem0 #x0000000000200208))
(define-fun drdoom_leaf_582 () (_ BitVec 8) (select mem0 #x0000000000200209))
(define-fun drdoom_leaf_585 () (_ BitVec 8) (select mem0 #x000000000020020a))
(define-fun drdoom_leaf_588 () (_ BitVec 8) (select mem0 #x000000000020020b))
(define-fun drdoom_leaf_591 () (_ BitVec 8) (select mem0 #x000000000020020c))
(define-fun drdoom_leaf_594 () (_ BitVec 8) (select mem0 #x000000000020020d))
(define-fun drdoom_leaf_597 () (_ BitVec 8) (select mem0 #x000000000020020e))
(define-fun drdoom_leaf_600 () (_ BitVec 8) (select mem0 #x000000000020020f))
(define-fun drdoom_leaf_603 () (_ BitVec 8) (select mem0 #x0000000000200210))
(define-fun drdoom_leaf_606 () (_ BitVec 8) (select mem0 #x0000000000200211))
(define-fun drdoom_leaf_609 () (_ BitVec 8) (select mem0 #x0000000000200212))
(define-fun drdoom_leaf_612 () (_ BitVec 8) (select mem0 #x0000000000200213))
(define-fun drdoom_leaf_615 () (_ BitVec 8) (select mem0 #x0000000000200214))
(define-fun drdoom_leaf_618 () (_ BitVec 8) (select mem0 #x0000000000200215))
(define-fun drdoom_leaf_621 () (_ BitVec 8) (select mem0 #x0000000000200216))
(define-fun drdoom_leaf_624 () (_ BitVec 8) (select mem0 #x0000000000200217))
(define-fun drdoom_leaf_627 () (_ BitVec 8) (select mem0 #x0000000000200218))
(define-fun drdoom_leaf_631 () (_ BitVec 8) (select mem0 #x0000000000200219))
(define-fun drdoom_leaf_634 () (_ BitVec 8) (select mem0 #x000000000020021a))
(define-fun drdoom_leaf_637 () (_ BitVec 8) (select mem0 #x000000000020021b))
(define-fun drdoom_leaf_640 () (_ BitVec 8) (select mem0 #x000000000020021c))
(define-fun drdoom_leaf_643 () (_ BitVec 8) (select mem0 #x000000000020021d))
(define-fun drdoom_leaf_646 () (_ BitVec 8) (select mem0 #x000000000020021e))
(define-fun drdoom_leaf_649 () (_ BitVec 8) (select mem0 #x000000000020021f))
(define-fun drdoom_leaf_652 () (_ BitVec 8) (select mem0 #x0000000000200220))
(define-fun drdoom_leaf_655 () (_ BitVec 8) (select mem0 #x0000000000200221))
(define-fun drdoom_leaf_658 () (_ BitVec 8) (select mem0 #x0000000000200222))
(define-fun drdoom_leaf_661 () (_ BitVec 8) (select mem0 #x0000000000200223))
(define-fun drdoom_leaf_664 () (_ BitVec 8) (select mem0 #x0000000000200224))
(define-fun drdoom_leaf_667 () (_ BitVec 8) (select mem0 #x0000000000200225))
(define-fun drdoom_leaf_670 () (_ BitVec 8) (select mem0 #x0000000000200226))
(define-fun drdoom_leaf_673 () (_ BitVec 8) (select mem0 #x0000000000200227))
(define-fun drdoom_leaf_676 () (_ BitVec 8) (select mem0 #x0000000000200228))
(define-fun drdoom_leaf_679 () (_ BitVec 8) (select mem0 #x0000000000200229))
(define-fun drdoom_leaf_682 () (_ BitVec 8) (select mem0 #x000000000020022a))
(define-fun drdoom_leaf_685 () (_ BitVec 8) (select mem0 #x000000000020022b))
(define-fun drdoom_leaf_688 () (_ BitVec 8) (select mem0 #x000000000020022c))
(define-fun drdoom_leaf_691 () (_ BitVec 8) (select mem0 #x000000000020022d))
(define-fun drdoom_leaf_694 () (_ BitVec 8) (select mem0 #x000000000020022e))
(define-fun drdoom_leaf_697 () (_ BitVec 8) (select mem0 #x000000000020022f))
(define-fun drdoom_leaf_700 () (_ BitVec 8) (select mem0 #x0000000000200230))
(define-fun drdoom_leaf_703 () (_ BitVec 8) (select mem0 #x0000000000200231))
(define-fun drdoom_leaf_706 () (_ BitVec 8) (select mem0 #x0000000000200232))
(define-fun drdoom_leaf_709 () (_ BitVec 8) (select mem0 #x0000000000200233))
(define-fun drdoom_leaf_712 () (_ BitVec 8) (select mem0 #x0000000000200234))
(define-fun drdoom_leaf_715 () (_ BitVec 8) (select mem0 #x0000000000200235))
(define-fun drdoom_leaf_718 () (_ BitVec 8) (select mem0 #x0000000000200236))
(define-fun drdoom_leaf_721 () (_ BitVec 8) (select mem0 #x0000000000200237))
(define-fun drdoom_leaf_724 () (_ BitVec 8) (select mem0 #x0000000000200238))
(define-fun drdoom_leaf_727 () (_ BitVec 8) (select mem0 #x0000000000200239))
(define-fun drdoom_leaf_730 () (_ BitVec 8) (select mem0 #x000000000020023a))
(define-fun drdoom_leaf_733 () (_ BitVec 8) (select mem0 #x000000000020023b))
(define-fun drdoom_leaf_736 () (_ BitVec 8) (select mem0 #x000000000020023c))
(define-fun drdoom_leaf_739 () (_ BitVec 8) (select mem0 #x000000000020023d))
(define-fun drdoom_leaf_742 () (_ BitVec 8) (select mem0 #x000000000020023e))
(define-fun drdoom_leaf_745 () (_ BitVec 8) (select mem0 #x000000000020023f))
(define-fun drdoom_leaf_748 () (_ BitVec 8) (select mem0 #x0000000000200240))
(define-fun drdoom_leaf_751 () (_ BitVec 8) (select mem0 #x0000000000200241))
(define-fun drdoom_leaf_754 () (_ BitVec 8) (select mem0 #x0000000000200242))
(define-fun drdoom_leaf_757 () (_ BitVec 8) (select mem0 #x0000000000200243))
(define-fun drdoom_leaf_760 () (_ BitVec 8) (select mem0 #x0000000000200244))
(define-fun drdoom_leaf_763 () (_ BitVec 8) (select mem0 #x0000000000200245))
(define-fun drdoom_leaf_766 () (_ BitVec 8) (select mem0 #x0000000000200246))
(define-fun drdoom_leaf_769 () (_ BitVec 8) (select mem0 #x0000000000200247))
(define-fun drdoom_leaf_772 () (_ BitVec 8) (select mem0 #x0000000000200248))
(define-fun drdoom_leaf_775 () (_ BitVec 8) (select mem0 #x0000000000200249))
(define-fun drdoom_leaf_778 () (_ BitVec 8) (select mem0 #x000000000020024a))
(define-fun drdoom_leaf_781 () (_ BitVec 8) (select mem0 #x000000000020024b))
(define-fun drdoom_leaf_784 () (_ BitVec 8) (select mem0 #x000000000020024c))
(define-fun drdoom_leaf_787 () (_ BitVec 8) (select mem0 #x000000000020024d))
(define-fun drdoom_leaf_790 () (_ BitVec 8) (select mem0 #x000000000020024e))
(define-fun drdoom_leaf_793 () (_ BitVec 8) (select mem0 #x000000000020024f))
(define-fun drdoom_leaf_796 () (_ BitVec 8) (select mem0 #x0000000000200250))
(define-fun drdoom_leaf_799 () (_ BitVec 8) (select mem0 #x0000000000200251))
(define-fun drdoom_leaf_802 () (_ BitVec 8) (select mem0 #x0000000000200252))
(define-fun drdoom_leaf_805 () (_ BitVec 8) (select mem0 #x0000000000200253))
(define-fun drdoom_leaf_808 () (_ BitVec 8) (select mem0 #x0000000000200254))
(define-fun drdoom_leaf_811 () (_ BitVec 8) (select mem0 #x0000000000200255))
(define-fun drdoom_leaf_814 () (_ BitVec 8) (select mem0 #x0000000000200256))
(define-fun drdoom_leaf_817 () (_ BitVec 8) (select mem0 #x0000000000200257))
(define-fun drdoom_leaf_820 () (_ BitVec 8) (select mem0 #x0000000000200258))
(define-fun drdoom_leaf_823 () (_ BitVec 8) (select mem0 #x0000000000200259))
(define-fun drdoom_leaf_826 () (_ BitVec 8) (select mem0 #x000000000020025a))
(define-fun drdoom_leaf_829 () (_ BitVec 8) (select mem0 #x000000000020025b))
(define-fun drdoom_leaf_832 () (_ BitVec 8) (select mem0 #x000000000020025c))
(define-fun drdoom_leaf_835 () (_ BitVec 8) (select mem0 #x000000000020025d))
(define-fun drdoom_leaf_838 () (_ BitVec 8) (select mem0 #x000000000020025e))
(define-fun drdoom_leaf_841 () (_ BitVec 8) (select mem0 #x000000000020025f))
(define-fun drdoom_leaf_844 () (_ BitVec 8) (select mem0 #x0000000000200260))
(define-fun drdoom_leaf_847 () (_ BitVec 8) (select mem0 #x0000000000200261))
(define-fun drdoom_leaf_850 () (_ BitVec 8) (select mem0 #x0000000000200262))
(define-fun drdoom_leaf_853 () (_ BitVec 8) (select mem0 #x0000000000200263))
(define-fun drdoom_leaf_856 () (_ BitVec 8) (select mem0 #x0000000000200264))
(define-fun drdoom_leaf_859 () (_ BitVec 8) (select mem0 #x0000000000200265))
(define-fun drdoom_leaf_862 () (_ BitVec 8) (select mem0 #x0000000000200266))
(define-fun drdoom_leaf_865 () (_ BitVec 8) (select mem0 #x0000000000200267))
(define-fun drdoom_leaf_868 () (_ BitVec 8) (select mem0 #x0000000000200268))
(define-fun drdoom_leaf_871 () (_ BitVec 8) (select mem0 #x0000000000200269))
(define-fun drdoom_leaf_874 () (_ BitVec 8) (select mem0 #x000000000020026a))
(define-fun drdoom_leaf_877 () (_ BitVec 8) (select mem0 #x000000000020026b))
(define-fun drdoom_leaf_880 () (_ BitVec 8) (select mem0 #x000000000020026c))
(define-fun drdoom_leaf_883 () (_ BitVec 8) (select mem0 #x000000000020026d))
(define-fun drdoom_leaf_886 () (_ BitVec 8) (select mem0 #x000000000020026e))
(define-fun drdoom_leaf_889 () (_ BitVec 8) (select mem0 #x000000000020026f))
(define-fun drdoom_leaf_892 () (_ BitVec 8) (select mem0 #x0000000000200270))
(define-fun drdoom_leaf_895 () (_ BitVec 8) (select mem0 #x0000000000200271))
(define-fun drdoom_leaf_898 () (_ BitVec 8) (select mem0 #x0000000000200272))
(define-fun drdoom_leaf_901 () (_ BitVec 8) (select mem0 #x0000000000200273))
(define-fun drdoom_leaf_904 () (_ BitVec 8) (select mem0 #x0000000000200274))
(define-fun drdoom_leaf_907 () (_ BitVec 8) (select mem0 #x0000000000200275))
(define-fun drdoom_leaf_910 () (_ BitVec 8) (select mem0 #x0000000000200276))
(define-fun drdoom_leaf_913 () (_ BitVec 8) (select mem0 #x0000000000200277))
(define-fun drdoom_leaf_916 () (_ BitVec 8) (select mem0 #x0000000000200278))
(define-fun drdoom_leaf_919 () (_ BitVec 8) (select mem0 #x0000000000200279))
(define-fun drdoom_leaf_922 () (_ BitVec 8) (select mem0 #x000000000020027a))
(define-fun drdoom_leaf_925 () (_ BitVec 8) (select mem0 #x000000000020027b))
(define-fun drdoom_leaf_928 () (_ BitVec 8) (select mem0 #x000000000020027c))
(define-fun drdoom_leaf_931 () (_ BitVec 8) (select mem0 #x000000000020027d))
(define-fun drdoom_leaf_934 () (_ BitVec 8) (select mem0 #x000000000020027e))
(define-fun drdoom_leaf_937 () (_ BitVec 8) (select mem0 #x000000000020027f))
(define-fun drdoom_leaf_940 () (_ BitVec 8) (select mem0 #x0000000000200280))
(define-fun drdoom_leaf_943 () (_ BitVec 8) (select mem0 #x0000000000200281))
(define-fun drdoom_leaf_946 () (_ BitVec 8) (select mem0 #x0000000000200282))
(define-fun drdoom_leaf_949 () (_ BitVec 8) (select mem0 #x0000000000200283))
(define-fun drdoom_leaf_952 () (_ BitVec 8) (select mem0 #x0000000000200284))
(define-fun drdoom_leaf_955 () (_ BitVec 8) (select mem0 #x0000000000200285))
(define-fun drdoom_leaf_958 () (_ BitVec 8) (select mem0 #x0000000000200286))
(define-fun drdoom_leaf_961 () (_ BitVec 8) (select mem0 #x0000000000200287))
(define-fun drdoom_leaf_964 () (_ BitVec 8) (select mem0 #x0000000000200288))
(define-fun drdoom_leaf_967 () (_ BitVec 8) (select mem0 #x0000000000200289))
(define-fun drdoom_leaf_970 () (_ BitVec 8) (select mem0 #x000000000020028a))
(define-fun drdoom_leaf_973 () (_ BitVec 8) (select mem0 #x000000000020028b))
(define-fun drdoom_leaf_976 () (_ BitVec 8) (select mem0 #x000000000020028c))
(define-fun drdoom_leaf_979 () (_ BitVec 8) (select mem0 #x000000000020028d))
(define-fun drdoom_leaf_982 () (_ BitVec 8) (select mem0 #x000000000020028e))
(define-fun drdoom_leaf_985 () (_ BitVec 8) (select mem0 #x000000000020028f))
(define-fun drdoom_leaf_988 () (_ BitVec 8) (select mem0 #x0000000000200290))
(define-fun drdoom_leaf_991 () (_ BitVec 8) (select mem0 #x0000000000200291))
(define-fun drdoom_leaf_994 () (_ BitVec 8) (select mem0 #x0000000000200292))
(define-fun drdoom_leaf_997 () (_ BitVec 8) (select mem0 #x0000000000200293))
(define-fun drdoom_leaf_1000 () (_ BitVec 8) (select mem0 #x0000000000200294))
(define-fun drdoom_leaf_1003 () (_ BitVec 8) (select mem0 #x0000000000200295))
(define-fun drdoom_leaf_1006 () (_ BitVec 8) (select mem0 #x0000000000200296))
(define-fun drdoom_leaf_1009 () (_ BitVec 8) (select mem0 #x0000000000200297))
(define-fun drdoom_leaf_1012 () (_ BitVec 8) (select mem0 #x0000000000200298))
(define-fun drdoom_leaf_1015 () (_ BitVec 8) (select mem0 #x0000000000200299))
(define-fun drdoom_leaf_1018 () (_ BitVec 8) (select mem0 #x000000000020029a))
(define-fun drdoom_leaf_1021 () (_ BitVec 8) (select mem0 #x000000000020029b))
(define-fun drdoom_leaf_1024 () (_ BitVec 8) (select mem0 #x000000000020029c))
(define-fun drdoom_leaf_1027 () (_ BitVec 8) (select mem0 #x000000000020029d))
(define-fun drdoom_leaf_1030 () (_ BitVec 8) (select mem0 #x000000000020029e))
(define-fun drdoom_leaf_1033 () (_ BitVec 8) (select mem0 #x000000000020029f))
(define-fun drdoom_leaf_1036 () (_ BitVec 8) (select mem0 #x00000000002002a0))
(define-fun drdoom_leaf_1039 () (_ BitVec 8) (select mem0 #x00000000002002a1))
(define-fun drdoom_leaf_1042 () (_ BitVec 8) (select mem0 #x00000000002002a2))
(define-fun drdoom_leaf_1045 () (_ BitVec 8) (select mem0 #x00000000002002a3))
(define-fun drdoom_leaf_1048 () (_ BitVec 8) (select mem0 #x00000000002002a4))
(define-fun drdoom_leaf_1051 () (_ BitVec 8) (select mem0 #x00000000002002a5))
(define-fun drdoom_leaf_1054 () (_ BitVec 8) (select mem0 #x00000000002002a6))
(define-fun drdoom_leaf_1057 () (_ BitVec 8) (select mem0 #x00000000002002a7))
(define-fun drdoom_leaf_1060 () (_ BitVec 8) (select mem0 #x00000000002002a8))
(define-fun drdoom_leaf_1063 () (_ BitVec 8) (select mem0 #x00000000002002a9))
(define-fun drdoom_leaf_1066 () (_ BitVec 8) (select mem0 #x00000000002002aa))
(define-fun drdoom_leaf_1069 () (_ BitVec 8) (select mem0 #x00000000002002ab))
(define-fun drdoom_leaf_1072 () (_ BitVec 8) (select mem0 #x00000000002002ac))
(define-fun drdoom_leaf_1075 () (_ BitVec 8) (select mem0 #x00000000002002ad))
(define-fun drdoom_leaf_1078 () (_ BitVec 8) (select mem0 #x00000000002002ae))
(define-fun drdoom_leaf_1081 () (_ BitVec 8) (select mem0 #x00000000002002af))
(define-fun drdoom_leaf_1084 () (_ BitVec 8) (select mem0 #x00000000002002b0))
(define-fun drdoom_leaf_1087 () (_ BitVec 8) (select mem0 #x00000000002002b1))
(define-fun drdoom_leaf_1090 () (_ BitVec 8) (select mem0 #x00000000002002b2))
(define-fun drdoom_leaf_1093 () (_ BitVec 8) (select mem0 #x00000000002002b3))
(define-fun drdoom_leaf_1096 () (_ BitVec 8) (select mem0 #x00000000002002b4))
(define-fun drdoom_leaf_1099 () (_ BitVec 8) (select mem0 #x00000000002002b5))
(define-fun drdoom_leaf_1102 () (_ BitVec 8) (select mem0 #x00000000002002b6))
(define-fun drdoom_leaf_1105 () (_ BitVec 8) (select mem0 #x00000000002002b7))
(define-fun drdoom_leaf_1108 () (_ BitVec 8) (select mem0 #x00000000002002b8))
(define-fun drdoom_leaf_1111 () (_ BitVec 8) (select mem0 #x00000000002002b9))
(define-fun drdoom_leaf_1114 () (_ BitVec 8) (select mem0 #x00000000002002ba))
(define-fun drdoom_leaf_1117 () (_ BitVec 8) (select mem0 #x00000000002002bb))
(define-fun drdoom_leaf_1120 () (_ BitVec 8) (select mem0 #x00000000002002bc))
(define-fun drdoom_leaf_1123 () (_ BitVec 8) (select mem0 #x00000000002002bd))
(define-fun drdoom_leaf_1126 () (_ BitVec 8) (select mem0 #x00000000002002be))
(define-fun drdoom_leaf_1129 () (_ BitVec 8) (select mem0 #x00000000002002bf))
(define-fun drdoom_leaf_1132 () (_ BitVec 8) (select mem0 #x00000000002002c0))
(define-fun drdoom_leaf_1135 () (_ BitVec 8) (select mem0 #x00000000002002c1))
(define-fun drdoom_leaf_1138 () (_ BitVec 8) (select mem0 #x00000000002002c2))
(define-fun drdoom_leaf_1141 () (_ BitVec 8) (select mem0 #x00000000002002c3))
(define-fun drdoom_leaf_1144 () (_ BitVec 8) (select mem0 #x00000000002002c4))
(define-fun drdoom_leaf_1147 () (_ BitVec 8) (select mem0 #x00000000002002c5))
(define-fun drdoom_leaf_1150 () (_ BitVec 8) (select mem0 #x00000000002002c6))
(define-fun drdoom_leaf_1153 () (_ BitVec 8) (select mem0 #x00000000002002c7))
(define-fun drdoom_leaf_1156 () (_ BitVec 8) (select mem0 #x00000000002002c8))
(define-fun drdoom_leaf_1159 () (_ BitVec 8) (select mem0 #x00000000002002c9))
(define-fun drdoom_leaf_1162 () (_ BitVec 8) (select mem0 #x00000000002002ca))
(define-fun drdoom_leaf_1165 () (_ BitVec 8) (select mem0 #x00000000002002cb))
(define-fun drdoom_leaf_1168 () (_ BitVec 8) (select mem0 #x00000000002002cc))
(define-fun drdoom_leaf_1171 () (_ BitVec 8) (select mem0 #x00000000002002cd))
(define-fun drdoom_leaf_1174 () (_ BitVec 8) (select mem0 #x00000000002002ce))
(define-fun drdoom_leaf_1177 () (_ BitVec 8) (select mem0 #x00000000002002cf))
(define-fun drdoom_leaf_1180 () (_ BitVec 8) (select mem0 #x00000000002002d0))
(define-fun drdoom_leaf_1183 () (_ BitVec 8) (select mem0 #x00000000002002d1))
(define-fun drdoom_leaf_1186 () (_ BitVec 8) (select mem0 #x00000000002002d2))
(define-fun drdoom_leaf_1189 () (_ BitVec 8) (select mem0 #x00000000002002d3))
(define-fun drdoom_leaf_1192 () (_ BitVec 8) (select mem0 #x00000000002002d4))
(define-fun drdoom_leaf_1195 () (_ BitVec 8) (select mem0 #x00000000002002d5))
(define-fun drdoom_leaf_1198 () (_ BitVec 8) (select mem0 #x00000000002002d6))
(define-fun drdoom_leaf_1201 () (_ BitVec 8) (select mem0 #x00000000002002d7))
(define-fun drdoom_leaf_1204 () (_ BitVec 8) (select mem0 #x00000000002002d8))
(define-fun drdoom_leaf_1207 () (_ BitVec 8) (select mem0 #x00000000002002d9))
(define-fun drdoom_leaf_1210 () (_ BitVec 8) (select mem0 #x00000000002002da))
(define-fun drdoom_leaf_1213 () (_ BitVec 8) (select mem0 #x00000000002002db))
(define-fun drdoom_leaf_1216 () (_ BitVec 8) (select mem0 #x00000000002002dc))
(define-fun drdoom_leaf_1219 () (_ BitVec 8) (select mem0 #x00000000002002dd))
(define-fun drdoom_leaf_1222 () (_ BitVec 8) (select mem0 #x00000000002002de))
(define-fun drdoom_leaf_1225 () (_ BitVec 8) (select mem0 #x00000000002002df))
(define-fun drdoom_leaf_1228 () (_ BitVec 8) (select mem0 #x00000000002002e0))
(define-fun drdoom_leaf_1232 () (_ BitVec 8) (select mem0 #x00000000002002e1))
(define-fun drdoom_leaf_1235 () (_ BitVec 8) (select mem0 #x00000000002002e2))
(define-fun drdoom_leaf_1238 () (_ BitVec 8) (select mem0 #x00000000002002e3))
(define-fun drdoom_leaf_1241 () (_ BitVec 8) (select mem0 #x00000000002002e4))
(define-fun drdoom_leaf_1244 () (_ BitVec 8) (select mem0 #x00000000002002e5))
(define-fun drdoom_leaf_1247 () (_ BitVec 8) (select mem0 #x00000000002002e6))
(define-fun drdoom_leaf_1250 () (_ BitVec 8) (select mem0 #x00000000002002e7))
(define-fun drdoom_leaf_1253 () (_ BitVec 8) (select mem0 #x00000000002002e8))
(define-fun drdoom_leaf_1256 () (_ BitVec 8) (select mem0 #x00000000002002e9))
(define-fun drdoom_leaf_1259 () (_ BitVec 8) (select mem0 #x00000000002002ea))
(define-fun drdoom_leaf_1262 () (_ BitVec 8) (select mem0 #x00000000002002eb))
(define-fun drdoom_leaf_1265 () (_ BitVec 8) (select mem0 #x00000000002002ec))
(define-fun drdoom_leaf_1268 () (_ BitVec 8) (select mem0 #x00000000002002ed))
(define-fun drdoom_leaf_1271 () (_ BitVec 8) (select mem0 #x00000000002002ee))
(define-fun drdoom_leaf_1274 () (_ BitVec 8) (select mem0 #x00000000002002ef))
(define-fun drdoom_leaf_1277 () (_ BitVec 8) (select mem0 #x00000000002002f0))
(define-fun drdoom_leaf_1280 () (_ BitVec 8) (select mem0 #x00000000002002f1))
(define-fun drdoom_leaf_1283 () (_ BitVec 8) (select mem0 #x00000000002002f2))
(define-fun drdoom_leaf_1286 () (_ BitVec 8) (select mem0 #x00000000002002f3))
(define-fun drdoom_leaf_1289 () (_ BitVec 8) (select mem0 #x00000000002002f4))
(define-fun drdoom_leaf_1292 () (_ BitVec 8) (select mem0 #x00000000002002f5))
(define-fun drdoom_leaf_1295 () (_ BitVec 8) (select mem0 #x00000000002002f6))
(define-fun drdoom_leaf_1298 () (_ BitVec 8) (select mem0 #x00000000002002f7))
(define-fun drdoom_leaf_1301 () (_ BitVec 8) (select mem0 #x00000000002002f8))
(define-fun drdoom_leaf_1304 () (_ BitVec 8) (select mem0 #x00000000002002f9))
(define-fun drdoom_leaf_1307 () (_ BitVec 8) (select mem0 #x00000000002002fa))
(define-fun drdoom_leaf_1310 () (_ BitVec 8) (select mem0 #x00000000002002fb))
(define-fun drdoom_leaf_1313 () (_ BitVec 8) (select mem0 #x00000000002002fc))
(define-fun drdoom_leaf_1316 () (_ BitVec 8) (select mem0 #x00000000002002fd))
(define-fun drdoom_leaf_1319 () (_ BitVec 8) (select mem0 #x00000000002002fe))
(define-fun drdoom_leaf_1322 () (_ BitVec 8) (select mem0 #x00000000002002ff))
(define-fun drdoom_leaf_1325 () (_ BitVec 8) (select mem0 #x0000000000200300))
(define-fun drdoom_leaf_1328 () (_ BitVec 8) (select mem0 #x0000000000200301))
(define-fun drdoom_leaf_1331 () (_ BitVec 8) (select mem0 #x0000000000200302))
(define-fun drdoom_leaf_1334 () (_ BitVec 8) (select mem0 #x0000000000200303))
(define-fun drdoom_leaf_1337 () (_ BitVec 8) (select mem0 #x0000000000200304))
(define-fun drdoom_leaf_1340 () (_ BitVec 8) (select mem0 #x0000000000200305))
(define-fun drdoom_leaf_1343 () (_ BitVec 8) (select mem0 #x0000000000200306))
(define-fun drdoom_leaf_1346 () (_ BitVec 8) (select mem0 #x0000000000200307))
(define-fun drdoom_leaf_1349 () (_ BitVec 8) (select mem0 #x0000000000200308))
(define-fun drdoom_leaf_1352 () (_ BitVec 8) (select mem0 #x0000000000200309))
(define-fun drdoom_leaf_1355 () (_ BitVec 8) (select mem0 #x000000000020030a))
(define-fun drdoom_leaf_1358 () (_ BitVec 8) (select mem0 #x000000000020030b))
(define-fun drdoom_leaf_1361 () (_ BitVec 8) (select mem0 #x000000000020030c))
(define-fun drdoom_leaf_1364 () (_ BitVec 8) (select mem0 #x000000000020030d))
(define-fun drdoom_leaf_1367 () (_ BitVec 8) (select mem0 #x000000000020030e))
(define-fun drdoom_leaf_1370 () (_ BitVec 8) (select mem0 #x000000000020030f))
(define-fun drdoom_leaf_1373 () (_ BitVec 8) (select mem0 #x0000000000200310))
(define-fun drdoom_leaf_1376 () (_ BitVec 8) (select mem0 #x0000000000200311))
(define-fun drdoom_leaf_1379 () (_ BitVec 8) (select mem0 #x0000000000200312))
(define-fun drdoom_leaf_1382 () (_ BitVec 8) (select mem0 #x0000000000200313))
(define-fun drdoom_leaf_1385 () (_ BitVec 8) (select mem0 #x0000000000200314))
(define-fun drdoom_leaf_1388 () (_ BitVec 8) (select mem0 #x0000000000200315))
(define-fun drdoom_leaf_1391 () (_ BitVec 8) (select mem0 #x0000000000200316))
(define-fun drdoom_leaf_1394 () (_ BitVec 8) (select mem0 #x0000000000200317))
(define-fun drdoom_leaf_1397 () (_ BitVec 8) (select mem0 #x0000000000200318))
(define-fun drdoom_leaf_1400 () (_ BitVec 8) (select mem0 #x0000000000200319))
(define-fun drdoom_leaf_1403 () (_ BitVec 8) (select mem0 #x000000000020031a))
(define-fun drdoom_leaf_1406 () (_ BitVec 8) (select mem0 #x000000000020031b))
(define-fun drdoom_leaf_1409 () (_ BitVec 8) (select mem0 #x000000000020031c))
(define-fun drdoom_leaf_1412 () (_ BitVec 8) (select mem0 #x000000000020031d))
(define-fun drdoom_leaf_1415 () (_ BitVec 8) (select mem0 #x000000000020031e))
(define-fun drdoom_leaf_1418 () (_ BitVec 8) (select mem0 #x000000000020031f))
(define-fun drdoom_leaf_1421 () (_ BitVec 8) (select mem0 #x0000000000200320))
(define-fun drdoom_leaf_1424 () (_ BitVec 8) (select mem0 #x0000000000200321))
(define-fun drdoom_leaf_1427 () (_ BitVec 8) (select mem0 #x0000000000200322))
(define-fun drdoom_leaf_1430 () (_ BitVec 8) (select mem0 #x0000000000200323))
(define-fun drdoom_leaf_1433 () (_ BitVec 8) (select mem0 #x0000000000200324))
(define-fun drdoom_leaf_1436 () (_ BitVec 8) (select mem0 #x0000000000200325))
(define-fun drdoom_leaf_1439 () (_ BitVec 8) (select mem0 #x0000000000200326))
(define-fun drdoom_leaf_1442 () (_ BitVec 8) (select mem0 #x0000000000200327))
(define-fun drdoom_leaf_1445 () (_ BitVec 8) (select mem0 #x0000000000200328))
(define-fun drdoom_leaf_1448 () (_ BitVec 8) (select mem0 #x0000000000200329))
(define-fun drdoom_leaf_1451 () (_ BitVec 8) (select mem0 #x000000000020032a))
(define-fun drdoom_leaf_1454 () (_ BitVec 8) (select mem0 #x000000000020032b))
(define-fun drdoom_leaf_1457 () (_ BitVec 8) (select mem0 #x000000000020032c))
(define-fun drdoom_leaf_1460 () (_ BitVec 8) (select mem0 #x000000000020032d))
(define-fun drdoom_leaf_1463 () (_ BitVec 8) (select mem0 #x000000000020032e))
(define-fun drdoom_leaf_1466 () (_ BitVec 8) (select mem0 #x000000000020032f))
(define-fun drdoom_leaf_1469 () (_ BitVec 8) (select mem0 #x0000000000200330))
(define-fun drdoom_leaf_1472 () (_ BitVec 8) (select mem0 #x0000000000200331))
(define-fun drdoom_leaf_1475 () (_ BitVec 8) (select mem0 #x0000000000200332))
(define-fun drdoom_leaf_1478 () (_ BitVec 8) (select mem0 #x0000000000200333))
(define-fun drdoom_leaf_1481 () (_ BitVec 8) (select mem0 #x0000000000200334))
(define-fun drdoom_leaf_1484 () (_ BitVec 8) (select mem0 #x0000000000200335))
(define-fun drdoom_leaf_1487 () (_ BitVec 8) (select mem0 #x0000000000200336))
(define-fun drdoom_leaf_1490 () (_ BitVec 8) (select mem0 #x0000000000200337))
(define-fun drdoom_leaf_1493 () (_ BitVec 8) (select mem0 #x0000000000200338))
(define-fun drdoom_leaf_1496 () (_ BitVec 8) (select mem0 #x0000000000200339))
(define-fun drdoom_leaf_1499 () (_ BitVec 8) (select mem0 #x000000000020033a))
(define-fun drdoom_leaf_1502 () (_ BitVec 8) (select mem0 #x000000000020033b))
(define-fun drdoom_leaf_1505 () (_ BitVec 8) (select mem0 #x000000000020033c))
(define-fun drdoom_leaf_1508 () (_ BitVec 8) (select mem0 #x000000000020033d))
(define-fun drdoom_leaf_1511 () (_ BitVec 8) (select mem0 #x000000000020033e))
(define-fun drdoom_leaf_1514 () (_ BitVec 8) (select mem0 #x000000000020033f))
(define-fun drdoom_leaf_1517 () (_ BitVec 8) (select mem0 #x0000000000200340))
(define-fun drdoom_leaf_1520 () (_ BitVec 8) (select mem0 #x0000000000200341))
(define-fun drdoom_leaf_1523 () (_ BitVec 8) (select mem0 #x0000000000200342))
(define-fun drdoom_leaf_1526 () (_ BitVec 8) (select mem0 #x0000000000200343))
(define-fun drdoom_leaf_1529 () (_ BitVec 8) (select mem0 #x0000000000200344))
(define-fun drdoom_leaf_1532 () (_ BitVec 8) (select mem0 #x0000000000200345))
(define-fun drdoom_leaf_1535 () (_ BitVec 8) (select mem0 #x0000000000200346))
(define-fun drdoom_leaf_1538 () (_ BitVec 8) (select mem0 #x0000000000200347))
(define-fun drdoom_leaf_1541 () (_ BitVec 8) (select mem0 #x0000000000200348))
(define-fun drdoom_leaf_1545 () (_ BitVec 8) (select mem0 #x0000000000200349))
(define-fun drdoom_leaf_1548 () (_ BitVec 8) (select mem0 #x000000000020034a))
(define-fun drdoom_leaf_1551 () (_ BitVec 8) (select mem0 #x000000000020034b))
(define-fun drdoom_leaf_1554 () (_ BitVec 8) (select mem0 #x000000000020034c))
(define-fun drdoom_leaf_1557 () (_ BitVec 8) (select mem0 #x000000000020034d))
(define-fun drdoom_leaf_1560 () (_ BitVec 8) (select mem0 #x000000000020034e))
(define-fun drdoom_leaf_1563 () (_ BitVec 8) (select mem0 #x000000000020034f))
(define-fun drdoom_leaf_1566 () (_ BitVec 8) (select mem0 #x0000000000200350))
(define-fun drdoom_leaf_1570 () (_ BitVec 8) (select mem0 #x0000000000200351))
(define-fun drdoom_leaf_1574 () (_ BitVec 8) (select mem0 #x0000000000200352))
(define-fun drdoom_leaf_1577 () (_ BitVec 8) (select mem0 #x0000000000200353))
(define-fun drdoom_leaf_1580 () (_ BitVec 8) (select mem0 #x0000000000200354))
(define-fun drdoom_leaf_1583 () (_ BitVec 8) (select mem0 #x0000000000200355))
(define-fun drdoom_leaf_1586 () (_ BitVec 8) (select mem0 #x0000000000200356))
(define-fun drdoom_leaf_1589 () (_ BitVec 8) (select mem0 #x0000000000200357))
(define-fun drdoom_leaf_1592 () (_ BitVec 8) (select mem0 #x0000000000200358))
(define-fun drdoom_leaf_1595 () (_ BitVec 8) (select mem0 #x0000000000200359))
(define-fun drdoom_leaf_1598 () (_ BitVec 8) (select mem0 #x000000000020035a))
(define-fun drdoom_leaf_1601 () (_ BitVec 8) (select mem0 #x000000000020035b))
(define-fun drdoom_leaf_1604 () (_ BitVec 8) (select mem0 #x000000000020035c))
(define-fun drdoom_leaf_1607 () (_ BitVec 8) (select mem0 #x000000000020035d))
(define-fun drdoom_leaf_1610 () (_ BitVec 8) (select mem0 #x000000000020035e))
(define-fun drdoom_leaf_1613 () (_ BitVec 8) (select mem0 #x000000000020035f))
(define-fun drdoom_leaf_1616 () (_ BitVec 8) (select mem0 #x0000000000200360))
(define-fun drdoom_leaf_1619 () (_ BitVec 8) (select mem0 #x0000000000200361))
(define-fun drdoom_leaf_1622 () (_ BitVec 8) (select mem0 #x0000000000200362))
(define-fun drdoom_leaf_1625 () (_ BitVec 8) (select mem0 #x0000000000200363))
(define-fun drdoom_leaf_1628 () (_ BitVec 8) (select mem0 #x0000000000200364))
(define-fun drdoom_leaf_1631 () (_ BitVec 8) (select mem0 #x0000000000200365))
(define-fun drdoom_leaf_1634 () (_ BitVec 8) (select mem0 #x0000000000200366))
(define-fun drdoom_leaf_1637 () (_ BitVec 8) (select mem0 #x0000000000200367))
(define-fun drdoom_leaf_1640 () (_ BitVec 8) (select mem0 #x0000000000200368))
(define-fun drdoom_leaf_1643 () (_ BitVec 8) (select mem0 #x0000000000200369))
(define-fun drdoom_leaf_1647 () (_ BitVec 8) (select mem0 #x000000000020036a))
(define-fun drdoom_leaf_1650 () (_ BitVec 8) (select mem0 #x000000000020036b))
(define-fun drdoom_leaf_1653 () (_ BitVec 8) (select mem0 #x000000000020036c))
(define-fun drdoom_leaf_1656 () (_ BitVec 8) (select mem0 #x000000000020036d))
(define-fun drdoom_leaf_1659 () (_ BitVec 8) (select mem0 #x000000000020036e))
(define-fun drdoom_leaf_1662 () (_ BitVec 8) (select mem0 #x000000000020036f))
(define-fun drdoom_leaf_1665 () (_ BitVec 8) (select mem0 #x0000000000200370))
(define-fun drdoom_leaf_1669 () (_ BitVec 8) (select mem0 #x0000000000200371))
(define-fun drdoom_leaf_1673 () (_ BitVec 8) (select mem0 #x0000000000200372))
(define-fun drdoom_leaf_1676 () (_ BitVec 8) (select mem0 #x0000000000200373))
(define-fun drdoom_leaf_1679 () (_ BitVec 8) (select mem0 #x0000000000200374))
(define-fun drdoom_leaf_1682 () (_ BitVec 8) (select mem0 #x0000000000200375))
(define-fun drdoom_leaf_1685 () (_ BitVec 8) (select mem0 #x0000000000200376))
(define-fun drdoom_leaf_1688 () (_ BitVec 8) (select mem0 #x0000000000200377))
(define-fun drdoom_leaf_1691 () (_ BitVec 8) (select mem0 #x0000000000200378))
(define-fun drdoom_leaf_1695 () (_ BitVec 8) (select mem0 #x0000000000200379))
(define-fun drdoom_leaf_1698 () (_ BitVec 8) (select mem0 #x000000000020037a))
(define-fun drdoom_leaf_1701 () (_ BitVec 8) (select mem0 #x000000000020037b))
(define-fun drdoom_leaf_1704 () (_ BitVec 8) (select mem0 #x000000000020037c))
(define-fun drdoom_leaf_1707 () (_ BitVec 8) (select mem0 #x000000000020037d))
(define-fun drdoom_leaf_1710 () (_ BitVec 8) (select mem0 #x000000000020037e))
(define-fun drdoom_leaf_1713 () (_ BitVec 8) (select mem0 #x000000000020037f))
(define-fun drdoom_leaf_1716 () (_ BitVec 8) (select mem0 #x0000000000200380))
(define-fun drdoom_leaf_1720 () (_ BitVec 8) (select mem0 #x0000000000200381))
(define-fun drdoom_leaf_1723 () (_ BitVec 8) (select mem0 #x0000000000200382))
(define-fun drdoom_leaf_1726 () (_ BitVec 8) (select mem0 #x0000000000200383))
(define-fun drdoom_leaf_1729 () (_ BitVec 8) (select mem0 #x0000000000200384))
(define-fun drdoom_leaf_1732 () (_ BitVec 8) (select mem0 #x0000000000200385))
(define-fun drdoom_leaf_1735 () (_ BitVec 8) (select mem0 #x0000000000200386))
(define-fun drdoom_leaf_1738 () (_ BitVec 8) (select mem0 #x0000000000200387))
(define-fun drdoom_leaf_1741 () (_ BitVec 8) (select mem0 #x0000000000200388))
(define-fun drdoom_leaf_1744 () (_ BitVec 8) (select mem0 #x0000000000200389))
(define-fun drdoom_leaf_1747 () (_ BitVec 8) (select mem0 #x000000000020038a))
(define-fun drdoom_leaf_1750 () (_ BitVec 8) (select mem0 #x000000000020038b))
(define-fun drdoom_leaf_1753 () (_ BitVec 8) (select mem0 #x000000000020038c))
(define-fun drdoom_leaf_1756 () (_ BitVec 8) (select mem0 #x000000000020038d))
(define-fun drdoom_leaf_1759 () (_ BitVec 8) (select mem0 #x000000000020038e))
(define-fun drdoom_leaf_1762 () (_ BitVec 8) (select mem0 #x000000000020038f))
(define-fun drdoom_leaf_1765 () (_ BitVec 8) (select mem0 #x0000000000200390))
(define-fun drdoom_leaf_1769 () (_ BitVec 8) (select mem0 #x0000000000200391))
(define-fun drdoom_leaf_1773 () (_ BitVec 8) (select mem0 #x0000000000200392))
(define-fun drdoom_leaf_1776 () (_ BitVec 8) (select mem0 #x0000000000200393))
(define-fun drdoom_leaf_1779 () (_ BitVec 8) (select mem0 #x0000000000200394))
(define-fun drdoom_leaf_1782 () (_ BitVec 8) (select mem0 #x0000000000200395))
(define-fun drdoom_leaf_1785 () (_ BitVec 8) (select mem0 #x0000000000200396))
(define-fun drdoom_leaf_1788 () (_ BitVec 8) (select mem0 #x0000000000200397))
(define-fun drdoom_leaf_1791 () (_ BitVec 8) (select mem0 #x0000000000200398))
(define-fun drdoom_leaf_1795 () (_ BitVec 8) (select mem0 #x0000000000200399))
(define-fun drdoom_leaf_1799 () (_ BitVec 8) (select mem0 #x000000000020039a))
(define-fun drdoom_leaf_1802 () (_ BitVec 8) (select mem0 #x000000000020039b))
(define-fun drdoom_leaf_1805 () (_ BitVec 8) (select mem0 #x000000000020039c))
(define-fun drdoom_leaf_1808 () (_ BitVec 8) (select mem0 #x000000000020039d))
(define-fun drdoom_leaf_1811 () (_ BitVec 8) (select mem0 #x000000000020039e))
(define-fun drdoom_leaf_1814 () (_ BitVec 8) (select mem0 #x000000000020039f))
(define-fun drdoom_leaf_1817 () (_ BitVec 8) (select mem0 #x00000000002003a0))
(define-fun drdoom_leaf_1820 () (_ BitVec 8) (select mem0 #x00000000002003a1))
(define-fun drdoom_leaf_1823 () (_ BitVec 8) (select mem0 #x00000000002003a2))
(define-fun drdoom_leaf_1826 () (_ BitVec 8) (select mem0 #x00000000002003a3))
(define-fun drdoom_leaf_1829 () (_ BitVec 8) (select mem0 #x00000000002003a4))
(define-fun drdoom_leaf_1832 () (_ BitVec 8) (select mem0 #x00000000002003a5))
(define-fun drdoom_leaf_1835 () (_ BitVec 8) (select mem0 #x00000000002003a6))
(define-fun drdoom_leaf_1838 () (_ BitVec 8) (select mem0 #x00000000002003a7))
(define-fun drdoom_leaf_1841 () (_ BitVec 8) (select mem0 #x00000000002003a8))
(define-fun drdoom_leaf_1844 () (_ BitVec 8) (select mem0 #x00000000002003a9))
(define-fun drdoom_leaf_1847 () (_ BitVec 8) (select mem0 #x00000000002003aa))
(define-fun drdoom_leaf_1850 () (_ BitVec 8) (select mem0 #x00000000002003ab))
(define-fun drdoom_leaf_1853 () (_ BitVec 8) (select mem0 #x00000000002003ac))
(define-fun drdoom_leaf_1856 () (_ BitVec 8) (select mem0 #x00000000002003ad))
(define-fun drdoom_leaf_1859 () (_ BitVec 8) (select mem0 #x00000000002003ae))
(define-fun drdoom_leaf_1862 () (_ BitVec 8) (select mem0 #x00000000002003af))
(define-fun drdoom_leaf_1865 () (_ BitVec 8) (select mem0 #x00000000002003b0))
(define-fun drdoom_leaf_1868 () (_ BitVec 8) (select mem0 #x00000000002003b1))
(define-fun drdoom_leaf_1871 () (_ BitVec 8) (select mem0 #x00000000002003b2))
(define-fun drdoom_leaf_1874 () (_ BitVec 8) (select mem0 #x00000000002003b3))
(define-fun drdoom_leaf_1877 () (_ BitVec 8) (select mem0 #x00000000002003b4))
(define-fun drdoom_leaf_1880 () (_ BitVec 8) (select mem0 #x00000000002003b5))
(define-fun drdoom_leaf_1883 () (_ BitVec 8) (select mem0 #x00000000002003b6))
(define-fun drdoom_leaf_1886 () (_ BitVec 8) (select mem0 #x00000000002003b7))
(define-fun drdoom_leaf_1889 () (_ BitVec 8) (select mem0 #x00000000002003b8))
(define-fun drdoom_leaf_1892 () (_ BitVec 8) (select mem0 #x00000000002003b9))
(define-fun drdoom_leaf_1895 () (_ BitVec 8) (select mem0 #x00000000002003ba))
(define-fun drdoom_leaf_1898 () (_ BitVec 8) (select mem0 #x00000000002003bb))
(define-fun drdoom_leaf_1901 () (_ BitVec 8) (select mem0 #x00000000002003bc))
(define-fun drdoom_leaf_1904 () (_ BitVec 8) (select mem0 #x00000000002003bd))
(define-fun drdoom_leaf_1907 () (_ BitVec 8) (select mem0 #x00000000002003be))
(define-fun drdoom_leaf_1910 () (_ BitVec 8) (select mem0 #x00000000002003bf))
(define-fun drdoom_leaf_1913 () (_ BitVec 8) (select mem0 #x00000000002003c0))
(define-fun drdoom_leaf_1916 () (_ BitVec 8) (select mem0 #x00000000002003c1))
(define-fun drdoom_leaf_1919 () (_ BitVec 8) (select mem0 #x00000000002003c2))
(define-fun drdoom_leaf_1922 () (_ BitVec 8) (select mem0 #x00000000002003c3))
(define-fun drdoom_leaf_1925 () (_ BitVec 8) (select mem0 #x00000000002003c4))
(define-fun drdoom_leaf_1928 () (_ BitVec 8) (select mem0 #x00000000002003c5))
(define-fun drdoom_leaf_1931 () (_ BitVec 8) (select mem0 #x00000000002003c6))
(define-fun drdoom_leaf_1934 () (_ BitVec 8) (select mem0 #x00000000002003c7))
(define-fun drdoom_leaf_1937 () (_ BitVec 8) (select mem0 #x00000000002003c8))
(define-fun drdoom_leaf_1940 () (_ BitVec 8) (select mem0 #x00000000002003c9))
(define-fun drdoom_leaf_1943 () (_ BitVec 8) (select mem0 #x00000000002003ca))
(define-fun drdoom_leaf_1946 () (_ BitVec 8) (select mem0 #x00000000002003cb))
(define-fun drdoom_leaf_1949 () (_ BitVec 8) (select mem0 #x00000000002003cc))
(define-fun drdoom_leaf_1952 () (_ BitVec 8) (select mem0 #x00000000002003cd))
(define-fun drdoom_leaf_1955 () (_ BitVec 8) (select mem0 #x00000000002003ce))
(define-fun drdoom_leaf_1958 () (_ BitVec 8) (select mem0 #x00000000002003cf))
(define-fun drdoom_leaf_1961 () (_ BitVec 8) (select mem0 #x00000000002003d0))
(define-fun drdoom_leaf_1964 () (_ BitVec 8) (select mem0 #x00000000002003d1))
(define-fun drdoom_leaf_1967 () (_ BitVec 8) (select mem0 #x00000000002003d2))
(define-fun drdoom_leaf_1970 () (_ BitVec 8) (select mem0 #x00000000002003d3))
(define-fun drdoom_leaf_1973 () (_ BitVec 8) (select mem0 #x00000000002003d4))
(define-fun drdoom_leaf_1976 () (_ BitVec 8) (select mem0 #x00000000002003d5))
(define-fun drdoom_leaf_1979 () (_ BitVec 8) (select mem0 #x00000000002003d6))
(define-fun drdoom_leaf_1982 () (_ BitVec 8) (select mem0 #x00000000002003d7))
(define-fun drdoom_leaf_1985 () (_ BitVec 8) (select mem0 #x00000000002003d8))
(define-fun drdoom_leaf_1988 () (_ BitVec 8) (select mem0 #x00000000002003d9))
(define-fun drdoom_leaf_1991 () (_ BitVec 8) (select mem0 #x00000000002003da))
(define-fun drdoom_leaf_1994 () (_ BitVec 8) (select mem0 #x00000000002003db))
(define-fun drdoom_leaf_1997 () (_ BitVec 8) (select mem0 #x00000000002003dc))
(define-fun drdoom_leaf_2000 () (_ BitVec 8) (select mem0 #x00000000002003dd))
(define-fun drdoom_leaf_2003 () (_ BitVec 8) (select mem0 #x00000000002003de))
(define-fun drdoom_leaf_2006 () (_ BitVec 8) (select mem0 #x00000000002003df))
(define-fun drdoom_leaf_2009 () (_ BitVec 8) (select mem0 #x00000000002003e0))
(define-fun drdoom_leaf_2012 () (_ BitVec 8) (select mem0 #x00000000002003e1))
(define-fun drdoom_leaf_2015 () (_ BitVec 8) (select mem0 #x00000000002003e2))
(define-fun drdoom_leaf_2018 () (_ BitVec 8) (select mem0 #x00000000002003e3))
(define-fun drdoom_leaf_2021 () (_ BitVec 8) (select mem0 #x00000000002003e4))
(define-fun drdoom_leaf_2024 () (_ BitVec 8) (select mem0 #x00000000002003e5))
(define-fun drdoom_leaf_2027 () (_ BitVec 8) (select mem0 #x00000000002003e6))
(define-fun drdoom_leaf_2030 () (_ BitVec 8) (select mem0 #x00000000002003e7))
(define-fun drdoom_leaf_2033 () (_ BitVec 8) (select mem0 #x00000000002003e8))
(define-fun drdoom_leaf_2036 () (_ BitVec 8) (select mem0 #x00000000002003e9))
(define-fun drdoom_leaf_2039 () (_ BitVec 8) (select mem0 #x00000000002003ea))
(define-fun drdoom_leaf_2042 () (_ BitVec 8) (select mem0 #x00000000002003eb))
(define-fun drdoom_leaf_2045 () (_ BitVec 8) (select mem0 #x00000000002003ec))
(define-fun drdoom_leaf_2048 () (_ BitVec 8) (select mem0 #x00000000002003ed))
(define-fun drdoom_leaf_2051 () (_ BitVec 8) (select mem0 #x00000000002003ee))
(define-fun drdoom_leaf_2054 () (_ BitVec 8) (select mem0 #x00000000002003ef))
(define-fun drdoom_leaf_2057 () (_ BitVec 8) (select mem0 #x00000000002003f0))
(define-fun drdoom_leaf_2060 () (_ BitVec 8) (select mem0 #x00000000002003f1))
(define-fun drdoom_leaf_2063 () (_ BitVec 8) (select mem0 #x00000000002003f2))
(define-fun drdoom_leaf_2066 () (_ BitVec 8) (select mem0 #x00000000002003f3))
(define-fun drdoom_leaf_2069 () (_ BitVec 8) (select mem0 #x00000000002003f4))
(define-fun drdoom_leaf_2072 () (_ BitVec 8) (select mem0 #x00000000002003f5))
(define-fun drdoom_leaf_2075 () (_ BitVec 8) (select mem0 #x00000000002003f6))
(define-fun drdoom_leaf_2078 () (_ BitVec 8) (select mem0 #x00000000002003f7))
(define-fun drdoom_leaf_2081 () (_ BitVec 8) (select mem0 #x00000000002003f8))
(define-fun drdoom_leaf_2084 () (_ BitVec 8) (select mem0 #x00000000002003f9))
(define-fun drdoom_leaf_2087 () (_ BitVec 8) (select mem0 #x00000000002003fa))
(define-fun drdoom_leaf_2090 () (_ BitVec 8) (select mem0 #x00000000002003fb))
(define-fun drdoom_leaf_2093 () (_ BitVec 8) (select mem0 #x00000000002003fc))
(define-fun drdoom_leaf_2096 () (_ BitVec 8) (select mem0 #x00000000002003fd))
(define-fun drdoom_leaf_2099 () (_ BitVec 8) (select mem0 #x00000000002003fe))
(define-fun drdoom_leaf_2102 () (_ BitVec 8) (select mem0 #x00000000002003ff))
(define-fun drdoom_leaf_2105 () (_ BitVec 8) (select mem0 #x0000000000200400))
(define-fun drdoom_leaf_2108 () (_ BitVec 8) (select mem0 #x0000000000200401))
(define-fun drdoom_leaf_2111 () (_ BitVec 8) (select mem0 #x0000000000200402))
(define-fun drdoom_leaf_2114 () (_ BitVec 8) (select mem0 #x0000000000200403))
(define-fun drdoom_leaf_2117 () (_ BitVec 8) (select mem0 #x0000000000200404))
(define-fun drdoom_leaf_2120 () (_ BitVec 8) (select mem0 #x0000000000200405))
(define-fun drdoom_leaf_2123 () (_ BitVec 8) (select mem0 #x0000000000200406))
(define-fun drdoom_leaf_2126 () (_ BitVec 8) (select mem0 #x0000000000200407))
(define-fun drdoom_leaf_2129 () (_ BitVec 8) (select mem0 #x0000000000200408))
(define-fun drdoom_leaf_2132 () (_ BitVec 8) (select mem0 #x0000000000200409))
(define-fun drdoom_leaf_2135 () (_ BitVec 8) (select mem0 #x000000000020040a))
(define-fun drdoom_leaf_2138 () (_ BitVec 8) (select mem0 #x000000000020040b))
(define-fun drdoom_leaf_2141 () (_ BitVec 8) (select mem0 #x000000000020040c))
(define-fun drdoom_leaf_2144 () (_ BitVec 8) (select mem0 #x000000000020040d))
(define-fun drdoom_leaf_2147 () (_ BitVec 8) (select mem0 #x000000000020040e))
(define-fun drdoom_leaf_2150 () (_ BitVec 8) (select mem0 #x000000000020040f))
(define-fun drdoom_leaf_2153 () (_ BitVec 8) (select mem0 #x0000000000200410))
(define-fun drdoom_leaf_2156 () (_ BitVec 8) (select mem0 #x0000000000200411))
(define-fun drdoom_leaf_2159 () (_ BitVec 8) (select mem0 #x0000000000200412))
(define-fun drdoom_leaf_2162 () (_ BitVec 8) (select mem0 #x0000000000200413))
(define-fun drdoom_leaf_2165 () (_ BitVec 8) (select mem0 #x0000000000200414))
(define-fun drdoom_leaf_2168 () (_ BitVec 8) (select mem0 #x0000000000200415))
(define-fun drdoom_leaf_2171 () (_ BitVec 8) (select mem0 #x0000000000200416))
(define-fun drdoom_leaf_2174 () (_ BitVec 8) (select mem0 #x0000000000200417))
(define-fun drdoom_leaf_2177 () (_ BitVec 8) (select mem0 #x0000000000200418))
(define-fun drdoom_leaf_2180 () (_ BitVec 8) (select mem0 #x0000000000200419))
(define-fun drdoom_leaf_2183 () (_ BitVec 8) (select mem0 #x000000000020041a))
(define-fun drdoom_leaf_2186 () (_ BitVec 8) (select mem0 #x000000000020041b))
(define-fun drdoom_leaf_2189 () (_ BitVec 8) (select mem0 #x000000000020041c))
(define-fun drdoom_leaf_2192 () (_ BitVec 8) (select mem0 #x000000000020041d))
(define-fun drdoom_leaf_2195 () (_ BitVec 8) (select mem0 #x000000000020041e))
(define-fun drdoom_leaf_2198 () (_ BitVec 8) (select mem0 #x000000000020041f))
(define-fun drdoom_leaf_2201 () (_ BitVec 8) (select mem0 #x0000000000200420))
(define-fun drdoom_leaf_2204 () (_ BitVec 8) (select mem0 #x0000000000200421))
(define-fun drdoom_leaf_2207 () (_ BitVec 8) (select mem0 #x0000000000200422))
(define-fun drdoom_leaf_2210 () (_ BitVec 8) (select mem0 #x0000000000200423))
(define-fun drdoom_leaf_2213 () (_ BitVec 8) (select mem0 #x0000000000200424))
(define-fun drdoom_leaf_2216 () (_ BitVec 8) (select mem0 #x0000000000200425))
(define-fun drdoom_leaf_2219 () (_ BitVec 8) (select mem0 #x0000000000200426))
(define-fun drdoom_leaf_2222 () (_ BitVec 8) (select mem0 #x0000000000200427))
(define-fun drdoom_leaf_2225 () (_ BitVec 8) (select mem0 #x0000000000200428))
(define-fun drdoom_leaf_2228 () (_ BitVec 8) (select mem0 #x0000000000200429))
(define-fun drdoom_leaf_2231 () (_ BitVec 8) (select mem0 #x000000000020042a))
(define-fun drdoom_leaf_2234 () (_ BitVec 8) (select mem0 #x000000000020042b))
(define-fun drdoom_leaf_2237 () (_ BitVec 8) (select mem0 #x000000000020042c))
(define-fun drdoom_leaf_2240 () (_ BitVec 8) (select mem0 #x000000000020042d))
(define-fun drdoom_leaf_2243 () (_ BitVec 8) (select mem0 #x000000000020042e))
(define-fun drdoom_leaf_2246 () (_ BitVec 8) (select mem0 #x000000000020042f))
(define-fun drdoom_leaf_2249 () (_ BitVec 8) (select mem0 #x0000000000200430))
(define-fun drdoom_leaf_2252 () (_ BitVec 8) (select mem0 #x0000000000200431))
(define-fun drdoom_leaf_2255 () (_ BitVec 8) (select mem0 #x0000000000200432))
(define-fun drdoom_leaf_2258 () (_ BitVec 8) (select mem0 #x0000000000200433))
(define-fun drdoom_leaf_2261 () (_ BitVec 8) (select mem0 #x0000000000200434))
(define-fun drdoom_leaf_2264 () (_ BitVec 8) (select mem0 #x0000000000200435))
(define-fun drdoom_leaf_2267 () (_ BitVec 8) (select mem0 #x0000000000200436))
(define-fun drdoom_leaf_2270 () (_ BitVec 8) (select mem0 #x0000000000200437))
(define-fun drdoom_leaf_2273 () (_ BitVec 8) (select mem0 #x0000000000200438))
(define-fun drdoom_leaf_2276 () (_ BitVec 8) (select mem0 #x0000000000200439))
(define-fun drdoom_leaf_2279 () (_ BitVec 8) (select mem0 #x000000000020043a))
(define-fun drdoom_leaf_2282 () (_ BitVec 8) (select mem0 #x000000000020043b))
(define-fun drdoom_leaf_2285 () (_ BitVec 8) (select mem0 #x000000000020043c))
(define-fun drdoom_leaf_2288 () (_ BitVec 8) (select mem0 #x000000000020043d))
(define-fun drdoom_leaf_2291 () (_ BitVec 8) (select mem0 #x000000000020043e))
(define-fun drdoom_leaf_2294 () (_ BitVec 8) (select mem0 #x000000000020043f))
(define-fun drdoom_leaf_2297 () (_ BitVec 8) (select mem0 #x0000000000200440))
(define-fun drdoom_leaf_2300 () (_ BitVec 8) (select mem0 #x0000000000200441))
(define-fun drdoom_leaf_2303 () (_ BitVec 8) (select mem0 #x0000000000200442))
(define-fun drdoom_leaf_2306 () (_ BitVec 8) (select mem0 #x0000000000200443))
(define-fun drdoom_leaf_2309 () (_ BitVec 8) (select mem0 #x0000000000200444))
(define-fun drdoom_leaf_2312 () (_ BitVec 8) (select mem0 #x0000000000200445))
(define-fun drdoom_leaf_2315 () (_ BitVec 8) (select mem0 #x0000000000200446))
(define-fun drdoom_leaf_2318 () (_ BitVec 8) (select mem0 #x0000000000200447))
(define-fun drdoom_leaf_2321 () (_ BitVec 8) (select mem0 #x0000000000200448))
(define-fun drdoom_leaf_2324 () (_ BitVec 8) (select mem0 #x0000000000200449))
(define-fun drdoom_leaf_2327 () (_ BitVec 8) (select mem0 #x000000000020044a))
(define-fun drdoom_leaf_2330 () (_ BitVec 8) (select mem0 #x000000000020044b))
(define-fun drdoom_leaf_2333 () (_ BitVec 8) (select mem0 #x000000000020044c))
(define-fun drdoom_leaf_2336 () (_ BitVec 8) (select mem0 #x000000000020044d))
(define-fun drdoom_leaf_2339 () (_ BitVec 8) (select mem0 #x000000000020044e))
(define-fun drdoom_leaf_2342 () (_ BitVec 8) (select mem0 #x000000000020044f))
(define-fun drdoom_leaf_2345 () (_ BitVec 8) (select mem0 #x0000000000200450))
(define-fun drdoom_leaf_2348 () (_ BitVec 8) (select mem0 #x0000000000200451))
(define-fun drdoom_leaf_2351 () (_ BitVec 8) (select mem0 #x0000000000200452))
(define-fun drdoom_leaf_2354 () (_ BitVec 8) (select mem0 #x0000000000200453))
(define-fun drdoom_leaf_2357 () (_ BitVec 8) (select mem0 #x0000000000200454))
(define-fun drdoom_leaf_2360 () (_ BitVec 8) (select mem0 #x0000000000200455))
(define-fun drdoom_leaf_2363 () (_ BitVec 8) (select mem0 #x0000000000200456))
(define-fun drdoom_leaf_2366 () (_ BitVec 8) (select mem0 #x0000000000200457))
(define-fun drdoom_leaf_2369 () (_ BitVec 8) (select mem0 #x0000000000200458))
(define-fun drdoom_leaf_2372 () (_ BitVec 8) (select mem0 #x0000000000200459))
(define-fun drdoom_leaf_2375 () (_ BitVec 8) (select mem0 #x000000000020045a))
(define-fun drdoom_leaf_2378 () (_ BitVec 8) (select mem0 #x000000000020045b))
(define-fun drdoom_leaf_2381 () (_ BitVec 8) (select mem0 #x000000000020045c))
(define-fun drdoom_leaf_2384 () (_ BitVec 8) (select mem0 #x000000000020045d))
(define-fun drdoom_leaf_2387 () (_ BitVec 8) (select mem0 #x000000000020045e))
(define-fun drdoom_leaf_2390 () (_ BitVec 8) (select mem0 #x000000000020045f))
(define-fun drdoom_leaf_2393 () (_ BitVec 8) (select mem0 #x0000000000200460))
(define-fun drdoom_leaf_2396 () (_ BitVec 8) (select mem0 #x0000000000200461))
(define-fun drdoom_leaf_2399 () (_ BitVec 8) (select mem0 #x0000000000200462))
(define-fun drdoom_leaf_2402 () (_ BitVec 8) (select mem0 #x0000000000200463))
(define-fun drdoom_leaf_2405 () (_ BitVec 8) (select mem0 #x0000000000200464))
(define-fun drdoom_leaf_2408 () (_ BitVec 8) (select mem0 #x0000000000200465))
(define-fun drdoom_leaf_2411 () (_ BitVec 8) (select mem0 #x0000000000200466))
(define-fun drdoom_leaf_2414 () (_ BitVec 8) (select mem0 #x0000000000200467))
(define-fun drdoom_leaf_2417 () (_ BitVec 8) (select mem0 #x0000000000200468))
(define-fun drdoom_leaf_2420 () (_ BitVec 8) (select mem0 #x0000000000200469))
(define-fun drdoom_leaf_2423 () (_ BitVec 8) (select mem0 #x000000000020046a))
(define-fun drdoom_leaf_2426 () (_ BitVec 8) (select mem0 #x000000000020046b))
(define-fun drdoom_leaf_2429 () (_ BitVec 8) (select mem0 #x000000000020046c))
(define-fun drdoom_leaf_2432 () (_ BitVec 8) (select mem0 #x000000000020046d))
(define-fun drdoom_leaf_2435 () (_ BitVec 8) (select mem0 #x000000000020046e))
(define-fun drdoom_leaf_2438 () (_ BitVec 8) (select mem0 #x000000000020046f))
(define-fun drdoom_leaf_2441 () (_ BitVec 8) (select mem0 #x0000000000200470))
(define-fun drdoom_leaf_2444 () (_ BitVec 8) (select mem0 #x0000000000200471))
(define-fun drdoom_leaf_2447 () (_ BitVec 8) (select mem0 #x0000000000200472))
(define-fun drdoom_leaf_2450 () (_ BitVec 8) (select mem0 #x0000000000200473))
(define-fun drdoom_leaf_2453 () (_ BitVec 8) (select mem0 #x0000000000200474))
(define-fun drdoom_leaf_2456 () (_ BitVec 8) (select mem0 #x0000000000200475))
(define-fun drdoom_leaf_2459 () (_ BitVec 8) (select mem0 #x0000000000200476))
(define-fun drdoom_leaf_2462 () (_ BitVec 8) (select mem0 #x0000000000200477))
(define-fun drdoom_leaf_2465 () (_ BitVec 8) (select mem0 #x0000000000200478))
(define-fun drdoom_leaf_2468 () (_ BitVec 8) (select mem0 #x0000000000200479))
(define-fun drdoom_leaf_2471 () (_ BitVec 8) (select mem0 #x000000000020047a))
(define-fun drdoom_leaf_2474 () (_ BitVec 8) (select mem0 #x000000000020047b))
(define-fun drdoom_leaf_2477 () (_ BitVec 8) (select mem0 #x000000000020047c))
(define-fun drdoom_leaf_2480 () (_ BitVec 8) (select mem0 #x000000000020047d))
(define-fun drdoom_leaf_2483 () (_ BitVec 8) (select mem0 #x000000000020047e))
(define-fun drdoom_leaf_2486 () (_ BitVec 8) (select mem0 #x000000000020047f))
(define-fun drdoom_leaf_2489 () (_ BitVec 8) (select mem0 #x0000000000200480))
(define-fun drdoom_leaf_2492 () (_ BitVec 8) (select mem0 #x0000000000200481))
(define-fun drdoom_leaf_2495 () (_ BitVec 8) (select mem0 #x0000000000200482))
(define-fun drdoom_leaf_2498 () (_ BitVec 8) (select mem0 #x0000000000200483))
(define-fun drdoom_leaf_2501 () (_ BitVec 8) (select mem0 #x0000000000200484))
(define-fun drdoom_leaf_2504 () (_ BitVec 8) (select mem0 #x0000000000200485))
(define-fun drdoom_leaf_2507 () (_ BitVec 8) (select mem0 #x0000000000200486))
(define-fun drdoom_leaf_2510 () (_ BitVec 8) (select mem0 #x0000000000200487))
(define-fun drdoom_leaf_2513 () (_ BitVec 8) (select mem0 #x0000000000200488))
(define-fun drdoom_leaf_2516 () (_ BitVec 8) (select mem0 #x0000000000200489))
(define-fun drdoom_leaf_2519 () (_ BitVec 8) (select mem0 #x000000000020048a))
(define-fun drdoom_leaf_2522 () (_ BitVec 8) (select mem0 #x000000000020048b))
(define-fun drdoom_leaf_2525 () (_ BitVec 8) (select mem0 #x000000000020048c))
(define-fun drdoom_leaf_2528 () (_ BitVec 8) (select mem0 #x000000000020048d))
(define-fun drdoom_leaf_2531 () (_ BitVec 8) (select mem0 #x000000000020048e))
(define-fun drdoom_leaf_2534 () (_ BitVec 8) (select mem0 #x000000000020048f))
(define-fun drdoom_leaf_2537 () (_ BitVec 8) (select mem0 #x0000000000200490))
(define-fun drdoom_leaf_2540 () (_ BitVec 8) (select mem0 #x0000000000200491))
(define-fun drdoom_leaf_2543 () (_ BitVec 8) (select mem0 #x0000000000200492))
(define-fun drdoom_leaf_2546 () (_ BitVec 8) (select mem0 #x0000000000200493))
(define-fun drdoom_leaf_2549 () (_ BitVec 8) (select mem0 #x0000000000200494))
(define-fun drdoom_leaf_2552 () (_ BitVec 8) (select mem0 #x0000000000200495))
(define-fun drdoom_leaf_2555 () (_ BitVec 8) (select mem0 #x0000000000200496))
(define-fun drdoom_leaf_2558 () (_ BitVec 8) (select mem0 #x0000000000200497))
(define-fun drdoom_leaf_2561 () (_ BitVec 8) (select mem0 #x0000000000200498))
(define-fun drdoom_leaf_2564 () (_ BitVec 8) (select mem0 #x0000000000200499))
(define-fun drdoom_leaf_2567 () (_ BitVec 8) (select mem0 #x000000000020049a))
(define-fun drdoom_leaf_2570 () (_ BitVec 8) (select mem0 #x000000000020049b))
(define-fun drdoom_leaf_2573 () (_ BitVec 8) (select mem0 #x000000000020049c))
(define-fun drdoom_leaf_2576 () (_ BitVec 8) (select mem0 #x000000000020049d))
(define-fun drdoom_leaf_2579 () (_ BitVec 8) (select mem0 #x000000000020049e))
(define-fun drdoom_leaf_2582 () (_ BitVec 8) (select mem0 #x000000000020049f))
(define-fun drdoom_leaf_2585 () (_ BitVec 8) (select mem0 #x00000000002004a0))
(define-fun drdoom_leaf_2588 () (_ BitVec 8) (select mem0 #x00000000002004a1))
(define-fun drdoom_leaf_2591 () (_ BitVec 8) (select mem0 #x00000000002004a2))
(define-fun drdoom_leaf_2594 () (_ BitVec 8) (select mem0 #x00000000002004a3))
(define-fun drdoom_leaf_2597 () (_ BitVec 8) (select mem0 #x00000000002004a4))
(define-fun drdoom_leaf_2600 () (_ BitVec 8) (select mem0 #x00000000002004a5))
(define-fun drdoom_leaf_2603 () (_ BitVec 8) (select mem0 #x00000000002004a6))
(define-fun drdoom_leaf_2606 () (_ BitVec 8) (select mem0 #x00000000002004a7))
(define-fun drdoom_leaf_2609 () (_ BitVec 8) (select mem0 #x00000000002004a8))
(define-fun drdoom_leaf_2612 () (_ BitVec 8) (select mem0 #x00000000002004a9))
(define-fun drdoom_leaf_2615 () (_ BitVec 8) (select mem0 #x00000000002004aa))
(define-fun drdoom_leaf_2618 () (_ BitVec 8) (select mem0 #x00000000002004ab))
(define-fun drdoom_leaf_2621 () (_ BitVec 8) (select mem0 #x00000000002004ac))
(define-fun drdoom_leaf_2624 () (_ BitVec 8) (select mem0 #x00000000002004ad))
(define-fun drdoom_leaf_2627 () (_ BitVec 8) (select mem0 #x00000000002004ae))
(define-fun drdoom_leaf_2630 () (_ BitVec 8) (select mem0 #x00000000002004af))
(define-fun drdoom_leaf_2633 () (_ BitVec 8) (select mem0 #x00000000002004b0))
(define-fun drdoom_leaf_2636 () (_ BitVec 8) (select mem0 #x00000000002004b1))
(define-fun drdoom_leaf_2639 () (_ BitVec 8) (select mem0 #x00000000002004b2))
(define-fun drdoom_leaf_2642 () (_ BitVec 8) (select mem0 #x00000000002004b3))
(define-fun drdoom_leaf_2645 () (_ BitVec 8) (select mem0 #x00000000002004b4))
(define-fun drdoom_leaf_2648 () (_ BitVec 8) (select mem0 #x00000000002004b5))
(define-fun drdoom_leaf_2651 () (_ BitVec 8) (select mem0 #x00000000002004b6))
(define-fun drdoom_leaf_2654 () (_ BitVec 8) (select mem0 #x00000000002004b7))
(define-fun drdoom_leaf_2657 () (_ BitVec 8) (select mem0 #x00000000002004b8))
(define-fun drdoom_leaf_2660 () (_ BitVec 8) (select mem0 #x00000000002004b9))
(define-fun drdoom_leaf_2663 () (_ BitVec 8) (select mem0 #x00000000002004ba))
(define-fun drdoom_leaf_2666 () (_ BitVec 8) (select mem0 #x00000000002004bb))
(define-fun drdoom_leaf_2669 () (_ BitVec 8) (select mem0 #x00000000002004bc))
(define-fun drdoom_leaf_2672 () (_ BitVec 8) (select mem0 #x00000000002004bd))
(define-fun drdoom_leaf_2675 () (_ BitVec 8) (select mem0 #x00000000002004be))
(define-fun drdoom_leaf_2678 () (_ BitVec 8) (select mem0 #x00000000002004bf))
(define-fun drdoom_leaf_2681 () (_ BitVec 8) (select mem0 #x00000000002004c0))
(define-fun drdoom_leaf_2684 () (_ BitVec 8) (select mem0 #x00000000002004c1))
(define-fun drdoom_leaf_2687 () (_ BitVec 8) (select mem0 #x00000000002004c2))
(define-fun drdoom_leaf_2690 () (_ BitVec 8) (select mem0 #x00000000002004c3))
(define-fun drdoom_leaf_2693 () (_ BitVec 8) (select mem0 #x00000000002004c4))
(define-fun drdoom_leaf_2696 () (_ BitVec 8) (select mem0 #x00000000002004c5))
(define-fun drdoom_leaf_2699 () (_ BitVec 8) (select mem0 #x00000000002004c6))
(define-fun drdoom_leaf_2702 () (_ BitVec 8) (select mem0 #x00000000002004c7))
(define-fun drdoom_leaf_2705 () (_ BitVec 8) (select mem0 #x00000000002004c8))
(define-fun drdoom_leaf_2708 () (_ BitVec 8) (select mem0 #x00000000002004c9))
(define-fun drdoom_leaf_2711 () (_ BitVec 8) (select mem0 #x00000000002004ca))
(define-fun drdoom_leaf_2714 () (_ BitVec 8) (select mem0 #x00000000002004cb))
(define-fun drdoom_leaf_2717 () (_ BitVec 8) (select mem0 #x00000000002004cc))
(define-fun drdoom_leaf_2720 () (_ BitVec 8) (select mem0 #x00000000002004cd))
(define-fun drdoom_leaf_2723 () (_ BitVec 8) (select mem0 #x00000000002004ce))
(define-fun drdoom_leaf_2726 () (_ BitVec 8) (select mem0 #x00000000002004cf))
(define-fun drdoom_leaf_2729 () (_ BitVec 8) (select mem0 #x00000000002004d0))
(define-fun drdoom_leaf_2732 () (_ BitVec 8) (select mem0 #x00000000002004d1))
(define-fun drdoom_leaf_2735 () (_ BitVec 8) (select mem0 #x00000000002004d2))
(define-fun drdoom_leaf_2738 () (_ BitVec 8) (select mem0 #x00000000002004d3))
(define-fun drdoom_leaf_2741 () (_ BitVec 8) (select mem0 #x00000000002004d4))
(define-fun drdoom_leaf_2744 () (_ BitVec 8) (select mem0 #x00000000002004d5))
(define-fun drdoom_leaf_2747 () (_ BitVec 8) (select mem0 #x00000000002004d6))
(define-fun drdoom_leaf_2750 () (_ BitVec 8) (select mem0 #x00000000002004d7))
(define-fun drdoom_leaf_2753 () (_ BitVec 8) (select mem0 #x00000000002004d8))
(define-fun drdoom_leaf_2756 () (_ BitVec 8) (select mem0 #x00000000002004d9))
(define-fun drdoom_leaf_2759 () (_ BitVec 8) (select mem0 #x00000000002004da))
(define-fun drdoom_leaf_2762 () (_ BitVec 8) (select mem0 #x00000000002004db))
(define-fun drdoom_leaf_2765 () (_ BitVec 8) (select mem0 #x00000000002004dc))
(define-fun drdoom_leaf_2768 () (_ BitVec 8) (select mem0 #x00000000002004dd))
(define-fun drdoom_leaf_2771 () (_ BitVec 8) (select mem0 #x00000000002004de))
(define-fun drdoom_leaf_2774 () (_ BitVec 8) (select mem0 #x00000000002004df))
(define-fun drdoom_leaf_2777 () (_ BitVec 8) (select mem0 #x00000000002004e0))
(define-fun drdoom_leaf_2780 () (_ BitVec 8) (select mem0 #x00000000002004e1))
(define-fun drdoom_leaf_2783 () (_ BitVec 8) (select mem0 #x00000000002004e2))
(define-fun drdoom_leaf_2786 () (_ BitVec 8) (select mem0 #x00000000002004e3))
(define-fun drdoom_leaf_2789 () (_ BitVec 8) (select mem0 #x00000000002004e4))
(define-fun drdoom_leaf_2792 () (_ BitVec 8) (select mem0 #x00000000002004e5))
(define-fun drdoom_leaf_2795 () (_ BitVec 8) (select mem0 #x00000000002004e6))
(define-fun drdoom_leaf_2798 () (_ BitVec 8) (select mem0 #x00000000002004e7))
(define-fun drdoom_leaf_2801 () (_ BitVec 8) (select mem0 #x00000000002004e8))
(define-fun drdoom_leaf_2804 () (_ BitVec 8) (select mem0 #x00000000002004e9))
(define-fun drdoom_leaf_2807 () (_ BitVec 8) (select mem0 #x00000000002004ea))
(define-fun drdoom_leaf_2810 () (_ BitVec 8) (select mem0 #x00000000002004eb))
(define-fun drdoom_leaf_2813 () (_ BitVec 8) (select mem0 #x00000000002004ec))
(define-fun drdoom_leaf_2816 () (_ BitVec 8) (select mem0 #x00000000002004ed))
(define-fun drdoom_leaf_2819 () (_ BitVec 8) (select mem0 #x00000000002004ee))
(define-fun drdoom_leaf_2822 () (_ BitVec 8) (select mem0 #x00000000002004ef))
(define-fun drdoom_leaf_2825 () (_ BitVec 8) (select mem0 #x00000000002004f0))
(define-fun drdoom_leaf_2828 () (_ BitVec 8) (select mem0 #x00000000002004f1))
(define-fun drdoom_leaf_2831 () (_ BitVec 8) (select mem0 #x00000000002004f2))
(define-fun drdoom_leaf_2834 () (_ BitVec 8) (select mem0 #x00000000002004f3))
(define-fun drdoom_leaf_2837 () (_ BitVec 8) (select mem0 #x00000000002004f4))
(define-fun drdoom_leaf_2840 () (_ BitVec 8) (select mem0 #x00000000002004f5))
(define-fun drdoom_leaf_2843 () (_ BitVec 8) (select mem0 #x00000000002004f6))
(define-fun drdoom_leaf_2846 () (_ BitVec 8) (select mem0 #x00000000002004f7))
(define-fun drdoom_leaf_2849 () (_ BitVec 8) (select mem0 #x00000000002004f8))
(define-fun drdoom_leaf_2852 () (_ BitVec 8) (select mem0 #x00000000002004f9))
(define-fun drdoom_leaf_2855 () (_ BitVec 8) (select mem0 #x00000000002004fa))
(define-fun drdoom_leaf_2858 () (_ BitVec 8) (select mem0 #x00000000002004fb))
(define-fun drdoom_leaf_2861 () (_ BitVec 8) (select mem0 #x00000000002004fc))
(define-fun drdoom_leaf_2864 () (_ BitVec 8) (select mem0 #x00000000002004fd))
(define-fun drdoom_leaf_2867 () (_ BitVec 8) (select mem0 #x00000000002004fe))
(define-fun drdoom_leaf_2870 () (_ BitVec 8) (select mem0 #x00000000002004ff))
(define-fun drdoom_leaf_2873 () (_ BitVec 8) (select mem0 #x0000000000200500))
(define-fun drdoom_leaf_2876 () (_ BitVec 8) (select mem0 #x0000000000200501))
(define-fun drdoom_leaf_2879 () (_ BitVec 8) (select mem0 #x0000000000200502))
(define-fun drdoom_leaf_2882 () (_ BitVec 8) (select mem0 #x0000000000200503))
(define-fun drdoom_leaf_2885 () (_ BitVec 8) (select mem0 #x0000000000200504))
(define-fun drdoom_leaf_2888 () (_ BitVec 8) (select mem0 #x0000000000200505))
(define-fun drdoom_leaf_2891 () (_ BitVec 8) (select mem0 #x0000000000200506))
(define-fun drdoom_leaf_2894 () (_ BitVec 8) (select mem0 #x0000000000200507))
(define-fun drdoom_leaf_2897 () (_ BitVec 8) (select mem0 #x0000000000200508))
(define-fun drdoom_leaf_2900 () (_ BitVec 8) (select mem0 #x0000000000200509))
(define-fun drdoom_leaf_2903 () (_ BitVec 8) (select mem0 #x000000000020050a))
(define-fun drdoom_leaf_2906 () (_ BitVec 8) (select mem0 #x000000000020050b))
(define-fun drdoom_leaf_2909 () (_ BitVec 8) (select mem0 #x000000000020050c))
(define-fun drdoom_leaf_2912 () (_ BitVec 8) (select mem0 #x000000000020050d))
(define-fun drdoom_leaf_2915 () (_ BitVec 8) (select mem0 #x000000000020050e))
(define-fun drdoom_leaf_2918 () (_ BitVec 8) (select mem0 #x000000000020050f))
(define-fun drdoom_leaf_2921 () (_ BitVec 8) (select mem0 #x0000000000200510))
(define-fun drdoom_leaf_2924 () (_ BitVec 8) (select mem0 #x0000000000200511))
(define-fun drdoom_leaf_2927 () (_ BitVec 8) (select mem0 #x0000000000200512))
(define-fun drdoom_leaf_2930 () (_ BitVec 8) (select mem0 #x0000000000200513))
(define-fun drdoom_leaf_2933 () (_ BitVec 8) (select mem0 #x0000000000200514))
(define-fun drdoom_leaf_2936 () (_ BitVec 8) (select mem0 #x0000000000200515))
(define-fun drdoom_leaf_2939 () (_ BitVec 8) (select mem0 #x0000000000200516))
(define-fun drdoom_leaf_2942 () (_ BitVec 8) (select mem0 #x0000000000200517))
(define-fun drdoom_leaf_2945 () (_ BitVec 8) (select mem0 #x0000000000200518))
(define-fun drdoom_leaf_2948 () (_ BitVec 8) (select mem0 #x0000000000200519))
(define-fun drdoom_leaf_2951 () (_ BitVec 8) (select mem0 #x000000000020051a))
(define-fun drdoom_leaf_2954 () (_ BitVec 8) (select mem0 #x000000000020051b))
(define-fun drdoom_leaf_2957 () (_ BitVec 8) (select mem0 #x000000000020051c))
(define-fun drdoom_leaf_2960 () (_ BitVec 8) (select mem0 #x000000000020051d))
(define-fun drdoom_leaf_2963 () (_ BitVec 8) (select mem0 #x000000000020051e))
(define-fun drdoom_leaf_2966 () (_ BitVec 8) (select mem0 #x000000000020051f))
(define-fun drdoom_leaf_2969 () (_ BitVec 8) (select mem0 #x0000000000200520))
(define-fun drdoom_leaf_2972 () (_ BitVec 8) (select mem0 #x0000000000200521))
(define-fun drdoom_leaf_2975 () (_ BitVec 8) (select mem0 #x0000000000200522))
(define-fun drdoom_leaf_2978 () (_ BitVec 8) (select mem0 #x0000000000200523))
(define-fun drdoom_leaf_2981 () (_ BitVec 8) (select mem0 #x0000000000200524))
(define-fun drdoom_leaf_2984 () (_ BitVec 8) (select mem0 #x0000000000200525))
(define-fun drdoom_leaf_2987 () (_ BitVec 8) (select mem0 #x0000000000200526))
(define-fun drdoom_leaf_2990 () (_ BitVec 8) (select mem0 #x0000000000200527))
(define-fun drdoom_leaf_2993 () (_ BitVec 8) (select mem0 #x0000000000200528))
(define-fun drdoom_leaf_2996 () (_ BitVec 8) (select mem0 #x0000000000200529))
(define-fun drdoom_leaf_2999 () (_ BitVec 8) (select mem0 #x000000000020052a))
(define-fun drdoom_leaf_3002 () (_ BitVec 8) (select mem0 #x000000000020052b))
(define-fun drdoom_leaf_3005 () (_ BitVec 8) (select mem0 #x000000000020052c))
(define-fun drdoom_leaf_3008 () (_ BitVec 8) (select mem0 #x000000000020052d))
(define-fun drdoom_leaf_3011 () (_ BitVec 8) (select mem0 #x000000000020052e))
(define-fun drdoom_leaf_3014 () (_ BitVec 8) (select mem0 #x000000000020052f))
(define-fun drdoom_leaf_3017 () (_ BitVec 8) (select mem0 #x0000000000200530))
(define-fun drdoom_leaf_3020 () (_ BitVec 8) (select mem0 #x0000000000200531))
(define-fun drdoom_leaf_3023 () (_ BitVec 8) (select mem0 #x0000000000200532))
(define-fun drdoom_leaf_3026 () (_ BitVec 8) (select mem0 #x0000000000200533))
(define-fun drdoom_leaf_3029 () (_ BitVec 8) (select mem0 #x0000000000200534))
(define-fun drdoom_leaf_3032 () (_ BitVec 8) (select mem0 #x0000000000200535))
(define-fun drdoom_leaf_3035 () (_ BitVec 8) (select mem0 #x0000000000200536))
(define-fun drdoom_leaf_3038 () (_ BitVec 8) (select mem0 #x0000000000200537))
(define-fun drdoom_leaf_3041 () (_ BitVec 8) (select mem0 #x0000000000200538))
(define-fun drdoom_leaf_3044 () (_ BitVec 8) (select mem0 #x0000000000200539))
(define-fun drdoom_leaf_3047 () (_ BitVec 8) (select mem0 #x000000000020053a))
(define-fun drdoom_leaf_3050 () (_ BitVec 8) (select mem0 #x000000000020053b))
(define-fun drdoom_leaf_3053 () (_ BitVec 8) (select mem0 #x000000000020053c))
(define-fun drdoom_leaf_3056 () (_ BitVec 8) (select mem0 #x000000000020053d))
(define-fun drdoom_leaf_3059 () (_ BitVec 8) (select mem0 #x000000000020053e))
(define-fun drdoom_leaf_3062 () (_ BitVec 8) (select mem0 #x000000000020053f))
(define-fun drdoom_leaf_3065 () (_ BitVec 8) (select mem0 #x0000000000200540))
(define-fun drdoom_leaf_3068 () (_ BitVec 8) (select mem0 #x0000000000200541))
(define-fun drdoom_leaf_3071 () (_ BitVec 8) (select mem0 #x0000000000200542))
(define-fun drdoom_leaf_3074 () (_ BitVec 8) (select mem0 #x0000000000200543))
(define-fun drdoom_leaf_3077 () (_ BitVec 8) (select mem0 #x0000000000200544))
(define-fun drdoom_leaf_3080 () (_ BitVec 8) (select mem0 #x0000000000200545))
(define-fun drdoom_leaf_3083 () (_ BitVec 8) (select mem0 #x0000000000200546))
(define-fun drdoom_leaf_3086 () (_ BitVec 8) (select mem0 #x0000000000200547))
(define-fun drdoom_leaf_3089 () (_ BitVec 8) (select mem0 #x0000000000200548))
(define-fun drdoom_leaf_3092 () (_ BitVec 8) (select mem0 #x0000000000200549))
(define-fun drdoom_leaf_3095 () (_ BitVec 8) (select mem0 #x000000000020054a))
(define-fun drdoom_leaf_3098 () (_ BitVec 8) (select mem0 #x000000000020054b))
(define-fun drdoom_leaf_3101 () (_ BitVec 8) (select mem0 #x000000000020054c))
(define-fun drdoom_leaf_3104 () (_ BitVec 8) (select mem0 #x000000000020054d))
(define-fun drdoom_leaf_3107 () (_ BitVec 8) (select mem0 #x000000000020054e))
(define-fun drdoom_leaf_3110 () (_ BitVec 8) (select mem0 #x000000000020054f))
(define-fun drdoom_leaf_3113 () (_ BitVec 8) (select mem0 #x0000000000200550))
(define-fun drdoom_leaf_3116 () (_ BitVec 8) (select mem0 #x0000000000200551))
(define-fun drdoom_leaf_3119 () (_ BitVec 8) (select mem0 #x0000000000200552))
(define-fun drdoom_leaf_3122 () (_ BitVec 8) (select mem0 #x0000000000200553))
(define-fun drdoom_leaf_3125 () (_ BitVec 8) (select mem0 #x0000000000200554))
(define-fun drdoom_leaf_3128 () (_ BitVec 8) (select mem0 #x0000000000200555))
(define-fun drdoom_leaf_3131 () (_ BitVec 8) (select mem0 #x0000000000200556))
(define-fun drdoom_leaf_3134 () (_ BitVec 8) (select mem0 #x0000000000200557))
(define-fun drdoom_leaf_3137 () (_ BitVec 8) (select mem0 #x0000000000200558))
(define-fun drdoom_leaf_3140 () (_ BitVec 8) (select mem0 #x0000000000200559))
(define-fun drdoom_leaf_3143 () (_ BitVec 8) (select mem0 #x000000000020055a))
(define-fun drdoom_leaf_3146 () (_ BitVec 8) (select mem0 #x000000000020055b))
(define-fun drdoom_leaf_3149 () (_ BitVec 8) (select mem0 #x000000000020055c))
(define-fun drdoom_leaf_3152 () (_ BitVec 8) (select mem0 #x000000000020055d))
(define-fun drdoom_leaf_3155 () (_ BitVec 8) (select mem0 #x000000000020055e))
(define-fun drdoom_leaf_3158 () (_ BitVec 8) (select mem0 #x000000000020055f))
(define-fun drdoom_leaf_3161 () (_ BitVec 8) (select mem0 #x0000000000200560))
(define-fun drdoom_leaf_3164 () (_ BitVec 8) (select mem0 #x0000000000200561))
(define-fun drdoom_leaf_3167 () (_ BitVec 8) (select mem0 #x0000000000200562))
(define-fun drdoom_leaf_3170 () (_ BitVec 8) (select mem0 #x0000000000200563))
(define-fun drdoom_leaf_3173 () (_ BitVec 8) (select mem0 #x0000000000200564))
(define-fun drdoom_leaf_3176 () (_ BitVec 8) (select mem0 #x0000000000200565))
(define-fun drdoom_leaf_3179 () (_ BitVec 8) (select mem0 #x0000000000200566))
(define-fun drdoom_leaf_3182 () (_ BitVec 8) (select mem0 #x0000000000200567))
(define-fun drdoom_leaf_3185 () (_ BitVec 8) (select mem0 #x0000000000200568))
(define-fun drdoom_leaf_3188 () (_ BitVec 8) (select mem0 #x0000000000200569))
(define-fun drdoom_leaf_3191 () (_ BitVec 8) (select mem0 #x000000000020056a))
(define-fun drdoom_leaf_3194 () (_ BitVec 8) (select mem0 #x000000000020056b))
(define-fun drdoom_leaf_3197 () (_ BitVec 8) (select mem0 #x000000000020056c))
(define-fun drdoom_leaf_3200 () (_ BitVec 8) (select mem0 #x000000000020056d))
(define-fun drdoom_leaf_3203 () (_ BitVec 8) (select mem0 #x000000000020056e))
(define-fun drdoom_leaf_3206 () (_ BitVec 8) (select mem0 #x000000000020056f))
(define-fun drdoom_leaf_3209 () (_ BitVec 8) (select mem0 #x0000000000200570))
(define-fun drdoom_leaf_3212 () (_ BitVec 8) (select mem0 #x0000000000200571))
(define-fun drdoom_leaf_3215 () (_ BitVec 8) (select mem0 #x0000000000200572))
(define-fun drdoom_leaf_3218 () (_ BitVec 8) (select mem0 #x0000000000200573))
(define-fun drdoom_leaf_3221 () (_ BitVec 8) (select mem0 #x0000000000200574))
(define-fun drdoom_leaf_3224 () (_ BitVec 8) (select mem0 #x0000000000200575))
(define-fun drdoom_leaf_3227 () (_ BitVec 8) (select mem0 #x0000000000200576))
(define-fun drdoom_leaf_3230 () (_ BitVec 8) (select mem0 #x0000000000200577))
(define-fun drdoom_leaf_3233 () (_ BitVec 8) (select mem0 #x0000000000200578))
(define-fun drdoom_leaf_3236 () (_ BitVec 8) (select mem0 #x0000000000200579))
(define-fun drdoom_leaf_3239 () (_ BitVec 8) (select mem0 #x000000000020057a))
(define-fun drdoom_leaf_3242 () (_ BitVec 8) (select mem0 #x000000000020057b))
(define-fun drdoom_leaf_3245 () (_ BitVec 8) (select mem0 #x000000000020057c))
(define-fun drdoom_leaf_3248 () (_ BitVec 8) (select mem0 #x000000000020057d))
(define-fun drdoom_leaf_3251 () (_ BitVec 8) (select mem0 #x000000000020057e))
(define-fun drdoom_leaf_3254 () (_ BitVec 8) (select mem0 #x000000000020057f))
(define-fun drdoom_leaf_3257 () (_ BitVec 8) (select mem0 #x0000000000200580))
(define-fun drdoom_leaf_3260 () (_ BitVec 8) (select mem0 #x0000000000200581))
(define-fun drdoom_leaf_3263 () (_ BitVec 8) (select mem0 #x0000000000200582))
(define-fun drdoom_leaf_3266 () (_ BitVec 8) (select mem0 #x0000000000200583))
(define-fun drdoom_leaf_3269 () (_ BitVec 8) (select mem0 #x0000000000200584))
(define-fun drdoom_leaf_3272 () (_ BitVec 8) (select mem0 #x0000000000200585))
(define-fun drdoom_leaf_3275 () (_ BitVec 8) (select mem0 #x0000000000200586))
(define-fun drdoom_leaf_3278 () (_ BitVec 8) (select mem0 #x0000000000200587))
(define-fun drdoom_leaf_3281 () (_ BitVec 8) (select mem0 #x0000000000200588))
(define-fun drdoom_leaf_3284 () (_ BitVec 8) (select mem0 #x0000000000200589))
(define-fun drdoom_leaf_3287 () (_ BitVec 8) (select mem0 #x000000000020058a))
(define-fun drdoom_leaf_3290 () (_ BitVec 8) (select mem0 #x000000000020058b))
(define-fun drdoom_leaf_3293 () (_ BitVec 8) (select mem0 #x000000000020058c))
(define-fun drdoom_leaf_3296 () (_ BitVec 8) (select mem0 #x000000000020058d))
(define-fun drdoom_leaf_3299 () (_ BitVec 8) (select mem0 #x000000000020058e))
(define-fun drdoom_leaf_3302 () (_ BitVec 8) (select mem0 #x000000000020058f))
(define-fun drdoom_leaf_3305 () (_ BitVec 8) (select mem0 #x0000000000200590))
(define-fun drdoom_leaf_3309 () (_ BitVec 8) (select mem0 #x0000000000200591))
(define-fun drdoom_leaf_3312 () (_ BitVec 8) (select mem0 #x0000000000200592))
(define-fun drdoom_leaf_3315 () (_ BitVec 8) (select mem0 #x0000000000200593))
(define-fun drdoom_leaf_3318 () (_ BitVec 8) (select mem0 #x0000000000200594))
(define-fun drdoom_leaf_3321 () (_ BitVec 8) (select mem0 #x0000000000200595))
(define-fun drdoom_leaf_3324 () (_ BitVec 8) (select mem0 #x0000000000200596))
(define-fun drdoom_leaf_3327 () (_ BitVec 8) (select mem0 #x0000000000200597))
(define-fun drdoom_leaf_3330 () (_ BitVec 8) (select mem0 #x0000000000200598))
(define-fun drdoom_leaf_3333 () (_ BitVec 8) (select mem0 #x0000000000200599))
(define-fun drdoom_leaf_3336 () (_ BitVec 8) (select mem0 #x000000000020059a))
(define-fun drdoom_leaf_3339 () (_ BitVec 8) (select mem0 #x000000000020059b))
(define-fun drdoom_leaf_3342 () (_ BitVec 8) (select mem0 #x000000000020059c))
(define-fun drdoom_leaf_3345 () (_ BitVec 8) (select mem0 #x000000000020059d))
(define-fun drdoom_leaf_3348 () (_ BitVec 8) (select mem0 #x000000000020059e))
(define-fun drdoom_leaf_3351 () (_ BitVec 8) (select mem0 #x000000000020059f))
(define-fun drdoom_leaf_3354 () (_ BitVec 8) (select mem0 #x00000000002005a0))
(define-fun drdoom_leaf_3357 () (_ BitVec 8) (select mem0 #x00000000002005a1))
(define-fun drdoom_leaf_3360 () (_ BitVec 8) (select mem0 #x00000000002005a2))
(define-fun drdoom_leaf_3363 () (_ BitVec 8) (select mem0 #x00000000002005a3))
(define-fun drdoom_leaf_3366 () (_ BitVec 8) (select mem0 #x00000000002005a4))
(define-fun drdoom_leaf_3369 () (_ BitVec 8) (select mem0 #x00000000002005a5))
(define-fun drdoom_leaf_3372 () (_ BitVec 8) (select mem0 #x00000000002005a6))
(define-fun drdoom_leaf_3375 () (_ BitVec 8) (select mem0 #x00000000002005a7))
(define-fun drdoom_leaf_3378 () (_ BitVec 8) (select mem0 #x00000000002005a8))
(define-fun drdoom_leaf_3381 () (_ BitVec 8) (select mem0 #x00000000002005a9))
(define-fun drdoom_leaf_3384 () (_ BitVec 8) (select mem0 #x00000000002005aa))
(define-fun drdoom_leaf_3387 () (_ BitVec 8) (select mem0 #x00000000002005ab))
(define-fun drdoom_leaf_3390 () (_ BitVec 8) (select mem0 #x00000000002005ac))
(define-fun drdoom_leaf_3393 () (_ BitVec 8) (select mem0 #x00000000002005ad))
(define-fun drdoom_leaf_3396 () (_ BitVec 8) (select mem0 #x00000000002005ae))
(define-fun drdoom_leaf_3399 () (_ BitVec 8) (select mem0 #x00000000002005af))
(define-fun drdoom_leaf_3402 () (_ BitVec 8) (select mem0 #x00000000002005b0))
(define-fun drdoom_leaf_3406 () (_ BitVec 8) (select mem0 #x00000000002005b1))
(define-fun drdoom_leaf_3409 () (_ BitVec 8) (select mem0 #x00000000002005b2))
(define-fun drdoom_leaf_3412 () (_ BitVec 8) (select mem0 #x00000000002005b3))
(define-fun drdoom_leaf_3415 () (_ BitVec 8) (select mem0 #x00000000002005b4))
(define-fun drdoom_leaf_3418 () (_ BitVec 8) (select mem0 #x00000000002005b5))
(define-fun drdoom_leaf_3421 () (_ BitVec 8) (select mem0 #x00000000002005b6))
(define-fun drdoom_leaf_3424 () (_ BitVec 8) (select mem0 #x00000000002005b7))
(define-fun drdoom_leaf_3427 () (_ BitVec 8) (select mem0 #x00000000002005b8))
(define-fun drdoom_leaf_3430 () (_ BitVec 8) (select mem0 #x00000000002005b9))
(define-fun drdoom_leaf_3433 () (_ BitVec 8) (select mem0 #x00000000002005ba))
(define-fun drdoom_leaf_3436 () (_ BitVec 8) (select mem0 #x00000000002005bb))
(define-fun drdoom_leaf_3439 () (_ BitVec 8) (select mem0 #x00000000002005bc))
(define-fun drdoom_leaf_3442 () (_ BitVec 8) (select mem0 #x00000000002005bd))
(define-fun drdoom_leaf_3445 () (_ BitVec 8) (select mem0 #x00000000002005be))
(define-fun drdoom_leaf_3448 () (_ BitVec 8) (select mem0 #x00000000002005bf))
(define-fun drdoom_leaf_3451 () (_ BitVec 8) (select mem0 #x00000000002005c0))
(define-fun drdoom_leaf_3454 () (_ BitVec 8) (select mem0 #x00000000002005c1))
(define-fun drdoom_leaf_3457 () (_ BitVec 8) (select mem0 #x00000000002005c2))
(define-fun drdoom_leaf_3460 () (_ BitVec 8) (select mem0 #x00000000002005c3))
(define-fun drdoom_leaf_3463 () (_ BitVec 8) (select mem0 #x00000000002005c4))
(define-fun drdoom_leaf_3466 () (_ BitVec 8) (select mem0 #x00000000002005c5))
(define-fun drdoom_leaf_3469 () (_ BitVec 8) (select mem0 #x00000000002005c6))
(define-fun drdoom_leaf_3472 () (_ BitVec 8) (select mem0 #x00000000002005c7))
(define-fun drdoom_leaf_3475 () (_ BitVec 8) (select mem0 #x00000000002005c8))
(define-fun drdoom_leaf_3478 () (_ BitVec 8) (select mem0 #x00000000002005c9))
(define-fun drdoom_leaf_3481 () (_ BitVec 8) (select mem0 #x00000000002005ca))
(define-fun drdoom_leaf_3484 () (_ BitVec 8) (select mem0 #x00000000002005cb))
(define-fun drdoom_leaf_3487 () (_ BitVec 8) (select mem0 #x00000000002005cc))
(define-fun drdoom_leaf_3490 () (_ BitVec 8) (select mem0 #x00000000002005cd))
(define-fun drdoom_leaf_3493 () (_ BitVec 8) (select mem0 #x00000000002005ce))
(define-fun drdoom_leaf_3496 () (_ BitVec 8) (select mem0 #x00000000002005cf))
(define-fun drdoom_leaf_3499 () (_ BitVec 8) (select mem0 #x00000000002005d0))
(define-fun drdoom_leaf_3502 () (_ BitVec 8) (select mem0 #x00000000002005d1))
(define-fun drdoom_leaf_3505 () (_ BitVec 8) (select mem0 #x00000000002005d2))
(define-fun drdoom_leaf_3508 () (_ BitVec 8) (select mem0 #x00000000002005d3))
(define-fun drdoom_leaf_3511 () (_ BitVec 8) (select mem0 #x00000000002005d4))
(define-fun drdoom_leaf_3514 () (_ BitVec 8) (select mem0 #x00000000002005d5))
(define-fun drdoom_leaf_3517 () (_ BitVec 8) (select mem0 #x00000000002005d6))
(define-fun drdoom_leaf_3520 () (_ BitVec 8) (select mem0 #x00000000002005d7))
(define-fun drdoom_leaf_3523 () (_ BitVec 8) (select mem0 #x00000000002005d8))
(define-fun drdoom_leaf_3526 () (_ BitVec 8) (select mem0 #x00000000002005d9))
(define-fun drdoom_leaf_3529 () (_ BitVec 8) (select mem0 #x00000000002005da))
(define-fun drdoom_leaf_3532 () (_ BitVec 8) (select mem0 #x00000000002005db))
(define-fun drdoom_leaf_3535 () (_ BitVec 8) (select mem0 #x00000000002005dc))
(define-fun drdoom_leaf_3538 () (_ BitVec 8) (select mem0 #x00000000002005dd))
(define-fun drdoom_leaf_3541 () (_ BitVec 8) (select mem0 #x00000000002005de))
(define-fun drdoom_leaf_3544 () (_ BitVec 8) (select mem0 #x00000000002005df))
(define-fun drdoom_leaf_3547 () (_ BitVec 8) (select mem0 #x00000000002005e0))
(define-fun drdoom_leaf_3550 () (_ BitVec 8) (select mem0 #x00000000002005e1))
(define-fun drdoom_leaf_3553 () (_ BitVec 8) (select mem0 #x00000000002005e2))
(define-fun drdoom_leaf_3556 () (_ BitVec 8) (select mem0 #x00000000002005e3))
(define-fun drdoom_leaf_3559 () (_ BitVec 8) (select mem0 #x00000000002005e4))
(define-fun drdoom_leaf_3562 () (_ BitVec 8) (select mem0 #x00000000002005e5))
(define-fun drdoom_leaf_3565 () (_ BitVec 8) (select mem0 #x00000000002005e6))
(define-fun drdoom_leaf_3568 () (_ BitVec 8) (select mem0 #x00000000002005e7))
(define-fun drdoom_leaf_3571 () (_ BitVec 8) (select mem0 #x00000000002005e8))
(define-fun drdoom_leaf_3574 () (_ BitVec 8) (select mem0 #x00000000002005e9))
(define-fun drdoom_leaf_3577 () (_ BitVec 8) (select mem0 #x00000000002005ea))
(define-fun drdoom_leaf_3580 () (_ BitVec 8) (select mem0 #x00000000002005eb))
(define-fun drdoom_leaf_3583 () (_ BitVec 8) (select mem0 #x00000000002005ec))
(define-fun drdoom_leaf_3586 () (_ BitVec 8) (select mem0 #x00000000002005ed))
(define-fun drdoom_leaf_3589 () (_ BitVec 8) (select mem0 #x00000000002005ee))
(define-fun drdoom_leaf_3592 () (_ BitVec 8) (select mem0 #x00000000002005ef))
(define-fun drdoom_leaf_3595 () (_ BitVec 8) (select mem0 #x00000000002005f0))
(define-fun drdoom_leaf_3599 () (_ BitVec 8) (select mem0 #x00000000002005f1))
(define-fun drdoom_leaf_3603 () (_ BitVec 8) (select mem0 #x00000000002005f2))
(define-fun drdoom_leaf_3606 () (_ BitVec 8) (select mem0 #x00000000002005f3))
(define-fun drdoom_leaf_3609 () (_ BitVec 8) (select mem0 #x00000000002005f4))
(define-fun drdoom_leaf_3612 () (_ BitVec 8) (select mem0 #x00000000002005f5))
(define-fun drdoom_leaf_3615 () (_ BitVec 8) (select mem0 #x00000000002005f6))
(define-fun drdoom_leaf_3618 () (_ BitVec 8) (select mem0 #x00000000002005f7))
(define-fun drdoom_leaf_3621 () (_ BitVec 8) (select mem0 #x00000000002005f8))
(define-fun drdoom_leaf_3624 () (_ BitVec 8) (select mem0 #x00000000002005f9))
(define-fun drdoom_leaf_3627 () (_ BitVec 8) (select mem0 #x00000000002005fa))
(define-fun drdoom_leaf_3630 () (_ BitVec 8) (select mem0 #x00000000002005fb))
(define-fun drdoom_leaf_3633 () (_ BitVec 8) (select mem0 #x00000000002005fc))
(define-fun drdoom_leaf_3636 () (_ BitVec 8) (select mem0 #x00000000002005fd))
(define-fun drdoom_leaf_3639 () (_ BitVec 8) (select mem0 #x00000000002005fe))
(define-fun drdoom_leaf_3642 () (_ BitVec 8) (select mem0 #x00000000002005ff))
(define-fun drdoom_leaf_3645 () (_ BitVec 8) (select mem0 #x0000000000200600))
(define-fun drdoom_leaf_3648 () (_ BitVec 8) (select mem0 #x0000000000200601))
(define-fun drdoom_leaf_3651 () (_ BitVec 8) (select mem0 #x0000000000200602))
(define-fun drdoom_leaf_3654 () (_ BitVec 8) (select mem0 #x0000000000200603))
(define-fun drdoom_leaf_3657 () (_ BitVec 8) (select mem0 #x0000000000200604))
(define-fun drdoom_leaf_3660 () (_ BitVec 8) (select mem0 #x0000000000200605))
(define-fun drdoom_leaf_3663 () (_ BitVec 8) (select mem0 #x0000000000200606))
(define-fun drdoom_leaf_3666 () (_ BitVec 8) (select mem0 #x0000000000200607))
(define-fun drdoom_leaf_3669 () (_ BitVec 8) (select mem0 #x0000000000200608))
(define-fun drdoom_leaf_3672 () (_ BitVec 8) (select mem0 #x0000000000200609))
(define-fun drdoom_leaf_3675 () (_ BitVec 8) (select mem0 #x000000000020060a))
(define-fun drdoom_leaf_3678 () (_ BitVec 8) (select mem0 #x000000000020060b))
(define-fun drdoom_leaf_3681 () (_ BitVec 8) (select mem0 #x000000000020060c))
(define-fun drdoom_leaf_3684 () (_ BitVec 8) (select mem0 #x000000000020060d))
(define-fun drdoom_leaf_3687 () (_ BitVec 8) (select mem0 #x000000000020060e))
(define-fun drdoom_leaf_3690 () (_ BitVec 8) (select mem0 #x000000000020060f))
(define-fun drdoom_leaf_3693 () (_ BitVec 8) (select mem0 #x0000000000200610))
(define-fun drdoom_leaf_3697 () (_ BitVec 8) (select mem0 #x0000000000200611))
(define-fun drdoom_leaf_3700 () (_ BitVec 8) (select mem0 #x0000000000200612))
(define-fun drdoom_leaf_3703 () (_ BitVec 8) (select mem0 #x0000000000200613))
(define-fun drdoom_leaf_3706 () (_ BitVec 8) (select mem0 #x0000000000200614))
(define-fun drdoom_leaf_3709 () (_ BitVec 8) (select mem0 #x0000000000200615))
(define-fun drdoom_leaf_3712 () (_ BitVec 8) (select mem0 #x0000000000200616))
(define-fun drdoom_leaf_3715 () (_ BitVec 8) (select mem0 #x0000000000200617))
(define-fun drdoom_leaf_3718 () (_ BitVec 8) (select mem0 #x0000000000200618))
(define-fun drdoom_leaf_3721 () (_ BitVec 8) (select mem0 #x0000000000200619))
(define-fun drdoom_leaf_3724 () (_ BitVec 8) (select mem0 #x000000000020061a))
(define-fun drdoom_leaf_3727 () (_ BitVec 8) (select mem0 #x000000000020061b))
(define-fun drdoom_leaf_3730 () (_ BitVec 8) (select mem0 #x000000000020061c))
(define-fun drdoom_leaf_3733 () (_ BitVec 8) (select mem0 #x000000000020061d))
(define-fun drdoom_leaf_3736 () (_ BitVec 8) (select mem0 #x000000000020061e))
(define-fun drdoom_leaf_3739 () (_ BitVec 8) (select mem0 #x000000000020061f))
(define-fun drdoom_leaf_3742 () (_ BitVec 8) (select mem0 #x0000000000200620))
(define-fun drdoom_leaf_3746 () (_ BitVec 8) (select mem0 #x0000000000200621))
(define-fun drdoom_leaf_3749 () (_ BitVec 8) (select mem0 #x0000000000200622))
(define-fun drdoom_leaf_3752 () (_ BitVec 8) (select mem0 #x0000000000200623))
(define-fun drdoom_leaf_3755 () (_ BitVec 8) (select mem0 #x0000000000200624))
(define-fun drdoom_leaf_3758 () (_ BitVec 8) (select mem0 #x0000000000200625))
(define-fun drdoom_leaf_3761 () (_ BitVec 8) (select mem0 #x0000000000200626))
(define-fun drdoom_leaf_3764 () (_ BitVec 8) (select mem0 #x0000000000200627))
(define-fun drdoom_leaf_3767 () (_ BitVec 8) (select mem0 #x0000000000200628))
(define-fun drdoom_leaf_3771 () (_ BitVec 8) (select mem0 #x0000000000200629))
(define-fun drdoom_leaf_3774 () (_ BitVec 8) (select mem0 #x000000000020062a))
(define-fun drdoom_leaf_3777 () (_ BitVec 8) (select mem0 #x000000000020062b))
(define-fun drdoom_leaf_3780 () (_ BitVec 8) (select mem0 #x000000000020062c))
(define-fun drdoom_leaf_3783 () (_ BitVec 8) (select mem0 #x000000000020062d))
(define-fun drdoom_leaf_3786 () (_ BitVec 8) (select mem0 #x000000000020062e))
(define-fun drdoom_leaf_3789 () (_ BitVec 8) (select mem0 #x000000000020062f))
(define-fun drdoom_leaf_3792 () (_ BitVec 8) (select mem0 #x0000000000200630))
(define-fun drdoom_leaf_3796 () (_ BitVec 8) (select mem0 #x0000000000200631))
(define-fun drdoom_leaf_3800 () (_ BitVec 8) (select mem0 #x0000000000200632))
(define-fun drdoom_leaf_3803 () (_ BitVec 8) (select mem0 #x0000000000200633))
(define-fun drdoom_leaf_3806 () (_ BitVec 8) (select mem0 #x0000000000200634))
(define-fun drdoom_leaf_3809 () (_ BitVec 8) (select mem0 #x0000000000200635))
(define-fun drdoom_leaf_3812 () (_ BitVec 8) (select mem0 #x0000000000200636))
(define-fun drdoom_leaf_3815 () (_ BitVec 8) (select mem0 #x0000000000200637))
(define-fun drdoom_leaf_3818 () (_ BitVec 8) (select mem0 #x0000000000200638))
(define-fun drdoom_leaf_3821 () (_ BitVec 8) (select mem0 #x0000000000200639))
(define-fun drdoom_leaf_3824 () (_ BitVec 8) (select mem0 #x000000000020063a))
(define-fun drdoom_leaf_3827 () (_ BitVec 8) (select mem0 #x000000000020063b))
(define-fun drdoom_leaf_3830 () (_ BitVec 8) (select mem0 #x000000000020063c))
(define-fun drdoom_leaf_3833 () (_ BitVec 8) (select mem0 #x000000000020063d))
(define-fun drdoom_leaf_3836 () (_ BitVec 8) (select mem0 #x000000000020063e))
(define-fun drdoom_leaf_3839 () (_ BitVec 8) (select mem0 #x000000000020063f))
(define-fun drdoom_leaf_3842 () (_ BitVec 8) (select mem0 #x0000000000200640))
(define-fun drdoom_leaf_3846 () (_ BitVec 8) (select mem0 #x0000000000200641))
(define-fun drdoom_leaf_3849 () (_ BitVec 8) (select mem0 #x0000000000200642))
(define-fun drdoom_leaf_3852 () (_ BitVec 8) (select mem0 #x0000000000200643))
(define-fun drdoom_leaf_3855 () (_ BitVec 8) (select mem0 #x0000000000200644))
(define-fun drdoom_leaf_3858 () (_ BitVec 8) (select mem0 #x0000000000200645))
(define-fun drdoom_leaf_3861 () (_ BitVec 8) (select mem0 #x0000000000200646))
(define-fun drdoom_leaf_3864 () (_ BitVec 8) (select mem0 #x0000000000200647))
(define-fun drdoom_leaf_3867 () (_ BitVec 8) (select mem0 #x0000000000200648))
(define-fun drdoom_leaf_3871 () (_ BitVec 8) (select mem0 #x0000000000200649))
(define-fun drdoom_leaf_3874 () (_ BitVec 8) (select mem0 #x000000000020064a))
(define-fun drdoom_leaf_3877 () (_ BitVec 8) (select mem0 #x000000000020064b))
(define-fun drdoom_leaf_3880 () (_ BitVec 8) (select mem0 #x000000000020064c))
(define-fun drdoom_leaf_3883 () (_ BitVec 8) (select mem0 #x000000000020064d))
(define-fun drdoom_leaf_3886 () (_ BitVec 8) (select mem0 #x000000000020064e))
(define-fun drdoom_leaf_3889 () (_ BitVec 8) (select mem0 #x000000000020064f))
(define-fun drdoom_leaf_3892 () (_ BitVec 8) (select mem0 #x0000000000200650))
(define-fun drdoom_leaf_3896 () (_ BitVec 8) (select mem0 #x0000000000200651))
(define-fun drdoom_leaf_3899 () (_ BitVec 8) (select mem0 #x0000000000200652))
(define-fun drdoom_leaf_3902 () (_ BitVec 8) (select mem0 #x0000000000200653))
(define-fun drdoom_leaf_3905 () (_ BitVec 8) (select mem0 #x0000000000200654))
(define-fun drdoom_leaf_3908 () (_ BitVec 8) (select mem0 #x0000000000200655))
(define-fun drdoom_leaf_3911 () (_ BitVec 8) (select mem0 #x0000000000200656))
(define-fun drdoom_leaf_3914 () (_ BitVec 8) (select mem0 #x0000000000200657))
(define-fun drdoom_leaf_3917 () (_ BitVec 8) (select mem0 #x0000000000200658))
(define-fun drdoom_leaf_3921 () (_ BitVec 8) (select mem0 #x0000000000200659))
(define-fun drdoom_leaf_3924 () (_ BitVec 8) (select mem0 #x000000000020065a))
(define-fun drdoom_leaf_3927 () (_ BitVec 8) (select mem0 #x000000000020065b))
(define-fun drdoom_leaf_3930 () (_ BitVec 8) (select mem0 #x000000000020065c))
(define-fun drdoom_leaf_3933 () (_ BitVec 8) (select mem0 #x000000000020065d))
(define-fun drdoom_leaf_3936 () (_ BitVec 8) (select mem0 #x000000000020065e))
(define-fun drdoom_leaf_3939 () (_ BitVec 8) (select mem0 #x000000000020065f))
(define-fun drdoom_leaf_3942 () (_ BitVec 8) (select mem0 #x0000000000200660))
(define-fun drdoom_leaf_3945 () (_ BitVec 8) (select mem0 #x0000000000200661))
(define-fun drdoom_leaf_3948 () (_ BitVec 8) (select mem0 #x0000000000200662))
(define-fun drdoom_leaf_3951 () (_ BitVec 8) (select mem0 #x0000000000200663))
(define-fun drdoom_leaf_3954 () (_ BitVec 8) (select mem0 #x0000000000200664))
(define-fun drdoom_leaf_3957 () (_ BitVec 8) (select mem0 #x0000000000200665))
(define-fun drdoom_leaf_3960 () (_ BitVec 8) (select mem0 #x0000000000200666))
(define-fun drdoom_leaf_3963 () (_ BitVec 8) (select mem0 #x0000000000200667))
(define-fun drdoom_leaf_3966 () (_ BitVec 8) (select mem0 #x0000000000200668))
(define-fun drdoom_leaf_3969 () (_ BitVec 8) (select mem0 #x0000000000200669))
(define-fun drdoom_leaf_3972 () (_ BitVec 8) (select mem0 #x000000000020066a))
(define-fun drdoom_leaf_3975 () (_ BitVec 8) (select mem0 #x000000000020066b))
(define-fun drdoom_leaf_3978 () (_ BitVec 8) (select mem0 #x000000000020066c))
(define-fun drdoom_leaf_3981 () (_ BitVec 8) (select mem0 #x000000000020066d))
(define-fun drdoom_leaf_3984 () (_ BitVec 8) (select mem0 #x000000000020066e))
(define-fun drdoom_leaf_3987 () (_ BitVec 8) (select mem0 #x000000000020066f))
(define-fun drdoom_leaf_3990 () (_ BitVec 8) (select mem0 #x0000000000200670))
(define-fun drdoom_leaf_3993 () (_ BitVec 8) (select mem0 #x0000000000200671))
(define-fun drdoom_leaf_3996 () (_ BitVec 8) (select mem0 #x0000000000200672))
(define-fun drdoom_leaf_3999 () (_ BitVec 8) (select mem0 #x0000000000200673))
(define-fun drdoom_leaf_4002 () (_ BitVec 8) (select mem0 #x0000000000200674))
(define-fun drdoom_leaf_4005 () (_ BitVec 8) (select mem0 #x0000000000200675))
(define-fun drdoom_leaf_4008 () (_ BitVec 8) (select mem0 #x0000000000200676))
(define-fun drdoom_leaf_4011 () (_ BitVec 8) (select mem0 #x0000000000200677))
(define-fun drdoom_leaf_4014 () (_ BitVec 8) (select mem0 #x0000000000200678))
(define-fun drdoom_leaf_4017 () (_ BitVec 8) (select mem0 #x0000000000200679))
(define-fun drdoom_leaf_4020 () (_ BitVec 8) (select mem0 #x000000000020067a))
(define-fun drdoom_leaf_4023 () (_ BitVec 8) (select mem0 #x000000000020067b))
(define-fun drdoom_leaf_4026 () (_ BitVec 8) (select mem0 #x000000000020067c))
(define-fun drdoom_leaf_4029 () (_ BitVec 8) (select mem0 #x000000000020067d))
(define-fun drdoom_leaf_4032 () (_ BitVec 8) (select mem0 #x000000000020067e))
(define-fun drdoom_leaf_4035 () (_ BitVec 8) (select mem0 #x000000000020067f))
(define-fun drdoom_leaf_4038 () (_ BitVec 8) (select mem0 #x0000000000200680))
(define-fun drdoom_leaf_4041 () (_ BitVec 8) (select mem0 #x0000000000200681))
(define-fun drdoom_leaf_4044 () (_ BitVec 8) (select mem0 #x0000000000200682))
(define-fun drdoom_leaf_4047 () (_ BitVec 8) (select mem0 #x0000000000200683))
(define-fun drdoom_leaf_4050 () (_ BitVec 8) (select mem0 #x0000000000200684))
(define-fun drdoom_leaf_4053 () (_ BitVec 8) (select mem0 #x0000000000200685))
(define-fun drdoom_leaf_4056 () (_ BitVec 8) (select mem0 #x0000000000200686))
(define-fun drdoom_leaf_4059 () (_ BitVec 8) (select mem0 #x0000000000200687))
(define-fun drdoom_leaf_4062 () (_ BitVec 8) (select mem0 #x0000000000200688))
(define-fun drdoom_leaf_4065 () (_ BitVec 8) (select mem0 #x0000000000200689))
(define-fun drdoom_leaf_4068 () (_ BitVec 8) (select mem0 #x000000000020068a))
(define-fun drdoom_leaf_4071 () (_ BitVec 8) (select mem0 #x000000000020068b))
(define-fun drdoom_leaf_4074 () (_ BitVec 8) (select mem0 #x000000000020068c))
(define-fun drdoom_leaf_4077 () (_ BitVec 8) (select mem0 #x000000000020068d))
(define-fun drdoom_leaf_4080 () (_ BitVec 8) (select mem0 #x000000000020068e))
(define-fun drdoom_leaf_4083 () (_ BitVec 8) (select mem0 #x000000000020068f))
(define-fun drdoom_leaf_4086 () (_ BitVec 8) (select mem0 #x0000000000200690))
(define-fun drdoom_leaf_4089 () (_ BitVec 8) (select mem0 #x0000000000200691))
(define-fun drdoom_leaf_4092 () (_ BitVec 8) (select mem0 #x0000000000200692))
(define-fun drdoom_leaf_4095 () (_ BitVec 8) (select mem0 #x0000000000200693))
(define-fun drdoom_leaf_4098 () (_ BitVec 8) (select mem0 #x0000000000200694))
(define-fun drdoom_leaf_4101 () (_ BitVec 8) (select mem0 #x0000000000200695))
(define-fun drdoom_leaf_4104 () (_ BitVec 8) (select mem0 #x0000000000200696))
(define-fun drdoom_leaf_4107 () (_ BitVec 8) (select mem0 #x0000000000200697))
(define-fun drdoom_leaf_4110 () (_ BitVec 8) (select mem0 #x0000000000200698))
(define-fun drdoom_leaf_4113 () (_ BitVec 8) (select mem0 #x0000000000200699))
(define-fun drdoom_leaf_4116 () (_ BitVec 8) (select mem0 #x000000000020069a))
(define-fun drdoom_leaf_4119 () (_ BitVec 8) (select mem0 #x000000000020069b))
(define-fun drdoom_leaf_4122 () (_ BitVec 8) (select mem0 #x000000000020069c))
(define-fun drdoom_leaf_4125 () (_ BitVec 8) (select mem0 #x000000000020069d))
(define-fun drdoom_leaf_4128 () (_ BitVec 8) (select mem0 #x000000000020069e))
(define-fun drdoom_leaf_4131 () (_ BitVec 8) (select mem0 #x000000000020069f))
(define-fun drdoom_leaf_4134 () (_ BitVec 8) (select mem0 #x00000000002006a0))
(define-fun drdoom_leaf_4137 () (_ BitVec 8) (select mem0 #x00000000002006a1))
(define-fun drdoom_leaf_4140 () (_ BitVec 8) (select mem0 #x00000000002006a2))
(define-fun drdoom_leaf_4143 () (_ BitVec 8) (select mem0 #x00000000002006a3))
(define-fun drdoom_leaf_4146 () (_ BitVec 8) (select mem0 #x00000000002006a4))
(define-fun drdoom_leaf_4149 () (_ BitVec 8) (select mem0 #x00000000002006a5))
(define-fun drdoom_leaf_4152 () (_ BitVec 8) (select mem0 #x00000000002006a6))
(define-fun drdoom_leaf_4155 () (_ BitVec 8) (select mem0 #x00000000002006a7))
(define-fun drdoom_leaf_4158 () (_ BitVec 8) (select mem0 #x00000000002006a8))
(define-fun drdoom_leaf_4161 () (_ BitVec 8) (select mem0 #x00000000002006a9))
(define-fun drdoom_leaf_4164 () (_ BitVec 8) (select mem0 #x00000000002006aa))
(define-fun drdoom_leaf_4167 () (_ BitVec 8) (select mem0 #x00000000002006ab))
(define-fun drdoom_leaf_4170 () (_ BitVec 8) (select mem0 #x00000000002006ac))
(define-fun drdoom_leaf_4173 () (_ BitVec 8) (select mem0 #x00000000002006ad))
(define-fun drdoom_leaf_4176 () (_ BitVec 8) (select mem0 #x00000000002006ae))
(define-fun drdoom_leaf_4179 () (_ BitVec 8) (select mem0 #x00000000002006af))
(define-fun drdoom_leaf_4182 () (_ BitVec 8) (select mem0 #x00000000002006b0))
(define-fun drdoom_leaf_4185 () (_ BitVec 8) (select mem0 #x00000000002006b1))
(define-fun drdoom_leaf_4188 () (_ BitVec 8) (select mem0 #x00000000002006b2))
(define-fun drdoom_leaf_4191 () (_ BitVec 8) (select mem0 #x00000000002006b3))
(define-fun drdoom_leaf_4194 () (_ BitVec 8) (select mem0 #x00000000002006b4))
(define-fun drdoom_leaf_4197 () (_ BitVec 8) (select mem0 #x00000000002006b5))
(define-fun drdoom_leaf_4200 () (_ BitVec 8) (select mem0 #x00000000002006b6))
(define-fun drdoom_leaf_4203 () (_ BitVec 8) (select mem0 #x00000000002006b7))
(define-fun drdoom_leaf_4206 () (_ BitVec 8) (select mem0 #x00000000002006b8))
(define-fun drdoom_leaf_4209 () (_ BitVec 8) (select mem0 #x00000000002006b9))
(define-fun drdoom_leaf_4212 () (_ BitVec 8) (select mem0 #x00000000002006ba))
(define-fun drdoom_leaf_4215 () (_ BitVec 8) (select mem0 #x00000000002006bb))
(define-fun drdoom_leaf_4218 () (_ BitVec 8) (select mem0 #x00000000002006bc))
(define-fun drdoom_leaf_4221 () (_ BitVec 8) (select mem0 #x00000000002006bd))
(define-fun drdoom_leaf_4224 () (_ BitVec 8) (select mem0 #x00000000002006be))
(define-fun drdoom_leaf_4227 () (_ BitVec 8) (select mem0 #x00000000002006bf))
(define-fun drdoom_leaf_4230 () (_ BitVec 8) (select mem0 #x00000000002006c0))
(define-fun drdoom_leaf_4233 () (_ BitVec 8) (select mem0 #x00000000002006c1))
(define-fun drdoom_leaf_4236 () (_ BitVec 8) (select mem0 #x00000000002006c2))
(define-fun drdoom_leaf_4239 () (_ BitVec 8) (select mem0 #x00000000002006c3))
(define-fun drdoom_leaf_4242 () (_ BitVec 8) (select mem0 #x00000000002006c4))
(define-fun drdoom_leaf_4245 () (_ BitVec 8) (select mem0 #x00000000002006c5))
(define-fun drdoom_leaf_4248 () (_ BitVec 8) (select mem0 #x00000000002006c6))
(define-fun drdoom_leaf_4251 () (_ BitVec 8) (select mem0 #x00000000002006c7))
(define-fun drdoom_leaf_4254 () (_ BitVec 8) (select mem0 #x00000000002006c8))
(define-fun drdoom_leaf_4257 () (_ BitVec 8) (select mem0 #x00000000002006c9))
(define-fun drdoom_leaf_4260 () (_ BitVec 8) (select mem0 #x00000000002006ca))
(define-fun drdoom_leaf_4263 () (_ BitVec 8) (select mem0 #x00000000002006cb))
(define-fun drdoom_leaf_4266 () (_ BitVec 8) (select mem0 #x00000000002006cc))
(define-fun drdoom_leaf_4269 () (_ BitVec 8) (select mem0 #x00000000002006cd))
(define-fun drdoom_leaf_4272 () (_ BitVec 8) (select mem0 #x00000000002006ce))
(define-fun drdoom_leaf_4275 () (_ BitVec 8) (select mem0 #x00000000002006cf))
(define-fun drdoom_leaf_4278 () (_ BitVec 8) (select mem0 #x00000000002006d0))
(define-fun drdoom_leaf_4281 () (_ BitVec 8) (select mem0 #x00000000002006d1))
(define-fun drdoom_leaf_4284 () (_ BitVec 8) (select mem0 #x00000000002006d2))
(define-fun drdoom_leaf_4287 () (_ BitVec 8) (select mem0 #x00000000002006d3))
(define-fun drdoom_leaf_4290 () (_ BitVec 8) (select mem0 #x00000000002006d4))
(define-fun drdoom_leaf_4293 () (_ BitVec 8) (select mem0 #x00000000002006d5))
(define-fun drdoom_leaf_4296 () (_ BitVec 8) (select mem0 #x00000000002006d6))
(define-fun drdoom_leaf_4299 () (_ BitVec 8) (select mem0 #x00000000002006d7))
(define-fun drdoom_leaf_4302 () (_ BitVec 8) (select mem0 #x00000000002006d8))
(define-fun drdoom_leaf_4305 () (_ BitVec 8) (select mem0 #x00000000002006d9))
(define-fun drdoom_leaf_4308 () (_ BitVec 8) (select mem0 #x00000000002006da))
(define-fun drdoom_leaf_4311 () (_ BitVec 8) (select mem0 #x00000000002006db))
(define-fun drdoom_leaf_4314 () (_ BitVec 8) (select mem0 #x00000000002006dc))
(define-fun drdoom_leaf_4317 () (_ BitVec 8) (select mem0 #x00000000002006dd))
(define-fun drdoom_leaf_4320 () (_ BitVec 8) (select mem0 #x00000000002006de))
(define-fun drdoom_leaf_4323 () (_ BitVec 8) (select mem0 #x00000000002006df))
(define-fun drdoom_leaf_4326 () (_ BitVec 8) (select mem0 #x00000000002006e0))
(define-fun drdoom_leaf_4329 () (_ BitVec 8) (select mem0 #x00000000002006e1))
(define-fun drdoom_leaf_4332 () (_ BitVec 8) (select mem0 #x00000000002006e2))
(define-fun drdoom_leaf_4335 () (_ BitVec 8) (select mem0 #x00000000002006e3))
(define-fun drdoom_leaf_4338 () (_ BitVec 8) (select mem0 #x00000000002006e4))
(define-fun drdoom_leaf_4341 () (_ BitVec 8) (select mem0 #x00000000002006e5))
(define-fun drdoom_leaf_4344 () (_ BitVec 8) (select mem0 #x00000000002006e6))
(define-fun drdoom_leaf_4347 () (_ BitVec 8) (select mem0 #x00000000002006e7))
(define-fun drdoom_leaf_4350 () (_ BitVec 8) (select mem0 #x00000000002006e8))
(define-fun drdoom_leaf_4353 () (_ BitVec 8) (select mem0 #x00000000002006e9))
(define-fun drdoom_leaf_4356 () (_ BitVec 8) (select mem0 #x00000000002006ea))
(define-fun drdoom_leaf_4359 () (_ BitVec 8) (select mem0 #x00000000002006eb))
(define-fun drdoom_leaf_4362 () (_ BitVec 8) (select mem0 #x00000000002006ec))
(define-fun drdoom_leaf_4365 () (_ BitVec 8) (select mem0 #x00000000002006ed))
(define-fun drdoom_leaf_4368 () (_ BitVec 8) (select mem0 #x00000000002006ee))
(define-fun drdoom_leaf_4371 () (_ BitVec 8) (select mem0 #x00000000002006ef))
(define-fun drdoom_leaf_4374 () (_ BitVec 8) (select mem0 #x00000000002006f0))
(define-fun drdoom_leaf_4377 () (_ BitVec 8) (select mem0 #x00000000002006f1))
(define-fun drdoom_leaf_4380 () (_ BitVec 8) (select mem0 #x00000000002006f2))
(define-fun drdoom_leaf_4383 () (_ BitVec 8) (select mem0 #x00000000002006f3))
(define-fun drdoom_leaf_4386 () (_ BitVec 8) (select mem0 #x00000000002006f4))
(define-fun drdoom_leaf_4389 () (_ BitVec 8) (select mem0 #x00000000002006f5))
(define-fun drdoom_leaf_4392 () (_ BitVec 8) (select mem0 #x00000000002006f6))
(define-fun drdoom_leaf_4395 () (_ BitVec 8) (select mem0 #x00000000002006f7))
(define-fun drdoom_leaf_4398 () (_ BitVec 8) (select mem0 #x00000000002006f8))
(define-fun drdoom_leaf_4401 () (_ BitVec 8) (select mem0 #x00000000002006f9))
(define-fun drdoom_leaf_4404 () (_ BitVec 8) (select mem0 #x00000000002006fa))
(define-fun drdoom_leaf_4407 () (_ BitVec 8) (select mem0 #x00000000002006fb))
(define-fun drdoom_leaf_4410 () (_ BitVec 8) (select mem0 #x00000000002006fc))
(define-fun drdoom_leaf_4413 () (_ BitVec 8) (select mem0 #x00000000002006fd))
(define-fun drdoom_leaf_4416 () (_ BitVec 8) (select mem0 #x00000000002006fe))
(define-fun drdoom_leaf_4419 () (_ BitVec 8) (select mem0 #x00000000002006ff))
(define-fun drdoom_leaf_4422 () (_ BitVec 8) (select mem0 #x0000000000200700))
(define-fun drdoom_leaf_4426 () (_ BitVec 8) (select mem0 #x0000000000200701))
(define-fun drdoom_leaf_4429 () (_ BitVec 8) (select mem0 #x0000000000200702))
(define-fun drdoom_leaf_4432 () (_ BitVec 8) (select mem0 #x0000000000200703))
(define-fun drdoom_leaf_4435 () (_ BitVec 8) (select mem0 #x0000000000200704))
(define-fun drdoom_leaf_4438 () (_ BitVec 8) (select mem0 #x0000000000200705))
(define-fun drdoom_leaf_4441 () (_ BitVec 8) (select mem0 #x0000000000200706))
(define-fun drdoom_leaf_4444 () (_ BitVec 8) (select mem0 #x0000000000200707))
(define-fun drdoom_leaf_4447 () (_ BitVec 8) (select mem0 #x0000000000200708))
(define-fun drdoom_leaf_4450 () (_ BitVec 8) (select mem0 #x0000000000200709))
(define-fun drdoom_leaf_4453 () (_ BitVec 8) (select mem0 #x000000000020070a))
(define-fun drdoom_leaf_4456 () (_ BitVec 8) (select mem0 #x000000000020070b))
(define-fun drdoom_leaf_4460 () (_ BitVec 8) (select mem0 #x000000000020070c))
(define-fun drdoom_leaf_4464 () (_ BitVec 8) (select mem0 #x000000000020070d))
(define-fun drdoom_leaf_4468 () (_ BitVec 8) (select mem0 #x000000000020070e))
(define-fun drdoom_leaf_4471 () (_ BitVec 8) (select mem0 #x000000000020070f))
(define-fun drdoom_leaf_4474 () (_ BitVec 8) (select mem0 #x0000000000200710))
(define-fun drdoom_leaf_4478 () (_ BitVec 8) (select mem0 #x0000000000200711))
(define-fun drdoom_leaf_4481 () (_ BitVec 8) (select mem0 #x0000000000200712))
(define-fun drdoom_leaf_4485 () (_ BitVec 8) (select mem0 #x0000000000200713))
(define-fun drdoom_leaf_4488 () (_ BitVec 8) (select mem0 #x0000000000200714))
(define-fun drdoom_leaf_4492 () (_ BitVec 8) (select mem0 #x0000000000200715))
(define-fun drdoom_leaf_4495 () (_ BitVec 8) (select mem0 #x0000000000200716))
(define-fun drdoom_leaf_4499 () (_ BitVec 8) (select mem0 #x0000000000200717))
(define-fun drdoom_leaf_4502 () (_ BitVec 8) (select mem0 #x0000000000200718))
(define-fun drdoom_leaf_4506 () (_ BitVec 8) (select mem0 #x0000000000200719))
(define-fun drdoom_leaf_4510 () (_ BitVec 8) (select mem0 #x000000000020071a))
(define-fun drdoom_leaf_4514 () (_ BitVec 8) (select mem0 #x000000000020071b))
(define-fun drdoom_leaf_4517 () (_ BitVec 8) (select mem0 #x000000000020071c))
(define-fun drdoom_leaf_4521 () (_ BitVec 8) (select mem0 #x000000000020071d))
(define-fun drdoom_leaf_4524 () (_ BitVec 8) (select mem0 #x000000000020071e))
(define-fun drdoom_leaf_4527 () (_ BitVec 8) (select mem0 #x000000000020071f))
(define-fun drdoom_leaf_4531 () (_ BitVec 8) (select mem0 #x0000000000200720))
(define-fun drdoom_leaf_4534 () (_ BitVec 8) (select mem0 #x0000000000200721))
(define-fun drdoom_leaf_4537 () (_ BitVec 8) (select mem0 #x0000000000200722))
(define-fun drdoom_leaf_4540 () (_ BitVec 8) (select mem0 #x0000000000200723))
(define-fun drdoom_leaf_4543 () (_ BitVec 8) (select mem0 #x0000000000200724))
(define-fun drdoom_leaf_4546 () (_ BitVec 8) (select mem0 #x0000000000200725))
(define-fun drdoom_leaf_4550 () (_ BitVec 8) (select mem0 #x0000000000200726))
(define-fun drdoom_leaf_4554 () (_ BitVec 8) (select mem0 #x0000000000200727))
(define-fun drdoom_leaf_4557 () (_ BitVec 8) (select mem0 #x0000000000200728))
(define-fun drdoom_leaf_4561 () (_ BitVec 8) (select mem0 #x0000000000200729))
(define-fun drdoom_leaf_4564 () (_ BitVec 8) (select mem0 #x000000000020072a))
(define-fun drdoom_leaf_4567 () (_ BitVec 8) (select mem0 #x000000000020072b))
(define-fun drdoom_leaf_4570 () (_ BitVec 8) (select mem0 #x000000000020072c))
(define-fun drdoom_leaf_4574 () (_ BitVec 8) (select mem0 #x000000000020072d))
(define-fun drdoom_leaf_4577 () (_ BitVec 8) (select mem0 #x000000000020072e))
(define-fun drdoom_leaf_4580 () (_ BitVec 8) (select mem0 #x000000000020072f))
(define-fun drdoom_leaf_4583 () (_ BitVec 8) (select mem0 #x0000000000200730))
(define-fun drdoom_leaf_4586 () (_ BitVec 8) (select mem0 #x0000000000200731))
(define-fun drdoom_leaf_4589 () (_ BitVec 8) (select mem0 #x0000000000200732))
(define-fun drdoom_leaf_4592 () (_ BitVec 8) (select mem0 #x0000000000200733))
(define-fun drdoom_leaf_4595 () (_ BitVec 8) (select mem0 #x0000000000200734))
(define-fun drdoom_leaf_4599 () (_ BitVec 8) (select mem0 #x0000000000200735))
(define-fun drdoom_leaf_4603 () (_ BitVec 8) (select mem0 #x0000000000200736))
(define-fun drdoom_leaf_4606 () (_ BitVec 8) (select mem0 #x0000000000200737))
(define-fun drdoom_leaf_4609 () (_ BitVec 8) (select mem0 #x0000000000200738))
(define-fun drdoom_leaf_4612 () (_ BitVec 8) (select mem0 #x0000000000200739))
(define-fun drdoom_leaf_4615 () (_ BitVec 8) (select mem0 #x000000000020073a))
(define-fun drdoom_leaf_4618 () (_ BitVec 8) (select mem0 #x000000000020073b))
(define-fun drdoom_leaf_4621 () (_ BitVec 8) (select mem0 #x000000000020073c))
(define-fun drdoom_leaf_4624 () (_ BitVec 8) (select mem0 #x000000000020073d))
(define-fun drdoom_leaf_4628 () (_ BitVec 8) (select mem0 #x000000000020073e))
(define-fun drdoom_leaf_4631 () (_ BitVec 8) (select mem0 #x000000000020073f))
(define-fun drdoom_leaf_4634 () (_ BitVec 8) (select mem0 #x0000000000200740))
(define-fun drdoom_leaf_4637 () (_ BitVec 8) (select mem0 #x0000000000200741))
(define-fun drdoom_leaf_4641 () (_ BitVec 8) (select mem0 #x0000000000200742))
(define-fun drdoom_leaf_4644 () (_ BitVec 8) (select mem0 #x0000000000200743))
(define-fun drdoom_leaf_4647 () (_ BitVec 8) (select mem0 #x0000000000200744))
(define-fun drdoom_leaf_4651 () (_ BitVec 8) (select mem0 #x0000000000200745))
(define-fun drdoom_leaf_4655 () (_ BitVec 8) (select mem0 #x0000000000200746))
(define-fun drdoom_leaf_4658 () (_ BitVec 64) (bvand drdoom_leaf_14 #x000000000000000f))
(define-fun drdoom_leaf_4685 () (_ BitVec 64) (bvand drdoom_leaf_6 #x000000000000000f))
(define-fun drdoom_leaf_5523 () (_ BitVec 8) (select mem0 drdoom_leaf_11))
(define-fun drdoom_leaf_5826 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_6))
(define-fun drdoom_leaf_6119 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_5523))
(define-fun drdoom_leaf_6269 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_11))
(define-fun drdoom_leaf_6273 () (_ BitVec 43) ((_ extract 63 21) drdoom_leaf_11))
(define-fun drdoom_leaf_6280 () (_ BitVec 21) ((_ extract 20 0) drdoom_leaf_11))
(define-fun drdoom_leaf_6287 () (_ BitVec 42) ((_ extract 63 22) drdoom_leaf_11))
(define-fun drdoom_leaf_6291 () (_ BitVec 22) ((_ extract 21 0) drdoom_leaf_11))
(define-fun drdoom_leaf_6306 () (_ BitVec 8) (select mem0 drdoom_leaf_14))
(define-fun drdoom_leaf_6912 () (_ BitVec 43) ((_ extract 63 21) drdoom_leaf_12))
(define-fun drdoom_leaf_7591 () (_ BitVec 22) ((_ extract 21 0) drdoom_leaf_12))
(define-fun drdoom_leaf_7851 () (_ BitVec 42) ((_ extract 63 22) drdoom_leaf_12))
(define-fun drdoom_leaf_7907 () (_ BitVec 21) ((_ extract 20 0) drdoom_leaf_12))
(define-fun drdoom_leaf_7981 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_12))
(define-fun drdoom_leaf_8128 () (_ BitVec 64) probe_mem)
(define-fun drdoom_leaf_8694 () (_ BitVec 8) (select mem0 drdoom_leaf_8128))
(define-fun drdoom_leaf_8709 () (_ BitVec 16) (let ((a!1 (not (or (and (= drdoom_leaf_6273
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_6280 #b111111111111111110000))
                    (bvule #b1000000000011101000111 drdoom_leaf_6291)
                    (not (= drdoom_leaf_6287
                            #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (not (= drdoom_leaf_6287
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_6287
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_6291 #b1000000001011101000000))
                    (bvule #b1000000101101111100101 drdoom_leaf_6291)))))
  (ite (or a!1 a!2) #x0000 #x0000)))
(define-fun drdoom_leaf_9183 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000010)))
(define-fun drdoom_leaf_9185 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000011)))
(define-fun drdoom_leaf_9187 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000012)))
(define-fun drdoom_leaf_9189 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000013)))
(define-fun drdoom_leaf_9191 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000014)))
(define-fun drdoom_leaf_9193 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000015)))
(define-fun drdoom_leaf_9195 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000016)))
(define-fun drdoom_leaf_9197 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_12 #x0000000000000017)))
(define-fun drdoom_leaf_9236 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000008)))
(define-fun drdoom_leaf_9237 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000009)))
(define-fun drdoom_leaf_9238 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000a)))
(define-fun drdoom_leaf_9239 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000b)))
(define-fun drdoom_leaf_9240 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000c)))
(define-fun drdoom_leaf_9241 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000d)))
(define-fun drdoom_leaf_9242 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000e)))
(define-fun drdoom_leaf_9243 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x000000000000000f)))
(define-fun drdoom_leaf_9282 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000001)))
(define-fun drdoom_leaf_9284 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000002)))
(define-fun drdoom_leaf_9286 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000003)))
(define-fun drdoom_leaf_9288 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000004)))
(define-fun drdoom_leaf_9290 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000005)))
(define-fun drdoom_leaf_9292 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000006)))
(define-fun drdoom_leaf_9294 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_11 #x0000000000000007)))
(define-fun drdoom_leaf_9350 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvadd (bvneg drdoom_leaf_6)
                                ((_ zero_extend 56) drdoom_leaf_9236))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffcf0007)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_9353 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_9236))
(define-fun drdoom_leaf_9360 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_9238))
(define-fun drdoom_leaf_9367 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_9238))
(define-fun drdoom_leaf_9379 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_9238))
(define-fun drdoom_leaf_9390 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_9238))
(define-fun drdoom_leaf_9411 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvadd (bvneg drdoom_leaf_6)
                                ((_ zero_extend 56) drdoom_leaf_5523))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #xffffffffffcf000f)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_9419 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_9284))
(define-fun drdoom_leaf_9421 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_9284))
(define-fun drdoom_leaf_9431 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_9284))
(define-fun drdoom_leaf_9440 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_9284))
(define-fun drdoom_leaf_9454 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd (bvneg drdoom_leaf_6) drdoom_leaf_11) #xffffffffffcf000f)))
(define-fun drdoom_leaf_9511 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_5523 drdoom_leaf_6306))))))
(define-fun drdoom_leaf_9512 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9511))))))
(define-fun drdoom_leaf_9513 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9512))))))
(define-fun drdoom_leaf_9514 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9513))))))
(define-fun drdoom_leaf_9515 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9514))))))
(define-fun drdoom_leaf_9516 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9515))))))
(define-fun drdoom_leaf_9517 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9516))))))
(define-fun drdoom_leaf_9518 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9517))))))
(define-fun drdoom_leaf_9519 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9518))))))
(define-fun drdoom_leaf_9520 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9519))))))
(define-fun drdoom_leaf_9521 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9520))))))
(define-fun drdoom_leaf_9522 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9521))))))
(define-fun drdoom_leaf_9523 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9522))))))
(define-fun drdoom_leaf_9524 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9523))))))
(define-fun drdoom_leaf_9525 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9524))))))
(define-fun drdoom_leaf_9526 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9525))))))
(define-fun drdoom_leaf_9527 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000f)))
     #x00
     drdoom_leaf_9526))
(define-fun drdoom_leaf_9535 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000001)))
(define-fun drdoom_leaf_9536 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9535))))))
(define-fun drdoom_leaf_9537 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9282 drdoom_leaf_9536))))))
(define-fun drdoom_leaf_9538 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9537))))))
(define-fun drdoom_leaf_9539 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9538))))))
(define-fun drdoom_leaf_9540 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9539))))))
(define-fun drdoom_leaf_9541 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9540))))))
(define-fun drdoom_leaf_9542 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9541))))))
(define-fun drdoom_leaf_9543 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9542))))))
(define-fun drdoom_leaf_9544 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9543))))))
(define-fun drdoom_leaf_9545 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9544))))))
(define-fun drdoom_leaf_9546 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9545))))))
(define-fun drdoom_leaf_9547 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9546))))))
(define-fun drdoom_leaf_9548 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9547))))))
(define-fun drdoom_leaf_9549 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9548))))))
(define-fun drdoom_leaf_9550 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9549))))))
(define-fun drdoom_leaf_9551 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9550))))))
(define-fun drdoom_leaf_9552 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff)))
     #x00
     drdoom_leaf_9551))
(define-fun drdoom_leaf_9560 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000002)))
(define-fun drdoom_leaf_9561 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9560))))))
(define-fun drdoom_leaf_9562 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9561))))))
(define-fun drdoom_leaf_9563 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9284 drdoom_leaf_9562))))))
(define-fun drdoom_leaf_9564 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9563))))))
(define-fun drdoom_leaf_9565 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9564))))))
(define-fun drdoom_leaf_9566 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9565))))))
(define-fun drdoom_leaf_9567 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9566))))))
(define-fun drdoom_leaf_9568 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9567))))))
(define-fun drdoom_leaf_9569 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9568))))))
(define-fun drdoom_leaf_9570 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9569))))))
(define-fun drdoom_leaf_9571 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9570))))))
(define-fun drdoom_leaf_9572 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9571))))))
(define-fun drdoom_leaf_9573 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9572))))))
(define-fun drdoom_leaf_9574 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9573))))))
(define-fun drdoom_leaf_9575 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9574))))))
(define-fun drdoom_leaf_9576 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9575))))))
(define-fun drdoom_leaf_9577 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe)))
     #x00
     drdoom_leaf_9576))
(define-fun drdoom_leaf_9585 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000003)))
(define-fun drdoom_leaf_9586 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffd)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9585))))))
(define-fun drdoom_leaf_9587 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9586))))))
(define-fun drdoom_leaf_9588 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9587))))))
(define-fun drdoom_leaf_9589 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9286 drdoom_leaf_9588))))))
(define-fun drdoom_leaf_9590 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9589))))))
(define-fun drdoom_leaf_9591 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9590))))))
(define-fun drdoom_leaf_9592 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9591))))))
(define-fun drdoom_leaf_9593 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9592))))))
(define-fun drdoom_leaf_9594 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9593))))))
(define-fun drdoom_leaf_9595 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9594))))))
(define-fun drdoom_leaf_9596 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9595))))))
(define-fun drdoom_leaf_9597 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9596))))))
(define-fun drdoom_leaf_9598 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9597))))))
(define-fun drdoom_leaf_9599 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9598))))))
(define-fun drdoom_leaf_9600 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9599))))))
(define-fun drdoom_leaf_9601 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9600))))))
(define-fun drdoom_leaf_9602 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd)))
     #x00
     drdoom_leaf_9601))
(define-fun drdoom_leaf_9610 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000004)))
(define-fun drdoom_leaf_9611 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffc)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9610))))))
(define-fun drdoom_leaf_9612 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffd)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9611))))))
(define-fun drdoom_leaf_9613 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9612))))))
(define-fun drdoom_leaf_9614 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9613))))))
(define-fun drdoom_leaf_9615 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9288 drdoom_leaf_9614))))))
(define-fun drdoom_leaf_9616 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9615))))))
(define-fun drdoom_leaf_9617 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9616))))))
(define-fun drdoom_leaf_9618 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9617))))))
(define-fun drdoom_leaf_9619 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9618))))))
(define-fun drdoom_leaf_9620 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9619))))))
(define-fun drdoom_leaf_9621 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9620))))))
(define-fun drdoom_leaf_9622 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9621))))))
(define-fun drdoom_leaf_9623 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9622))))))
(define-fun drdoom_leaf_9624 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9623))))))
(define-fun drdoom_leaf_9625 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9624))))))
(define-fun drdoom_leaf_9626 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9625))))))
(define-fun drdoom_leaf_9627 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc)))
     #x00
     drdoom_leaf_9626))
(define-fun drdoom_leaf_9635 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000005)))
(define-fun drdoom_leaf_9636 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffb)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9635))))))
(define-fun drdoom_leaf_9637 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffc)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9636))))))
(define-fun drdoom_leaf_9638 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffd)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9637))))))
(define-fun drdoom_leaf_9639 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9638))))))
(define-fun drdoom_leaf_9640 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9639))))))
(define-fun drdoom_leaf_9641 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9290 drdoom_leaf_9640))))))
(define-fun drdoom_leaf_9642 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9641))))))
(define-fun drdoom_leaf_9643 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9642))))))
(define-fun drdoom_leaf_9644 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9643))))))
(define-fun drdoom_leaf_9645 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9644))))))
(define-fun drdoom_leaf_9646 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9645))))))
(define-fun drdoom_leaf_9647 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9646))))))
(define-fun drdoom_leaf_9648 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9647))))))
(define-fun drdoom_leaf_9649 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9648))))))
(define-fun drdoom_leaf_9650 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9649))))))
(define-fun drdoom_leaf_9651 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9650))))))
(define-fun drdoom_leaf_9652 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb)))
     #x00
     drdoom_leaf_9651))
(define-fun drdoom_leaf_9660 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000006)))
(define-fun drdoom_leaf_9661 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffa)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9660))))))
(define-fun drdoom_leaf_9662 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffb)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9661))))))
(define-fun drdoom_leaf_9663 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffc)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9662))))))
(define-fun drdoom_leaf_9664 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffd)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9663))))))
(define-fun drdoom_leaf_9665 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9664))))))
(define-fun drdoom_leaf_9666 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9665))))))
(define-fun drdoom_leaf_9667 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9292 drdoom_leaf_9666))))))
(define-fun drdoom_leaf_9668 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9294 drdoom_leaf_9667))))))
(define-fun drdoom_leaf_9669 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9668))))))
(define-fun drdoom_leaf_9670 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9669))))))
(define-fun drdoom_leaf_9671 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9670))))))
(define-fun drdoom_leaf_9672 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9671))))))
(define-fun drdoom_leaf_9673 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9672))))))
(define-fun drdoom_leaf_9674 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9673))))))
(define-fun drdoom_leaf_9675 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9674))))))
(define-fun drdoom_leaf_9676 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9675))))))
(define-fun drdoom_leaf_9677 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa)))
     #x00
     drdoom_leaf_9676))
(define-fun drdoom_leaf_9685 () (_ BitVec 8) (select mem0 (bvadd drdoom_leaf_14 #x0000000000000007)))
(define-fun drdoom_leaf_9686 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffff9)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_5523 drdoom_leaf_9685))))))
(define-fun drdoom_leaf_9687 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffa)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9282 drdoom_leaf_9686))))))
(define-fun drdoom_leaf_9688 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffb)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9284 drdoom_leaf_9687))))))
(define-fun drdoom_leaf_9689 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffc)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9286 drdoom_leaf_9688))))))
(define-fun drdoom_leaf_9690 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffd)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9288 drdoom_leaf_9689))))))
(define-fun drdoom_leaf_9691 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xfffffffffffffffe)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9290 drdoom_leaf_9690))))))
(define-fun drdoom_leaf_9692 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #xffffffffffffffff)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9292 drdoom_leaf_9691))))))
(define-fun drdoom_leaf_9693 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_14
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_9294 drdoom_leaf_9692))))))
(define-fun drdoom_leaf_9694 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9693))))))
(define-fun drdoom_leaf_9695 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9694))))))
(define-fun drdoom_leaf_9696 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9695))))))
(define-fun drdoom_leaf_9697 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9696))))))
(define-fun drdoom_leaf_9698 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9697))))))
(define-fun drdoom_leaf_9699 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9698))))))
(define-fun drdoom_leaf_9700 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9699))))))
(define-fun drdoom_leaf_9701 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9700))))))
(define-fun drdoom_leaf_9702 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffff9)))
     #x00
     drdoom_leaf_9701))
(define-fun drdoom_leaf_9723 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 63 56)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9725 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 55 48)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9727 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 47 40)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9729 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 39 32)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9731 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 31 24)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9733 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 23 16)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9735 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
  ((_ extract 15 8)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9243))))))))
(define-fun drdoom_leaf_9738 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 63 56)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9740 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 55 48)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9742 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 47 40)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9744 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 39 32)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9746 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 31 24)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9748 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 23 16)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9750 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
  ((_ extract 15 8)
    (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) drdoom_leaf_9294))))))))
(define-fun drdoom_leaf_9752 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (= drdoom_leaf_8128
              (bvadd a!3
                     (bvmul #x0100000000000000
                            ((_ zero_extend 56) drdoom_leaf_9243))))))
  (ite a!4 drdoom_leaf_5523 drdoom_leaf_8694))))))
(define-fun drdoom_leaf_9753 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9750 drdoom_leaf_9752))))))
(define-fun drdoom_leaf_9754 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9748 drdoom_leaf_9753))))))
(define-fun drdoom_leaf_9755 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9746 drdoom_leaf_9754))))))
(define-fun drdoom_leaf_9756 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9744 drdoom_leaf_9755))))))
(define-fun drdoom_leaf_9757 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9742 drdoom_leaf_9756))))))
(define-fun drdoom_leaf_9758 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9740 drdoom_leaf_9757))))))
(define-fun drdoom_leaf_9759 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9236)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9237)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9238)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9239)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9240)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9241)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9242)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9243)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9738 drdoom_leaf_9758))))))
(define-fun drdoom_leaf_9760 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9236 drdoom_leaf_9759))))))
(define-fun drdoom_leaf_9761 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9735 drdoom_leaf_9760))))))
(define-fun drdoom_leaf_9762 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9733 drdoom_leaf_9761))))))
(define-fun drdoom_leaf_9763 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9731 drdoom_leaf_9762))))))
(define-fun drdoom_leaf_9764 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9729 drdoom_leaf_9763))))))
(define-fun drdoom_leaf_9765 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9727 drdoom_leaf_9764))))))
(define-fun drdoom_leaf_9766 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9725 drdoom_leaf_9765))))))
(define-fun drdoom_leaf_9767 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9723 drdoom_leaf_9766))))))
(define-fun drdoom_leaf_9768 () (_ BitVec 8) (ite (= drdoom_leaf_8128 drdoom_leaf_11) #x00 drdoom_leaf_9767))
(define-fun drdoom_leaf_9769 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000001))
     #x00
     drdoom_leaf_9768))
(define-fun drdoom_leaf_9770 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000002))
     #x00
     drdoom_leaf_9769))
(define-fun drdoom_leaf_9771 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000003))
     #x00
     drdoom_leaf_9770))
(define-fun drdoom_leaf_9772 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000004))
     #x00
     drdoom_leaf_9771))
(define-fun drdoom_leaf_9773 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000005))
     #x00
     drdoom_leaf_9772))
(define-fun drdoom_leaf_9774 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000006))
     #x00
     drdoom_leaf_9773))
(define-fun drdoom_leaf_9775 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000007))
     #x00
     drdoom_leaf_9774))
(define-fun drdoom_leaf_9776 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000008))
     #x00
     drdoom_leaf_9775))
(define-fun drdoom_leaf_9777 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000009))
     #x00
     drdoom_leaf_9776))
(define-fun drdoom_leaf_9778 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000a))
     #x00
     drdoom_leaf_9777))
(define-fun drdoom_leaf_9779 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000b))
     #x00
     drdoom_leaf_9778))
(define-fun drdoom_leaf_9780 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000c))
     #x00
     drdoom_leaf_9779))
(define-fun drdoom_leaf_9781 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000d))
     #x00
     drdoom_leaf_9780))
(define-fun drdoom_leaf_9782 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000e))
     #x00
     drdoom_leaf_9781))
(define-fun drdoom_leaf_9783 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000f))
     #x00
     drdoom_leaf_9782))
(define-fun drdoom_leaf_9787 () (_ BitVec 16) (let ((a!1 (bvule #b1011010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_6269)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9454
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_8709))))
(define-fun drdoom_leaf_9788 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_5523)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_9282)))
                  (bvmul #b000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9421))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_5523)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_9282)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9431))))
      (a!3 (not (and (= drdoom_leaf_9440 #b00)
                     (= drdoom_leaf_9286 #x00)
                     (= drdoom_leaf_9288 #x00)
                     (= drdoom_leaf_9290 #x00)
                     (= drdoom_leaf_9292 #x00)
                     (= drdoom_leaf_9294 #x00)))))
(let ((a!4 (not (or (and (= drdoom_leaf_9419 #b000)
                         (= drdoom_leaf_9286 #x00)
                         (= drdoom_leaf_9288 #x00)
                         (= drdoom_leaf_9290 #x00)
                         (= drdoom_leaf_9292 #x00)
                         (= drdoom_leaf_9294 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= drdoom_leaf_9440 #b00)
                         (= drdoom_leaf_9286 #x00)
                         (= drdoom_leaf_9288 #x00)
                         (= drdoom_leaf_9290 #x00)
                         (= drdoom_leaf_9292 #x00)
                         (= drdoom_leaf_9294 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    (bvule #b1000000101101111011101 a!2)))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_9787))))
(define-fun drdoom_leaf_9789 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_6119)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9411
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_9788))))
(define-fun drdoom_leaf_9790 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_9236)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_9237)))
                  (bvmul #b000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9367))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_9236)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_9237)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9379))))
      (a!3 (not (and (= drdoom_leaf_9390 #b00)
                     (= drdoom_leaf_9239 #x00)
                     (= drdoom_leaf_9240 #x00)
                     (= drdoom_leaf_9241 #x00)
                     (= drdoom_leaf_9242 #x00)
                     (= drdoom_leaf_9243 #x00)))))
(let ((a!4 (not (or (and (= drdoom_leaf_9360 #b000)
                         (= drdoom_leaf_9239 #x00)
                         (= drdoom_leaf_9240 #x00)
                         (= drdoom_leaf_9241 #x00)
                         (= drdoom_leaf_9242 #x00)
                         (= drdoom_leaf_9243 #x00)
                         (bvule a!1 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= drdoom_leaf_9390 #b00)
                         (= drdoom_leaf_9239 #x00)
                         (= drdoom_leaf_9240 #x00)
                         (= drdoom_leaf_9241 #x00)
                         (= drdoom_leaf_9242 #x00)
                         (= drdoom_leaf_9243 #x00)
                         (bvule a!2 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!2)))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_9789))))
(define-fun drdoom_leaf_9791 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_9353)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9350
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_9790))))
(define-fun drdoom_leaf_9804 () (_ BitVec 57) (let ((a!1 (bvadd (bvadd (bvadd (bvneg drdoom_leaf_6)
                                ((_ zero_extend 56) drdoom_leaf_9183))
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #xffffffffffcf000f)))
  ((_ extract 63 7) a!4))))))
(define-fun drdoom_leaf_9807 () (_ BitVec 7) ((_ extract 6 0) drdoom_leaf_9183))
(define-fun drdoom_leaf_9813 () (_ BitVec 3) ((_ extract 7 5) drdoom_leaf_9187))
(define-fun drdoom_leaf_9820 () (_ BitVec 5) ((_ extract 4 0) drdoom_leaf_9187))
(define-fun drdoom_leaf_9830 () (_ BitVec 6) ((_ extract 5 0) drdoom_leaf_9187))
(define-fun drdoom_leaf_9839 () (_ BitVec 2) ((_ extract 7 6) drdoom_leaf_9187))
(define-fun drdoom_leaf_9870 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9518))))))
(define-fun drdoom_leaf_9871 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9870))))))
(define-fun drdoom_leaf_9872 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9871))))))
(define-fun drdoom_leaf_9873 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9872))))))
(define-fun drdoom_leaf_9874 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9873))))))
(define-fun drdoom_leaf_9875 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9874))))))
(define-fun drdoom_leaf_9876 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9875))))))
(define-fun drdoom_leaf_9877 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9876))))))
(define-fun drdoom_leaf_9878 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000f)))
     #x00
     drdoom_leaf_9877))
(define-fun drdoom_leaf_9881 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9543))))))
(define-fun drdoom_leaf_9882 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9881))))))
(define-fun drdoom_leaf_9883 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9882))))))
(define-fun drdoom_leaf_9884 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9883))))))
(define-fun drdoom_leaf_9885 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9884))))))
(define-fun drdoom_leaf_9886 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9885))))))
(define-fun drdoom_leaf_9887 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9886))))))
(define-fun drdoom_leaf_9888 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9887))))))
(define-fun drdoom_leaf_9889 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff)))
     #x00
     drdoom_leaf_9888))
(define-fun drdoom_leaf_9892 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9568))))))
(define-fun drdoom_leaf_9893 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9892))))))
(define-fun drdoom_leaf_9894 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9893))))))
(define-fun drdoom_leaf_9895 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9894))))))
(define-fun drdoom_leaf_9896 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9895))))))
(define-fun drdoom_leaf_9897 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9896))))))
(define-fun drdoom_leaf_9898 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9897))))))
(define-fun drdoom_leaf_9899 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9898))))))
(define-fun drdoom_leaf_9900 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe)))
     #x00
     drdoom_leaf_9899))
(define-fun drdoom_leaf_9903 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9593))))))
(define-fun drdoom_leaf_9904 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9903))))))
(define-fun drdoom_leaf_9905 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9904))))))
(define-fun drdoom_leaf_9906 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9905))))))
(define-fun drdoom_leaf_9907 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9906))))))
(define-fun drdoom_leaf_9908 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9907))))))
(define-fun drdoom_leaf_9909 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9908))))))
(define-fun drdoom_leaf_9910 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9909))))))
(define-fun drdoom_leaf_9911 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd)))
     #x00
     drdoom_leaf_9910))
(define-fun drdoom_leaf_9914 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9618))))))
(define-fun drdoom_leaf_9915 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9914))))))
(define-fun drdoom_leaf_9916 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9915))))))
(define-fun drdoom_leaf_9917 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9916))))))
(define-fun drdoom_leaf_9918 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9917))))))
(define-fun drdoom_leaf_9919 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9918))))))
(define-fun drdoom_leaf_9920 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9919))))))
(define-fun drdoom_leaf_9921 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9920))))))
(define-fun drdoom_leaf_9922 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc)))
     #x00
     drdoom_leaf_9921))
(define-fun drdoom_leaf_9925 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9643))))))
(define-fun drdoom_leaf_9926 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9925))))))
(define-fun drdoom_leaf_9927 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9926))))))
(define-fun drdoom_leaf_9928 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9927))))))
(define-fun drdoom_leaf_9929 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9928))))))
(define-fun drdoom_leaf_9930 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9929))))))
(define-fun drdoom_leaf_9931 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9930))))))
(define-fun drdoom_leaf_9932 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9931))))))
(define-fun drdoom_leaf_9933 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb)))
     #x00
     drdoom_leaf_9932))
(define-fun drdoom_leaf_9936 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9668))))))
(define-fun drdoom_leaf_9937 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9936))))))
(define-fun drdoom_leaf_9938 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9937))))))
(define-fun drdoom_leaf_9939 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9938))))))
(define-fun drdoom_leaf_9940 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9939))))))
(define-fun drdoom_leaf_9941 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9940))))))
(define-fun drdoom_leaf_9942 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9941))))))
(define-fun drdoom_leaf_9943 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9942))))))
(define-fun drdoom_leaf_9944 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa)))
     #x00
     drdoom_leaf_9943))
(define-fun drdoom_leaf_9947 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9693))))))
(define-fun drdoom_leaf_9948 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_9947))))))
(define-fun drdoom_leaf_9949 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_9948))))))
(define-fun drdoom_leaf_9950 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_9949))))))
(define-fun drdoom_leaf_9951 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_9950))))))
(define-fun drdoom_leaf_9952 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_9951))))))
(define-fun drdoom_leaf_9953 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_9952))))))
(define-fun drdoom_leaf_9954 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_9953))))))
(define-fun drdoom_leaf_9955 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffff9)))
     #x00
     drdoom_leaf_9954))
(define-fun drdoom_leaf_10011 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9236 drdoom_leaf_9759))))))
(define-fun drdoom_leaf_10012 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9735 drdoom_leaf_10011))))))
(define-fun drdoom_leaf_10013 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9733 drdoom_leaf_10012))))))
(define-fun drdoom_leaf_10014 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9731 drdoom_leaf_10013))))))
(define-fun drdoom_leaf_10015 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9729 drdoom_leaf_10014))))))
(define-fun drdoom_leaf_10016 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9727 drdoom_leaf_10015))))))
(define-fun drdoom_leaf_10017 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9725 drdoom_leaf_10016))))))
(define-fun drdoom_leaf_10018 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_9183)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9185)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9187)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9189)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9191)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9193)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9195)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9197)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9723 drdoom_leaf_10017))))))
(define-fun drdoom_leaf_10019 () (_ BitVec 8) (ite (= drdoom_leaf_8128 drdoom_leaf_11) #x00 drdoom_leaf_10018))
(define-fun drdoom_leaf_10020 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000001))
     #x00
     drdoom_leaf_10019))
(define-fun drdoom_leaf_10021 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000002))
     #x00
     drdoom_leaf_10020))
(define-fun drdoom_leaf_10022 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000003))
     #x00
     drdoom_leaf_10021))
(define-fun drdoom_leaf_10023 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000004))
     #x00
     drdoom_leaf_10022))
(define-fun drdoom_leaf_10024 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000005))
     #x00
     drdoom_leaf_10023))
(define-fun drdoom_leaf_10025 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000006))
     #x00
     drdoom_leaf_10024))
(define-fun drdoom_leaf_10026 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000007))
     #x00
     drdoom_leaf_10025))
(define-fun drdoom_leaf_10027 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000008))
     #x00
     drdoom_leaf_10026))
(define-fun drdoom_leaf_10028 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000009))
     #x00
     drdoom_leaf_10027))
(define-fun drdoom_leaf_10029 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000a))
     #x00
     drdoom_leaf_10028))
(define-fun drdoom_leaf_10030 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000b))
     #x00
     drdoom_leaf_10029))
(define-fun drdoom_leaf_10031 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000c))
     #x00
     drdoom_leaf_10030))
(define-fun drdoom_leaf_10032 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000d))
     #x00
     drdoom_leaf_10031))
(define-fun drdoom_leaf_10033 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000e))
     #x00
     drdoom_leaf_10032))
(define-fun drdoom_leaf_10034 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000f))
     #x00
     drdoom_leaf_10033))
(define-fun drdoom_leaf_10040 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_9183)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_9185)))
                  (bvmul #b000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9820))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_9183)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_9185)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9830))))
      (a!3 (not (and (= drdoom_leaf_9839 #b00)
                     (= drdoom_leaf_9189 #x00)
                     (= drdoom_leaf_9191 #x00)
                     (= drdoom_leaf_9193 #x00)
                     (= drdoom_leaf_9195 #x00)
                     (= drdoom_leaf_9197 #x00)))))
(let ((a!4 (not (or (and (= drdoom_leaf_9813 #b000)
                         (= drdoom_leaf_9189 #x00)
                         (= drdoom_leaf_9191 #x00)
                         (= drdoom_leaf_9193 #x00)
                         (= drdoom_leaf_9195 #x00)
                         (= drdoom_leaf_9197 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or (bvule #b1000000101101111011101 a!2)
                    (and (= drdoom_leaf_9839 #b00)
                         (= drdoom_leaf_9189 #x00)
                         (= drdoom_leaf_9191 #x00)
                         (= drdoom_leaf_9193 #x00)
                         (= drdoom_leaf_9195 #x00)
                         (= drdoom_leaf_9197 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    a!3))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_9787))))
(define-fun drdoom_leaf_10041 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_9807)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9804
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_10040))))
(define-fun drdoom_leaf_10042 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_9236)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_9237)))
                  (bvmul #b000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9367))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_9236)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_9237)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9379))))
      (a!3 (not (and (= drdoom_leaf_9390 #b00)
                     (= drdoom_leaf_9239 #x00)
                     (= drdoom_leaf_9240 #x00)
                     (= drdoom_leaf_9241 #x00)
                     (= drdoom_leaf_9242 #x00)
                     (= drdoom_leaf_9243 #x00)))))
(let ((a!4 (not (or (and (= drdoom_leaf_9360 #b000)
                         (= drdoom_leaf_9239 #x00)
                         (= drdoom_leaf_9240 #x00)
                         (= drdoom_leaf_9241 #x00)
                         (= drdoom_leaf_9242 #x00)
                         (= drdoom_leaf_9243 #x00)
                         (bvule a!1 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= drdoom_leaf_9390 #b00)
                         (= drdoom_leaf_9239 #x00)
                         (= drdoom_leaf_9240 #x00)
                         (= drdoom_leaf_9241 #x00)
                         (= drdoom_leaf_9242 #x00)
                         (= drdoom_leaf_9243 #x00)
                         (bvule a!2 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!2)))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_10041))))
(define-fun drdoom_leaf_10043 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_9353)
                         #b0000111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9350
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_10042))))
(define-fun drdoom_leaf_10050 () (_ BitVec 57) ((_ extract 63 7)
  (bvadd (bvadd (bvneg drdoom_leaf_6) drdoom_leaf_12) #xffffffffffcf0017)))
(define-fun drdoom_leaf_10069 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_6306))))))
(define-fun drdoom_leaf_10070 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10069))))))
(define-fun drdoom_leaf_10071 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10070))))))
(define-fun drdoom_leaf_10072 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10071))))))
(define-fun drdoom_leaf_10073 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10072))))))
(define-fun drdoom_leaf_10074 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10073))))))
(define-fun drdoom_leaf_10075 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10074))))))
(define-fun drdoom_leaf_10076 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10075))))))
(define-fun drdoom_leaf_10077 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_5523
     drdoom_leaf_10076))
(define-fun drdoom_leaf_10078 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9282
     drdoom_leaf_10077))
(define-fun drdoom_leaf_10079 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9284
     drdoom_leaf_10078))
(define-fun drdoom_leaf_10080 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9286
     drdoom_leaf_10079))
(define-fun drdoom_leaf_10081 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9288
     drdoom_leaf_10080))
(define-fun drdoom_leaf_10082 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9290
     drdoom_leaf_10081))
(define-fun drdoom_leaf_10083 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9292
     drdoom_leaf_10082))
(define-fun drdoom_leaf_10084 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000017))
     drdoom_leaf_9294
     drdoom_leaf_10083))
(define-fun drdoom_leaf_10085 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000f)))
     #x00
     drdoom_leaf_10084))
(define-fun drdoom_leaf_10088 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9535))))))
(define-fun drdoom_leaf_10089 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10088))))))
(define-fun drdoom_leaf_10090 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10089))))))
(define-fun drdoom_leaf_10091 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10090))))))
(define-fun drdoom_leaf_10092 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10091))))))
(define-fun drdoom_leaf_10093 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10092))))))
(define-fun drdoom_leaf_10094 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10093))))))
(define-fun drdoom_leaf_10095 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10094))))))
(define-fun drdoom_leaf_10096 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_5523
     drdoom_leaf_10095))
(define-fun drdoom_leaf_10097 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9282
     drdoom_leaf_10096))
(define-fun drdoom_leaf_10098 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9284
     drdoom_leaf_10097))
(define-fun drdoom_leaf_10099 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9286
     drdoom_leaf_10098))
(define-fun drdoom_leaf_10100 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9288
     drdoom_leaf_10099))
(define-fun drdoom_leaf_10101 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9290
     drdoom_leaf_10100))
(define-fun drdoom_leaf_10102 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9292
     drdoom_leaf_10101))
(define-fun drdoom_leaf_10103 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9294
     drdoom_leaf_10102))
(define-fun drdoom_leaf_10104 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff)))
     #x00
     drdoom_leaf_10103))
(define-fun drdoom_leaf_10107 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9560))))))
(define-fun drdoom_leaf_10108 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10107))))))
(define-fun drdoom_leaf_10109 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10108))))))
(define-fun drdoom_leaf_10110 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10109))))))
(define-fun drdoom_leaf_10111 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10110))))))
(define-fun drdoom_leaf_10112 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10111))))))
(define-fun drdoom_leaf_10113 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10112))))))
(define-fun drdoom_leaf_10114 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10113))))))
(define-fun drdoom_leaf_10115 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_5523
     drdoom_leaf_10114))
(define-fun drdoom_leaf_10116 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9282
     drdoom_leaf_10115))
(define-fun drdoom_leaf_10117 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9284
     drdoom_leaf_10116))
(define-fun drdoom_leaf_10118 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9286
     drdoom_leaf_10117))
(define-fun drdoom_leaf_10119 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9288
     drdoom_leaf_10118))
(define-fun drdoom_leaf_10120 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9290
     drdoom_leaf_10119))
(define-fun drdoom_leaf_10121 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9292
     drdoom_leaf_10120))
(define-fun drdoom_leaf_10122 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9294
     drdoom_leaf_10121))
(define-fun drdoom_leaf_10123 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe)))
     #x00
     drdoom_leaf_10122))
(define-fun drdoom_leaf_10126 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9585))))))
(define-fun drdoom_leaf_10127 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10126))))))
(define-fun drdoom_leaf_10128 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10127))))))
(define-fun drdoom_leaf_10129 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10128))))))
(define-fun drdoom_leaf_10130 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10129))))))
(define-fun drdoom_leaf_10131 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10130))))))
(define-fun drdoom_leaf_10132 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10131))))))
(define-fun drdoom_leaf_10133 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10132))))))
(define-fun drdoom_leaf_10134 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_5523
     drdoom_leaf_10133))
(define-fun drdoom_leaf_10135 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9282
     drdoom_leaf_10134))
(define-fun drdoom_leaf_10136 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9284
     drdoom_leaf_10135))
(define-fun drdoom_leaf_10137 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9286
     drdoom_leaf_10136))
(define-fun drdoom_leaf_10138 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9288
     drdoom_leaf_10137))
(define-fun drdoom_leaf_10139 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9290
     drdoom_leaf_10138))
(define-fun drdoom_leaf_10140 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9292
     drdoom_leaf_10139))
(define-fun drdoom_leaf_10141 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9294
     drdoom_leaf_10140))
(define-fun drdoom_leaf_10142 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd)))
     #x00
     drdoom_leaf_10141))
(define-fun drdoom_leaf_10145 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9610))))))
(define-fun drdoom_leaf_10146 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10145))))))
(define-fun drdoom_leaf_10147 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10146))))))
(define-fun drdoom_leaf_10148 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10147))))))
(define-fun drdoom_leaf_10149 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10148))))))
(define-fun drdoom_leaf_10150 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10149))))))
(define-fun drdoom_leaf_10151 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10150))))))
(define-fun drdoom_leaf_10152 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10151))))))
(define-fun drdoom_leaf_10153 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_5523
     drdoom_leaf_10152))
(define-fun drdoom_leaf_10154 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9282
     drdoom_leaf_10153))
(define-fun drdoom_leaf_10155 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9284
     drdoom_leaf_10154))
(define-fun drdoom_leaf_10156 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9286
     drdoom_leaf_10155))
(define-fun drdoom_leaf_10157 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9288
     drdoom_leaf_10156))
(define-fun drdoom_leaf_10158 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9290
     drdoom_leaf_10157))
(define-fun drdoom_leaf_10159 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9292
     drdoom_leaf_10158))
(define-fun drdoom_leaf_10160 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9294
     drdoom_leaf_10159))
(define-fun drdoom_leaf_10161 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc)))
     #x00
     drdoom_leaf_10160))
(define-fun drdoom_leaf_10164 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9635))))))
(define-fun drdoom_leaf_10165 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10164))))))
(define-fun drdoom_leaf_10166 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10165))))))
(define-fun drdoom_leaf_10167 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10166))))))
(define-fun drdoom_leaf_10168 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10167))))))
(define-fun drdoom_leaf_10169 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10168))))))
(define-fun drdoom_leaf_10170 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10169))))))
(define-fun drdoom_leaf_10171 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10170))))))
(define-fun drdoom_leaf_10172 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_5523
     drdoom_leaf_10171))
(define-fun drdoom_leaf_10173 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9282
     drdoom_leaf_10172))
(define-fun drdoom_leaf_10174 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9284
     drdoom_leaf_10173))
(define-fun drdoom_leaf_10175 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9286
     drdoom_leaf_10174))
(define-fun drdoom_leaf_10176 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9288
     drdoom_leaf_10175))
(define-fun drdoom_leaf_10177 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9290
     drdoom_leaf_10176))
(define-fun drdoom_leaf_10178 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9292
     drdoom_leaf_10177))
(define-fun drdoom_leaf_10179 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9294
     drdoom_leaf_10178))
(define-fun drdoom_leaf_10180 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb)))
     #x00
     drdoom_leaf_10179))
(define-fun drdoom_leaf_10183 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9660))))))
(define-fun drdoom_leaf_10184 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10183))))))
(define-fun drdoom_leaf_10185 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10184))))))
(define-fun drdoom_leaf_10186 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10185))))))
(define-fun drdoom_leaf_10187 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10186))))))
(define-fun drdoom_leaf_10188 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10187))))))
(define-fun drdoom_leaf_10189 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10188))))))
(define-fun drdoom_leaf_10190 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10189))))))
(define-fun drdoom_leaf_10191 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000a))
     drdoom_leaf_5523
     drdoom_leaf_10190))
(define-fun drdoom_leaf_10192 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_9282
     drdoom_leaf_10191))
(define-fun drdoom_leaf_10193 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9284
     drdoom_leaf_10192))
(define-fun drdoom_leaf_10194 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9286
     drdoom_leaf_10193))
(define-fun drdoom_leaf_10195 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9288
     drdoom_leaf_10194))
(define-fun drdoom_leaf_10196 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9290
     drdoom_leaf_10195))
(define-fun drdoom_leaf_10197 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9292
     drdoom_leaf_10196))
(define-fun drdoom_leaf_10198 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9294
     drdoom_leaf_10197))
(define-fun drdoom_leaf_10199 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa)))
     #x00
     drdoom_leaf_10198))
(define-fun drdoom_leaf_10202 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000001)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9236 drdoom_leaf_9685))))))
(define-fun drdoom_leaf_10203 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000002)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9237 drdoom_leaf_10202))))))
(define-fun drdoom_leaf_10204 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000003)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9238 drdoom_leaf_10203))))))
(define-fun drdoom_leaf_10205 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000004)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9239 drdoom_leaf_10204))))))
(define-fun drdoom_leaf_10206 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000005)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9240 drdoom_leaf_10205))))))
(define-fun drdoom_leaf_10207 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000006)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9241 drdoom_leaf_10206))))))
(define-fun drdoom_leaf_10208 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000007)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9242 drdoom_leaf_10207))))))
(define-fun drdoom_leaf_10209 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_14 a!4) drdoom_leaf_9243 drdoom_leaf_10208))))))
(define-fun drdoom_leaf_10210 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000009))
     drdoom_leaf_5523
     drdoom_leaf_10209))
(define-fun drdoom_leaf_10211 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000a))
     drdoom_leaf_9282
     drdoom_leaf_10210))
(define-fun drdoom_leaf_10212 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_9284
     drdoom_leaf_10211))
(define-fun drdoom_leaf_10213 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9286
     drdoom_leaf_10212))
(define-fun drdoom_leaf_10214 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9288
     drdoom_leaf_10213))
(define-fun drdoom_leaf_10215 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9290
     drdoom_leaf_10214))
(define-fun drdoom_leaf_10216 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9292
     drdoom_leaf_10215))
(define-fun drdoom_leaf_10217 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9294
     drdoom_leaf_10216))
(define-fun drdoom_leaf_10218 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffff9)))
     #x00
     drdoom_leaf_10217))
(define-fun drdoom_leaf_10252 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000008)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9236 drdoom_leaf_8694))))))
(define-fun drdoom_leaf_10253 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x0000000000000009)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9735 drdoom_leaf_10252))))))
(define-fun drdoom_leaf_10254 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000a)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9733 drdoom_leaf_10253))))))
(define-fun drdoom_leaf_10255 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000b)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9731 drdoom_leaf_10254))))))
(define-fun drdoom_leaf_10256 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000c)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9729 drdoom_leaf_10255))))))
(define-fun drdoom_leaf_10257 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000d)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9727 drdoom_leaf_10256))))))
(define-fun drdoom_leaf_10258 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000e)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9725 drdoom_leaf_10257))))))
(define-fun drdoom_leaf_10259 () (_ BitVec 8) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) drdoom_leaf_5523)
                         (bvmul #x0000000000000100
                                ((_ zero_extend 56) drdoom_leaf_9282)))
                  (bvmul #x0000000000010000
                         ((_ zero_extend 56) drdoom_leaf_9284)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000
                                ((_ zero_extend 56) drdoom_leaf_9286)))
                  (bvmul #x0000000100000000
                         ((_ zero_extend 56) drdoom_leaf_9288)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000
                                ((_ zero_extend 56) drdoom_leaf_9290)))
                  (bvmul #x0001000000000000
                         ((_ zero_extend 56) drdoom_leaf_9292)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000
                                ((_ zero_extend 56) drdoom_leaf_9294)))
                  #x000000000000000f)))
  (ite (= drdoom_leaf_8128 a!4) drdoom_leaf_9723 drdoom_leaf_10258))))))
(define-fun drdoom_leaf_10260 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_5523
     drdoom_leaf_10259))
(define-fun drdoom_leaf_10261 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9750
     drdoom_leaf_10260))
(define-fun drdoom_leaf_10262 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9748
     drdoom_leaf_10261))
(define-fun drdoom_leaf_10263 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9746
     drdoom_leaf_10262))
(define-fun drdoom_leaf_10264 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9744
     drdoom_leaf_10263))
(define-fun drdoom_leaf_10265 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9742
     drdoom_leaf_10264))
(define-fun drdoom_leaf_10266 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9740
     drdoom_leaf_10265))
(define-fun drdoom_leaf_10267 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000017))
     drdoom_leaf_9738
     drdoom_leaf_10266))
(define-fun drdoom_leaf_10268 () (_ BitVec 8) (ite (= drdoom_leaf_8128 drdoom_leaf_11) #x00 drdoom_leaf_10267))
(define-fun drdoom_leaf_10269 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000001))
     #x00
     drdoom_leaf_10268))
(define-fun drdoom_leaf_10270 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000002))
     #x00
     drdoom_leaf_10269))
(define-fun drdoom_leaf_10271 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000003))
     #x00
     drdoom_leaf_10270))
(define-fun drdoom_leaf_10272 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000004))
     #x00
     drdoom_leaf_10271))
(define-fun drdoom_leaf_10273 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000005))
     #x00
     drdoom_leaf_10272))
(define-fun drdoom_leaf_10274 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000006))
     #x00
     drdoom_leaf_10273))
(define-fun drdoom_leaf_10275 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000007))
     #x00
     drdoom_leaf_10274))
(define-fun drdoom_leaf_10276 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000008))
     #x00
     drdoom_leaf_10275))
(define-fun drdoom_leaf_10277 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000009))
     #x00
     drdoom_leaf_10276))
(define-fun drdoom_leaf_10278 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000a))
     #x00
     drdoom_leaf_10277))
(define-fun drdoom_leaf_10279 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000b))
     #x00
     drdoom_leaf_10278))
(define-fun drdoom_leaf_10280 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000c))
     #x00
     drdoom_leaf_10279))
(define-fun drdoom_leaf_10281 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000d))
     #x00
     drdoom_leaf_10280))
(define-fun drdoom_leaf_10282 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000e))
     #x00
     drdoom_leaf_10281))
(define-fun drdoom_leaf_10283 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000f))
     #x00
     drdoom_leaf_10282))
(define-fun drdoom_leaf_10289 () (_ BitVec 16) (let ((a!1 (not (or (bvule #b1000000000011100110111 drdoom_leaf_7591)
                    (not (= drdoom_leaf_7851
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_6912
                            #b0000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_7907 #b111111111111111101000)))))
      (a!2 (not (or (bvule #b1000000101101111010101 drdoom_leaf_7591)
                    (not (= drdoom_leaf_7851
                            #b000000000000000000000000000000000000000000))
                    (and (= drdoom_leaf_7851
                            #b000000000000000000000000000000000000000000)
                         (bvule drdoom_leaf_7591 #b1000000001011100111000))))))
  (ite (or a!1 a!2) #x0000 drdoom_leaf_9787)))
(define-fun drdoom_leaf_10290 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_7981)
                         #b0010111))))
(let ((a!2 (not (or (not (= drdoom_leaf_10050
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_10289))))
(define-fun drdoom_leaf_10291 () (_ BitVec 16) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) drdoom_leaf_5523)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) drdoom_leaf_9282)))
                  (bvmul #b000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9421))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) drdoom_leaf_5523)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) drdoom_leaf_9282)))
                  (bvmul #b0000010000000000000000
                         ((_ zero_extend 16) drdoom_leaf_9431))))
      (a!3 (not (and (= drdoom_leaf_9440 #b00)
                     (= drdoom_leaf_9286 #x00)
                     (= drdoom_leaf_9288 #x00)
                     (= drdoom_leaf_9290 #x00)
                     (= drdoom_leaf_9292 #x00)
                     (= drdoom_leaf_9294 #x00)))))
(let ((a!4 (not (or (and (= drdoom_leaf_9419 #b000)
                         (= drdoom_leaf_9286 #x00)
                         (= drdoom_leaf_9288 #x00)
                         (= drdoom_leaf_9290 #x00)
                         (= drdoom_leaf_9292 #x00)
                         (= drdoom_leaf_9294 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= drdoom_leaf_9440 #b00)
                         (= drdoom_leaf_9286 #x00)
                         (= drdoom_leaf_9288 #x00)
                         (= drdoom_leaf_9290 #x00)
                         (= drdoom_leaf_9292 #x00)
                         (= drdoom_leaf_9294 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    (bvule #b1000000101101111011101 a!2)))))
  (ite (or a!4 a!5) #x0000 drdoom_leaf_10290))))
(define-fun drdoom_leaf_10292 () (_ BitVec 16) (let ((a!1 (bvule #b1010010
                  (bvadd (bvadd (bvneg drdoom_leaf_5826) drdoom_leaf_6119)
                         #b0001111))))
(let ((a!2 (not (or (not (= drdoom_leaf_9411
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
  (ite a!2 #x0000 drdoom_leaf_10291))))
(define-fun drdoom_leaf_10300 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_5523
     drdoom_leaf_6306))
(define-fun drdoom_leaf_10301 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9282
     drdoom_leaf_10300))
(define-fun drdoom_leaf_10302 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9284
     drdoom_leaf_10301))
(define-fun drdoom_leaf_10303 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9286
     drdoom_leaf_10302))
(define-fun drdoom_leaf_10304 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9288
     drdoom_leaf_10303))
(define-fun drdoom_leaf_10305 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9290
     drdoom_leaf_10304))
(define-fun drdoom_leaf_10306 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9292
     drdoom_leaf_10305))
(define-fun drdoom_leaf_10307 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000017))
     drdoom_leaf_9294
     drdoom_leaf_10306))
(define-fun drdoom_leaf_10308 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000f)))
     #x00
     drdoom_leaf_10307))
(define-fun drdoom_leaf_10309 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_5523
     drdoom_leaf_9535))
(define-fun drdoom_leaf_10310 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9282
     drdoom_leaf_10309))
(define-fun drdoom_leaf_10311 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9284
     drdoom_leaf_10310))
(define-fun drdoom_leaf_10312 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9286
     drdoom_leaf_10311))
(define-fun drdoom_leaf_10313 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9288
     drdoom_leaf_10312))
(define-fun drdoom_leaf_10314 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9290
     drdoom_leaf_10313))
(define-fun drdoom_leaf_10315 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9292
     drdoom_leaf_10314))
(define-fun drdoom_leaf_10316 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9294
     drdoom_leaf_10315))
(define-fun drdoom_leaf_10317 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000e))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff)))
     #x00
     drdoom_leaf_10316))
(define-fun drdoom_leaf_10318 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_5523
     drdoom_leaf_9560))
(define-fun drdoom_leaf_10319 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9282
     drdoom_leaf_10318))
(define-fun drdoom_leaf_10320 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9284
     drdoom_leaf_10319))
(define-fun drdoom_leaf_10321 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9286
     drdoom_leaf_10320))
(define-fun drdoom_leaf_10322 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9288
     drdoom_leaf_10321))
(define-fun drdoom_leaf_10323 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9290
     drdoom_leaf_10322))
(define-fun drdoom_leaf_10324 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9292
     drdoom_leaf_10323))
(define-fun drdoom_leaf_10325 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9294
     drdoom_leaf_10324))
(define-fun drdoom_leaf_10326 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000d))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe)))
     #x00
     drdoom_leaf_10325))
(define-fun drdoom_leaf_10327 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_5523
     drdoom_leaf_9585))
(define-fun drdoom_leaf_10328 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9282
     drdoom_leaf_10327))
(define-fun drdoom_leaf_10329 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9284
     drdoom_leaf_10328))
(define-fun drdoom_leaf_10330 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9286
     drdoom_leaf_10329))
(define-fun drdoom_leaf_10331 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9288
     drdoom_leaf_10330))
(define-fun drdoom_leaf_10332 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9290
     drdoom_leaf_10331))
(define-fun drdoom_leaf_10333 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9292
     drdoom_leaf_10332))
(define-fun drdoom_leaf_10334 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9294
     drdoom_leaf_10333))
(define-fun drdoom_leaf_10335 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000c))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd)))
     #x00
     drdoom_leaf_10334))
(define-fun drdoom_leaf_10336 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_5523
     drdoom_leaf_9610))
(define-fun drdoom_leaf_10337 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9282
     drdoom_leaf_10336))
(define-fun drdoom_leaf_10338 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9284
     drdoom_leaf_10337))
(define-fun drdoom_leaf_10339 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9286
     drdoom_leaf_10338))
(define-fun drdoom_leaf_10340 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9288
     drdoom_leaf_10339))
(define-fun drdoom_leaf_10341 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9290
     drdoom_leaf_10340))
(define-fun drdoom_leaf_10342 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9292
     drdoom_leaf_10341))
(define-fun drdoom_leaf_10343 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9294
     drdoom_leaf_10342))
(define-fun drdoom_leaf_10344 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000b))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc)))
     #x00
     drdoom_leaf_10343))
(define-fun drdoom_leaf_10345 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_5523
     drdoom_leaf_9635))
(define-fun drdoom_leaf_10346 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9282
     drdoom_leaf_10345))
(define-fun drdoom_leaf_10347 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9284
     drdoom_leaf_10346))
(define-fun drdoom_leaf_10348 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9286
     drdoom_leaf_10347))
(define-fun drdoom_leaf_10349 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9288
     drdoom_leaf_10348))
(define-fun drdoom_leaf_10350 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9290
     drdoom_leaf_10349))
(define-fun drdoom_leaf_10351 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9292
     drdoom_leaf_10350))
(define-fun drdoom_leaf_10352 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9294
     drdoom_leaf_10351))
(define-fun drdoom_leaf_10353 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x000000000000000a))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb)))
     #x00
     drdoom_leaf_10352))
(define-fun drdoom_leaf_10354 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000a))
     drdoom_leaf_5523
     drdoom_leaf_9660))
(define-fun drdoom_leaf_10355 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_9282
     drdoom_leaf_10354))
(define-fun drdoom_leaf_10356 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9284
     drdoom_leaf_10355))
(define-fun drdoom_leaf_10357 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9286
     drdoom_leaf_10356))
(define-fun drdoom_leaf_10358 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9288
     drdoom_leaf_10357))
(define-fun drdoom_leaf_10359 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9290
     drdoom_leaf_10358))
(define-fun drdoom_leaf_10360 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9292
     drdoom_leaf_10359))
(define-fun drdoom_leaf_10361 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9294
     drdoom_leaf_10360))
(define-fun drdoom_leaf_10362 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000009))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa)))
     #x00
     drdoom_leaf_10361))
(define-fun drdoom_leaf_10363 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000009))
     drdoom_leaf_5523
     drdoom_leaf_9685))
(define-fun drdoom_leaf_10364 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000a))
     drdoom_leaf_9282
     drdoom_leaf_10363))
(define-fun drdoom_leaf_10365 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000b))
     drdoom_leaf_9284
     drdoom_leaf_10364))
(define-fun drdoom_leaf_10366 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000c))
     drdoom_leaf_9286
     drdoom_leaf_10365))
(define-fun drdoom_leaf_10367 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000d))
     drdoom_leaf_9288
     drdoom_leaf_10366))
(define-fun drdoom_leaf_10368 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000e))
     drdoom_leaf_9290
     drdoom_leaf_10367))
(define-fun drdoom_leaf_10369 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x000000000000000f))
     drdoom_leaf_9292
     drdoom_leaf_10368))
(define-fun drdoom_leaf_10370 () (_ BitVec 8) (ite (= drdoom_leaf_14 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_9294
     drdoom_leaf_10369))
(define-fun drdoom_leaf_10371 () (_ BitVec 8) (ite (or (= drdoom_leaf_14 drdoom_leaf_11)
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000001))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000002))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000003))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000004))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000005))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000006))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000007))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #x0000000000000008))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xffffffffffffffff))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffe))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffd))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffc))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffb))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffffa))
         (= drdoom_leaf_14 (bvadd drdoom_leaf_11 #xfffffffffffffff9)))
     #x00
     drdoom_leaf_10370))
(define-fun drdoom_leaf_10397 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000010))
     drdoom_leaf_5523
     drdoom_leaf_8694))
(define-fun drdoom_leaf_10398 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000011))
     drdoom_leaf_9750
     drdoom_leaf_10397))
(define-fun drdoom_leaf_10399 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000012))
     drdoom_leaf_9748
     drdoom_leaf_10398))
(define-fun drdoom_leaf_10400 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000013))
     drdoom_leaf_9746
     drdoom_leaf_10399))
(define-fun drdoom_leaf_10401 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000014))
     drdoom_leaf_9744
     drdoom_leaf_10400))
(define-fun drdoom_leaf_10402 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000015))
     drdoom_leaf_9742
     drdoom_leaf_10401))
(define-fun drdoom_leaf_10403 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000016))
     drdoom_leaf_9740
     drdoom_leaf_10402))
(define-fun drdoom_leaf_10404 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_12 #x0000000000000017))
     drdoom_leaf_9738
     drdoom_leaf_10403))
(define-fun drdoom_leaf_10405 () (_ BitVec 8) (ite (= drdoom_leaf_8128 drdoom_leaf_11) #x00 drdoom_leaf_10404))
(define-fun drdoom_leaf_10406 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000001))
     #x00
     drdoom_leaf_10405))
(define-fun drdoom_leaf_10407 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000002))
     #x00
     drdoom_leaf_10406))
(define-fun drdoom_leaf_10408 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000003))
     #x00
     drdoom_leaf_10407))
(define-fun drdoom_leaf_10409 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000004))
     #x00
     drdoom_leaf_10408))
(define-fun drdoom_leaf_10410 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000005))
     #x00
     drdoom_leaf_10409))
(define-fun drdoom_leaf_10411 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000006))
     #x00
     drdoom_leaf_10410))
(define-fun drdoom_leaf_10412 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000007))
     #x00
     drdoom_leaf_10411))
(define-fun drdoom_leaf_10413 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000008))
     #x00
     drdoom_leaf_10412))
(define-fun drdoom_leaf_10414 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x0000000000000009))
     #x00
     drdoom_leaf_10413))
(define-fun drdoom_leaf_10415 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000a))
     #x00
     drdoom_leaf_10414))
(define-fun drdoom_leaf_10416 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000b))
     #x00
     drdoom_leaf_10415))
(define-fun drdoom_leaf_10417 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000c))
     #x00
     drdoom_leaf_10416))
(define-fun drdoom_leaf_10418 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000d))
     #x00
     drdoom_leaf_10417))
(define-fun drdoom_leaf_10419 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000e))
     #x00
     drdoom_leaf_10418))
(define-fun drdoom_leaf_10420 () (_ BitVec 8) (ite (= drdoom_leaf_8128 (bvadd drdoom_leaf_11 #x000000000000000f))
     #x00
     drdoom_leaf_10419))
; instance: mask of leaf 4658
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 4685
(assert (let ((leaf_0 drdoom_leaf_6)) (= (bvand (bvand leaf_0 #x000000000000000f) #xfffffffffffffff0)
   #x0000000000000000)))
; instance: mask of leaf 8709
(assert (let ((leaf_0 drdoom_leaf_6291) (leaf_1 drdoom_leaf_6287) (leaf_2 drdoom_leaf_6280) (leaf_3 drdoom_leaf_6273)) (let ((a!1 (not (or (and (= leaf_3
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_2 #b111111111111111110000))
                    (bvule #b1000000000011101000111 leaf_0)
                    (not (= leaf_1 #b000000000000000000000000000000000000000000)))))
      (a!2 (not (or (not (= leaf_1 #b000000000000000000000000000000000000000000))
                    (and (= leaf_1 #b000000000000000000000000000000000000000000)
                         (bvule leaf_0 #b1000000001011101000000))
                    (bvule #b1000000101101111100101 leaf_0)))))
  (= (bvand (ite (or a!1 a!2) #x0000 #x0000) #xffff) #x0000))))
; instance: mask of leaf 9787
(assert (let ((leaf_0 drdoom_leaf_8709) (leaf_1 drdoom_leaf_6269) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9454)) (let ((a!1 (bvule #b1011010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 9788
(assert (let ((leaf_0 drdoom_leaf_9787) (leaf_1 drdoom_leaf_9431) (leaf_2 drdoom_leaf_9282) (leaf_3 drdoom_leaf_5523) (leaf_4 drdoom_leaf_9294) (leaf_5 drdoom_leaf_9292) (leaf_6 drdoom_leaf_9290) (leaf_7 drdoom_leaf_9288) (leaf_8 drdoom_leaf_9286) (leaf_9 drdoom_leaf_9440) (leaf_10 drdoom_leaf_9421) (leaf_11 drdoom_leaf_9419)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) leaf_3)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_2)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_10))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_2)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_1))))
      (a!3 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)))))
(let ((a!4 (not (or (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    (bvule #b1000000101101111011101 a!2)))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 9789
(assert (let ((leaf_0 drdoom_leaf_9788) (leaf_1 drdoom_leaf_6119) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9411)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 9790
(assert (let ((leaf_0 drdoom_leaf_9789) (leaf_1 drdoom_leaf_9379) (leaf_2 drdoom_leaf_9237) (leaf_3 drdoom_leaf_9236) (leaf_4 drdoom_leaf_9243) (leaf_5 drdoom_leaf_9242) (leaf_6 drdoom_leaf_9241) (leaf_7 drdoom_leaf_9240) (leaf_8 drdoom_leaf_9239) (leaf_9 drdoom_leaf_9390) (leaf_10 drdoom_leaf_9367) (leaf_11 drdoom_leaf_9360)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) leaf_3)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_2)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_10))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_2)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_1))))
      (a!3 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)))))
(let ((a!4 (not (or (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!1 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!2)))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 9791
(assert (let ((leaf_0 drdoom_leaf_9790) (leaf_1 drdoom_leaf_9353) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9350)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 10040
(assert (let ((leaf_0 drdoom_leaf_9787) (leaf_1 drdoom_leaf_9197) (leaf_2 drdoom_leaf_9195) (leaf_3 drdoom_leaf_9193) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9189) (leaf_6 drdoom_leaf_9839) (leaf_7 drdoom_leaf_9830) (leaf_8 drdoom_leaf_9185) (leaf_9 drdoom_leaf_9183) (leaf_10 drdoom_leaf_9820) (leaf_11 drdoom_leaf_9813)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) leaf_9)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_8)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_10))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_9)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_8)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_7))))
      (a!3 (not (and (= leaf_6 #b00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)
                     (= leaf_3 #x00)
                     (= leaf_2 #x00)
                     (= leaf_1 #x00)))))
(let ((a!4 (not (or (and (= leaf_11 #b000)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or (bvule #b1000000101101111011101 a!2)
                    (and (= leaf_6 #b00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (= leaf_3 #x00)
                         (= leaf_2 #x00)
                         (= leaf_1 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    a!3))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 10041
(assert (let ((leaf_0 drdoom_leaf_10040) (leaf_1 drdoom_leaf_9807) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9804)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 10042
(assert (let ((leaf_0 drdoom_leaf_10041) (leaf_1 drdoom_leaf_9379) (leaf_2 drdoom_leaf_9237) (leaf_3 drdoom_leaf_9236) (leaf_4 drdoom_leaf_9243) (leaf_5 drdoom_leaf_9242) (leaf_6 drdoom_leaf_9241) (leaf_7 drdoom_leaf_9240) (leaf_8 drdoom_leaf_9239) (leaf_9 drdoom_leaf_9390) (leaf_10 drdoom_leaf_9367) (leaf_11 drdoom_leaf_9360)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) leaf_3)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_2)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_10))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_2)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_1))))
      (a!3 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)))))
(let ((a!4 (not (or (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!1 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!2)))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 10043
(assert (let ((leaf_0 drdoom_leaf_10042) (leaf_1 drdoom_leaf_9353) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9350)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0000111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 10289
(assert (let ((leaf_0 drdoom_leaf_9787) (leaf_1 drdoom_leaf_7591) (leaf_2 drdoom_leaf_7851) (leaf_3 drdoom_leaf_7907) (leaf_4 drdoom_leaf_6912)) (let ((a!1 (not (or (bvule #b1000000000011100110111 leaf_1)
                    (not (= leaf_2 #b000000000000000000000000000000000000000000))
                    (and (= leaf_4
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_3 #b111111111111111101000)))))
      (a!2 (not (or (bvule #b1000000101101111010101 leaf_1)
                    (not (= leaf_2 #b000000000000000000000000000000000000000000))
                    (and (= leaf_2 #b000000000000000000000000000000000000000000)
                         (bvule leaf_1 #b1000000001011100111000))))))
(let ((a!3 (= (bvand (ite (or a!1 a!2) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!3)))))))
; instance: mask of leaf 10290
(assert (let ((leaf_0 drdoom_leaf_10289) (leaf_1 drdoom_leaf_7981) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_10050)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0010111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: mask of leaf 10291
(assert (let ((leaf_0 drdoom_leaf_10290) (leaf_1 drdoom_leaf_9431) (leaf_2 drdoom_leaf_9282) (leaf_3 drdoom_leaf_5523) (leaf_4 drdoom_leaf_9294) (leaf_5 drdoom_leaf_9292) (leaf_6 drdoom_leaf_9290) (leaf_7 drdoom_leaf_9288) (leaf_8 drdoom_leaf_9286) (leaf_9 drdoom_leaf_9440) (leaf_10 drdoom_leaf_9421) (leaf_11 drdoom_leaf_9419)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 13) leaf_3)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_2)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_10))))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_3)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_2)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_1))))
      (a!3 (not (and (= leaf_9 #b00)
                     (= leaf_8 #x00)
                     (= leaf_7 #x00)
                     (= leaf_6 #x00)
                     (= leaf_5 #x00)
                     (= leaf_4 #x00)))))
(let ((a!4 (not (or (and (= leaf_11 #b000)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!1 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!2)
                    a!3)))
      (a!5 (not (or a!3
                    (and (= leaf_9 #b00)
                         (= leaf_8 #x00)
                         (= leaf_7 #x00)
                         (= leaf_6 #x00)
                         (= leaf_5 #x00)
                         (= leaf_4 #x00)
                         (bvule a!2 #b1000000001011101000000))
                    (bvule #b1000000101101111011101 a!2)))))
(let ((a!6 (= (bvand (ite (or a!4 a!5) #x0000 leaf_0) #xffff) #x0000)))
  (not (and (= (bvand leaf_0 #xffff) #x0000) (not a!6))))))))
; instance: mask of leaf 10292
(assert (let ((leaf_0 drdoom_leaf_10291) (leaf_1 drdoom_leaf_6119) (leaf_2 drdoom_leaf_5826) (leaf_3 drdoom_leaf_9411)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_2) leaf_1) #b0001111))))
(let ((a!2 (not (or (not (= leaf_3
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!1))))
(let ((a!3 (not (= (bvand (ite a!2 #x0000 leaf_0) #xffff) #x0000))))
  (not (and (= (bvand leaf_0 #xffff) #x0000) a!3)))))))
; instance: node 4665 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvsub leaf_0 #x0000000000010000) (bvadd leaf_0 #xffffffffffff0000))))
; instance: node 4684 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6)) (= (bvadd #x0000000000310000 leaf_0) (bvadd leaf_0 #x0000000000310000))))
; instance: node 4694 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6)) (= (bvadd (bvadd leaf_0 #x0000000000310000) #x000000000000004b)
   (bvadd leaf_0 #x000000000031004b))))
; instance: node 5451 (extract)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))))))
  (= a!4 leaf_0)))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9294) (x1 drdoom_leaf_9292) (x2 drdoom_leaf_9290) (x3 drdoom_leaf_9288) (x4 drdoom_leaf_9286) (x5 drdoom_leaf_9284) (x6 drdoom_leaf_9282) (x7 drdoom_leaf_5523) (y0 ((_ zero_extend 56) drdoom_leaf_9294)) (y1 ((_ zero_extend 56) drdoom_leaf_9292)) (y2 ((_ zero_extend 56) drdoom_leaf_9290)) (y3 ((_ zero_extend 56) drdoom_leaf_9288)) (y4 ((_ zero_extend 56) drdoom_leaf_9286)) (y5 ((_ zero_extend 56) drdoom_leaf_9284)) (y6 ((_ zero_extend 56) drdoom_leaf_9282)) (y7 ((_ zero_extend 56) drdoom_leaf_5523))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 5458 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9294)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 5458 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9292)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 5458 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9292)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9290)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 5458 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9290)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9288)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 5458 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9288)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9286)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 5458 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9286)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9284)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 5458 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9284)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9282)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 5458 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9282)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_5523)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 5458 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_5523)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 5458 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9294) (leaf_1 drdoom_leaf_9292) (leaf_2 drdoom_leaf_9290) (leaf_3 drdoom_leaf_9288) (leaf_4 drdoom_leaf_9286) (leaf_5 drdoom_leaf_9284) (leaf_6 drdoom_leaf_9282) (leaf_7 drdoom_leaf_5523)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 5486 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000012 leaf_0) (bvadd leaf_0 #x0000000000000012))))
; instance: node 5489 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000013 leaf_0) (bvadd leaf_0 #x0000000000000013))))
; instance: node 5495 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000015 leaf_0) (bvadd leaf_0 #x0000000000000015))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9197) (x1 drdoom_leaf_9195) (x2 drdoom_leaf_9193) (x3 drdoom_leaf_9191) (x4 drdoom_leaf_9189) (x5 drdoom_leaf_9187) (x6 drdoom_leaf_9185) (x7 drdoom_leaf_9183) (y0 ((_ zero_extend 56) drdoom_leaf_9197)) (y1 ((_ zero_extend 56) drdoom_leaf_9195)) (y2 ((_ zero_extend 56) drdoom_leaf_9193)) (y3 ((_ zero_extend 56) drdoom_leaf_9191)) (y4 ((_ zero_extend 56) drdoom_leaf_9189)) (y5 ((_ zero_extend 56) drdoom_leaf_9187)) (y6 ((_ zero_extend 56) drdoom_leaf_9185)) (y7 ((_ zero_extend 56) drdoom_leaf_9183))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 5510 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9197)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 5510 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9195)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 5510 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9195)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9193)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 5510 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9193)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9191)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 5510 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9191)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9189)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 5510 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9189)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9187)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 5510 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9187)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9185)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 5510 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9185)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_9183)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 5510 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_9183)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 5510 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9197) (leaf_1 drdoom_leaf_9195) (leaf_2 drdoom_leaf_9193) (leaf_3 drdoom_leaf_9191) (leaf_4 drdoom_leaf_9189) (leaf_5 drdoom_leaf_9187) (leaf_6 drdoom_leaf_9185) (leaf_7 drdoom_leaf_9183)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 5514 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_11) (leaf_1 drdoom_leaf_14)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010007))))
; instance: node 5525 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 5528 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 5531 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 5534 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 5537 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 5540 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 5543 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 5553 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvsub leaf_0 #x0000000000010007) (bvadd leaf_0 #xfffffffffffefff9))))
; instance: node 5570 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000014 leaf_0) (bvadd leaf_0 #x0000000000000014))))
; instance: node 5579 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000011 leaf_0) (bvadd leaf_0 #x0000000000000011))))
; instance: node 5587 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000016 leaf_0) (bvadd leaf_0 #x0000000000000016))))
; instance: node 5592 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000017 leaf_0) (bvadd leaf_0 #x0000000000000017))))
; instance: node 5605 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000010 leaf_0) (bvadd leaf_0 #x0000000000000010))))
; instance: node 5606 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_12) (leaf_1 drdoom_leaf_14)) (= (bvsub (bvadd leaf_0 #x0000000000000010) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x0000000000010017))))
; instance: node 5716 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: node 5718 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: node 5723 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 5737 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 5746 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_11) (leaf_1 drdoom_leaf_14)) (= (bvsub (bvadd leaf_0 #x0000000000000008) (bvadd leaf_1 #xfffffffffffefff9))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001000f))))
; instance: node 5747 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 5761 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 5771 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 5772 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 5777 (extract)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 ((_ extract 7 0)
             (bvadd a!3 (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7))))))
  (= a!4 leaf_0)))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9243) (x1 drdoom_leaf_9242) (x2 drdoom_leaf_9241) (x3 drdoom_leaf_9240) (x4 drdoom_leaf_9239) (x5 drdoom_leaf_9238) (x6 drdoom_leaf_9237) (x7 drdoom_leaf_9236) (y0 ((_ zero_extend 56) drdoom_leaf_9243)) (y1 ((_ zero_extend 56) drdoom_leaf_9242)) (y2 ((_ zero_extend 56) drdoom_leaf_9241)) (y3 ((_ zero_extend 56) drdoom_leaf_9240)) (y4 ((_ zero_extend 56) drdoom_leaf_9239)) (y5 ((_ zero_extend 56) drdoom_leaf_9238)) (y6 ((_ zero_extend 56) drdoom_leaf_9237)) (y7 ((_ zero_extend 56) drdoom_leaf_9236))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 5781 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9243)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 5781 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9242)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 5781 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9242)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9241)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 5781 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9241)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9240)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 5781 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9240)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9239)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 5781 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9239)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9238)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 5781 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9238)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9237)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 5781 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9237)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_9236)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 5781 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_9236)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 5781 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9243) (leaf_1 drdoom_leaf_9242) (leaf_2 drdoom_leaf_9241) (leaf_3 drdoom_leaf_9240) (leaf_4 drdoom_leaf_9239) (leaf_5 drdoom_leaf_9238) (leaf_6 drdoom_leaf_9237) (leaf_7 drdoom_leaf_9236)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 5785 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243) (leaf_8 drdoom_leaf_14)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_8) ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvsub (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  (bvadd leaf_8 #xfffffffffffefff9)))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000010007)))
  (= a!4 a!8)))))))
; instance: node 5799 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 5805 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_6)) (= (bvmul #xffffffffffffffff leaf_0) (bvneg leaf_0))))
; instance: node 5809 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6) (leaf_1 drdoom_leaf_9236) (leaf_2 drdoom_leaf_9237) (leaf_3 drdoom_leaf_9238) (leaf_4 drdoom_leaf_9239) (leaf_5 drdoom_leaf_9240) (leaf_6 drdoom_leaf_9241) (leaf_7 drdoom_leaf_9242) (leaf_8 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_0) ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #xffffffffffcf0007
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  #xffffffffffcf0007)))
  (= a!4 a!8)))))))
; instance: node 5818 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 5827 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: node 5829 (bvmul)
(assert (let ((leaf_0 drdoom_leaf_5826)) (= (bvmul #b1111111 leaf_0) (bvneg leaf_0))))
; instance: node 5831 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9353) (leaf_1 drdoom_leaf_5826)) (= (bvadd #b0000111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0000111))))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_9367) (x1 drdoom_leaf_9237) (x2 drdoom_leaf_9236) (y0 ((_ zero_extend 16) drdoom_leaf_9367)) (y1 ((_ zero_extend 13) drdoom_leaf_9237)) (y2 ((_ zero_extend 13) drdoom_leaf_9236))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 5865 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_9367)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 5865 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_9237)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 5865 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_9237)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 5865 (concat, rule 1) link 2
(assert (let ((leaf_2 drdoom_leaf_9236)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 5865 (concat, rule 1) bound 2
(assert (let ((leaf_2 drdoom_leaf_9236)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 5865 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_9367) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9236)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 13) leaf_2)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_1)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 5869 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 5871 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 5873 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_9379) (x1 drdoom_leaf_9237) (x2 drdoom_leaf_9236) (y0 ((_ zero_extend 16) drdoom_leaf_9379)) (y1 ((_ zero_extend 14) drdoom_leaf_9237)) (y2 ((_ zero_extend 14) drdoom_leaf_9236))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 5896 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_9379)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 5896 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_9237)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 5896 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_9237)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 5896 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_9236)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 5896 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_9236)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 5896 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_9379) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9236)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_2)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_1)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 5920 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 6106 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6) (leaf_1 drdoom_leaf_5523) (leaf_2 drdoom_leaf_9282) (leaf_3 drdoom_leaf_9284) (leaf_4 drdoom_leaf_9286) (leaf_5 drdoom_leaf_9288) (leaf_6 drdoom_leaf_9290) (leaf_7 drdoom_leaf_9292) (leaf_8 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_0) ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #xffffffffffcf000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  #xffffffffffcf000f)))
  (= a!4 a!8)))))))
; instance: node 6108 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvsub leaf_0 #x000000000001000f) (bvadd leaf_0 #xfffffffffffefff1))))
; instance: rule 3 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000100000000000000000000)
                (not (= ((_ extract 87 80) x0) #x00)))))
  (not a!1))))
; instance: node 6112 (extract, rule 3) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000100000000000000000000))
; instance: rule 4 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000100000000000000000000000000)
                (not (= ((_ extract 111 104) x0) #x00)))))
  (not a!1))))
; instance: node 6116 (extract, rule 4) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000100000000000000000000000000))
; instance: node 6124 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294) (leaf_8 drdoom_leaf_14)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_8) ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000001000f)))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9)) a!8)))))))
; instance: rule 5 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000010000000000000000000000)
                (not (= ((_ extract 95 88) x0) #x00)))))
  (not a!1))))
; instance: node 6127 (extract, rule 5) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000010000000000000000000000))
; instance: node 6144 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6159 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_11) (leaf_1 drdoom_leaf_14)) (= (bvsub leaf_0 (bvadd leaf_1 #xfffffffffffefff1))
   (bvadd (bvadd leaf_0 (bvneg leaf_1)) #x000000000001000f))))
; instance: rule 6 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000001000000000000000000000000)
                (not (= ((_ extract 103 96) x0) #x00)))))
  (not a!1))))
; instance: node 6161 (extract, rule 6) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000001000000000000000000000000))
; instance: node 6165 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6119) (leaf_1 drdoom_leaf_5826)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 6173 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6175 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6177 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6179 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6181 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6183 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6185 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_9421) (x1 drdoom_leaf_9282) (x2 drdoom_leaf_5523) (y0 ((_ zero_extend 16) drdoom_leaf_9421)) (y1 ((_ zero_extend 13) drdoom_leaf_9282)) (y2 ((_ zero_extend 13) drdoom_leaf_5523))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 6189 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_9421)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 6189 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_9282)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 6189 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_9282)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 6189 (concat, rule 1) link 2
(assert (let ((leaf_2 drdoom_leaf_5523)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 6189 (concat, rule 1) bound 2
(assert (let ((leaf_2 drdoom_leaf_5523)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 6189 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_9421) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_5523)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 13) leaf_2)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_1)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: rule 7 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000000010000)
                (not (= ((_ extract 23 16) x0) #x00)))))
  (not a!1))))
; instance: node 6193 (extract, rule 7) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000000010000))
; instance: rule 8 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000001000000)
                (not (= ((_ extract 31 24) x0) #x00)))))
  (not a!1))))
; instance: node 6195 (extract, rule 8) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000001000000))
; instance: rule 9 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000100000000)
                (not (= ((_ extract 39 32) x0) #x00)))))
  (not a!1))))
; instance: node 6196 (extract, rule 9) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000100000000))
; instance: rule 10 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000010000000000)
                (not (= ((_ extract 47 40) x0) #x00)))))
  (not a!1))))
; instance: node 6198 (extract, rule 10) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000010000000000))
; instance: rule 11 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000001000000000000)
                (not (= ((_ extract 55 48) x0) #x00)))))
  (not a!1))))
; instance: node 6199 (extract, rule 11) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000001000000000000))
; instance: rule 12 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00010000000000000000000000000000)
                (not (= ((_ extract 119 112) x0) #x00)))))
  (not a!1))))
; instance: node 6201 (extract, rule 12) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00010000000000000000000000000000))
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_9431) (x1 drdoom_leaf_9282) (x2 drdoom_leaf_5523) (y0 ((_ zero_extend 16) drdoom_leaf_9431)) (y1 ((_ zero_extend 14) drdoom_leaf_9282)) (y2 ((_ zero_extend 14) drdoom_leaf_5523))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 6219 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_9431)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 6219 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_9282)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 6219 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_9282)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 6219 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_5523)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 6219 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_5523)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 6219 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_9431) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_5523)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_2)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_1)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: rule 13 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000000000000000100)
                (not (= ((_ extract 15 8) x0) #x00)))))
  (not a!1))))
; instance: node 6222 (extract, rule 13) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000000000000000100))
; instance: node 6225 (extract)
(assert (= #x00 ((_ extract 7 0) #x00000000000000000000000000000000)))
; instance: rule 14 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x01000000000000000000000000000000)
                (not (= ((_ extract 127 120) x0) #x00)))))
  (not a!1))))
; instance: node 6227 (extract, rule 14) bound 0
(assert (bvult #x00000000000000000000000000000000 #x01000000000000000000000000000000))
; instance: rule 15 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000000100000000000000)
                (not (= ((_ extract 63 56) x0) #x00)))))
  (not a!1))))
; instance: node 6236 (extract, rule 15) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000000100000000000000))
; instance: rule 16 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000000010000000000000000)
                (not (= ((_ extract 71 64) x0) #x00)))))
  (not a!1))))
; instance: node 6237 (extract, rule 16) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000000010000000000000000))
; instance: rule 17 (extract)
(assert (let ((x0 #x00000000000000000000000000000000)) (let ((a!1 (and (bvult x0 #x00000000000001000000000000000000)
                (not (= ((_ extract 79 72) x0) #x00)))))
  (not a!1))))
; instance: node 6238 (extract, rule 17) bound 0
(assert (bvult #x00000000000000000000000000000000 #x00000000000001000000000000000000))
; instance: node 6258 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11) (leaf_1 drdoom_leaf_6)) (= (bvadd #xffffffffffcf000f leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcf000f))))
; instance: node 6274 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6269) (leaf_1 drdoom_leaf_5826)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 6370 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000001 leaf_0) (bvadd leaf_0 #x0000000000000001))))
; instance: node 6437 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000002 leaf_0) (bvadd leaf_0 #x0000000000000002))))
; instance: node 6504 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000003 leaf_0) (bvadd leaf_0 #x0000000000000003))))
; instance: node 6571 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000004 leaf_0) (bvadd leaf_0 #x0000000000000004))))
; instance: node 6638 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000005 leaf_0) (bvadd leaf_0 #x0000000000000005))))
; instance: node 6705 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000006 leaf_0) (bvadd leaf_0 #x0000000000000006))))
; instance: node 6772 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000007 leaf_0) (bvadd leaf_0 #x0000000000000007))))
; instance: node 6845 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xffffffffffffffff leaf_0) (bvadd leaf_0 #xffffffffffffffff))))
; instance: node 6848 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffffe leaf_0) (bvadd leaf_0 #xfffffffffffffffe))))
; instance: node 6851 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffffd leaf_0) (bvadd leaf_0 #xfffffffffffffffd))))
; instance: node 6854 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffffc leaf_0) (bvadd leaf_0 #xfffffffffffffffc))))
; instance: node 6857 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffffb leaf_0) (bvadd leaf_0 #xfffffffffffffffb))))
; instance: node 6860 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffffa leaf_0) (bvadd leaf_0 #xfffffffffffffffa))))
; instance: node 6863 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (bvadd #xfffffffffffffff9 leaf_0) (bvadd leaf_0 #xfffffffffffffff9))))
; instance: node 6865 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: node 6867 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 6869 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 6871 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 6873 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 6875 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 6877 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_5523) (leaf_1 drdoom_leaf_9282) (leaf_2 drdoom_leaf_9284) (leaf_3 drdoom_leaf_9286) (leaf_4 drdoom_leaf_9288) (leaf_5 drdoom_leaf_9290) (leaf_6 drdoom_leaf_9292) (leaf_7 drdoom_leaf_9294)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 6879 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xffffffffffffffff
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xffffffffffffffff)))
  (= a!4 a!5)))))))
; instance: node 6881 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffffe
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffffe)))
  (= a!4 a!5)))))))
; instance: node 6883 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffffd
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffffd)))
  (= a!4 a!5)))))))
; instance: node 6885 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffffc
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffffc)))
  (= a!4 a!5)))))))
; instance: node 6887 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffffb
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffffb)))
  (= a!4 a!5)))))))
; instance: node 6889 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffffa
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffffa)))
  (= a!4 a!5)))))))
; instance: node 6891 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9236) (leaf_1 drdoom_leaf_9237) (leaf_2 drdoom_leaf_9238) (leaf_3 drdoom_leaf_9239) (leaf_4 drdoom_leaf_9240) (leaf_5 drdoom_leaf_9241) (leaf_6 drdoom_leaf_9242) (leaf_7 drdoom_leaf_9243)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #xfffffffffffffff9
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #xfffffffffffffff9)))
  (= a!4 a!5)))))))
; instance: node 6915 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 6929 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 7003 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 7014 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 7136 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 7159 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000007
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000007)))
  (= a!4 a!5)))))))
; instance: rule 1 (concat)
(assert (let ((x0 drdoom_leaf_9820) (x1 drdoom_leaf_9185) (x2 drdoom_leaf_9183) (y0 ((_ zero_extend 16) drdoom_leaf_9820)) (y1 ((_ zero_extend 13) drdoom_leaf_9185)) (y2 ((_ zero_extend 13) drdoom_leaf_9183))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b000010000000000000000)
                            (bvmul y1 #b000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 4 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b000000000000100000000)
            (bvult y2 #b000000000000100000000)
            (not a!1))))))
; instance: node 7160 (concat, rule 1) link 0
(assert (let ((leaf_0 drdoom_leaf_9820)) (= leaf_0 ((_ extract 4 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 7160 (concat, rule 1) link 1
(assert (let ((leaf_1 drdoom_leaf_9185)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 13) leaf_1)))))
; instance: node 7160 (concat, rule 1) bound 1
(assert (let ((leaf_1 drdoom_leaf_9185)) (bvult ((_ zero_extend 13) leaf_1) #b000000000000100000000)))
; instance: node 7160 (concat, rule 1) link 2
(assert (let ((leaf_2 drdoom_leaf_9183)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 13) leaf_2)))))
; instance: node 7160 (concat, rule 1) bound 2
(assert (let ((leaf_2 drdoom_leaf_9183)) (bvult ((_ zero_extend 13) leaf_2) #b000000000000100000000)))
; instance: node 7160 (concat, rule 1) recombine
(assert (let ((leaf_0 drdoom_leaf_9820) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9183)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b000010000000000000000)
                         (bvmul ((_ zero_extend 13) leaf_1)
                                #b000000000000100000000))
                  ((_ zero_extend 13) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 13) leaf_2)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_1)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 7181 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_6) (leaf_1 drdoom_leaf_9183) (leaf_2 drdoom_leaf_9185) (leaf_3 drdoom_leaf_9187) (leaf_4 drdoom_leaf_9189) (leaf_5 drdoom_leaf_9191) (leaf_6 drdoom_leaf_9193) (leaf_7 drdoom_leaf_9195) (leaf_8 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_1)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_0) ((_ zero_extend 56) leaf_1))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_2)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_3)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_4)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_5)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_6)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_7)))))
(let ((a!4 (bvadd #xffffffffffcf000f
                  (bvneg leaf_0)
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_8)))
                  #xffffffffffcf000f)))
  (= a!4 a!8)))))))
; instance: node 7183 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000001
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000001)))
  (= a!4 a!5)))))))
; instance: node 7185 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000002
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000002)))
  (= a!4 a!5)))))))
; instance: node 7214 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: node 7215 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: rule 2 (concat)
(assert (let ((x0 drdoom_leaf_9830) (x1 drdoom_leaf_9185) (x2 drdoom_leaf_9183) (y0 ((_ zero_extend 16) drdoom_leaf_9830)) (y1 ((_ zero_extend 14) drdoom_leaf_9185)) (y2 ((_ zero_extend 14) drdoom_leaf_9183))) (let ((a!1 (= (concat (concat x0 x1) x2)
              (bvadd (bvadd (bvmul y0 #b0000010000000000000000)
                            (bvmul y1 #b0000000000000100000000))
                     y2))))
  (not (and (= x0 ((_ extract 5 0) y0))
            (= x1 ((_ extract 7 0) y1))
            (= x2 ((_ extract 7 0) y2))
            (bvult y1 #b0000000000000100000000)
            (bvult y2 #b0000000000000100000000)
            (not a!1))))))
; instance: node 7243 (concat, rule 2) link 0
(assert (let ((leaf_0 drdoom_leaf_9830)) (= leaf_0 ((_ extract 5 0) ((_ zero_extend 16) leaf_0)))))
; instance: node 7243 (concat, rule 2) link 1
(assert (let ((leaf_1 drdoom_leaf_9185)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 14) leaf_1)))))
; instance: node 7243 (concat, rule 2) bound 1
(assert (let ((leaf_1 drdoom_leaf_9185)) (bvult ((_ zero_extend 14) leaf_1) #b0000000000000100000000)))
; instance: node 7243 (concat, rule 2) link 2
(assert (let ((leaf_2 drdoom_leaf_9183)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 14) leaf_2)))))
; instance: node 7243 (concat, rule 2) bound 2
(assert (let ((leaf_2 drdoom_leaf_9183)) (bvult ((_ zero_extend 14) leaf_2) #b0000000000000100000000)))
; instance: node 7243 (concat, rule 2) recombine
(assert (let ((leaf_0 drdoom_leaf_9830) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9183)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 16) leaf_0)
                                #b0000010000000000000000)
                         (bvmul ((_ zero_extend 14) leaf_1)
                                #b0000000000000100000000))
                  ((_ zero_extend 14) leaf_2)))
      (a!2 (bvadd (bvadd ((_ zero_extend 14) leaf_2)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_1)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_0)))))
  (= a!1 a!2))))
; instance: node 7291 (bvsub)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197) (leaf_8 drdoom_leaf_14)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2))))
      (a!5 (bvadd (bvadd (bvadd (bvneg leaf_8) ((_ zero_extend 56) leaf_0))
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4))))
      (a!6 (bvadd (bvadd a!5
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6))))
      (a!7 (bvadd (bvadd a!6
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000008))
      (a!8 (bvadd (bvadd a!7
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x000000000001000f)))
  (= (bvsub a!4 (bvadd leaf_8 #xfffffffffffefff9)) a!8)))))))
; instance: node 7340 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (bvadd #x0000000000000008 leaf_0) (bvadd leaf_0 #x0000000000000008))))
; instance: node 7392 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000004
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000004)))
  (= a!4 a!5)))))))
; instance: node 7394 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000005
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000005)))
  (= a!4 a!5)))))))
; instance: node 7448 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000003
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000003)))
  (= a!4 a!5)))))))
; instance: node 7462 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9807) (leaf_1 drdoom_leaf_5826)) (= (bvadd #b0001111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0001111))))
; instance: node 7464 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (bvadd #x0000000000000006
                  (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))))
      (a!5 (bvadd (bvadd a!3
                         (bvmul #x0100000000000000 ((_ zero_extend 56) leaf_7)))
                  #x0000000000000006)))
  (= a!4 a!5)))))))
; instance: node 7488 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_9183) (leaf_1 drdoom_leaf_9185) (leaf_2 drdoom_leaf_9187) (leaf_3 drdoom_leaf_9189) (leaf_4 drdoom_leaf_9191) (leaf_5 drdoom_leaf_9193) (leaf_6 drdoom_leaf_9195) (leaf_7 drdoom_leaf_9197)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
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
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9702) (x1 drdoom_leaf_9677) (x2 drdoom_leaf_9652) (x3 drdoom_leaf_9627) (x4 drdoom_leaf_9602) (x5 drdoom_leaf_9577) (x6 drdoom_leaf_9552) (x7 drdoom_leaf_9527) (y0 ((_ zero_extend 56) drdoom_leaf_9702)) (y1 ((_ zero_extend 56) drdoom_leaf_9677)) (y2 ((_ zero_extend 56) drdoom_leaf_9652)) (y3 ((_ zero_extend 56) drdoom_leaf_9627)) (y4 ((_ zero_extend 56) drdoom_leaf_9602)) (y5 ((_ zero_extend 56) drdoom_leaf_9577)) (y6 ((_ zero_extend 56) drdoom_leaf_9552)) (y7 ((_ zero_extend 56) drdoom_leaf_9527))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 7492 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9702)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 7492 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9677)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 7492 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9677)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9652)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 7492 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9652)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9627)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 7492 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9627)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9602)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 7492 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9602)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9577)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 7492 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9577)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9552)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 7492 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9552)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_9527)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 7492 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_9527)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 7492 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9702) (leaf_1 drdoom_leaf_9677) (leaf_2 drdoom_leaf_9652) (leaf_3 drdoom_leaf_9627) (leaf_4 drdoom_leaf_9602) (leaf_5 drdoom_leaf_9577) (leaf_6 drdoom_leaf_9552) (leaf_7 drdoom_leaf_9527)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 7509 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_7981) (leaf_1 drdoom_leaf_5826)) (= (bvadd #b0010111 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #b0010111))))
; instance: node 7511 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000f leaf_0) (bvadd leaf_0 #x000000000000000f))))
; instance: node 7570 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000d leaf_0) (bvadd leaf_0 #x000000000000000d))))
; instance: node 7655 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6291) (leaf_1 drdoom_leaf_6287) (leaf_2 drdoom_leaf_6280) (leaf_3 drdoom_leaf_6273) (leaf_4 drdoom_leaf_6269) (leaf_5 drdoom_leaf_5826) (leaf_6 drdoom_leaf_9454) (leaf_7 drdoom_leaf_9197) (leaf_8 drdoom_leaf_9195) (leaf_9 drdoom_leaf_9193) (leaf_10 drdoom_leaf_9191) (leaf_11 drdoom_leaf_9189) (leaf_12 drdoom_leaf_9839) (leaf_13 drdoom_leaf_9830) (leaf_14 drdoom_leaf_9185) (leaf_15 drdoom_leaf_9183) (leaf_16 drdoom_leaf_9820) (leaf_17 drdoom_leaf_9813) (leaf_18 drdoom_leaf_9807) (leaf_19 drdoom_leaf_9804) (leaf_20 drdoom_leaf_9379) (leaf_21 drdoom_leaf_9237) (leaf_22 drdoom_leaf_9236) (leaf_23 drdoom_leaf_9243) (leaf_24 drdoom_leaf_9242) (leaf_25 drdoom_leaf_9241) (leaf_26 drdoom_leaf_9240) (leaf_27 drdoom_leaf_9239) (leaf_28 drdoom_leaf_9390) (leaf_29 drdoom_leaf_9367) (leaf_30 drdoom_leaf_9360) (leaf_31 drdoom_leaf_9353) (leaf_32 drdoom_leaf_9350)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_31) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 13) leaf_22)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_21)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_29))))
      (a!4 (bvadd (bvadd ((_ zero_extend 14) leaf_22)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_21)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_20))))
      (a!5 (not (and (= leaf_28 #b00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     (= leaf_25 #x00)
                     (= leaf_24 #x00)
                     (= leaf_23 #x00))))
      (a!8 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_18) #b0001111)))
      (a!10 (bvadd (bvadd ((_ zero_extend 13) leaf_15)
                          (bvmul #b000000000000100000000
                                 ((_ zero_extend 13) leaf_14)))
                   (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_16))))
      (a!11 (bvadd (bvadd ((_ zero_extend 14) leaf_15)
                          (bvmul #b0000000000000100000000
                                 ((_ zero_extend 14) leaf_14)))
                   (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_13))))
      (a!12 (not (and (= leaf_12 #b00)
                      (= leaf_11 #x00)
                      (= leaf_10 #x00)
                      (= leaf_9 #x00)
                      (= leaf_8 #x00)
                      (= leaf_7 #x00))))
      (a!15 (bvule #b1011010 (bvadd (bvadd (bvneg leaf_5) leaf_4) #b0001111)))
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
      (a!6 (not (or (and (= leaf_30 #b000)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (bvule a!3 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!4)
                    a!5)))
      (a!7 (not (or a!5
                    (and (= leaf_28 #b00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (bvule a!4 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!4))))
      (a!9 (not (or (not (= leaf_19
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!13 (not (or (and (= leaf_17 #b000)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (= leaf_9 #x00)
                          (= leaf_8 #x00)
                          (= leaf_7 #x00)
                          (bvule a!10 #b111111111111111110000))
                     (bvule #b1000000000011100111111 a!11)
                     a!12)))
      (a!14 (not (or (bvule #b1000000101101111011101 a!11)
                     (and (= leaf_12 #b00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (= leaf_9 #x00)
                          (= leaf_8 #x00)
                          (= leaf_7 #x00)
                          (bvule a!11 #b1000000001011101000000))
                     a!12)))
      (a!16 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!15))))
(let ((a!19 (or a!2 (or a!6 a!7) a!9 (or a!13 a!14) a!16 (or a!17 a!18))))
  (= (distinct a!19 a!19) false))))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9685) (x1 drdoom_leaf_9660) (x2 drdoom_leaf_9635) (x3 drdoom_leaf_9610) (x4 drdoom_leaf_9585) (x5 drdoom_leaf_9560) (x6 drdoom_leaf_9535) (x7 drdoom_leaf_6306) (y0 ((_ zero_extend 56) drdoom_leaf_9685)) (y1 ((_ zero_extend 56) drdoom_leaf_9660)) (y2 ((_ zero_extend 56) drdoom_leaf_9635)) (y3 ((_ zero_extend 56) drdoom_leaf_9610)) (y4 ((_ zero_extend 56) drdoom_leaf_9585)) (y5 ((_ zero_extend 56) drdoom_leaf_9560)) (y6 ((_ zero_extend 56) drdoom_leaf_9535)) (y7 ((_ zero_extend 56) drdoom_leaf_6306))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 7657 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9685)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 7657 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9660)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 7657 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9660)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9635)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 7657 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9635)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9610)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 7657 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9610)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9585)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 7657 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9585)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9560)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 7657 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9560)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9535)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 7657 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9535)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_6306)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 7657 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_6306)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 7657 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9685) (leaf_1 drdoom_leaf_9660) (leaf_2 drdoom_leaf_9635) (leaf_3 drdoom_leaf_9610) (leaf_4 drdoom_leaf_9585) (leaf_5 drdoom_leaf_9560) (leaf_6 drdoom_leaf_9535) (leaf_7 drdoom_leaf_6306)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 7715 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000c leaf_0) (bvadd leaf_0 #x000000000000000c))))
; instance: node 7731 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000e leaf_0) (bvadd leaf_0 #x000000000000000e))))
; instance: node 7766 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000a leaf_0) (bvadd leaf_0 #x000000000000000a))))
; instance: node 7768 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x000000000000000b leaf_0) (bvadd leaf_0 #x000000000000000b))))
; instance: node 7892 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12)) (= (bvadd #x0000000000000009 leaf_0) (bvadd leaf_0 #x0000000000000009))))
; instance: node 7928 (bvadd)
(assert (let ((leaf_0 drdoom_leaf_12) (leaf_1 drdoom_leaf_6)) (= (bvadd #xffffffffffcf0017 leaf_0 (bvneg leaf_1))
   (bvadd (bvadd (bvneg leaf_1) leaf_0) #xffffffffffcf0017))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_9955) (x1 drdoom_leaf_9944) (x2 drdoom_leaf_9933) (x3 drdoom_leaf_9922) (x4 drdoom_leaf_9911) (x5 drdoom_leaf_9900) (x6 drdoom_leaf_9889) (x7 drdoom_leaf_9878) (y0 ((_ zero_extend 56) drdoom_leaf_9955)) (y1 ((_ zero_extend 56) drdoom_leaf_9944)) (y2 ((_ zero_extend 56) drdoom_leaf_9933)) (y3 ((_ zero_extend 56) drdoom_leaf_9922)) (y4 ((_ zero_extend 56) drdoom_leaf_9911)) (y5 ((_ zero_extend 56) drdoom_leaf_9900)) (y6 ((_ zero_extend 56) drdoom_leaf_9889)) (y7 ((_ zero_extend 56) drdoom_leaf_9878))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 8000 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_9955)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 8000 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_9944)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 8000 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_9944)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_9933)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 8000 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_9933)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_9922)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 8000 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_9922)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_9911)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 8000 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_9911)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_9900)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 8000 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_9900)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_9889)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 8000 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_9889)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_9878)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 8000 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_9878)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 8000 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_9955) (leaf_1 drdoom_leaf_9944) (leaf_2 drdoom_leaf_9933) (leaf_3 drdoom_leaf_9922) (leaf_4 drdoom_leaf_9911) (leaf_5 drdoom_leaf_9900) (leaf_6 drdoom_leaf_9889) (leaf_7 drdoom_leaf_9878)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 8049 (distinct)
(assert (let ((leaf_0 drdoom_leaf_9878) (leaf_1 drdoom_leaf_9889) (leaf_2 drdoom_leaf_9900) (leaf_3 drdoom_leaf_9911) (leaf_4 drdoom_leaf_9922) (leaf_5 drdoom_leaf_9933) (leaf_6 drdoom_leaf_9944) (leaf_7 drdoom_leaf_9955)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 8055 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10043)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 8218 (distinct)
(assert (let ((leaf_0 drdoom_leaf_9527) (leaf_1 drdoom_leaf_9552) (leaf_2 drdoom_leaf_9577) (leaf_3 drdoom_leaf_9602) (leaf_4 drdoom_leaf_9627) (leaf_5 drdoom_leaf_9652) (leaf_6 drdoom_leaf_9677) (leaf_7 drdoom_leaf_9702)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 8219 (distinct)
(assert (let ((leaf_0 drdoom_leaf_13)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8221 (distinct)
(assert (let ((leaf_0 drdoom_leaf_21)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8261 (distinct)
(assert (let ((leaf_0 drdoom_leaf_20)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8263 (distinct)
(assert (let ((leaf_0 drdoom_leaf_19)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8278 (distinct)
(assert (let ((leaf_0 drdoom_leaf_22)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8300 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10034)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8334 (distinct)
(assert (let ((leaf_0 drdoom_leaf_8)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8342 (distinct)
(assert (let ((leaf_0 drdoom_leaf_29)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8345 (distinct)
(assert (let ((leaf_0 drdoom_leaf_14)) (= (distinct (bvadd leaf_0 #x0000000000000008)
             (bvadd leaf_0 #x0000000000000008))
   false)))
; instance: node 8347 (distinct)
(assert (let ((leaf_0 drdoom_leaf_9791)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_10218) (x1 drdoom_leaf_10199) (x2 drdoom_leaf_10180) (x3 drdoom_leaf_10161) (x4 drdoom_leaf_10142) (x5 drdoom_leaf_10123) (x6 drdoom_leaf_10104) (x7 drdoom_leaf_10085) (y0 ((_ zero_extend 56) drdoom_leaf_10218)) (y1 ((_ zero_extend 56) drdoom_leaf_10199)) (y2 ((_ zero_extend 56) drdoom_leaf_10180)) (y3 ((_ zero_extend 56) drdoom_leaf_10161)) (y4 ((_ zero_extend 56) drdoom_leaf_10142)) (y5 ((_ zero_extend 56) drdoom_leaf_10123)) (y6 ((_ zero_extend 56) drdoom_leaf_10104)) (y7 ((_ zero_extend 56) drdoom_leaf_10085))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 8527 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_10218)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 8527 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_10199)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 8527 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_10199)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_10180)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 8527 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_10180)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_10161)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 8527 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_10161)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_10142)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 8527 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_10142)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_10123)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 8527 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_10123)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_10104)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 8527 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_10104)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_10085)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 8527 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_10085)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 8527 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_10218) (leaf_1 drdoom_leaf_10199) (leaf_2 drdoom_leaf_10180) (leaf_3 drdoom_leaf_10161) (leaf_4 drdoom_leaf_10142) (leaf_5 drdoom_leaf_10123) (leaf_6 drdoom_leaf_10104) (leaf_7 drdoom_leaf_10085)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 8592 (distinct)
(assert (let ((leaf_0 drdoom_leaf_9783)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8711 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6291) (leaf_1 drdoom_leaf_6287) (leaf_2 drdoom_leaf_6280) (leaf_3 drdoom_leaf_6273) (leaf_4 drdoom_leaf_6269) (leaf_5 drdoom_leaf_5826) (leaf_6 drdoom_leaf_9454) (leaf_7 drdoom_leaf_9431) (leaf_8 drdoom_leaf_9282) (leaf_9 drdoom_leaf_5523) (leaf_10 drdoom_leaf_9294) (leaf_11 drdoom_leaf_9292) (leaf_12 drdoom_leaf_9290) (leaf_13 drdoom_leaf_9288) (leaf_14 drdoom_leaf_9286) (leaf_15 drdoom_leaf_9440) (leaf_16 drdoom_leaf_9421) (leaf_17 drdoom_leaf_9419) (leaf_18 drdoom_leaf_6119) (leaf_19 drdoom_leaf_9411) (leaf_20 drdoom_leaf_9379) (leaf_21 drdoom_leaf_9237) (leaf_22 drdoom_leaf_9236) (leaf_23 drdoom_leaf_9243) (leaf_24 drdoom_leaf_9242) (leaf_25 drdoom_leaf_9241) (leaf_26 drdoom_leaf_9240) (leaf_27 drdoom_leaf_9239) (leaf_28 drdoom_leaf_9390) (leaf_29 drdoom_leaf_9367) (leaf_30 drdoom_leaf_9360) (leaf_31 drdoom_leaf_9353) (leaf_32 drdoom_leaf_9350)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_31) #b0000111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 13) leaf_22)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_21)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_29))))
      (a!4 (bvadd (bvadd ((_ zero_extend 14) leaf_22)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_21)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_20))))
      (a!5 (not (and (= leaf_28 #b00)
                     (= leaf_27 #x00)
                     (= leaf_26 #x00)
                     (= leaf_25 #x00)
                     (= leaf_24 #x00)
                     (= leaf_23 #x00))))
      (a!8 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_18) #b0001111)))
      (a!10 (bvadd (bvadd ((_ zero_extend 13) leaf_9)
                          (bvmul #b000000000000100000000
                                 ((_ zero_extend 13) leaf_8)))
                   (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_16))))
      (a!11 (bvadd (bvadd ((_ zero_extend 14) leaf_9)
                          (bvmul #b0000000000000100000000
                                 ((_ zero_extend 14) leaf_8)))
                   (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_7))))
      (a!12 (not (and (= leaf_15 #b00)
                      (= leaf_14 #x00)
                      (= leaf_13 #x00)
                      (= leaf_12 #x00)
                      (= leaf_11 #x00)
                      (= leaf_10 #x00))))
      (a!15 (bvule #b1011010 (bvadd (bvadd (bvneg leaf_5) leaf_4) #b0001111)))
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
      (a!6 (not (or (and (= leaf_30 #b000)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (bvule a!3 #b111111111111111111000))
                    (bvule #b1000000000011101000111 a!4)
                    a!5)))
      (a!7 (not (or a!5
                    (and (= leaf_28 #b00)
                         (= leaf_27 #x00)
                         (= leaf_26 #x00)
                         (= leaf_25 #x00)
                         (= leaf_24 #x00)
                         (= leaf_23 #x00)
                         (bvule a!4 #b1000000001011101001000))
                    (bvule #b1000000101101111100101 a!4))))
      (a!9 (not (or (not (= leaf_19
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!13 (not (or (and (= leaf_17 #b000)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (bvule a!10 #b111111111111111110000))
                     (bvule #b1000000000011100111111 a!11)
                     a!12)))
      (a!14 (not (or a!12
                     (and (= leaf_15 #b00)
                          (= leaf_14 #x00)
                          (= leaf_13 #x00)
                          (= leaf_12 #x00)
                          (= leaf_11 #x00)
                          (= leaf_10 #x00)
                          (bvule a!11 #b1000000001011101000000))
                     (bvule #b1000000101101111011101 a!11))))
      (a!16 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!15))))
(let ((a!19 (or a!2 (or a!6 a!7) a!9 (or a!13 a!14) a!16 (or a!17 a!18))))
  (= (distinct a!19 a!19) false))))))
; instance: node 8786 (distinct)
(assert (let ((leaf_0 drdoom_leaf_11)) (= (distinct leaf_0 leaf_0) false)))
; instance: rule 0 (concat)
(assert (let ((x0 drdoom_leaf_10371) (x1 drdoom_leaf_10362) (x2 drdoom_leaf_10353) (x3 drdoom_leaf_10344) (x4 drdoom_leaf_10335) (x5 drdoom_leaf_10326) (x6 drdoom_leaf_10317) (x7 drdoom_leaf_10308) (y0 ((_ zero_extend 56) drdoom_leaf_10371)) (y1 ((_ zero_extend 56) drdoom_leaf_10362)) (y2 ((_ zero_extend 56) drdoom_leaf_10353)) (y3 ((_ zero_extend 56) drdoom_leaf_10344)) (y4 ((_ zero_extend 56) drdoom_leaf_10335)) (y5 ((_ zero_extend 56) drdoom_leaf_10326)) (y6 ((_ zero_extend 56) drdoom_leaf_10317)) (y7 ((_ zero_extend 56) drdoom_leaf_10308))) (let ((a!1 (bvadd (bvadd (bvadd (bvmul y0 #x0100000000000000)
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
; instance: node 8807 (concat, rule 0) link 0
(assert (let ((leaf_0 drdoom_leaf_10371)) (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
; instance: node 8807 (concat, rule 0) link 1
(assert (let ((leaf_1 drdoom_leaf_10362)) (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
; instance: node 8807 (concat, rule 0) bound 1
(assert (let ((leaf_1 drdoom_leaf_10362)) (bvult ((_ zero_extend 56) leaf_1) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 2
(assert (let ((leaf_2 drdoom_leaf_10353)) (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
; instance: node 8807 (concat, rule 0) bound 2
(assert (let ((leaf_2 drdoom_leaf_10353)) (bvult ((_ zero_extend 56) leaf_2) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 3
(assert (let ((leaf_3 drdoom_leaf_10344)) (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
; instance: node 8807 (concat, rule 0) bound 3
(assert (let ((leaf_3 drdoom_leaf_10344)) (bvult ((_ zero_extend 56) leaf_3) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 4
(assert (let ((leaf_4 drdoom_leaf_10335)) (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
; instance: node 8807 (concat, rule 0) bound 4
(assert (let ((leaf_4 drdoom_leaf_10335)) (bvult ((_ zero_extend 56) leaf_4) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 5
(assert (let ((leaf_5 drdoom_leaf_10326)) (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
; instance: node 8807 (concat, rule 0) bound 5
(assert (let ((leaf_5 drdoom_leaf_10326)) (bvult ((_ zero_extend 56) leaf_5) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 6
(assert (let ((leaf_6 drdoom_leaf_10317)) (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
; instance: node 8807 (concat, rule 0) bound 6
(assert (let ((leaf_6 drdoom_leaf_10317)) (bvult ((_ zero_extend 56) leaf_6) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) link 7
(assert (let ((leaf_7 drdoom_leaf_10308)) (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
; instance: node 8807 (concat, rule 0) bound 7
(assert (let ((leaf_7 drdoom_leaf_10308)) (bvult ((_ zero_extend 56) leaf_7) #x0000000000000100)))
; instance: node 8807 (concat, rule 0) recombine
(assert (let ((leaf_0 drdoom_leaf_10371) (leaf_1 drdoom_leaf_10362) (leaf_2 drdoom_leaf_10353) (leaf_3 drdoom_leaf_10344) (leaf_4 drdoom_leaf_10335) (leaf_5 drdoom_leaf_10326) (leaf_6 drdoom_leaf_10317) (leaf_7 drdoom_leaf_10308)) (let ((a!1 (bvadd (bvadd (bvmul ((_ zero_extend 56) leaf_0) #x0100000000000000)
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
; instance: node 8854 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10085) (leaf_1 drdoom_leaf_10104) (leaf_2 drdoom_leaf_10123) (leaf_3 drdoom_leaf_10142) (leaf_4 drdoom_leaf_10161) (leaf_5 drdoom_leaf_10180) (leaf_6 drdoom_leaf_10199) (leaf_7 drdoom_leaf_10218)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 8855 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10283)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 8870 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6291) (leaf_1 drdoom_leaf_6287) (leaf_2 drdoom_leaf_6280) (leaf_3 drdoom_leaf_6273) (leaf_4 drdoom_leaf_6269) (leaf_5 drdoom_leaf_5826) (leaf_6 drdoom_leaf_9454) (leaf_7 drdoom_leaf_7591) (leaf_8 drdoom_leaf_7851) (leaf_9 drdoom_leaf_7907) (leaf_10 drdoom_leaf_6912) (leaf_11 drdoom_leaf_7981) (leaf_12 drdoom_leaf_10050) (leaf_13 drdoom_leaf_9431) (leaf_14 drdoom_leaf_9282) (leaf_15 drdoom_leaf_5523) (leaf_16 drdoom_leaf_9294) (leaf_17 drdoom_leaf_9292) (leaf_18 drdoom_leaf_9290) (leaf_19 drdoom_leaf_9288) (leaf_20 drdoom_leaf_9286) (leaf_21 drdoom_leaf_9440) (leaf_22 drdoom_leaf_9421) (leaf_23 drdoom_leaf_9419) (leaf_24 drdoom_leaf_6119) (leaf_25 drdoom_leaf_9411)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_24) #b0001111)))
      (a!3 (bvadd (bvadd ((_ zero_extend 13) leaf_15)
                         (bvmul #b000000000000100000000
                                ((_ zero_extend 13) leaf_14)))
                  (bvmul #b000010000000000000000 ((_ zero_extend 16) leaf_22))))
      (a!4 (bvadd (bvadd ((_ zero_extend 14) leaf_15)
                         (bvmul #b0000000000000100000000
                                ((_ zero_extend 14) leaf_14)))
                  (bvmul #b0000010000000000000000 ((_ zero_extend 16) leaf_13))))
      (a!5 (not (and (= leaf_21 #b00)
                     (= leaf_20 #x00)
                     (= leaf_19 #x00)
                     (= leaf_18 #x00)
                     (= leaf_17 #x00)
                     (= leaf_16 #x00))))
      (a!8 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_11) #b0010111)))
      (a!10 (not (or (bvule #b1000000000011100110111 leaf_7)
                     (not (= leaf_8
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_10
                             #b0000000000000000000000000000000000000000000)
                          (bvule leaf_9 #b111111111111111101000)))))
      (a!11 (not (or (bvule #b1000000101101111010101 leaf_7)
                     (not (= leaf_8
                             #b000000000000000000000000000000000000000000))
                     (and (= leaf_8
                             #b000000000000000000000000000000000000000000)
                          (bvule leaf_7 #b1000000001011100111000)))))
      (a!12 (bvule #b1011010 (bvadd (bvadd (bvneg leaf_5) leaf_4) #b0001111)))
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
      (a!6 (not (or (and (= leaf_23 #b000)
                         (= leaf_20 #x00)
                         (= leaf_19 #x00)
                         (= leaf_18 #x00)
                         (= leaf_17 #x00)
                         (= leaf_16 #x00)
                         (bvule a!3 #b111111111111111110000))
                    (bvule #b1000000000011100111111 a!4)
                    a!5)))
      (a!7 (not (or a!5
                    (and (= leaf_21 #b00)
                         (= leaf_20 #x00)
                         (= leaf_19 #x00)
                         (= leaf_18 #x00)
                         (= leaf_17 #x00)
                         (= leaf_16 #x00)
                         (bvule a!4 #b1000000001011101000000))
                    (bvule #b1000000101101111011101 a!4))))
      (a!9 (not (or (not (= leaf_12
                            #b000000000000000000000000000000000000000000000000000000000))
                    a!8)))
      (a!13 (not (or (not (= leaf_6
                             #b000000000000000000000000000000000000000000000000000000000))
                     a!12))))
(let ((a!16 (or a!2 (or a!6 a!7) a!9 (or a!10 a!11) a!13 (or a!14 a!15))))
  (= (distinct a!16 a!16) false))))))
; instance: node 8872 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10292)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 8988 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10308) (leaf_1 drdoom_leaf_10317) (leaf_2 drdoom_leaf_10326) (leaf_3 drdoom_leaf_10335) (leaf_4 drdoom_leaf_10344) (leaf_5 drdoom_leaf_10353) (leaf_6 drdoom_leaf_10362) (leaf_7 drdoom_leaf_10371)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 8989 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10420)) (= (distinct leaf_0 leaf_0) false)))
; instance: node 9004 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6291) (leaf_1 drdoom_leaf_6287) (leaf_2 drdoom_leaf_6280) (leaf_3 drdoom_leaf_6273) (leaf_4 drdoom_leaf_6269) (leaf_5 drdoom_leaf_5826) (leaf_6 drdoom_leaf_9454) (leaf_7 drdoom_leaf_7591) (leaf_8 drdoom_leaf_7851) (leaf_9 drdoom_leaf_7907) (leaf_10 drdoom_leaf_6912) (leaf_11 drdoom_leaf_7981) (leaf_12 drdoom_leaf_10050)) (let ((a!1 (bvule #b1010010 (bvadd (bvadd (bvneg leaf_5) leaf_11) #b0010111)))
      (a!3 (not (or (bvule #b1000000000011100110111 leaf_7)
                    (not (= leaf_8 #b000000000000000000000000000000000000000000))
                    (and (= leaf_10
                            #b0000000000000000000000000000000000000000000)
                         (bvule leaf_9 #b111111111111111101000)))))
      (a!4 (not (or (bvule #b1000000101101111010101 leaf_7)
                    (not (= leaf_8 #b000000000000000000000000000000000000000000))
                    (and (= leaf_8 #b000000000000000000000000000000000000000000)
                         (bvule leaf_7 #b1000000001011100111000)))))
      (a!5 (bvule #b1011010 (bvadd (bvadd (bvneg leaf_5) leaf_4) #b0001111)))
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
; instance: node 9006 (distinct)
(assert (let ((leaf_0 drdoom_leaf_10290)) (let ((a!1 (and (= (bvand leaf_0 #xffff) #x0000)
                (not (= (distinct leaf_0 leaf_0) false)))))
  (not a!1))))
; instance: node 9122 (distinct)
(assert (let ((leaf_0 drdoom_leaf_6306) (leaf_1 drdoom_leaf_9535) (leaf_2 drdoom_leaf_9560) (leaf_3 drdoom_leaf_9585) (leaf_4 drdoom_leaf_9610) (leaf_5 drdoom_leaf_9635) (leaf_6 drdoom_leaf_9660) (leaf_7 drdoom_leaf_9685)) (let ((a!1 (bvadd (bvadd ((_ zero_extend 56) leaf_0)
                         (bvmul #x0000000000000100 ((_ zero_extend 56) leaf_1)))
                  (bvmul #x0000000000010000 ((_ zero_extend 56) leaf_2)))))
(let ((a!2 (bvadd (bvadd a!1
                         (bvmul #x0000000001000000 ((_ zero_extend 56) leaf_3)))
                  (bvmul #x0000000100000000 ((_ zero_extend 56) leaf_4)))))
(let ((a!3 (bvadd (bvadd a!2
                         (bvmul #x0000010000000000 ((_ zero_extend 56) leaf_5)))
                  (bvmul #x0001000000000000 ((_ zero_extend 56) leaf_6)))))
(let ((a!4 (distinct (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7)))
                     (bvadd a!3
                            (bvmul #x0100000000000000
                                   ((_ zero_extend 56) leaf_7))))))
  (= a!4 false)))))))
; instance: node 9123 (distinct)
(assert (= (distinct #x0000000000000000 #x0000000000000000) false))
; instance: node 9124 (distinct)
(assert (let ((leaf_0 drdoom_leaf_8694)) (= (distinct leaf_0 leaf_0) false)))
