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
; The recompiled C's own sections are placed symbolically (assumption A16): own0_text_shift: .text at 0x310000 + it. The assertions assume_A16_* say where a linker may put them, as the "; A16" lines below say (spike/recheck/recheck.py rebuilds them from these lines).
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
(assert (! (let ((?x37867 (bvand in_RSP (_ bv15 64))))
 (= ?x37867 (_ bv8 64))) :named assume_A2_align))
(assert (! (bvuge in_RSP (_ bv65536 64)) :named assume_A2_low))
(assert (! (bvule in_RSP (_ bv18446744073709486080 64)) :named assume_A2_high))
(assert (! (let ((?x5898 (bvadd in_RSP (_ bv65536 64))))
 (let (($x13364 (bvule ?x5898 (_ bv2097152 64))))
 (let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x11584 (bvule (_ bv2097440 64) ?x18879)))
 (or $x11584 $x13364))))) :named assume_A2_image_0x200000))
(assert (! (let ((?x5898 (bvadd in_RSP (_ bv65536 64))))
 (let (($x13380 (bvule ?x5898 (_ bv2101536 64))))
 (let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x11620 (bvule (_ bv2101594 64) ?x18879)))
 (or $x11620 $x13380))))) :named assume_A2_image_0x201120))
(assert (! (let (($x1742 (bvult in_RDI in_RSP)))
 (let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x7960 (bvule ?x18879 in_RDI)))
 (let (($x8719 (and $x7960 $x1742)))
 (not $x8719))))) :named assume_A3_RDI))
(assert (! (let ((?x2279 (bvadd in_RSP (_ bv8 64))))
 (let (($x6276 (bvult in_RDI ?x2279)))
 (let (($x16560 (bvuge in_RDI in_RSP)))
 (let (($x6287 (and $x16560 $x6276)))
 (not $x6287))))) :named assume_A3_RDI_return_address))
(assert (! (let (($x6269 (bvult in_RSI in_RSP)))
 (let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let (($x4098 (bvule ?x18879 in_RSI)))
 (let (($x2669 (and $x4098 $x6269)))
 (not $x2669))))) :named assume_A3_RSI))
(assert (! (let ((?x2279 (bvadd in_RSP (_ bv8 64))))
 (let (($x8728 (bvult in_RSI ?x2279)))
 (let (($x16507 (bvuge in_RSI in_RSP)))
 (let (($x15901 (and $x16507 $x8728)))
 (not $x15901))))) :named assume_A3_RSI_return_address))
(assert (! (= in_DF (_ bv0 8)) :named assume_A5_DF))
(assert (! (let ((?x21906 (bvand own0_text_shift (_ bv15 64))))
 (= ?x21906 (_ bv0 64))) :named assume_A16_0_text_align))
(assert (! (let ((?x17605 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x18866 (bvule ?x17605 (_ bv140737488355270 64))))
 (let (($x18872 (bvuge ?x17605 (_ bv4096 64))))
 (and $x18872 $x18866)))) :named assume_A16_0_text_range))
(assert (! (let ((?x17605 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x17557 (bvule (_ bv2097440 64) ?x17605)))
 (let ((?x18862 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x14099 (bvule ?x18862 (_ bv2097152 64))))
 (or $x14099 $x17557))))) :named assume_A16_0_text_outside_0x200000))
(assert (! (let ((?x17605 (bvadd own0_text_shift (_ bv3211264 64))))
 (let (($x21665 (bvule (_ bv2101594 64) ?x17605)))
 (let ((?x18862 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x18780 (bvule ?x18862 (_ bv2101536 64))))
 (or $x18780 $x21665))))) :named assume_A16_0_text_outside_0x201120))
(assert (! (let ((?x17605 (bvadd own0_text_shift (_ bv3211264 64))))
 (let ((?x5898 (bvadd in_RSP (_ bv65536 64))))
 (let (($x17097 (bvule ?x5898 ?x17605)))
 (let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
 (let ((?x18862 (bvadd own0_text_shift (_ bv3211322 64))))
 (let (($x21661 (bvule ?x18862 ?x18879)))
 (or $x21661 $x17097))))))) :named assume_A16_0_text_stack))
(assert
 (let (($x35817 (bvult probe_mem in_RSP)))
(let ((?x18879 (bvadd in_RSP (_ bv18446744073709486080 64))))
(let (($x38609 (bvule ?x18879 probe_mem)))
(let (($x21589 (and $x38609 $x35817)))
(let (($x8189 (not $x21589)))
(let (($x14893 (and $x8189 false)))
(let (($x18230 (or false false false false false false false false false false $x14893)))
(and $x18230)))))))))
(check-sat)
