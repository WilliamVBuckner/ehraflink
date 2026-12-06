# ehraflink

Links each eHRAF World Cultures collection, by OWC code, to a glottocode, coordinates and D-PLACE (EA, SCCS and Binford) records, and builds a language tree for any sample of them.

```r
remotes::install_github("WilliamVBuckner/ehraflink")
```

```r
library(ehraflink)

d <- link_owc(read.csv("ehraf_export.csv"))          # any data with an owc column
s <- d[d$type %in% "society" & !is.na(d$glottocode) & !duplicated(d$owc), ]

u <- "https://github.com/rbouckaert/global-language-tree-pipeline/releases/download/v2.0.0/global-language-summary-tree-relabelled_cartoonised.tree.gz"
download.file(u, basename(u), mode = "wb")
tr <- read_beast(basename(u))

b <- build_tree(tr, s$glottocode)
s$taxon <- b$map$taxon[match(s$glottocode, b$map$glottocode)]
A <- ape::vcv(b$tree, corr = TRUE)
```

`s` now has one row per society, with coordinates and a `taxon` that matches the rows of `A`, as needed for a phylogenetic random effect such as `(1 | gr(taxon, cov = A))` in brms. Societies that share a language share a tip.

`crosswalk` has one row for each of the 465 collections listed in eHRAF World Cultures in December 2026. Of these, 387 are single societies, 385 of them with a glottocode and coordinates, and the rest are country, regional, cluster or diaspora files. `link` says how each was matched: 292 of the societies by D-PLACE's own HRAF code, 42 by hand to a D-PLACE society, and 51 to Glottolog alone. `dplace_name` and `glottolog_name` give the name each source uses, and for societies, wherever a link made by hand joins two different names, `note` gives the reason or the source. All 186 SCCS cases are there, each once, and `psf` and `srs` mark HRAF's Probability Sample Files and Simple Random Sample.

A collection can be broader than the society it is linked to. The Ojibwa file is linked to the SCCS case, the Northern Saulteaux, while HRAF attaches six other EA societies to it, and the Cambodians file is linked to Angkor-period Khmer with a focal year of 1292. `dplace_name`, `focal_year` and `ea_other` show what each link stands for, and HRAF flags the documents that match the time and place of each SCCS and EA case, so check them against the documents you coded.

`build_tree()` works on any rooted tree with branch lengths, or any set of such trees with the same tips, that has glottocodes in its tip labels. Dialects take the tip of their language. Languages missing from the tree are grafted by their Glottolog classification: as sister to a single closest relative, halfway along its branch; at the common ancestor of several equally close relatives; or at the root if there are none. `b$map` records how each glottocode was placed (`tip`, `language`, `sister`, `mrca` or `root`), and the order of the sample does not matter.

Grafts are approximations. They are placed by their relatives in the tree and not by one another, they end at the present even for Latin or Akkadian, and a language grafted at the root shares no history with any other. A family-level glottocode that is not a tip of the tree is grafted as a tip of its own beside its member languages, with a warning. With the global tree, 37 of the 378 glottocodes of the single societies are grafted, seven of them at the root, as are 20 of the 186 for the SCCS cases. Refitting a model without them (`b$map$how %in% c("sister", "mrca", "root")`) shows how much they matter.

The global language tree (Bouckaert et al. 2026) is not included. `read_beast()` reads its summary tree, which `ape::read.nexus()` cannot.

`data-raw/build.R` rebuilds the data from `ehraf_cultures.csv`, `manual_links.csv`, which holds every link and note made by hand, and pinned releases of D-PLACE (v3.3.0) and Glottolog (v5.4).

The package is licensed CC BY-NC 4.0, the terms of D-PLACE, from which the crosswalk derives. The R code alone may also be used under the MIT licence, and the Glottolog table is CC BY 4.0, as `inst/COPYRIGHTS` sets out. OWC codes, culture names and counts are from eHRAF World Cultures (Human Relations Area Files). Please cite these sources, and the tree if you use it.

Bouckaert, R. et al. (2026). Global language diversification is linked to socio-ecology and threat status. SocArXiv. https://doi.org/10.31235/osf.io/f8tr6_v2

Hammarström, H., Forkel, R., Haspelmath, M. & Bank, S. (2026). Glottolog 5.4. Max Planck Institute for Evolutionary Anthropology. https://glottolog.org

Kirby, K. R. et al. (2016). D-PLACE: A global database of cultural, linguistic and environmental diversity. PLoS ONE, 11(7), e0158391. https://doi.org/10.1371/journal.pone.0158391
