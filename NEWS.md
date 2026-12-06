# ehraflink 0.2.4

* The error for an unrooted tree says how to mark a tree with a polytomy at its root as rooted.

# ehraflink 0.2.3

* The README example keeps every row of the data. It used to keep only the first row for each society.
* `crosswalk` gains `ea_focal_year`, the focal year of the EA record, which often differs from the SCCS one in `focal_year`.
* `build_tree()` stops on a tree with negative or missing branch lengths.

# ehraflink 0.2.2

* The package is now licensed CC BY-NC 4.0, the terms of the D-PLACE data in `crosswalk`. The R code alone may still be used under the MIT licence.
* Western Woods Cree (NG08) is coded to Swampy Cree instead of Woods Cree.

# ehraflink 0.2.1

* Links made by hand that join two different names now give their reason or source in `note`.
* `build_tree()` warns when a family-level glottocode is grafted as a tip of its own.

# ehraflink 0.2.0

* `build_tree()` places every graft on the tree as given, so the order of the sample no longer changes the result. Languages grafted at the same point form a polytomy.
* `build_tree()` takes factors, drops missing and blank glottocodes, and stops on a tree that is unrooted or has no branch lengths. With several trees it keeps their names and stops if their tips differ.
* `map$how` is now `language` for a dialect placed on the tip of its language.
* `read_beast()` reads translate blocks written on one line, quoted labels with spaces and trees written over several lines. A tip with no entry in the translate block keeps its label.
* `link_owc()` returns OWC codes in upper case and stops if the column is missing.
* `crosswalk` gains `psf`, `srs`, `dplace_name` and `ea_other`. Other EA societies attached to a collection moved from `note` to `ea_other`.
* D-PLACE data are CC BY-NC 4.0, not CC BY 4.0 as the README said.

# ehraflink 0.1.0

* First version.
