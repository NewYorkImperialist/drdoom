; drdoom equivalence certificate (aarch64)
; A = original header_sum @ 0x484 (124 bytes), B = recovered header_sum @ 0x110000 (76 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Asked of z3 5.5.0 with a work budget of 1,000,000,000 rlimit units (counts differ between z3 versions).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them.
; recompiled with: Homebrew clang version 23.1.1, flags: --no-default-config -nostdlibinc -target arm64-apple-macos13 -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -fsigned-char -ffixed-x18 -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic QF_ABV)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun in_sp () (_ BitVec 64))
(declare-fun in_x0 () (_ BitVec 64))
(declare-fun in_x1 () (_ BitVec 64))
(declare-fun in_x2 () (_ BitVec 64))
(declare-fun in_x3 () (_ BitVec 64))
(declare-fun in_x4 () (_ BitVec 64))
(declare-fun in_x5 () (_ BitVec 64))
(declare-fun in_x6 () (_ BitVec 64))
(declare-fun in_x7 () (_ BitVec 64))
(declare-fun mem0 () (Array (_ BitVec 64) (_ BitVec 8)))
(declare-fun probe_mem () (_ BitVec 64))
(assert
 (let ((?x483 (bvand in_sp (_ bv15 64))))
 (= ?x483 (_ bv0 64))))
(assert
 (bvuge in_sp (_ bv123145302310912 64)))
(assert
 (bvult in_sp (_ bv140737488289792 64)))
(assert
 (let (($x284 (bvult in_x0 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1150 (bvule ?x1120 in_x0)))
 (let (($x1151 (and $x1150 $x284)))
 (not $x1151))))))
(assert
 (let (($x784 (bvult in_x1 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1153 (bvule ?x1120 in_x1)))
 (let (($x1154 (and $x1153 $x784)))
 (not $x1154))))))
(assert
 (let (($x788 (bvult in_x2 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1156 (bvule ?x1120 in_x2)))
 (let (($x1157 (and $x1156 $x788)))
 (not $x1157))))))
(assert
 (let (($x19 (bvult in_x3 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1158 (bvule ?x1120 in_x3)))
 (let (($x1140 (and $x1158 $x19)))
 (not $x1140))))))
(assert
 (let (($x779 (bvult in_x4 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1159 (bvule ?x1120 in_x4)))
 (let (($x1137 (and $x1159 $x779)))
 (not $x1137))))))
(assert
 (let (($x783 (bvult in_x5 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1192 (bvule ?x1120 in_x5)))
 (let (($x1160 (and $x1192 $x783)))
 (not $x1160))))))
(assert
 (let (($x770 (bvult in_x6 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1193 (bvule ?x1120 in_x6)))
 (let (($x1194 (and $x1193 $x770)))
 (not $x1194))))))
(assert
 (let (($x774 (bvult in_x7 in_sp)))
 (let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x1131 (bvule ?x1120 in_x7)))
 (let (($x1195 (and $x1131 $x774)))
 (not $x1195))))))
(assert
 (let ((?x514 (select mem0 (_ bv1768 64))))
 (= (_ bv3 8) ?x514)))
(assert
 (let ((?x518 (select mem0 (_ bv1769 64))))
 (= (_ bv0 8) ?x518)))
(assert
 (let ((?x666 (select mem0 (_ bv1770 64))))
 (= (_ bv5 8) ?x666)))
(assert
 (let ((?x687 (select mem0 (_ bv1771 64))))
 (= (_ bv0 8) ?x687)))
(assert
 (let ((?x311 (select mem0 (_ bv1772 64))))
 (= (_ bv7 8) ?x311)))
(assert
 (let ((?x315 (select mem0 (_ bv1773 64))))
 (= (_ bv0 8) ?x315)))
(assert
 (let ((?x318 (select mem0 (_ bv1774 64))))
 (= (_ bv0 8) ?x318)))
(assert
 (let ((?x477 (select mem0 (_ bv1775 64))))
 (= (_ bv1 8) ?x477)))
(assert
 (let (($x891 (bvult probe_mem in_sp)))
(let ((?x1120 (bvadd in_sp (_ bv18446744073709486080 64))))
(let (($x1178 (bvule ?x1120 probe_mem)))
(let (($x1179 (and $x1178 $x891)))
(let (($x1180 (not $x1179)))
(let (($x1181 (and $x1180 false)))
(let (($x1182 (or false false false false false false false false false false false false false false $x1181)))
(let ((?x617 (bvadd in_x0 (_ bv7 64))))
(let (($x1167 (bvult ?x617 in_sp)))
(let (($x1166 (bvule ?x1120 ?x617)))
(let (($x1168 (and $x1166 $x1167)))
(let (($x1169 (not $x1168)))
(let ((?x539 (bvadd in_x0 (_ bv6 64))))
(let (($x1165 (bvult ?x539 in_sp)))
(let (($x1202 (bvule ?x1120 ?x539)))
(let (($x1203 (and $x1202 $x1165)))
(let (($x1204 (not $x1203)))
(let ((?x654 (bvadd in_x0 (_ bv5 64))))
(let (($x1164 (bvult ?x654 in_sp)))
(let (($x1200 (bvule ?x1120 ?x654)))
(let (($x1123 (and $x1200 $x1164)))
(let (($x1201 (not $x1123)))
(let ((?x717 (bvadd in_x0 (_ bv1 64))))
(let (($x1198 (bvult ?x717 in_sp)))
(let (($x1197 (bvule (bvadd in_sp (_ bv18446744073709486077 64)) ?x717)))
(let (($x1163 (and $x1197 $x1198)))
(let (($x1199 (not $x1163)))
(let (($x284 (bvult in_x0 in_sp)))
(let (($x1150 (bvule ?x1120 in_x0)))
(let (($x1151 (and $x1150 $x284)))
(let (($x1152 (not $x1151)))
(and $x1152 $x1199 $x1201 $x1204 $x1169 $x1182)))))))))))))))))))))))))))))))))
(check-sat)
