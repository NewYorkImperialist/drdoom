; drdoom normalisation lemmas for the certificate of original clamp vs recovered clamp (x86_64)
; 46 lemmas. Each block asks for a counterexample to one rewrite (or one step of a split one,
; see lemmas()); every answer must be unsat.
; With these, the normalised query (<name>.smt2) is unsat only if the original query
; (<name>.original.smt2) is: see lemmas() in drdoom/equiv.py for the induction.
; recompiled with: Homebrew clang version 23.1.1, flags: --target=x86_64-linux-gnu -nostdinc -isystem <clang resource dir>/include -O2 -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-exceptions -fno-pic -fno-builtin -fno-inline-functions -fno-vectorize -fno-slp-vectorize -ferror-limit=20 -fno-color-diagnostics
; drdoom 0.0.1, compiler sandbox: sandbox-exec
(set-logic ALL)
; lemma: mask of leaf 208
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1087 (= (bvand (bvand leaf_0 (_ bv15 64)) (_ bv18446744073709551600 64)) (_ bv0 64))))
(not $x1087)))
(check-sat)
(pop 1)
; lemma: node 216 (bvsub)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1090 (= (bvsub leaf_0 (_ bv65536 64)) (bvadd leaf_0 (_ bv18446744073709486080 64)))))
(not $x1090)))
(check-sat)
(pop 1)
; lemma: node 314 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1092 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1094 (= ?x1092 (bvneg leaf_0))))
(not $x1094))))
(check-sat)
(pop 1)
; lemma: node 315 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(declare-fun leaf_1 () (_ BitVec 32))
(assert
 (let (($x1095 (= (bvadd leaf_0 (bvneg leaf_1)) (bvadd (bvneg leaf_1) leaf_0))))
(not $x1095)))
(check-sat)
(pop 1)
; lemma: node 514 (bvmul)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1092 (bvmul (_ bv4294967295 32) leaf_0)))
(let (($x1094 (= ?x1092 (bvneg leaf_0))))
(not $x1094))))
(check-sat)
(pop 1)
; lemma: node 709 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1102 (= (bvadd (_ bv1 64) leaf_0) (bvadd leaf_0 (_ bv1 64)))))
(not $x1102)))
(check-sat)
(pop 1)
; lemma: node 713 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1105 (= (bvadd (_ bv2 64) leaf_0) (bvadd leaf_0 (_ bv2 64)))))
(not $x1105)))
(check-sat)
(pop 1)
; lemma: node 717 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1108 (= (bvadd (_ bv3 64) leaf_0) (bvadd leaf_0 (_ bv3 64)))))
(not $x1108)))
(check-sat)
(pop 1)
; lemma: node 721 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1111 (= (bvadd (_ bv4 64) leaf_0) (bvadd leaf_0 (_ bv4 64)))))
(not $x1111)))
(check-sat)
(pop 1)
; lemma: node 725 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1114 (= (bvadd (_ bv5 64) leaf_0) (bvadd leaf_0 (_ bv5 64)))))
(not $x1114)))
(check-sat)
(pop 1)
; lemma: node 729 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1117 (= (bvadd (_ bv6 64) leaf_0) (bvadd leaf_0 (_ bv6 64)))))
(not $x1117)))
(check-sat)
(pop 1)
; lemma: node 733 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1120 (= (bvadd (_ bv7 64) leaf_0) (bvadd leaf_0 (_ bv7 64)))))
(not $x1120)))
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
 (let ((?x1196 (bvadd (bvadd (bvadd (bvmul y0 (_ bv72057594037927936 64)) (bvmul y1 (_ bv281474976710656 64))) (bvmul y2 (_ bv1099511627776 64))) (bvmul y3 (_ bv4294967296 64)))))
(let ((?x1202 (bvadd (bvadd (bvadd ?x1196 (bvmul y4 (_ bv16777216 64))) (bvmul y5 (_ bv65536 64))) (bvmul y6 (_ bv256 64)))))
(let ((?x1189 (concat x0 x1 x2 x3 x4 x5 x6 x7)))
(let (($x1204 (= ?x1189 (bvadd ?x1202 y7))))
(not $x1204))))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 0
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1351 (= leaf_0 ((_ extract 7 0) ((_ zero_extend 56) leaf_0)))))
(not $x1351)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let (($x1354 (= leaf_1 ((_ extract 7 0) ((_ zero_extend 56) leaf_1)))))
(not $x1354)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_1 () (_ BitVec 8))
(assert
 (let ((?x1352 ((_ zero_extend 56) leaf_1)))
(let (($x1355 (bvult ?x1352 (_ bv256 64))))
(not $x1355))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let (($x1358 (= leaf_2 ((_ extract 7 0) ((_ zero_extend 56) leaf_2)))))
(not $x1358)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 2
(push 1)
; benchmark generated from python API
(declare-fun leaf_2 () (_ BitVec 8))
(assert
 (let ((?x1356 ((_ zero_extend 56) leaf_2)))
(let (($x1359 (bvult ?x1356 (_ bv256 64))))
(not $x1359))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let (($x1362 (= leaf_3 ((_ extract 7 0) ((_ zero_extend 56) leaf_3)))))
(not $x1362)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 3
(push 1)
; benchmark generated from python API
(declare-fun leaf_3 () (_ BitVec 8))
(assert
 (let ((?x1360 ((_ zero_extend 56) leaf_3)))
(let (($x1363 (bvult ?x1360 (_ bv256 64))))
(not $x1363))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let (($x1366 (= leaf_4 ((_ extract 7 0) ((_ zero_extend 56) leaf_4)))))
(not $x1366)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 4
(push 1)
; benchmark generated from python API
(declare-fun leaf_4 () (_ BitVec 8))
(assert
 (let ((?x1364 ((_ zero_extend 56) leaf_4)))
(let (($x1367 (bvult ?x1364 (_ bv256 64))))
(not $x1367))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let (($x1370 (= leaf_5 ((_ extract 7 0) ((_ zero_extend 56) leaf_5)))))
(not $x1370)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 5
(push 1)
; benchmark generated from python API
(declare-fun leaf_5 () (_ BitVec 8))
(assert
 (let ((?x1368 ((_ zero_extend 56) leaf_5)))
(let (($x1371 (bvult ?x1368 (_ bv256 64))))
(not $x1371))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let (($x1374 (= leaf_6 ((_ extract 7 0) ((_ zero_extend 56) leaf_6)))))
(not $x1374)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 6
(push 1)
; benchmark generated from python API
(declare-fun leaf_6 () (_ BitVec 8))
(assert
 (let ((?x1372 ((_ zero_extend 56) leaf_6)))
(let (($x1375 (bvult ?x1372 (_ bv256 64))))
(not $x1375))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) link 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let (($x1378 (= leaf_7 ((_ extract 7 0) ((_ zero_extend 56) leaf_7)))))
(not $x1378)))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) bound 7
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x1376 ((_ zero_extend 56) leaf_7)))
(let (($x1379 (bvult ?x1376 (_ bv256 64))))
(not $x1379))))
(check-sat)
(pop 1)
; lemma: node 747 (concat, rule 0) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_7 () (_ BitVec 8))
(assert
 (let ((?x1388 (bvadd (bvadd ((_ zero_extend 56) leaf_7) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_6))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_5)))))
(let ((?x1390 (bvadd (bvadd ?x1388 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_4))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_3)))))
(let ((?x1392 (bvadd (bvadd ?x1390 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_2))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_1)))))
(let ((?x1376 ((_ zero_extend 56) leaf_7)))
(let ((?x1401 (bvadd (bvmul ((_ zero_extend 56) leaf_0) (_ bv72057594037927936 64)) (bvmul ((_ zero_extend 56) leaf_1) (_ bv281474976710656 64)))))
(let ((?x1403 (bvadd (bvadd ?x1401 (bvmul ((_ zero_extend 56) leaf_2) (_ bv1099511627776 64))) (bvmul ((_ zero_extend 56) leaf_3) (_ bv4294967296 64)))))
(let ((?x1405 (bvadd (bvadd ?x1403 (bvmul ((_ zero_extend 56) leaf_4) (_ bv16777216 64))) (bvmul ((_ zero_extend 56) leaf_5) (_ bv65536 64)))))
(let (($x1408 (= (bvadd (bvadd ?x1405 (bvmul ((_ zero_extend 56) leaf_6) (_ bv256 64))) ?x1376) (bvadd ?x1392 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_0))))))
(not $x1408))))))))))
(check-sat)
(pop 1)
; lemma: node 751 (bvadd)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let ((?x1409 (bvadd leaf_0 (_ bv8 64))))
(let ((?x1149 (bvadd (_ bv8 64) leaf_0)))
(let (($x1410 (= ?x1149 ?x1409)))
(not $x1410)))))
(check-sat)
(pop 1)
; lemma: rule 1 (concat)
(push 1)
; benchmark generated from python API
(declare-fun y0 () (_ BitVec 64))
(declare-fun x0 () (_ BitVec 32))
(declare-fun y1 () (_ BitVec 64))
(declare-fun x1 () (_ BitVec 32))
(assert
 (= x0 ((_ extract 31 0) y0)))
