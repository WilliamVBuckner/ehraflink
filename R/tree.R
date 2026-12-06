#' Build a language tree for a sample
#'
#' Prunes a tree down to the languages in a sample. Dialects are put on the
#' tip of their language. Languages that are not in the tree are grafted on
#' based on their Glottolog classification.
#'
#' A grafted language is placed by its closest relatives in the tree. If
#' there is one closest relative it becomes the sister of that language,
#' halfway along its branch. If there are several that are equally close it
#' goes at their most recent common ancestor. If it has no relatives in the
#' tree it goes at the root. Note that if the tree does not group those
#' relatives together, their common ancestor will be older than Glottolog
#' implies. Grafted tips end at the present, even for ancient languages like
#' Latin.
#'
#' All grafts are placed on the original tree, so the order of the sample
#' does not matter. Languages grafted at the same point form a polytomy. Two
#' related languages that both go to the root share no history in the tree,
#' and there is a warning when this happens. There is also a warning for a
#' family-level glottocode that is not in the tree. It is grafted as a tip of
#' its own next to its member languages. You can pick one of its languages
#' instead or keep it as a proxy.
#'
#' The pruned tree is rooted at the common ancestor of the sample, so the
#' correlations from \code{ape::vcv} are relative to that root. If you
#' rebuild the tree for a smaller sample the root can move, and the other
#' correlations change with it. To drop societies from an analysis keep the
#' same matrix, or take their rows and columns out of it.
#'
#' @param tree a rooted \code{phylo} or \code{multiPhylo} object with branch
#'   lengths and glottocodes in the tip labels, like \code{"kiku1240"} or
#'   \code{"kiku1240_Kikuyu"}. The trees in a \code{multiPhylo} need to have
#'   the same tips. Note that \code{ape} treats a tree with a polytomy at the
#'   root as unrooted unless it has a root edge.
#' @param glottocode the glottocodes of the sample. Missing values are
#'   dropped.
#' @return A list with \code{tree}, the pruned tree or trees with glottocodes
#'   as tip labels, and \code{map}, which has a row for each glottocode. This
#'   gives its tip (\code{taxon}), how it was placed (\code{how}) and the
#'   relatives that were used (\code{ref}). \code{how} is \code{tip},
#'   \code{language} (a dialect on the tip of its language), \code{sister},
#'   \code{mrca} or \code{root}.
#' @examples
#' tr <- ape::read.tree(text = "(((ital1282:1,stan1288:1):1,sinh1246:2):1,hebr1245:3);")
#' b <- build_tree(tr, c("fior1235", "lati1261", "vedd1240", "natc1249", "ital1282"))
#' b$map
#' ape::vcv(b$tree, corr = TRUE)
#' @export
build_tree <- function(tree, glottocode) {
  g <- trimws(as.character(glottocode))
  g <- unique(g[!is.na(g) & g != ""])
  if (!length(g)) stop("no glottocodes")
  one <- inherits(tree, "phylo")
  if (!one && !inherits(tree, "multiPhylo")) stop("tree is not a phylo or multiPhylo object")
  tr <- lapply(if (one) list(tree) else lapply(seq_along(tree), function(i) tree[[i]]), tips)
  if (!all(vapply(tr, function(x) setequal(x$tip.label, tr[[1]]$tip.label), NA))) stop("the trees differ in their tips")
  a <- anchors(g, tr[[1]]$tip.label)
  tr <- lapply(tr, graft, a = a)
  if (one) return(list(tree = tr[[1]], map = a))
  list(tree = structure(tr, names = names(tree), class = "multiPhylo"), map = a)
}

tips <- function(tr) {
  if (!ape::is.rooted(tr) || is.null(tr$edge.length)) stop("the tree must be rooted and have branch lengths (if its root is a polytomy, set its root.edge to 0)")
  if (!all(is.finite(tr$edge.length)) || any(tr$edge.length < 0)) stop("the tree has negative or missing branch lengths")
  m <- regexpr("[a-z0-9]{4}[0-9]{4}", tr$tip.label)
  if (any(m < 0)) stop("tip labels without a glottocode")
  tr$tip.label <- regmatches(tr$tip.label, m)
  if (anyDuplicated(tr$tip.label)) stop("duplicated glottocodes among tips")
  tr
}

anchors <- function(g, tips) {
  gl <- ehraflink::glottolog
  bad <- setdiff(g, gl$glottocode)
  if (length(bad)) stop("not in Glottolog: ", paste(bad, collapse = ", "))
  lang <- gl$language[match(g, gl$glottocode)]
  taxon <- ifelse(g %in% tips | is.na(lang), g, lang)
  how <- ifelse(g %in% tips, "tip", ifelse(taxon %in% tips, "language", "root"))
  ref <- rep(NA_character_, length(g))
  p <- strsplit(gl$path[match(tips, gl$glottocode)], "/")
  an <- data.frame(tip = rep(tips, lengths(p)), node = unlist(p))
  for (i in which(how == "root")) {
    up <- c(taxon[i], rev(strsplit(gl$path[match(taxon[i], gl$glottocode)], "/")[[1]]))
    for (n in up[!is.na(up)]) {
      k <- sort(an$tip[an$node %in% n])
      if (length(k)) { how[i] <- if (length(k) == 1) "sister" else "mrca"; ref[i] <- paste(k, collapse = ","); break }
    }
  }
  f <- g[is.na(lang) & how != "tip"]
  if (length(f)) warning("family-level glottocodes grafted as tips of their own: ", paste(f, collapse = ", "), call. = FALSE)
  r <- unique(taxon[how == "root"])
  fam <- gl$path[match(r, gl$glottocode)]
  fam <- ifelse(is.na(fam), r, sub("/.*", "", fam))
  r <- r[fam %in% fam[duplicated(fam)]]
  if (length(r)) warning("related languages grafted separately at the root: ", paste(r, collapse = ", "), call. = FALSE)
  data.frame(glottocode = g, taxon = taxon, how = how, ref = ref)
}

# all grafts are placed on the tree as given, then added together
graft <- function(tr, a) {
  w <- a[a$how %in% c("sister", "mrca", "root") & !duplicated(a$taxon), ]
  w <- w[order(w$taxon, method = "radix"), ]
  n <- ape::Ntip(tr)
  e <- tr$edge
  len <- tr$edge.length
  if (nrow(w)) {
    d <- ape::node.depth.edgelength(tr)
    ref <- strsplit(w$ref, ",")
    at <- vapply(seq_len(nrow(w)), function(i) switch(w$how[i], root = n + 1L,
      sister = match(ref[[i]], tr$tip.label), mrca = ape::getMRCA(tr, ref[[i]])), 1L)
    for (s in unique(at[w$how == "sister"])) {
      k <- which(e[, 2] == s)
      v <- max(e) + 1L
      len[k] <- len[k] / 2
      e[k, 2] <- v
      e <- rbind(e, c(v, s))
      len <- c(len, len[k])
      d[v] <- d[s] - len[k]
      at[at == s] <- v
    }
    e[e > n] <- e[e > n] + nrow(w)
    e <- rbind(e, cbind(at + nrow(w), n + seq_len(nrow(w))))
    len <- c(len, max(d) - d[at])
    tr <- structure(list(edge = e, edge.length = len, tip.label = c(tr$tip.label, w$taxon),
      Nnode = max(e) - n - nrow(w)), class = "phylo")
  }
  tr <- ape::keep.tip(tr, unique(a$taxon))
  tr$root.edge <- 0
  tr
}
