#' eHRAF World Cultures crosswalk
#'
#' One row for each of the 465 collections that were in eHRAF World Cultures
#' in December 2026, with its OWC code and its links to D-PLACE and Glottolog.
#'
#' Note that a collection is often broader than the society it is linked to.
#' It can cover several communities or periods, while the D-PLACE record
#' describes one community at one date. \code{dplace_name},
#' \code{focal_year} and \code{ea_other} show what the link stands for. HRAF
#' also flags the documents that match the time and place of each SCCS and EA
#' case. Only societies have coordinates. These come from D-PLACE if there is
#' a D-PLACE society and from Glottolog if not. Nine were set by hand and say
#' so in \code{note}.
#'
#' @format A data frame with 465 rows and 24 columns:
#' \describe{
#'   \item{owc}{OWC code.}
#'   \item{culture, region, subregion, subsistence}{as given in eHRAF.}
#'   \item{docs, paragraphs}{number of documents and paragraphs in the
#'     collection.}
#'   \item{psf, srs}{whether it is in HRAF's Probability Sample Files or
#'     Simple Random Sample.}
#'   \item{type}{\code{society}, \code{cluster} (several societies),
#'     \code{region} (country, regional or historical files) or
#'     \code{diaspora}.}
#'   \item{link}{how it was matched. \code{dplace} means D-PLACE has the HRAF
#'     code, \code{manual} means it was matched to a D-PLACE society by hand,
#'     \code{glottolog} means it only has a glottocode and \code{none} means
#'     it is not matched.}
#'   \item{dplace_id, dplace_name}{the D-PLACE society and its name there.
#'     This is the SCCS record if there is one, otherwise EA or Binford.}
#'   \item{ea_id, sccs_id, binford_id}{the records for that same society.}
#'   \item{ea_other}{other EA societies that D-PLACE or HRAF's EA table link
#'     to the collection.}
#'   \item{glottocode, glottolog_name}{the glottocode D-PLACE gives the
#'     society, or one given by hand, and its name in Glottolog.}
#'   \item{lat, lon}{coordinates.}
#'   \item{focal_year, ea_focal_year}{the D-PLACE focal year for the record in
#'     \code{dplace_id} and for the one in \code{ea_id}. These are different
#'     for most SCCS societies.}
#'   \item{note}{the reason or source for any decision that needed one. A
#'     society matched by hand with no note is one where the eHRAF name and
#'     the D-PLACE or Glottolog name are the same apart from spelling.
#'     Diaspora files are linked to the language of the group.}
#' }
#' @source eHRAF World Cultures, Human Relations Area Files
#'   (\url{https://ehrafworldcultures.yale.edu}). D-PLACE v3.3.0 (Kirby et
#'   al. 2016, \doi{10.1371/journal.pone.0158391}), licensed CC BY-NC 4.0.
#'   Glottolog 5.4 (Hammarström et al. 2026, \url{https://glottolog.org}),
#'   licensed CC BY 4.0. The script that builds it is \code{data-raw/build.R}
#'   in the source repository.
"crosswalk"

#' Glottolog classification
#'
#' Every languoid in Glottolog 5.4 with its language (for dialects and
#' languages) and the path of its ancestors, separated by \code{/}.
#'
#' @format A data frame with 27,275 rows and 3 columns: \code{glottocode},
#'   \code{language} and \code{path}.
#' @source Glottolog 5.4 (Hammarström et al. 2026,
#'   \url{https://glottolog.org}), licensed CC BY 4.0.
"glottolog"