(assert
 (= x1 ((_ extract 31 0) y1)))
(assert
 (bvult y1 (_ bv4294967296 64)))
(assert
 (let ((?x1420 (concat x0 x1)))
(let (($x1423 (= ?x1420 (bvadd (bvmul y0 (_ bv4294967296 64)) y1))))
(not $x1423))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 1) link 0
(push 1)
; benchmark generated from python API
(assert
 (let (($x1425 (= (_ bv0 32) ((_ extract 31 0) (_ bv0 64)))))
(not $x1425)))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 1) link 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let ((?x1246 ((_ extract 31 0) ?x1320)))
(let (($x1248 (= leaf_0 ?x1246)))
(not $x1248)))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 1) bound 1
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let (($x1255 (bvult ?x1320 (_ bv4294967296 64))))
(not $x1255))))
(check-sat)
(pop 1)
; lemma: node 794 (concat, rule 1) recombine
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let (($x1254 (= (bvadd (bvmul (_ bv0 64) (_ bv4294967296 64)) ?x1320) ?x1320)))
(not $x1254))))
(check-sat)
(pop 1)
; lemma: node 811 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let (($x1256 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1256)))
(check-sat)
(pop 1)
; lemma: node 812 (extract)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 32))
(assert
 (let ((?x1320 ((_ zero_extend 32) leaf_0)))
(let ((?x1246 ((_ extract 31 0) ?x1320)))
(let (($x1249 (= ?x1246 leaf_0)))
(not $x1249)))))
(check-sat)
(pop 1)
; lemma: node 813 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_7 () (_ BitVec 8))
(declare-fun leaf_6 () (_ BitVec 8))
(declare-fun leaf_5 () (_ BitVec 8))
(declare-fun leaf_4 () (_ BitVec 8))
(declare-fun leaf_3 () (_ BitVec 8))
(declare-fun leaf_2 () (_ BitVec 8))
(declare-fun leaf_1 () (_ BitVec 8))
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let ((?x1267 (bvadd (bvadd ((_ zero_extend 56) leaf_0) (bvmul (_ bv256 64) ((_ zero_extend 56) leaf_1))) (bvmul (_ bv65536 64) ((_ zero_extend 56) leaf_2)))))
(let ((?x1266 (bvadd (bvadd ?x1267 (bvmul (_ bv16777216 64) ((_ zero_extend 56) leaf_3))) (bvmul (_ bv4294967296 64) ((_ zero_extend 56) leaf_4)))))
(let ((?x1269 (bvadd (bvadd ?x1266 (bvmul (_ bv1099511627776 64) ((_ zero_extend 56) leaf_5))) (bvmul (_ bv281474976710656 64) ((_ zero_extend 56) leaf_6)))))
(let ((?x1259 (bvadd ?x1269 (bvmul (_ bv72057594037927936 64) ((_ zero_extend 56) leaf_7)))))
(let (($x1251 (= (and (distinct ?x1259 ?x1259) true) false)))
(not $x1251)))))))
(check-sat)
(pop 1)
; lemma: node 815 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 816 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 817 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 818 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 819 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 820 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1285 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1285)))
(check-sat)
(pop 1)
; lemma: node 821 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 64))
(assert
 (let (($x1280 (= (and (distinct (bvadd leaf_0 (_ bv8 64)) (bvadd leaf_0 (_ bv8 64))) true) false)))
(not $x1280)))
(check-sat)
(pop 1)
; lemma: node 827 (distinct)
(push 1)
; benchmark generated from python API
(declare-fun leaf_0 () (_ BitVec 8))
(assert
 (let (($x1276 (= (and (distinct leaf_0 leaf_0) true) false)))
(not $x1276)))
(check-sat)
(pop 1)
