ids <- function(z) unlist(strsplit(z[!is.na(z)], ";"))

test_that("crosswalk is consistent", {
  expect_false(anyDuplicated(crosswalk$owc) > 0)
  expect_true(all(na.omit(crosswalk$glottocode) %in% glottolog$glottocode))
  expect_false(anyDuplicated(na.omit(crosswalk$dplace_id)) > 0)
  expect_setequal(ids(crosswalk$sccs_id), paste0("SCCS", 1:186))
  expect_false(anyDuplicated(ids(c(crosswalk$ea_id, crosswalk$ea_other))) > 0)
  expect_equal(c(sum(crosswalk$psf), sum(crosswalk$srs)), c(60, 28))
  expect_equal(is.na(crosswalk$lat), is.na(crosswalk$lon))
  expect_equal(sum(crosswalk$type == "society" & is.na(crosswalk$glottocode)), 2)
  expect_equal(unlist(crosswalk[crosswalk$owc == "NG06", c("focal_year", "ea_focal_year")], use.names = FALSE), c(1930, 1870))
  expect_true(all(is.na(crosswalk$ea_focal_year[is.na(crosswalk$ea_id)])))
})

test_that("link_owc adds the crosswalk in order", {
  d <- link_owc(data.frame(owc = c("OR20", " fx10", "ES14", "or20"), y = 1:4))
  expect_equal(d$glottocode, c("ulit1238", "juho1239", "stan1293", "ulit1238"))
  expect_equal(d$owc, c("OR20", "FX10", "ES14", "OR20"))
  expect_equal(d$y, 1:4)
  expect_equal(link_owc(data.frame(code = factor("FX10")), "code")$owc, "FX10")
  expect_equal(link_owc(data.frame(owc = "FX10", glottocode = "mine"))$glottocode, "mine")
  expect_warning(d <- link_owc(data.frame(owc = c("ZZ99", NA, "FX10"))), "ZZ99")
  expect_equal(d$culture, c(NA, NA, "San"))
  expect_error(link_owc(data.frame(x = 1)), "no column named owc")
})

tips <- c("ital1282", "stan1290", "stan1288", "roma1327", "sinh1246", "hebr1245", "arap1274", "toba1269", "moco1246", "omah1247", "stan1293")
set.seed(1)
tr <- ape::rcoal(length(tips), tip.label = tips)
g <- c("ital1282", "lati1261", "vedd1240", "natc1249", "gros1243", "abip1241", "fior1235", "jama1262", "sara1340", "ndyu1242")

test_that("build_tree places tips and grafts", {
  b <- build_tree(tr, g)
  expect_equal(b$map$how, c("tip", "mrca", "sister", "root", "sister", "mrca", "language", "sister", "sister", "sister"))
  expect_equal(b$map$taxon[7], "ital1282")
  expect_equal(b$map$ref[8:10], rep("stan1293", 3))
  expect_setequal(b$tree$tip.label, unique(b$map$taxon))
  expect_true(ape::is.rooted(b$tree))
  expect_true(ape::is.ultrametric(b$tree))
  expect_equal(max(ape::node.depth.edgelength(b$tree)), max(ape::node.depth.edgelength(tr)))
  d <- ape::cophenetic.phylo(build_tree(tr, c(g, "sinh1246", "roma1327"))$tree)
  h <- tr$edge.length[tr$edge[, 2] == match("sinh1246", tr$tip.label)]
  expect_equal(d["vedd1240", "sinh1246"], h)
  expect_equal(d["lati1261", "ital1282"], d["lati1261", "roma1327"])
  expect_equal(d["natc1249", "ital1282"], 2 * max(ape::node.depth.edgelength(tr)))
})

test_that("the order of the sample does not matter", {
  g <- c(g, "stan1293")
  A <- ape::vcv(build_tree(tr, g)$tree)
  expect_equal(A["jama1262", "sara1340"], A["jama1262", "ndyu1242"])
  expect_equal(A["jama1262", "sara1340"], A["jama1262", "stan1293"])
  for (i in 1:10) {
    B <- ape::vcv(build_tree(tr, sample(g))$tree)
    expect_equal(B[rownames(A), colnames(A)], A)
  }
})

test_that("build_tree takes factors and drops missing values", {
  b <- build_tree(tr, g)
  f <- build_tree(tr, factor(c(g, NA, "", " ital1282 ")))
  expect_equal(f$map, b$map)
  expect_equal(ape::vcv(f$tree), ape::vcv(b$tree))
  expect_warning(r <- build_tree(tr, "roma1334"), "family-level")
  expect_equal(r$map$ref, "ital1282,roma1327,stan1288,stan1290")
  expect_equal(ape::Ntip(build_tree(tr, "fior1235")$tree), 1)
})

test_that("build_tree warns of related languages at the root", {
  sem <- ape::read.tree(text = "(hebr1245:2,arap1274:2);")
  expect_warning(b <- build_tree(sem, c("hebr1245", "ital1282", "stan1288", "natc1249")), "ital1282, stan1288")
  expect_equal(b$map$how, c("tip", "root", "root", "root"))
  expect_equal(ape::vcv(b$tree)["ital1282", "stan1288"], 0)
  expect_no_warning(build_tree(sem, c("hebr1245", "ital1282", "natc1249")))
})

