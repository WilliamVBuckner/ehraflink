stopifnot("run this in a UTF-8 session" = l10n_info()[["UTF-8"]])
dl <- function(u, f) { if (!file.exists(f)) download.file(u, f, mode = "wb"); f }
rd <- function(f) read.csv(f, na.strings = "", encoding = "UTF-8")
s <- rd(dl("https://raw.githubusercontent.com/D-PLACE/dplace-cldf/v3.3.0/cldf/societies.csv", "dplace_societies_v3.3.0.csv"))
l <- rd(dl("https://raw.githubusercontent.com/glottolog/glottolog-cldf/v5.4/cldf/languages.csv", "glottolog_languages_v5.4.csv"))
v <- rd(dl("https://raw.githubusercontent.com/glottolog/glottolog-cldf/v5.4/cldf/values.csv", "glottolog_values_v5.4.csv"))
e <- rd("ehraf_cultures.csv")
m <- rd("manual_links.csv")

ds <- c("sccs", "ea", "binford", "wnai", "carneiro6", "carneiro4")
s$ds <- sub("dplace-dataset-", "", s$Contribution_ID)
s <- s[s$ds %in% ds, ]
s$r <- match(s$ds, ds)

# in manual_links, a dplace_id of "none" drops the d-place society found by hraf code
stopifnot(!anyDuplicated(e$owc), !anyDuplicated(m$owc), all(m$owc %in% e$owc),
  all(setdiff(m$dplace_id, c("none", NA)) %in% s$ID), all(na.omit(m$glottocode) %in% l$Glottocode),
  all(unlist(strsplit(na.omit(m$ea_other), ";")) %in% s$ID[s$ds == "ea"]),
  all(is.na(m$lat) == is.na(m$lon)), all(abs(na.omit(m$lat)) <= 90), all(abs(na.omit(m$lon)) <= 180),
  all(m$type %in% c("society", "cluster", "region", "diaspora", NA)))

# d-place society for each owc: sccs first, else the only one, else by name
norm <- function(z) gsub("[^a-z]", "", tolower(iconv(z, "UTF-8", "ASCII", sub = "")))
pick <- function(o, nm) {
  h <- s[s$HRAF_ID %in% o, ]
  if (!nrow(h)) return(c(NA, NA))
  h <- h[order(h$r, h$ID), ]
  if (h$ds[1] == "sccs" || sum(h$ds == h$ds[1]) == 1) return(c(h$ID[1], "sccs or single"))
  h <- h[h$ds == h$ds[1], ]
  x <- which(norm(h$Name) == norm(nm))
  if (!length(x)) x <- which(grepl(norm(nm), norm(h$Name)))
  if (length(x)) return(c(h$ID[x[1]], "name"))
  c(h$ID[1], "first")
}
p <- t(mapply(pick, e$owc, e$culture))
e$dplace_id <- p[, 1]
e$link <- ifelse(is.na(e$dplace_id), NA, "dplace")
e$type <- ifelse(is.na(e$dplace_id), NA, "society")

i <- match(e$owc, m$owc)
e$type <- ifelse(is.na(m$type[i]), e$type, m$type[i])
e$note <- m$note[i]
stopifnot(!is.na(e$type))
k <- which(e$type != "society" | !is.na(m$dplace_id[i]))
e$dplace_id[k] <- ifelse(m$dplace_id[i[k]] %in% "none", NA, m$dplace_id[i[k]])
e$link[k] <- ifelse(is.na(e$dplace_id[k]), NA, "manual")
p[k, 2] <- NA

d <- s[match(e$dplace_id, s$ID), ]
e$dplace_name <- d$Name
e$glottocode <- d$Glottocode
g <- !is.na(m$glottocode[i])
e$glottocode[g] <- m$glottocode[i[g]]
e$link[g & is.na(e$link)] <- "glottolog"
e$link[is.na(e$link)] <- "none"

