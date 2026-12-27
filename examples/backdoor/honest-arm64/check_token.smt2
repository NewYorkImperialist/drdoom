; drdoom equivalence certificate (aarch64)
; drdoom certificate format 3
; A = original check_token @ 0x2d8 (64 bytes), B = recovered check_token @ 0x110000 (64 bytes)
; sha256 A (original bytes): a81aedece4167bcd1fcab489b4493a66cd0e0bbc618809dccb09b86895251da1
; sha256 B (recompiled bytes): 49342603cd81201b021bdbb35a9a8ee80d90cc9ddc152c761fe1408784217cb6
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them;
; <name>.link.smt2 instantiates the lemmas so that this query follows from the original.
; The recompiled C's own sections are placed symbolically (assumption A16): own0_text_shift: .text at 0x110000 + it. The assertions assume_A16_* say where a linker may put them, as the "; A16" lines below say (spike/recheck/recheck.py rebuilds them from these lines).
; A16 object sha256: b12b92a2ecbbd4d3db42783411fb24ad60d3c8d218fec0bdad28a6b5880ca7ca (check_token.o, the compiled C)
; A16 placement link sha256: e865d84be8598800efe567d713f919c0adb9d54d49914c013de23e3c0c1a8f91 (check_token.own.elf, the C linked with its sections moved, its relocations kept)
; A16 section own0_text_shift: at 0x110000, 0x40 bytes, aligned to 0x4, code
; A16 keep out: 0x0 to 0x8000
; A16 stack: in_sp - 0x10000 to in_sp + 0x10000
; The 10 assertions named assume_* are the assumptions (equiv.named_assumptions); the
; unnamed one is the question. <name>.assumptions.smt2 asks for an input they all allow (sat).
; sha256 recovered C: f757f8a80a766b312860335ccc309a0aaaa3c2391c48e7b0143befb18c7db4ba
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_sp () (_ BitVec 64))
(declare-fun in_x0 () (_ BitVec 64))
(declare-fun in_x1 () (_ BitVec 64))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(assert (! (let ((?x63261 (bvand in_sp (_ bv15 64))))
 (= ?x63261 (_ bv0 64))) :named assume_A2_align))
(assert (! (bvuge in_sp (_ bv65536 64)) :named assume_A2_low))
(assert (! (bvule in_sp (_ bv18446744073709486080 64)) :named assume_A2_high))
(assert (! (let ((?x61991 (bvadd in_sp (_ bv65536 64))))
 (let (($x63265 (bvule ?x61991 (_ bv0 64))))
 (let ((?x132831 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x132867 (bvule (_ bv32768 64) ?x132831)))
 (or $x132867 $x63265))))) :named assume_A2_image_0x0))
(assert (! (let (($x133107 (bvult in_x0 in_sp)))
 (let ((?x132831 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x132579 (bvule ?x132831 in_x0)))
 (let (($x132817 (and $x132579 $x133107)))
 (not $x132817))))) :named assume_A3_x0))
(assert (! (let (($x133098 (bvult in_x1 in_sp)))
 (let ((?x132831 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x133011 (bvule ?x132831 in_x1)))
 (let (($x133023 (and $x133011 $x133098)))
 (not $x133023))))) :named assume_A3_x1))
(assert (! (let ((?x133165 (bvand own0_text_shift (_ bv3 64))))
 (= ?x133165 (_ bv0 64))) :named assume_A16_0_text_align))
(assert (! (let ((?x132810 (bvadd own0_text_shift (_ bv1114112 64))))
 (let (($x132668 (bvule ?x132810 (_ bv281474976710592 64))))
 (let (($x62033 (bvuge ?x132810 (_ bv4096 64))))
 (and $x62033 $x132668)))) :named assume_A16_0_text_range))
(assert (! (let ((?x132810 (bvadd own0_text_shift (_ bv1114112 64))))
 (let (($x10458 (bvule (_ bv32768 64) ?x132810)))
 (let ((?x61405 (bvadd own0_text_shift (_ bv1114176 64))))
 (let (($x7446 (bvule ?x61405 (_ bv0 64))))
 (or $x7446 $x10458))))) :named assume_A16_0_text_outside_0x0))
(assert (! (let ((?x132810 (bvadd own0_text_shift (_ bv1114112 64))))
 (let ((?x61991 (bvadd in_sp (_ bv65536 64))))
 (let (($x17944 (bvule ?x61991 ?x132810)))
 (let ((?x132831 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let ((?x61405 (bvadd own0_text_shift (_ bv1114176 64))))
 (let (($x132854 (bvule ?x61405 ?x132831)))
 (or $x132854 $x17944))))))) :named assume_A16_0_text_stack))
(assert
 (let (($x133109 (bvult probe_mem in_sp)))
(let ((?x132831 (bvadd in_sp (_ bv18446744073709486080 64))))
(let (($x63138 (bvule ?x132831 probe_mem)))
(let (($x63137 (and $x63138 $x133109)))
(let (($x61431 (not $x63137)))
(let (($x61430 (and $x61431 false)))
(let (($x61429 (or false false false false false false false false false false false false false false false false false false false false false false $x61430)))
(and $x61429)))))))))
(check-sat)