test_that("build_tree warns of grafted family-level codes", {
  mon <- ape::read.tree(text = "(((huzh1238:1,minh1238:1):1,halh1238:2):1,hebr1245:3);")
  expect_warning(b <- build_tree(mon, c("tuuu1240", "huzh1238", "minh1238")), "tuuu1240")
  expect_equal(b$map$how, c("mrca", "tip", "tip"))
  expect_equal(ape::Ntip(b$tree), 3)
  expect_no_warning(build_tree(mon, c("huzh1238", "minh1238", "hebr1245")))
  expect_no_warning(build_tree(ape::read.tree(text = "((tuuu1240:1,halh1238:1):1,hebr1245:2);"), "tuuu1240"))
})

test_that("build_tree checks its input", {
  expect_error(build_tree(tr, "xxxx0000"), "not in Glottolog")
  expect_error(build_tree(tr, c(NA, "")), "no glottocodes")
  expect_error(build_tree(ape::unroot(tr), "ital1282"), "rooted")
  star <- ape::read.tree(text = "(ital1282:1,stan1288:1,hebr1245:1);")
  expect_error(build_tree(star, "ital1282"), "root.edge")
  star$root.edge <- 0
  expect_equal(ape::Ntip(build_tree(star, c("ital1282", "hebr1245"))$tree), 2)
  expect_error(build_tree(ape::read.tree(text = "((ital1282,stan1288),hebr1245);"), "ital1282"), "branch lengths")
  expect_error(build_tree(ape::read.tree(text = "((ital1282:1,stan1288:1):-0.5,hebr1245:0.5);"), "ital1282"), "negative")
  expect_error(build_tree(ape::read.tree(text = "((ital1282:1,stan1288:NaN):1,hebr1245:2);"), "ital1282"), "negative or missing")
  expect_error(build_tree(ape::read.tree(text = "((Italian:1,stan1288:1):1,hebr1245:2);"), "ital1282"), "without a glottocode")
  expect_error(build_tree(ape::read.tree(text = "((ital1282_a:1,ital1282_b:1):1,hebr1245:2);"), "ital1282"), "duplicated")
  expect_error(build_tree(list(tr), "ital1282"), "phylo")
})

test_that("build_tree takes several trees", {
  m <- build_tree(c(a = tr, b = ape::rcoal(length(tips), tip.label = tips)), g)
  expect_s3_class(m$tree, "multiPhylo")
  expect_named(m$tree, c("a", "b"))
  expect_equal(m$map, build_tree(tr, g)$map)
  expect_equal(ape::vcv(m$tree$a), ape::vcv(build_tree(tr, g)$tree))
  expect_true(all(sapply(m$tree, function(x) setequal(x$tip.label, m$map$taxon))))
  expect_error(build_tree(c(tr, ape::drop.tip(tr, "ital1282")), "hebr1245"), "differ")
})

nex <- function(...) {
  f <- tempfile()
  writeLines(c("#NEXUS", "Begin trees;", ..., "End;"), f)
  read_beast(f)
}

test_that("read_beast reads BEAST NEXUS trees", {
  t <- nex("\tTranslate", "\t\t1 ital1282_Italian,", "\t\t2 stan1288_Spanish,", "\t\t3 'stan1290_French'",
    ";tree STATE_1 = [&R] ((1[&height=0,rate={1,2}]:1.0,2[&height=0]:1.0)[&posterior=1]:0.5,3:1.5)[&height=1.5]:0.0;")
  expect_setequal(t$tip.label, c("ital1282_Italian", "stan1288_Spanish", "stan1290_French"))
  expect_equal(sum(t$edge.length), 4)
  expect_equal(build_tree(t, "stan1290")$map$how, "tip")
})

test_that("read_beast reads other layouts", {
  expect_equal(nex("translate", "1 'Italian ital1282',", "2 'Spanish, stan1288';", "tree T = (1:1,2:1);")$tip.label,
    c("Italian ital1282", "Spanish, stan1288"))
  expect_equal(nex("translate 1 ital1282, 2 stan1288;", "tree T = (1:1,2:1);")$tip.label, c("ital1282", "stan1288"))
  t <- nex("translate", "1 ital1282,", "2 stan1288;", "tree T =", "(1:1.5,", "2:1.5);")
  expect_equal(t$tip.label, c("ital1282", "stan1288"))
  expect_equal(t$edge.length, c(1.5, 1.5))
  expect_equal(nex("translate", "1 ital1282,", "2 stan1288;", "tree T = (1:1,2:1); end;")$tip.label, c("ital1282", "stan1288"))
  expect_equal(nex("tree a = (ital1282:1,stan1288:1);", "tree b = (natc1249:1,hebr1245:1);")$tip.label, c("ital1282", "stan1288"))
  expect_equal(nex("translate", "1 ital1282,", "2 stan1288;", "tree T = (1:1,3:1);")$tip.label, c("ital1282", "3"))
  expect_error(nex("translate", "1 ital1282;"), "no tree")
})
