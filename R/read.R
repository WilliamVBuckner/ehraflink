#' Read a BEAST NEXUS tree
#'
#' Reads the first tree in a NEXUS file from BEAST or TreeAnnotator. This is
#' for files like the summary tree of the global language tree, which
#' \code{ape::read.nexus} cannot read. The annotations are dropped and the
#' tips are labelled from the translate block.
#'
#' @param file a NEXUS file. It can be gzipped.
#' @return A \code{phylo} object.
#' @examples
#' f <- tempfile()
#' writeLines(c("#NEXUS", "Begin trees;", "Translate", "1 ital1282_Italian,",
#'   "2 stan1288_Spanish;", "tree TREE1 = (1[&height=0]:1.0,2[&height=0]:1.0);", "End;"), f)
#' read_beast(f)
#' @export
read_beast <- function(file) {
  x <- readLines(file, warn = FALSE, encoding = "UTF-8")
  b <- grep("^\\s*begin\\s+trees", x, ignore.case = TRUE)[1]
  x <- paste(x[(if (is.na(b)) 1 else b):length(x)], collapse = "\n")
  x <- gsub("\\[[^]]*\\]", "", x, perl = TRUE)
  nw <- regmatches(x, regexpr("\\btree\\s[^=;]*=[^;]*;", x, ignore.case = TRUE, perl = TRUE))
  if (!length(nw)) stop("no tree in ", file)
  tr <- ape::read.tree(text = gsub("[\r\n\t]", "", sub("^[^=]*=\\s*", "", nw)))
  tl <- regmatches(x, regexpr("\\btranslate\\s[^;]*;", x, ignore.case = TRUE, perl = TRUE))
  if (length(tl)) {
    tl <- strsplit(sub("^translate", "", tl, ignore.case = TRUE), "\n", fixed = TRUE)[[1]]
    tl <- unlist(regmatches(tl, gregexpr("[^\\s,;]+\\s+('[^']*'|[^\\s,;]+)", tl, perl = TRUE)))
    i <- match(tr$tip.label, sub("\\s.*$", "", tl))
    tr$tip.label[!is.na(i)] <- gsub("^'|'$", "", sub("^\\S+\\s+", "", tl))[i[!is.na(i)]]
  }
  tr
}
