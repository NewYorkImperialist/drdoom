; drdoom equivalence certificate (x86_64)
; A = original clamp @ 0x201190 (13 bytes), B = recovered clamp @ 0x310000 (13 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_RSI () (_ BitVec 64))
(declare-fun in_RDX () (_ BitVec 64))
(declare-fun in_RCX () (_ BitVec 64))
(declare-fun in_R8 () (_ BitVec 64))
(declare-fun in_R9 () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun probe_mem () (_ BitVec 64))
(declare-fun in_R15 () (_ BitVec 64))
(declare-fun in_R14 () (_ BitVec 64))
(declare-fun in_R13 () (_ BitVec 64))
(declare-fun in_R12 () (_ BitVec 64))
(declare-fun in_RBP () (_ BitVec 64))
(declare-fun in_RBX () (_ BitVec 64))
(assert
 (let ((?x208 (bvand in_RSP (_ bv15 64))))
 (= ?x208 (_ bv8 64))))
(assert
 (bvuge in_RSP (_ bv123145302310912 64)))
(assert
 (bvult in_RSP (_ bv140737488289792 64)))
(assert
 (let (($x218 (bvult in_RDI in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x217 (bvule ?x216 in_RDI)))
 (let (($x219 (and $x217 $x218)))
 (not $x219))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x223 (bvult in_RDI ?x222)))
 (let (($x221 (bvuge in_RDI in_RSP)))
 (let (($x224 (and $x221 $x223)))
 (not $x224))))))
(assert
 (let (($x227 (bvult in_RSI in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x226 (bvule ?x216 in_RSI)))
 (let (($x228 (and $x226 $x227)))
 (not $x228))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x231 (bvult in_RSI ?x222)))
 (let (($x230 (bvuge in_RSI in_RSP)))
 (let (($x232 (and $x230 $x231)))
 (not $x232))))))
(assert
 (let (($x235 (bvult in_RDX in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x234 (bvule ?x216 in_RDX)))
 (let (($x236 (and $x234 $x235)))
 (not $x236))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x239 (bvult in_RDX ?x222)))
 (let (($x238 (bvuge in_RDX in_RSP)))
 (let (($x240 (and $x238 $x239)))
 (not $x240))))))
(assert
 (let (($x243 (bvult in_RCX in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x242 (bvule ?x216 in_RCX)))
 (let (($x244 (and $x242 $x243)))
 (not $x244))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x247 (bvult in_RCX ?x222)))
 (let (($x246 (bvuge in_RCX in_RSP)))
 (let (($x248 (and $x246 $x247)))
 (not $x248))))))
(assert
 (let (($x251 (bvult in_R8 in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x250 (bvule ?x216 in_R8)))
 (let (($x252 (and $x250 $x251)))
 (not $x252))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x255 (bvult in_R8 ?x222)))
 (let (($x254 (bvuge in_R8 in_RSP)))
 (let (($x256 (and $x254 $x255)))
 (not $x256))))))
(assert
 (let (($x259 (bvult in_R9 in_RSP)))
 (let ((?x216 (bvsub in_RSP (_ bv65536 64))))
 (let (($x258 (bvule ?x216 in_R9)))
 (let (($x260 (and $x258 $x259)))
 (not $x260))))))
(assert
 (let ((?x222 (bvadd in_RSP (_ bv8 64))))
 (let (($x263 (bvult in_R9 ?x222)))
 (let (($x262 (bvuge in_R9 in_RSP)))
 (let (($x264 (and $x262 $x263)))
 (not $x264))))))
(assert
 (= in_DF (_ bv0 8)))
(assert
 (let ((?x30 (select mem0 (_ bv2097496 64))))
 (= (_ bv94 8) ?x30)))
(assert
 (let ((?x34 (select mem0 (_ bv2097497 64))))
 (= (_ bv18 8) ?x34)))
(assert
 (let ((?x38 (select mem0 (_ bv2097498 64))))
 (= (_ bv32 8) ?x38)))
(assert
 (let ((?x42 (select mem0 (_ bv2097499 64))))
 (= (_ bv0 8) ?x42)))
(assert
 (let ((?x46 (select mem0 (_ bv2097500 64))))
 (= (_ bv0 8) ?x46)))
(assert
 (let ((?x49 (select mem0 (_ bv2097501 64))))
 (= (_ bv0 8) ?x49)))
(assert
 (let ((?x52 (select mem0 (_ bv2097502 64))))
 (= (_ bv0 8) ?x52)))
(assert
 (let ((?x55 (select mem0 (_ bv2097503 64))))
 (= (_ bv0 8) ?x55)))
(assert
 (let ((?x58 (select mem0 (_ bv2097504 64))))
 (= (_ bv144 8) ?x58)))
(assert
 (let ((?x62 (select mem0 (_ bv2097505 64))))
 (= (_ bv18 8) ?x62)))
(assert
 (let ((?x65 (select mem0 (_ bv2097506 64))))
 (= (_ bv32 8) ?x65)))
(assert
 (let ((?x68 (select mem0 (_ bv2097507 64))))
 (= (_ bv0 8) ?x68)))
