; drdoom normalisation lemmas for the certificate of original add32 vs recovered add32 (x86_64)
; 52 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; sha256 recovered C: e5d8845962c41aa6b41c798e9230fa7a427c92e527c6f5d3006c4322f5b3fb18
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -std=gnu17 -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 41908
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x54503 (= (bvand (bvand leaf_0 (_ bv7 64)) (_ bv18446744073709551608 64)) (_ bv0 64))))
(not $x54503)))
(check-sat)
(pop 1)
; lemma: mask of leaf 117128
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x120992 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x120992)))
(check-sat)
(pop 1)
; lemma: rule 0 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 8))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 8))
(declare-fun y2 () (_ BitVec 64))
(declare-fun x2 () (_ BitVec 8))
(declare-fun y3 () (_ BitVec 64))
(declare-fun x3 () (_ BitVec 8))
(declare-fun y4 () (_ BitVec 64))
(declare-fun x4 () (_ BitVec 8))
(declare-fun y5 () (_ BitVec 64))
(declare-fun x5 () (_ BitVec 8))
(declare-fun y6 () (_ BitVec 64))
(declare-fun x6 () (_ BitVec 8))
(declare-fun y7 () (_ BitVec 64))
(declare-fun x7 () (_ BitVec 8))
(assert
 (= x0 ((_ extract 7 0) y0)))
(assert
 (= x1 ((_ extract 7 0) y1)))
(assert
 (= x2 ((_ extract 7 0) y2)))
(assert
 (= x3 ((_ extract 7 0) y3)))
(assert
 (= x4 ((_ extract 7 0) y4)))
(assert
 (= x5 ((_ extract 7 0) y5)))
(assert
 (= x6 ((_ extract 7 0) y6)))
(assert
 (= x7 ((_ extract 7 0) y7)))
(assert
 (bvult y1 (_ bv256 64)))
(assert
 (bvult y2 (_ bv256 64)))
(assert
 (bvult y3 (_ bv256 64)))
(assert
 (bvult y4 (_ bv256 64)))
(assert
 (bvult y5 (_ bv256 64)))
(assert
 (bvult y6 (_ bv256 64)))
(assert
 (bvult y7 (_ bv256 64)))
