#' Build a language tree for a sample
#'
#' Prunes a tree to the languages of a sample. A dialect takes the tip of its
#' language. A language missing from the tree is grafted by its Glottolog
#' classification: as sister to its single closest relative in the tree,
#' halfway along that relative's branch; at the most recent common ancestor
#' of several equally close relatives; or at the root if it has none.
#'
#' Every graft is placed on the tree as given, so the order of the sample
#' does not matter, and languages grafted at the same point form a polytomy.
#' Grafted languages are placed by their relatives in the tree, not by one
#' another: two related languages that both go to the root share no history,
#' and are named in a warning.
#' Where the tree does not group the relatives together, their common
#' ancestor is older than Glottolog implies. Grafted tips end at the present,
#' even for ancient languages. A family-level glottocode that is not a tip of
#' the tree is grafted in the same way, as a tip of its own beside its member
#' languages, with a warning: choose one of its languages instead, or keep it
#' as a proxy.
#'
#' The pruned tree is rooted at the common ancestor of the sample, so a
#' covariance matrix taken from it is relative to that root. To drop
#' societies from an analysis without changing the other correlations, take
#' them out of the matrix rather than building the tree again.
#'
#' @param tree a rooted \code{phylo} or \code{multiPhylo} object with branch
#'   lengths, whose tip labels contain glottocodes, such as \code{"kiku1240"}
#'   or \code{"kiku1240_Kikuyu"}. The trees of a \code{multiPhylo} must share
#'   their tips. \code{ape} counts a tree whose root is a polytomy as
#'   unrooted unless it has a root edge.
#' @param glottocode the sample's glottocodes. Missing values are dropped.
#' @return a list: \code{tree}, the tree or trees, with glottocodes as tip
#'   labels, and \code{map}, with a row for each glottocode: its tip
#'   (\code{taxon}), how it was placed (\code{how}) and the relatives used
#'   (\code{ref}). \code{how} is \code{tip}, \code{language} (a dialect on the
#'   tip of its language), \code{sister}, \code{mrca} or \code{root}.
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