(assert
 (let ((?x71 (select mem0 (_ bv2097508 64))))
 (= (_ bv0 8) ?x71)))
(assert
 (let ((?x74 (select mem0 (_ bv2097509 64))))
 (= (_ bv0 8) ?x74)))
(assert
 (let ((?x77 (select mem0 (_ bv2097510 64))))
 (= (_ bv0 8) ?x77)))
(assert
 (let ((?x80 (select mem0 (_ bv2097511 64))))
 (= (_ bv0 8) ?x80)))
(assert
 (let ((?x83 (select mem0 (_ bv2097512 64))))
 (= (_ bv106 8) ?x83)))
(assert
 (let ((?x87 (select mem0 (_ bv2097513 64))))
 (= (_ bv18 8) ?x87)))
(assert
 (let ((?x90 (select mem0 (_ bv2097514 64))))
 (= (_ bv32 8) ?x90)))
(assert
 (let ((?x93 (select mem0 (_ bv2097515 64))))
 (= (_ bv0 8) ?x93)))
(assert
 (let ((?x96 (select mem0 (_ bv2097516 64))))
 (= (_ bv0 8) ?x96)))
(assert
 (let ((?x99 (select mem0 (_ bv2097517 64))))
 (= (_ bv0 8) ?x99)))
(assert
 (let ((?x102 (select mem0 (_ bv2097518 64))))
 (= (_ bv0 8) ?x102)))
(assert
 (let ((?x105 (select mem0 (_ bv2097519 64))))
 (= (_ bv0 8) ?x105)))
(assert
 (let ((?x108 (select mem0 (_ bv2097520 64))))
 (= (_ bv122 8) ?x108)))
(assert
 (let ((?x112 (select mem0 (_ bv2097521 64))))
 (= (_ bv18 8) ?x112)))
(assert
 (let ((?x115 (select mem0 (_ bv2097522 64))))
 (= (_ bv32 8) ?x115)))
(assert
 (let ((?x118 (select mem0 (_ bv2097523 64))))
 (= (_ bv0 8) ?x118)))
(assert
 (let ((?x121 (select mem0 (_ bv2097524 64))))
 (= (_ bv0 8) ?x121)))
(assert
 (let ((?x124 (select mem0 (_ bv2097525 64))))
 (= (_ bv0 8) ?x124)))
(assert
 (let ((?x127 (select mem0 (_ bv2097526 64))))
 (= (_ bv0 8) ?x127)))
(assert
 (let ((?x130 (select mem0 (_ bv2097527 64))))
 (= (_ bv0 8) ?x130)))
(assert
 (let ((?x133 (select mem0 (_ bv2097528 64))))
 (= (_ bv103 8) ?x133)))
(assert
 (let ((?x137 (select mem0 (_ bv2097529 64))))
 (= (_ bv18 8) ?x137)))
(assert
 (let ((?x140 (select mem0 (_ bv2097530 64))))
 (= (_ bv32 8) ?x140)))
(assert
 (let ((?x143 (select mem0 (_ bv2097531 64))))
 (= (_ bv0 8) ?x143)))
(assert
 (let ((?x146 (select mem0 (_ bv2097532 64))))
 (= (_ bv0 8) ?x146)))
(assert
 (let ((?x149 (select mem0 (_ bv2097533 64))))
 (= (_ bv0 8) ?x149)))
(assert
 (let ((?x152 (select mem0 (_ bv2097534 64))))
 (= (_ bv0 8) ?x152)))
(assert
 (let ((?x155 (select mem0 (_ bv2097535 64))))
 (= (_ bv0 8) ?x155)))
(assert
 (let ((?x158 (select mem0 (_ bv2097536 64))))
 (= (_ bv159 8) ?x158)))
(assert
 (let ((?x162 (select mem0 (_ bv2097537 64))))
 (= (_ bv18 8) ?x162)))
(assert
 (let ((?x165 (select mem0 (_ bv2097538 64))))
 (= (_ bv32 8) ?x165)))
(assert
 (let ((?x168 (select mem0 (_ bv2097539 64))))
 (= (_ bv0 8) ?x168)))
(assert
 (let ((?x171 (select mem0 (_ bv2097540 64))))
 (= (_ bv0 8) ?x171)))
(assert
 (let ((?x174 (select mem0 (_ bv2097541 64))))
 (= (_ bv0 8) ?x174)))
(assert
 (let ((?x177 (select mem0 (_ bv2097542 64))))
 (= (_ bv0 8) ?x177)))
(assert
 (let ((?x180 (select mem0 (_ bv2097543 64))))
 (= (_ bv0 8) ?x180)))
(assert
 (let ((?x183 (select mem0 (_ bv2097544 64))))
 (= (_ bv170 8) ?x183)))
(assert
 (let ((?x187 (select mem0 (_ bv2097545 64))))
 (= (_ bv18 8) ?x187)))
(assert
 (let ((?x190 (select mem0 (_ bv2097546 64))))
 (= (_ bv32 8) ?x190)))
(assert
 (let ((?x193 (select mem0 (_ bv2097547 64))))
 (= (_ bv0 8) ?x193)))
