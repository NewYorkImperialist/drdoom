; drdoom equivalence certificate (aarch64)
; A = original header_sum @ 0x484 (124 bytes), B = recovered header_sum @ 0x110000 (76 bytes)
; The query asks for an entry state where A and B behave differently.
; unsat = no such state exists = equivalent (under the assumptions in drdoom/equiv.py).
; Bit-vector arithmetic is in drdoom's linear normal form (equiv._Normaliser: identities only).
; <name>.lemmas.smt2 proves each rewrite; <name>.original.smt2 is the query before them.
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
 (let ((?x313 (bvand in_sp (_ bv15 64))))
 (= ?x313 (_ bv0 64))))
(assert
 (bvuge in_sp (_ bv123145302310912 64)))
(assert
 (bvult in_sp (_ bv140737488289792 64)))
(assert
 (let (($x435 (bvult in_x0 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x262 (bvule ?x27 in_x0)))
 (let (($x183 (and $x262 $x435)))
 (not $x183))))))
(assert
 (let (($x350 (bvult in_x1 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x50 (bvule ?x27 in_x1)))
 (let (($x184 (and $x50 $x350)))
 (not $x184))))))
(assert
 (let (($x215 (bvult in_x2 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x156 (bvule ?x27 in_x2)))
 (let (($x57 (and $x156 $x215)))
 (not $x57))))))
(assert
 (let (($x490 (bvult in_x3 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x29 (bvule ?x27 in_x3)))
 (let (($x164 (and $x29 $x490)))
 (not $x164))))))
(assert
 (let (($x443 (bvult in_x4 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x161 (bvule ?x27 in_x4)))
 (let (($x166 (and $x161 $x443)))
 (not $x166))))))
(assert
 (let (($x43 (bvult in_x5 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x34 (bvule ?x27 in_x5)))
 (let (($x89 (and $x34 $x43)))
 (not $x89))))))
(assert
 (let (($x201 (bvult in_x6 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x106 (bvule ?x27 in_x6)))
 (let (($x40 (and $x106 $x201)))
 (not $x40))))))
(assert
 (let (($x199 (bvult in_x7 in_sp)))
 (let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
 (let (($x79 (bvule ?x27 in_x7)))
 (let (($x180 (and $x79 $x199)))
 (not $x180))))))
(assert
 (let ((?x279 (select mem0 (_ bv1768 64))))
 (= (_ bv3 8) ?x279)))
(assert
 (let ((?x432 (select mem0 (_ bv1769 64))))
 (= (_ bv0 8) ?x432)))
(assert
 (let ((?x421 (select mem0 (_ bv1770 64))))
 (= (_ bv5 8) ?x421)))
(assert
 (let ((?x299 (select mem0 (_ bv1771 64))))
 (= (_ bv0 8) ?x299)))
(assert
 (let ((?x295 (select mem0 (_ bv1772 64))))
 (= (_ bv7 8) ?x295)))
(assert
 (let ((?x302 (select mem0 (_ bv1773 64))))
 (= (_ bv0 8) ?x302)))
(assert
 (let ((?x290 (select mem0 (_ bv1774 64))))
 (= (_ bv0 8) ?x290)))
(assert
 (let ((?x289 (select mem0 (_ bv1775 64))))
 (= (_ bv1 8) ?x289)))
(assert
 (let (($x35 (bvult probe_mem in_sp)))
(let ((?x27 (bvadd in_sp (_ bv18446744073709486080 64))))
(let (($x54 (bvule ?x27 probe_mem)))
(let (($x52 (and $x54 $x35)))
(let (($x51 (not $x52)))
(let (($x143 (and $x51 false)))
(let (($x128 (or false false false false false false false false false false false false false false $x143)))
(and $x128)))))))))
(check-sat)