(assert
 (let ((?x37835 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x104476 (bvadd (bvadd (bvadd ?x37835 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x72545 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x43088 (= ?x72545 (bvadd ?x104476 y7))))
(not $x43088))))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x144295 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x144295)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x136860 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x136860)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x144230 ((_ zero_extend 56) leaf_1)))
(let (($x153400 (bvult ?x144230 (_ bv256 64))))
(not $x153400))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x148143 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x148143)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x58044 ((_ zero_extend 56) leaf_2)))
(let (($x104326 (bvult ?x58044 (_ bv256 64))))
(not $x104326))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x129474 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x129474)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x132812 ((_ zero_extend 56) leaf_3)))
(let (($x34006 (bvult ?x132812 (_ bv256 64))))
(not $x34006))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x82345 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x82345)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x41827 ((_ zero_extend 56) leaf_4)))
(let (($x39529 (bvult ?x41827 (_ bv256 64))))
(not $x39529))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x128602 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x128602)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x75604 ((_ zero_extend 56) leaf_5)))
(let (($x129445 (bvult ?x75604 (_ bv256 64))))
(not $x129445))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x31660 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x31660)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x100697 ((_ zero_extend 56) leaf_6)))
(let (($x75738 (bvult ?x100697 (_ bv256 64))))
(not $x75738))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x110014 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x110014)))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x104425 ((_ zero_extend 56) leaf_7)))
(let (($x89998 (bvult ?x104425 (_ bv256 64))))
(not $x89998))))
(check-sat)
(pop 1)
; lemma: node 8517 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x104425 ((_ zero_extend 56) leaf_7)))
(let ((?x158241 (bvadd (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0)))))
(let ((?x144002 (bvadd (bvadd ?x158241 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x103933 (bvadd (bvadd ?x144002 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x100493 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x156190 (bvadd (bvadd ?x100493 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x4233 (bvadd (bvadd ?x156190 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x101459 (= (bvadd (bvadd ?x4233 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x104425) (bvadd (bvadd ?x103933 ?x104425) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))))))
(not $x101459))))))))))
(check-sat)
(pop 1)
; lemma: node 18008 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 20105 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x32048 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x32048)))
(check-sat)
(pop 1)
; lemma: node 28891 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_2 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x19028 (bvmul (_ bv13835058055282163712 64) ((_ zero_extend 63) leaf_0))))
(let ((?x158477 (bvmul (_ bv3458764513820540928 62) ((_ zero_extend 61) leaf_0))))
(let ((?x84062 (bvmul (_ bv864691128455135232 60) ((_ zero_extend 59) leaf_0))))
(let ((?x136859 (bvmul (_ bv216172782113783808 58) ((_ zero_extend 57) leaf_0))))
(let ((?x72827 (bvmul (_ bv54043195528445952 56) ((_ zero_extend 55) leaf_0))))
(let ((?x159039 (bvmul (_ bv13510798882111488 54) ((_ zero_extend 53) leaf_0))))
(let ((?x80248 (bvmul (_ bv3377699720527872 52) ((_ zero_extend 51) leaf_0))))
(let ((?x98774 (bvmul (_ bv844424930131968 50) ((_ zero_extend 49) leaf_0))))
(let ((?x144180 (bvmul (_ bv211106232532992 48) ((_ zero_extend 47) leaf_0))))
(let ((?x11903 (bvmul (_ bv52776558133248 46) ((_ zero_extend 45) leaf_0))))
(let ((?x42370 (bvmul (_ bv13194139533312 44) ((_ zero_extend 43) leaf_0))))
(let ((?x76966 (bvmul (_ bv3298534883328 42) ((_ zero_extend 41) leaf_0))))
(let ((?x18995 (bvmul (_ bv824633720832 40) ((_ zero_extend 39) leaf_0))))
(let ((?x135132 (bvmul (_ bv206158430208 38) ((_ zero_extend 37) leaf_0))))
(let ((?x66676 (bvmul (_ bv51539607552 36) ((_ zero_extend 35) leaf_0))))
(let ((?x106502 (bvmul (_ bv12884901888 34) ((_ zero_extend 33) leaf_0))))
(let ((?x151998 (bvadd ?x106502 ((_ zero_extend 2) (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_1) leaf_2) (_ bv4294967294 32))))))
(let ((?x68351 (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x151998) ?x66676)) ?x135132)) ?x18995)))
(let ((?x128647 (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x68351) ?x76966)) ?x42370)) ?x11903)))
(let ((?x32269 (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x128647) ?x144180)) ?x98774)) ?x80248)))
(let ((?x135091 (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x32269) ?x159039)) ?x72827)) ?x136859)))
(let ((?x103944 (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd ((_ zero_extend 2) ?x135091) ?x84062)) ?x158477)) ?x19028)))
(let ((?x5427 (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_1) leaf_2) (_ bv4294967294 32))))
(let ((?x5173 (concat leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 ?x5427)))
(let (($x31664 (= ?x5173 ?x103944)))
(not $x31664)))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 32314 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x13738 (bvadd leaf_0 (_ bv3211264 64))))
(let ((?x106162 (bvadd (_ bv3211264 64) leaf_0)))
(let (($x20171 (= ?x106162 ?x13738)))
(not $x20171)))))
(check-sat)
(pop 1)
; lemma: node 35383 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1744 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x1744)))
(check-sat)
(pop 1)
; lemma: node 41107 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159155 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x159155)))
(check-sat)
(pop 1)
; lemma: node 44916 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x38020 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x38020)))
(check-sat)
(pop 1)
; lemma: node 46516 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x122899 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x122899)))
(check-sat)
(pop 1)
; lemma: node 47411 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 60422 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x44694 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x56936 (bvnot leaf_0)))
(let (($x110043 (= ?x56936 ?x44694)))
(not $x110043)))))
(check-sat)
(pop 1)
; lemma: node 64057 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x101244 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x101244)))
(check-sat)
(pop 1)
; lemma: node 67120 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x53422 ((_ zero_extend 56) leaf_0)))
(let ((?x22882 (bvadd (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)) (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let ((?x158285 (bvadd (bvadd ?x22882 (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x120802 (bvadd (bvadd ?x158285 (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x7026 (bvadd (bvadd ?x120802 ?x53422) (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3)))))
(let (($x135985 (= (and (distinct ?x7026 ?x7026) true) false)))
(not $x135985))))))))
(check-sat)
(pop 1)
; lemma: node 72717 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 80793 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x44694 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x56936 (bvnot leaf_0)))
(let (($x110043 (= ?x56936 ?x44694)))
(not $x110043)))))
(check-sat)
(pop 1)
; lemma: node 81261 (concat)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 1))
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_2 () (_ BitVec 32))
(assert
 (let ((?x106502 (bvmul (_ bv12884901888 34) ((_ zero_extend 33) leaf_0))))
(let ((?x66676 (bvmul (_ bv51539607552 36) ((_ zero_extend 35) leaf_0))))
(let ((?x104691 (bvadd ?x66676 ((_ zero_extend 2) (bvadd ((_ zero_extend 2) (bvadd leaf_2 leaf_1)) ?x106502)))))
(let ((?x135132 (bvmul (_ bv206158430208 38) ((_ zero_extend 37) leaf_0))))
(let ((?x18995 (bvmul (_ bv824633720832 40) ((_ zero_extend 39) leaf_0))))
(let ((?x76966 (bvmul (_ bv3298534883328 42) ((_ zero_extend 41) leaf_0))))
(let ((?x10219 (bvadd ?x76966 ((_ zero_extend 2) (bvadd ?x18995 ((_ zero_extend 2) (bvadd ?x135132 ((_ zero_extend 2) ?x104691))))))))
(let ((?x42370 (bvmul (_ bv13194139533312 44) ((_ zero_extend 43) leaf_0))))
(let ((?x11903 (bvmul (_ bv52776558133248 46) ((_ zero_extend 45) leaf_0))))
(let ((?x144180 (bvmul (_ bv211106232532992 48) ((_ zero_extend 47) leaf_0))))
(let ((?x78989 (bvadd ?x144180 ((_ zero_extend 2) (bvadd ?x11903 ((_ zero_extend 2) (bvadd ?x42370 ((_ zero_extend 2) ?x10219))))))))
(let ((?x98774 (bvmul (_ bv844424930131968 50) ((_ zero_extend 49) leaf_0))))
(let ((?x80248 (bvmul (_ bv3377699720527872 52) ((_ zero_extend 51) leaf_0))))
(let ((?x159039 (bvmul (_ bv13510798882111488 54) ((_ zero_extend 53) leaf_0))))
(let ((?x38917 (bvadd ?x159039 ((_ zero_extend 2) (bvadd ?x80248 ((_ zero_extend 2) (bvadd ?x98774 ((_ zero_extend 2) ?x78989))))))))
(let ((?x72827 (bvmul (_ bv54043195528445952 56) ((_ zero_extend 55) leaf_0))))
(let ((?x136859 (bvmul (_ bv216172782113783808 58) ((_ zero_extend 57) leaf_0))))
(let ((?x84062 (bvmul (_ bv864691128455135232 60) ((_ zero_extend 59) leaf_0))))
(let ((?x64706 (bvadd ?x84062 ((_ zero_extend 2) (bvadd ?x136859 ((_ zero_extend 2) (bvadd ?x72827 ((_ zero_extend 2) ?x38917))))))))
(let ((?x158477 (bvmul (_ bv3458764513820540928 62) ((_ zero_extend 61) leaf_0))))
(let ((?x19028 (bvmul (_ bv13835058055282163712 64) ((_ zero_extend 63) leaf_0))))
(let ((?x148085 (bvadd leaf_2 leaf_1)))
(let ((?x154424 (concat leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 leaf_0 ?x148085)))
(let (($x80393 (= ?x154424 (bvadd ?x19028 ((_ zero_extend 2) (bvadd ?x158477 ((_ zero_extend 2) ?x64706)))))))
(not $x80393))))))))))))))))))))))))))
(check-sat)
(pop 1)
; lemma: node 89891 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x159611 (= (bvadd (bvadd leaf_0 (_ bv3211264 64)) (_ bv6 64)) (bvadd leaf_0 (_ bv3211270 64)))))
(not $x159611)))
(check-sat)
(pop 1)
; lemma: node 96690 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x41123 (= (bvnot (bvadd (bvmul (_ bv4294967294 32) leaf_0) (_ bv4294967294 32))) (bvadd (bvmul (_ bv2 32) leaf_0) (_ bv1 32)))))
(not $x41123)))
(check-sat)
(pop 1)
; lemma: node 98209 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 32))
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x71563 (= (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_0) (_ bv4294967294 32)) leaf_1) (bvadd (bvadd (bvmul (_ bv4294967294 32) leaf_0) leaf_1) (_ bv4294967294 32)))))
(not $x71563)))
(check-sat)
(pop 1)
; lemma: node 98381 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x136676 (bvadd leaf_0 (_ bv8 64))))
(let ((?x110747 (bvadd (_ bv8 64) leaf_0)))
(let (($x50525 (= ?x110747 ?x136676)))
(not $x50525)))))
(check-sat)
(pop 1)
; lemma: node 104367 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x133220 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x133220)))
(check-sat)
(pop 1)
; lemma: node 105395 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 107377 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x59953 (bvmul (_ bv4294967294 32) leaf_0)))
(let ((?x7309 (bvadd ?x59953 (_ bv4294967294 32))))
(let (($x24177 (= (bvmul (_ bv2 32) (bvadd (bvneg leaf_0) (_ bv4294967295 32))) ?x7309)))
(not $x24177)))))
(check-sat)
(pop 1)
; lemma: node 110330 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 120789 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x47908 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x47908)))
(check-sat)
(pop 1)
; lemma: node 129398 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x44694 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x56936 (bvnot leaf_0)))
(let (($x110043 (= ?x56936 ?x44694)))
(not $x110043)))))
(check-sat)
(pop 1)
; lemma: node 135579 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x157273 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x157273)))
(check-sat)
(pop 1)
; lemma: node 137966 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x142973 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x142973)))
(check-sat)
(pop 1)
; lemma: node 152085 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x44694 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x56936 (bvnot leaf_0)))
(let (($x110043 (= ?x56936 ?x44694)))
(not $x110043)))))
(check-sat)
(pop 1)
; lemma: node 152790 (bvnot)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x44694 (bvadd (bvneg leaf_0) (_ bv4294967295 32))))
(let ((?x56936 (bvnot leaf_0)))
(let (($x110043 (= ?x56936 ?x44694)))
(not $x110043)))))
(check-sat)
(pop 1)
; lemma: node 156744 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let ((?x123243 (bvadd leaf_1 leaf_0)))
(let (($x111438 (= (bvadd leaf_0 leaf_1) ?x123243)))
(not $x111438))))
(check-sat)
(pop 1)
; lemma: node 158723 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x59953 (bvmul (_ bv4294967294 32) leaf_0)))
(let ((?x7309 (bvadd ?x59953 (_ bv4294967294 32))))
(let (($x24177 (= (bvmul (_ bv2 32) (bvadd (bvneg leaf_0) (_ bv4294967295 32))) ?x7309)))
(not $x24177)))))
(check-sat)
(pop 1)
; lemma: node 158984 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x142973 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x142973)))
(check-sat)
(pop 1)
; lemma: node 159130 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x156894 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x156894)))
(check-sat)
(pop 1)