(assert
 (let ((?x196 (select mem0 (_ bv2097548 64))))
 (= (_ bv0 8) ?x196)))
(assert
 (let ((?x199 (select mem0 (_ bv2097549 64))))
 (= (_ bv0 8) ?x199)))
(assert
 (let ((?x202 (select mem0 (_ bv2097550 64))))
 (= (_ bv0 8) ?x202)))
(assert
 (let ((?x205 (select mem0 (_ bv2097551 64))))
 (= (_ bv0 8) ?x205)))
(assert
 (let ((?x826 (select mem0 probe_mem)))
(let (($x827 (and (distinct ?x826 ?x826) true)))
(let (($x823 (bvult probe_mem in_RSP)))
(let ((?x216 (bvsub in_RSP (_ bv65536 64))))
(let (($x822 (bvule ?x216 probe_mem)))
(let (($x824 (and $x822 $x823)))
(let (($x825 (not $x824)))
(let (($x828 (and $x825 $x827)))
(let ((?x751 (bvadd (_ bv8 64) in_RSP)))
(let (($x821 (and (distinct ?x751 ?x751) true)))
(let (($x820 (and (distinct in_R15 in_R15) true)))
(let (($x819 (and (distinct in_R14 in_R14) true)))
(let (($x818 (and (distinct in_R13 in_R13) true)))
(let (($x817 (and (distinct in_R12 in_R12) true)))
(let (($x816 (and (distinct in_RBP in_RBP) true)))
(let (($x815 (and (distinct in_RBX in_RBX) true)))
(let ((?x499 ((_ extract 31 0) in_RSI)))
(let ((?x291 ((_ extract 31 0) in_RDI)))
(let ((?x271 ((_ extract 31 0) in_RDX)))
(let ((?x314 (bvmul (_ bv4294967295 32) ?x271)))
(let ((?x315 (bvadd ?x291 ?x314)))
(let (($x327 (bvsle (_ bv0 32) ?x315)))
(let (($x489 (not $x327)))
(let ((?x309 ((_ extract 31 31) in_RDI)))
(let ((?x316 ((_ extract 31 31) ?x315)))
(let (($x317 (= ?x316 ?x309)))
(let (($x318 (not $x317)))
(let ((?x310 ((_ extract 31 31) in_RDX)))
(let (($x311 (= ?x309 ?x310)))
(let (($x312 (not $x311)))
(let (($x319 (and $x312 $x318)))
(let (($x475 (not $x319)))
(let (($x478 (or $x475 $x489)))
(let (($x477 (or $x319 $x327)))
(let (($x483 (and $x477 $x478)))
(let ((?x471 (ite $x483 ?x271 ?x291)))
(let ((?x514 (bvmul (_ bv4294967295 32) ?x499)))
(let ((?x515 (bvadd ?x291 ?x514)))
(let (($x527 (bvsle (_ bv0 32) ?x515)))
(let (($x684 (not $x527)))
(let ((?x516 ((_ extract 31 31) ?x515)))
(let (($x517 (= ?x516 ?x309)))
(let (($x518 (not $x517)))
(let ((?x511 ((_ extract 31 31) in_RSI)))
(let (($x512 (= ?x309 ?x511)))
(let (($x513 (not $x512)))
(let (($x519 (and $x513 $x518)))
(let (($x670 (not $x519)))
(let (($x686 (or $x670 $x684)))
(let (($x666 (or $x519 $x527)))
(let (($x687 (and $x666 $x686)))
(let ((?x691 (ite $x687 ?x471 ?x499)))
(let ((?x794 (concat (_ bv0 32) ?x691)))
(let ((?x812 ((_ extract 31 0) ?x794)))
(let (($x811 (and (distinct ?x812 ?x812) true)))
(let ((?x706 (select mem0 in_RSP)))
(let ((?x709 (bvadd (_ bv1 64) in_RSP)))
(let ((?x710 (select mem0 ?x709)))
(let ((?x713 (bvadd (_ bv2 64) in_RSP)))
(let ((?x714 (select mem0 ?x713)))
(let ((?x717 (bvadd (_ bv3 64) in_RSP)))
(let ((?x718 (select mem0 ?x717)))
(let ((?x721 (bvadd (_ bv4 64) in_RSP)))
(let ((?x722 (select mem0 ?x721)))
(let ((?x725 (bvadd (_ bv5 64) in_RSP)))
(let ((?x726 (select mem0 ?x725)))
(let ((?x729 (bvadd (_ bv6 64) in_RSP)))
(let ((?x730 (select mem0 ?x729)))
(let ((?x733 (bvadd (_ bv7 64) in_RSP)))
(let ((?x734 (select mem0 ?x733)))
(let ((?x747 (concat ?x734 ?x730 ?x726 ?x722 ?x718 ?x714 ?x710 ?x706)))
(let (($x813 (and (distinct ?x747 ?x747) true)))
(let (($x829 (or $x813 $x811 $x815 $x816 $x817 $x818 $x819 $x820 $x821 $x828)))
(and $x829)))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
(check-sat)
