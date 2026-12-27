; drdoom equivalence certificate (aarch64)
; ASSUMES (not checked): q0 is not compared at the return (the declared return type has no floating-point part)
; ASSUMES (not checked): q1 is not compared at the return (the declared return type has no floating-point part)
; drdoom certificate format 3
; A = original header_sum @ 0x484 (124 bytes), B = recovered header_sum @ 0x110000 (76 bytes)
; sha256 A (original bytes): efa617e7c6ee68fdf7b16ddb8a97aa0552a9c796ac13275fbd5d0a51aabce4e8
; sha256 B (recompiled bytes): 86a19f146194c47d4cfac2e638adc06fca078d0a0db684ec3ae13727f2fe3760
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them;
; <name>.link.smt2 instantiates the lemmas so that this query follows from the original.
; The recompiled C's own sections are placed symbolically (assumption A16): own0_text_shift: .text at 0x110000 + it. The assertions assume_A16_* say where a linker may put them, as the "; A16" lines below say (recheck/recheck.py rebuilds them from these lines).
; A16 object sha256: 4df148ac8f53d20b1710bcd9178e7cdbfe83d64b10f188f69a552a03f36087a5 (header_sum.o, the compiled C)
; A16 placement link sha256: bc2ccd379575325dcb721b961eaa86889662c660c650fb5ee9772c256d5094aa (header_sum.own.elf, the C linked with its sections moved, its relocations kept)
; A16 section own0_text_shift: at 0x110000, 0x4c bytes, aligned to 0x4, code
; A16 keep out: 0x0 to 0xc000
; A16 stack: in_sp - 0x10000 to in_sp + 0x10000
; The 9 assertions named assume_* are the assumptions (equiv.named_assumptions); the
; unnamed one is the question. <name>.assumptions.smt2 asks for an input they all allow (sat).
; sha256 recovered C: e1574ed95fa52587d03d2fd9d712f8d8a156c97d21d10e9dbd64b95232be6124
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -fno-blocks -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_sp () (_ BitVec 64))
(declare-fun in_x0 () (_ BitVec 64))
(declare-fun own0_text_shift () (_ BitVec 64))
(declare-fun probe_mem () (_ BitVec 64))
(assert (! (let ((?x881 (bvand in_sp (_ bv15 64))))
 (= ?x881 (_ bv0 64))) :named assume_A2_align))
(assert (! (bvuge in_sp (_ bv65536 64)) :named assume_A2_low))
(assert (! (bvule in_sp (_ bv18446744073709486080 64)) :named assume_A2_high))
(assert (! (let ((?x22 (bvadd in_sp (_ bv65536 64))))
 (let (($x676 (bvule ?x22 (_ bv0 64))))
 (let ((?x1789 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1760 (bvule (_ bv49152 64) ?x1789)))
 (or $x1760 $x676))))) :named assume_A2_image_0x0))
(assert (! (let (($x14 (bvult in_x0 in_sp)))
 (let ((?x1789 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1790 (bvule ?x1789 in_x0)))
 (let (($x1754 (and $x1790 $x14)))
 (not $x1754))))) :named assume_A3_x0))
(assert (! (let ((?x679 (bvand own0_text_shift (_ bv3 64))))
 (= ?x679 (_ bv0 64))) :named assume_A16_0_text_align))
(assert (! (let ((?x1112 (bvadd own0_text_shift (_ bv1114112 64))))
 (let (($x1773 (bvule ?x1112 (_ bv281474976710580 64))))
 (let (($x1794 (bvuge ?x1112 (_ bv4096 64))))
 (and $x1794 $x1773)))) :named assume_A16_0_text_range))
(assert (! (let ((?x1112 (bvadd own0_text_shift (_ bv1114112 64))))
 (let (($x1755 (bvule (_ bv49152 64) ?x1112)))
 (let ((?x1758 (bvadd own0_text_shift (_ bv1114188 64))))
 (let (($x1783 (bvule ?x1758 (_ bv0 64))))
 (or $x1783 $x1755))))) :named assume_A16_0_text_outside_0x0))
(assert (! (let ((?x1112 (bvadd own0_text_shift (_ bv1114112 64))))
 (let ((?x22 (bvadd in_sp (_ bv65536 64))))
 (let (($x1752 (bvule ?x22 ?x1112)))
 (let ((?x1789 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let ((?x1758 (bvadd own0_text_shift (_ bv1114188 64))))
 (let (($x6423 (bvule ?x1758 ?x1789)))
 (or $x6423 $x1752))))))) :named assume_A16_0_text_stack))
(assert
 (let (($x1116 (bvult probe_mem in_sp)))
(let ((?x1789 (bvadd in_sp (_ bv18446744073709486080 64))))
(let (($x6428 (bvule ?x1789 probe_mem)))
(let (($x6429 (and $x6428 $x1116)))
(let (($x1775 (not $x6429)))
(let (($x1779 (and $x1775 false)))
(let (($x6422 (or false false false false false false false false false false false false false false false false false false false false false false $x1779)))
(let ((?x919 (bvadd in_x0 (_ bv7 64))))
(let (($x1743 (bvult ?x919 in_sp)))
(let (($x1745 (bvule ?x1789 ?x919)))
(let (($x1746 (and $x1745 $x1743)))
(let (($x1792 (not $x1746)))
(let ((?x494 (bvadd in_x0 (_ bv6 64))))
(let (($x1744 (bvult ?x494 in_sp)))
(let (($x1742 (bvule ?x1789 ?x494)))
(let (($x1747 (and $x1742 $x1744)))
(let (($x1748 (not $x1747)))
(let ((?x819 (bvadd in_x0 (_ bv5 64))))
(let (($x1121 (bvult ?x819 in_sp)))
(let (($x1766 (bvule ?x1789 ?x819)))
(let (($x1780 (and $x1766 $x1121)))
(let (($x1512 (not $x1780)))
(let (($x1120 (bvult (bvadd (bvadd (bvneg in_sp) in_x0) (_ bv65540 64)) (_ bv65539 64))))
(let (($x1781 (not $x1120)))
(let (($x14 (bvult in_x0 in_sp)))
(let (($x1790 (bvule ?x1789 in_x0)))
(let (($x1754 (and $x1790 $x14)))
(let (($x1770 (not $x1754)))
(and $x1770 $x1781 $x1512 $x1748 $x1792 $x6422))))))))))))))))))))))))))))))
(check-sat)
