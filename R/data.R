#' eHRAF World Cultures crosswalk
#'
#' One row for each of the 465 collections listed in eHRAF World Cultures in
#' December 2026, by OWC code, linked to D-PLACE and Glottolog.
#'
#' A collection can be broader than the society it is linked to. It may cover
#' several communities or periods, while the D-PLACE record describes one
#' community at one date. \code{dplace_name}, \code{focal_year} and
#' \code{ea_other} show what the link stands for, and HRAF flags the documents
#' that match the time and place of each SCCS and EA case. Only societies
#' have coordinates: D-PLACE's where there is a D-PLACE society and
#' Glottolog's otherwise, apart from nine set by hand, which say so in
#' \code{note}.
#'
#' @format A data frame with 465 rows and 24 columns:
#' \describe{
#'   \item{owc}{OWC code.}
#'   \item{culture, region, subregion, subsistence}{as eHRAF gives them.}
#'   \item{docs, paragraphs}{documents and paragraphs in the collection.}
#'   \item{psf, srs}{whether it is in HRAF's Probability Sample Files or
#'     Simple Random Sample.}
#'   \item{type}{\code{society}, \code{cluster} (several societies),
#'     \code{region} (country, regional or historical files) or
#'     \code{diaspora}.}
#'   \item{link}{how it was matched: by D-PLACE's own HRAF code
#'     (\code{dplace}), by hand to a D-PLACE society (\code{manual}), to
#'     Glottolog only (\code{glottolog}) or not at all (\code{none}).}
#'   \item{dplace_id, dplace_name}{the D-PLACE society and its name there: the
#'     SCCS record if there is one, else EA or Binford.}
#'   \item{ea_id, sccs_id, binford_id}{records of that same society.}
#'   \item{ea_other}{other EA societies that D-PLACE or HRAF's EA table
#'     attaches to the collection.}
#'   \item{glottocode, glottolog_name}{D-PLACE's glottocode for the society,
#'     or one given by hand, and its Glottolog name.}
#'   \item{lat, lon}{coordinates.}
#'   \item{focal_year, ea_focal_year}{D-PLACE's focal year for the record in
#'     \code{dplace_id} and for the one in \code{ea_id}. For most SCCS
#'     societies the two differ.}
#'   \item{note}{the reason or source for any decision that needed one. For
#'     societies, a link made by hand with no note is one where eHRAF's name
#'     and the D-PLACE or Glottolog name agree, apart from spelling. Diaspora
#'     files are linked to the language of the group.}
#' }
#' @source eHRAF World Cultures, Human Relations Area Files
#'   (\url{https://ehrafworldcultures.yale.edu}). D-PLACE v3.3.0 (Kirby et
#'   al. 2016, \doi{10.1371/journal.pone.0158391}), licensed CC BY-NC 4.0.
#'   Glottolog 5.4 (Hammarström et al. 2026, \url{https://glottolog.org}),
#'   licensed CC BY 4.0. Rebuilt by \code{data-raw/build.R} in the source
#'   repository.
"crosswalk"

#' Glottolog classification
#'
#' Each Glottolog 5.4 languoid with its language (for dialects and languages)
#' and its path of ancestors, separated by \code{/}.
#'
#' @format A data frame with 27,275 rows and 3 columns: \code{glottocode},
#'   \code{language} and \code{path}.
#' @source Glottolog 5.4 (Hammarström et al. 2026,
#'   \url{https://glottolog.org}), licensed CC BY 4.0.
"glottolog"
