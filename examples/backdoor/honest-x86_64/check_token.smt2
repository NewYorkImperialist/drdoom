; drdoom equivalence certificate (x86_64)
; drdoom certificate format 3
; A = original check_token @ 0x201120 (58 bytes), B = recovered check_token @ 0x310000 (58 bytes)
; sha256 A (original bytes): fb589b2f5c641301692428f90b90ee1c0bc988849bcb39b9ef5efc77c1168d9c
; sha256 B (recompiled bytes): fb589b2f5c641301692428f90b90ee1c0bc988849bcb39b9ef5efc77c1168d9c
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them;
; <name>.link.smt2 instantiates the lemmas so that this query follows from the original.
; The recompiled C's own sections are placed symbolically (assumption A16): own0_text_shift: .text at 0x310000 + it. The assertions assume_A16_* say where a linker may put them, as the "; A16" lines below say (recheck/recheck.py rebuilds them from these lines).
; A16 object sha256: 93baa8917460ab6e167802b9c7cb773e686868e21a42b796da038dc099d604f3 (check_token.o, the compiled C)
; A16 placement link sha256: dc6137dc9a018319713943d124474448bf381c1826eccf27560765bdf857579e (check_token.own.elf, the C linked with its sections moved, its relocations kept)
; A16 section own0_text_shift: at 0x310000, 0x3a bytes, aligned to 0x10, code
; A16 keep out: 0x200000 to 0x200120
; A16 keep out: 0x201120 to 0x20115a
; A16 stack: in_RSP - 0x10000 to in_RSP + 0x10000
; The 15 assertions named assume_* are the assumptions (equiv.named_assumptions); the
; unnamed one is the question. <name>.assumptions.smt2 asks for an input they all allow (sat).
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_RSP () (_ BitVec 64))
(declare-fun in_RDI () (_ BitVec 64))
(declare-fun in_RSI () (_ BitVec 64))
(declare-fun in_DF () (_ BitVec 8))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(assert (! (let ((?x808 (bvand in_RSP (_ bv15 64))))
 (= ?x808 (_ bv8 64))) :named assume_A2_align))
(assert (! (bvuge in_RSP (_ bv65536 64)) :named assume_A2_low))
(assert (! (bvule in_RSP (_ bv18446744073709486080 64)) :named assume_A2_high))
(assert (! (let ((?x40497 (bvadd in_RSP (_ bv65536 64))))
 (let (($x22370 (bvule ?x40497 (_ bv2097152 64))))
 (let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x37436 (bvule (_ bv2097440 64) ?x6956)))
 (or $x37436 $x22370))))) :named assume_A2_image_0x200000))
(assert (! (let ((?x40497 (bvadd in_RSP (_ bv65536 64))))
 (let (($x13754 (bvule ?x40497 (_ bv2101536 64))))
 (let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x22218 (bvule (_ bv2101594 64) ?x6956)))
 (or $x22218 $x13754))))) :named assume_A2_image_0x201120))
(assert (! (let (($x17089 (bvult in_RDI in_RSP)))
 (let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x22192 (bvule ?x6956 in_RDI)))
 (let (($x8703 (and $x22192 $x17089)))
 (not $x8703))))) :named assume_A3_RDI))
(assert (! (let ((?x16612 (bvadd in_RSP (_ bv8 64))))
 (let (($x20280 (bvult in_RDI ?x16612)))
 (let (($x10737 (bvuge in_RDI in_RSP)))
 (let (($x19242 (and $x10737 $x20280)))
 (not $x19242))))) :named assume_A3_RDI_return_address))
(assert (! (let (($x32701 (bvult in_RSI in_RSP)))
 (let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x28407 (bvule ?x6956 in_RSI)))
 (let (($x10450 (and $x28407 $x32701)))
 (not $x10450))))) :named assume_A3_RSI))
(assert (! (let ((?x16612 (bvadd in_RSP (_ bv8 64))))
 (let (($x26893 (bvult in_RSI ?x16612)))
 (let (($x19243 (bvuge in_RSI in_RSP)))
 (let (($x5044 (and $x19243 $x26893)))
 (not $x5044))))) :named assume_A3_RSI_return_address))
(assert (! (= in_DF (_ bv0 8)) :named assume_A5_DF))
(assert (! (let ((?x23132 (bvand own0_text_shift (_ bv15 64))))
 (= ?x23132 (_ bv0 64))) :named assume_A16_0_text_align))
(assert (! (let ((?x28384 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x22181 (bvule ?x28384 (_ bv140737488355270 64))))
 (let (($x33101 (bvuge ?x28384 (_ bv4096 64))))
 (and $x33101 $x22181)))) :named assume_A16_0_text_range))
(assert (! (let ((?x28384 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x25449 (bvule (_ bv2097440 64) ?x28384)))
 (let ((?x3470 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x6023 (bvule ?x3470 (_ bv2097152 64))))
 (or $x6023 $x25449))))) :named assume_A16_0_text_outside_0x200000))
(assert (! (let ((?x28384 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x1350 (bvule (_ bv2101594 64) ?x28384)))
 (let ((?x3470 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x24880 (bvule ?x3470 (_ bv2101536 64))))
 (or $x24880 $x1350))))) :named assume_A16_0_text_outside_0x201120))
(assert (! (let ((?x28384 (bvadd own0_text_shift (_ bv3211264 64))))
 (let ((?x40497 (bvadd in_RSP (_ bv65536 64))))
 (let (($x39783 (bvule ?x40497 ?x28384)))
 (let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let ((?x3470 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x29386 (bvule ?x3470 ?x6956)))
 (or $x29386 $x39783))))))) :named assume_A16_0_text_stack))
(assert
 (let (($x31149 (bvult probe_mem in_RSP)))
(let ((?x6956 (bvadd in_RSP (_ bv18446744073709486080 64))))
(let (($x926 (bvule ?x6956 probe_mem)))
(let (($x27708 (and $x926 $x31149)))
(let (($x29845 (not $x27708)))
(let (($x574 (and $x29845 false)))
(let (($x27374 (or false false false false false false false false false false $x574)))
(and $x27374)))))))))
(check-sat)
