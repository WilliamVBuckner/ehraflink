# ehraflink

I made this R package for cross-cultural work with eHRAF. It matches each eHRAF culture (by its OWC code) to a glottocode, coordinates, and its EA, SCCS or Binford society in D-PLACE, and it prunes a language tree down to your sample so you can deal with Galton's problem.

```r
remotes::install_github("WilliamVBuckner/ehraflink")
```

```r
library(ehraflink)

d <- link_owc(read.csv("ehraf_export.csv"))          # any data with an owc column
d <- d[d$type %in% "society" & !is.na(d$glottocode), ]

u <- "https://github.com/rbouckaert/global-language-tree-pipeline/releases/download/v2.0.0/global-language-summary-tree-relabelled_cartoonised.tree.gz"
download.file(u, basename(u), mode = "wb")
tr <- read_beast(basename(u))

b <- build_tree(tr, d$glottocode)
d$taxon <- b$map$taxon[match(d$glottocode, b$map$glottocode)]
A <- ape::vcv(b$tree, corr = TRUE)
```

Every row of `d` then has coordinates and a `taxon` that matches the rows of `A`, so it can go into a brms model with `(1 | gr(taxon, cov = A))`. This keeps every row of the data. If there is a row for each paragraph you probably want to aggregate to one row per society first.

The crosswalk has all 465 collections that were in eHRAF World Cultures in December 2026. Of the 387 single societies, 385 have a glottocode and coordinates. For 292 of these D-PLACE already has the HRAF code. Another 42 I had to match by hand, mostly because D-PLACE has the society but not the code. The other 51 are not matched to D-PLACE and just have a glottocode from Glottolog. When the names are different (the Canelos Quichua of Ecuador are listed as Northern Pastaza Quichua in Glottolog) the `note` column says why. All 186 SCCS societies are in it.

Note that eHRAF collections are often broader than the society they are linked to (the Ojibwa collection is linked to the Northern Saulteaux of Canada, for example), so check `dplace_name` and `focal_year` against the documents you coded. If you are using EA codes the date to check is `ea_focal_year`, as the EA and SCCS dates for the same society are often different.

For the tree I use the global language tree from Bouckaert et al. (2026). It isn't included in the package so the code above downloads it, but `build_tree()` works with any rooted tree that has branch lengths and glottocodes in the tip labels. Some languages are not in the tree, many of them extinct ones like Latin and Natchez. These get grafted on based on their Glottolog classification (Latin goes at the base of the Romance languages, Natchez has no relatives in the tree so it goes at the root). This happens for 37 of the 378 glottocodes for the single societies. Also note that societies with the same language, or dialects of one language, are put on the same tip (the Betsileo and Tanala of Madagascar are both on Plateau Malagasy). This is 23 of the 385 societies. `b$map` shows how each one was placed. I would also run the model without the grafted languages to see if they change anything. To do this drop those rows but keep the same `A`. If you rebuild the tree for a smaller sample the root can move, and the correlations between the remaining languages change with it.

There is more detail in the help pages (`?crosswalk` and `?build_tree`). The script that builds the crosswalk is `data-raw/build.R`.

D-PLACE is licensed CC BY-NC 4.0 and the crosswalk comes from D-PLACE, so the package has to be CC BY-NC 4.0 as well. The R code by itself is MIT (see `inst/COPYRIGHTS`). If you use the package please cite D-PLACE, Glottolog and eHRAF, as well as Bouckaert et al. if you use their tree.

Bouckaert, R. et al. (2026). Global language diversification is linked to socio-ecology and threat status. SocArXiv. https://doi.org/10.31235/osf.io/f8tr6_v2

Hammarström, H., Forkel, R., Haspelmath, M. & Bank, S. (2026). Glottolog 5.4. Max Planck Institute for Evolutionary Anthropology. https://glottolog.org

Kirby, K. R. et al. (2016). D-PLACE: A global database of cultural, linguistic and environmental diversity. PLoS ONE, 11(7), e0158391. https://doi.org/10.1371/journal.pone.0158391
