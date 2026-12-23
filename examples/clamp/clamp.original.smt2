; drdoom equivalence certificate (x86_64)
; A = original clamp @ 0x201190 (13 bytes), B = recovered clamp @ 0x310000 (13 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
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
 (let ((?x466 (select mem0 probe_mem)))
(let (($x443 (and (distinct ?x466 ?x466) true)))
(let (($x490 (bvult probe_mem in_RSP)))
(let ((?x216 (bvsub in_RSP (_ bv65536 64))))
(let (($x337 (bvule ?x216 probe_mem)))
(let (($x321 (and $x337 $x490)))
(let (($x507 (not $x321)))
(let (($x416 (and $x507 $x443)))
(let ((?x353 (bvadd (_ bv8 64) in_RSP)))
(let (($x486 (and (distinct ?x353 ?x353) true)))
(let (($x350 (and (distinct in_R15 in_R15) true)))
(let (($x498 (and (distinct in_R14 in_R14) true)))
(let (($x435 (and (distinct in_R13 in_R13) true)))
(let (($x501 (and (distinct in_R12 in_R12) true)))
(let (($x487 (and (distinct in_RBP in_RBP) true)))
(let (($x441 (and (distinct in_RBX in_RBX) true)))
(let ((?x428 ((_ extract 31 0) in_RSI)))
(let ((?x282 ((_ extract 31 0) in_RDI)))
(let ((?x271 ((_ extract 31 0) in_RDX)))
(let ((?x299 (bvmul (_ bv4294967295 32) ?x271)))
(let ((?x300 (bvadd ?x282 ?x299)))
(let (($x292 (bvsle (_ bv0 32) ?x300)))
(let (($x424 (not $x292)))
(let ((?x294 ((_ extract 31 31) in_RDI)))
(let ((?x301 ((_ extract 31 31) ?x300)))
(let (($x302 (= ?x301 ?x294)))
(let (($x303 (not $x302)))
(let ((?x295 ((_ extract 31 31) in_RDX)))
(let (($x296 (= ?x294 ?x295)))
(let (($x297 (not $x296)))
(let (($x304 (and $x297 $x303)))
(let (($x422 (not $x304)))
(let (($x289 (or $x422 $x424)))
(let (($x290 (or $x292 $x304)))
(let (($x287 (and $x290 $x289)))
(let ((?x269 (ite $x287 ?x271 ?x282)))
(let ((?x285 (bvmul (_ bv4294967295 32) ?x428)))
(let ((?x281 (bvadd ?x282 ?x285)))
(let ((?x280 ((_ extract 31 31) ?x281)))
(let (($x279 (= ?x280 ?x294)))
(let (($x278 (not $x279)))
(let ((?x463 ((_ extract 31 31) in_RSI)))
(let (($x331 (= ?x294 ?x463)))
(let (($x291 (not $x331)))
(let (($x308 (and $x291 $x278)))
(let (($x460 (not $x308)))
(let (($x432 (bvsle (_ bv0 32) ?x281)))
(let (($x442 (not $x432)))
(let (($x421 (or $x442 $x460)))
(let (($x310 (or $x308 $x432)))
(let (($x288 (and $x310 $x421)))
(let ((?x272 (ite $x288 ?x269 ?x428)))
(let ((?x313 (concat (_ bv0 32) ?x272)))
(let ((?x496 ((_ extract 31 0) ?x313)))
(let (($x497 (and (distinct ?x496 ?x496) true)))
(let ((?x286 (select mem0 in_RSP)))
(let ((?x315 (bvadd (_ bv1 64) in_RSP)))
(let ((?x314 (select mem0 ?x315)))
(let ((?x354 (bvadd (_ bv2 64) in_RSP)))
(let ((?x457 (select mem0 ?x354)))
(let ((?x447 (bvadd (_ bv3 64) in_RSP)))
(let ((?x451 (select mem0 ?x447)))
(let ((?x467 (bvadd (_ bv4 64) in_RSP)))
(let ((?x465 (select mem0 ?x467)))
(let ((?x277 (bvadd (_ bv5 64) in_RSP)))
(let ((?x343 (select mem0 ?x277)))
(let ((?x330 (bvadd (_ bv6 64) in_RSP)))
(let ((?x336 (select mem0 ?x330)))
(let ((?x418 (bvadd (_ bv7 64) in_RSP)))
(let ((?x283 (select mem0 ?x418)))
(let ((?x332 (concat ?x283 ?x336 ?x343 ?x465 ?x451 ?x457 ?x314 ?x286)))
(let (($x492 (and (distinct ?x332 ?x332) true)))
(let (($x319 (or $x492 $x497 $x441 $x487 $x501 $x435 $x498 $x350 $x486 $x416)))
(and $x319)))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
(check-sat)