# ea, sccs and binford records of the same society share a d-place xd_id;
# ea_other is every other ea society that d-place or hraf attaches to the owc
f <- function(z) if (length(z)) paste(sort(unique(z), method = "radix"), collapse = ";") else NA
sib <- function(r) {
  xd <- d$xd_id[r]
  h <- s[s$HRAF_ID %in% e$owc[r] | s$ID %in% e$dplace_id[r] | (!is.na(xd) & s$xd_id %in% xd), ]
  hs <- h$ID %in% e$dplace_id[r] | (!is.na(xd) & h$xd_id %in% xd)
  ea <- h$ID[h$ds == "ea" & hs]
  o <- setdiff(h$ID[h$ds == "ea"], ea)
  c(f(ea), f(h$ID[h$ds == "sccs" & hs]), f(h$ID[h$ds == "binford" & hs]),
    f(c(o, na.omit(strsplit(m$ea_other[i[r]], ";")[[1]]))), length(o))
}
x <- t(sapply(seq_len(nrow(e)), sib))
x[is.na(e$dplace_id), 1:3] <- NA
e$ea_id <- x[, 1]; e$sccs_id <- x[, 2]; e$binford_id <- x[, 3]
e$ea_other <- sapply(strsplit(x[, 4], ";"), function(z) f(setdiff(z, c(unlist(strsplit(e$ea_id, ";")), NA))))
multi <- which(p[, 2] %in% c("name", "first") | (x[, 5] != "0" & e$link == "dplace"))
nt <- paste("D-PLACE links several EA societies to this OWC;",
  c("sccs or single" = "used the SCCS society", name = "picked by name", first = "picked the first; check")[p[multi, 2]])
e$note[multi] <- ifelse(is.na(e$note[multi]), nt, paste(nt, e$note[multi], sep = "; "))

# coordinates from d-place, else glottolog, else by hand
gl <- l[match(e$glottocode, l$Glottocode), ]
e$glottolog_name <- gl$Name
e$lat <- d$Latitude; e$lon <- d$Longitude
y <- is.na(e$lat) & e$type == "society" & !is.na(e$glottocode)
e$lat[y] <- gl$Latitude[y]; e$lon[y] <- gl$Longitude[y]
z <- !is.na(m$lat[i])
e$lat[z] <- m$lat[i[z]]; e$lon[z] <- m$lon[i[z]]
e$focal_year <- d$main_focal_year
e$ea_focal_year <- s$main_focal_year[match(e$ea_id, s$ID)]
e$psf <- grepl("PSF", e$samples); e$srs <- grepl("SRS", e$samples)

sc <- unlist(strsplit(na.omit(e$sccs_id), ";"))
ea <- unlist(strsplit(na.omit(c(e$ea_id, e$ea_other)), ";"))
stopifnot(all(na.omit(e$glottocode) %in% l$Glottocode), !anyDuplicated(sc), !anyDuplicated(ea), !anyDuplicated(na.omit(e$dplace_id)),
  !grepl(";", na.omit(e$ea_id)))
cols <- c("owc", "culture", "region", "subregion", "subsistence", "docs", "paragraphs", "psf", "srs", "type", "link",
  "dplace_id", "dplace_name", "ea_id", "ea_other", "sccs_id", "binford_id", "glottocode", "glottolog_name",
  "lat", "lon", "focal_year", "ea_focal_year", "note")
crosswalk <- e[order(e$region, e$subregion, e$culture, method = "radix"), cols]
rownames(crosswalk) <- NULL
write.csv(crosswalk, "ehraf_crosswalk.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
stopifnot(isTRUE(all.equal(rd("ehraf_crosswalk.csv"), crosswalk, check.attributes = FALSE)))

v <- v[v$Parameter_ID == "classification", ]
glottolog <- data.frame(glottocode = l$Glottocode,
  language = ifelse(l$Level == "dialect", l$Language_ID, ifelse(l$Level == "language", l$Glottocode, NA)),
  path = v$Value[match(l$Glottocode, v$Language_ID)])
save(crosswalk, file = "../data/crosswalk.rda", compress = "xz")
save(glottolog, file = "../data/glottolog.rda", compress = "xz")
table(crosswalk$type, crosswalk$link)
