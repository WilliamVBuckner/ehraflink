#' Add the crosswalk to eHRAF records
#'
#' @param d a data frame with a column of OWC codes.
#' @param owc the name of that column.
#' @return \code{d} with the crosswalk columns added and its OWC codes in
#'   upper case. Columns that are already in \code{d} are not replaced. Codes
#'   that are not in the crosswalk get missing values and a warning.
#' @examples
#' link_owc(data.frame(owc = c("FX10", "OR20"), trait = c(1, 0)))
#' @export
link_owc <- function(d, owc = "owc") {
  if (!owc %in% names(d)) stop("no column named ", owc)
  cw <- ehraflink::crosswalk
  d[[owc]] <- toupper(trimws(d[[owc]]))
  i <- match(d[[owc]], cw$owc)
  if (anyNA(i)) warning("not in crosswalk: ", paste(unique(d[[owc]][is.na(i)]), collapse = ", "))
  x <- cw[i, setdiff(names(cw), names(d)), drop = FALSE]
  rownames(x) <- NULL
  cbind(d, x)
}
