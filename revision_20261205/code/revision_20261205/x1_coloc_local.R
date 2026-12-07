#!/usr/bin/env Rscript
# Local X1: coffee-AF colocalization at FTO, CYP1A1-CYP1A2, AHR.
# Inputs: per-variant files shipped in the v6.2.1 candidate archive
#         + local 1000G EUR plink panel (phase3_mr/refpanel/EUR).
# Two estimators: coloc.abf (p12 = 1e-5 and 1e-6, no LD needed) and
#                 coloc.susie (needs LD; requires allele alignment to panel).

suppressPackageStartupMessages({
  library(data.table)
  library(coloc)
  library(susieR)
  library(Matrix)
})

DIR <- "C:/a3work/x1_final"
BIM <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.bim"
BED <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.bed"
FAM <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.fam"
OUT <- file.path(DIR, "x1_coloc_local.tsv")

regions <- list(
  FTO           = list(chr = "16", lead = "rs1421085",
                       coffee = "coloc_FTO_coffee_region_v42.csv",
                       af_nielsen = "coloc_FTO_Nielsen_region_v45.tsv"),
  CYP1A1_CYP1A2 = list(chr = "15", lead = "rs2472297",
                       coffee = "CYP1A1-CYP1A2_coffee.tsv",
                       af_nielsen = "CYP1A1-CYP1A2_Nielsen.tsv"),
  AHR           = list(chr = "7",  lead = "rs4410790",
                       coffee = "AHR_coffee.tsv",
                       af_nielsen = "AHR_Nielsen.tsv")
)

comp <- c(A = "T", T = "A", C = "G", G = "C")

read_coffee <- function(region) {
  d <- fread(file.path(DIR, regions[[region]]$coffee))
  if (!"rsid" %in% names(d)) stop("unexpected coffee columns: ", paste(names(d), collapse = ","))
  out <- d[, .(SNP = rsid, ea = toupper(ea), nea = toupper(nea), eaf = as.numeric(eaf),
               beta = as.numeric(beta), se = as.numeric(se))]
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

read_af_nielsen <- function(region) {
  d <- fread(file.path(DIR, regions[[region]]$af_nielsen))
  if ("variant_id" %in% names(d)) {
    out <- d[, .(SNP = variant_id, ea = toupper(effect_allele), nea = toupper(other_allele),
                 eaf = as.numeric(effect_allele_frequency), beta = as.numeric(beta),
                 se = as.numeric(standard_error))]
  } else if (all(c("rsid", "ea", "nea") %in% names(d))) {
    out <- d[, .(SNP = rsid, ea = toupper(ea), nea = toupper(nea), eaf = as.numeric(eaf),
                 beta = as.numeric(beta), se = as.numeric(se))]
  } else stop("unexpected Nielsen columns: ", paste(names(d), collapse = ","))
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

read_af_r13 <- function() {
  d <- fread(file.path(DIR, "coloc_FTO_R13_raw_v42.tsv"))
  d[, SNP := sub(",.*$", "", rsids)]
  out <- d[, .(SNP = SNP, ea = toupper(alt), nea = toupper(ref), eaf = as.numeric(af_alt),
               beta = as.numeric(beta), se = as.numeric(sebeta))]
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

# align b onto a's effect allele (strand-aware)
harmonise <- function(a, b) {
  m <- merge(a, b, by = "SNP", suffixes = c(".a", ".b"))
  m <- m[m$ea.a %in% names(comp) & m$nea.a %in% names(comp) &
           m$ea.b %in% names(comp) & m$nea.b %in% names(comp)]
  same   <- m$ea.a == m$ea.b   & m$nea.a == m$nea.b
  swap   <- m$ea.a == m$nea.b  & m$nea.a == m$ea.b
  same_c <- m$ea.a == comp[m$ea.b]  & m$nea.a == comp[m$nea.b]
  swap_c <- m$ea.a == comp[m$nea.b] & m$nea.a == comp[m$ea.b]
  keep <- same | swap | same_c | swap_c
  m <- m[keep]
  flip <- (swap | swap_c)[keep]
  m$beta.b[flip] <- -m$beta.b[flip]
  m$eaf.b[flip] <- 1 - m$eaf.b[flip]
  m
}

read_bim <- fread(BIM, select = c(1, 2, 4, 5, 6),
                  col.names = c("chr", "SNP", "pos", "A1", "A2"))
read_bim[, bed_idx := .I]           # BED row order, captured BEFORE setkey
read_bim[, `:=`(A1 = toupper(A1), A2 = toupper(A2))]
setkey(read_bim, SNP)
n_fam <- length(readLines(FAM))
bytes_per_snp <- ceiling(n_fam / 4)

read_bed_ld <- function(snps) {
  b <- read_bim[unique(snps), on = "SNP", nomatch = 0]
  b <- b[!is.na(pos) & !duplicated(SNP)]
  if (nrow(b) < 50) stop("too few SNPs in EUR panel: ", nrow(b))
  con <- file(BED, "rb")
  on.exit(close(con), add = TRUE)
  readBin(con, "raw", 3L)
  G <- matrix(NA_integer_, nrow = n_fam, ncol = nrow(b))
  for (j in seq_len(nrow(b))) {
    seek(con, where = 3 + (b$bed_idx[j] - 1) * bytes_per_snp, origin = "start")
    raw <- readBin(con, "raw", bytes_per_snp)
    if (length(raw) < bytes_per_snp) stop("short BED read at SNP ", b$SNP[j])
    for (i in seq_len(n_fam)) {
      code <- bitwAnd(bitwShiftR(as.integer(raw[(i - 1) %/% 4 + 1]), 2 * ((i - 1) %% 4)), 3L)
      # PLINK1: 00 hom-A1, 01 missing, 10 het, 11 hom-A2 -> dosage of A2
      G[i, j] <- if (code == 0L) 0L else if (code == 1L) NA_integer_ else if (code == 2L) 1L else 2L
    }
  }
  colnames(G) <- b$SNP
  LD <- suppressWarnings(cor(G, use = "pairwise.complete.obs"))
  LD[is.na(LD)] <- 0
  diag(LD) <- 1
  if (min(eigen(LD, symmetric = TRUE, only.values = TRUE)$values) < 1e-6) {
    LD <- as.matrix(nearPD(LD, corr = TRUE, keepDiag = TRUE)$mat)
  }
  rownames(LD) <- colnames(LD) <- b$SNP
  list(LD = LD, alleles = b[, .(SNP, A1, A2)])
}

run_one <- function(region, af) {
  a <- read_coffee(region)
  b <- if (af == "Nielsen") read_af_nielsen(region) else read_af_r13()
  m <- harmonise(a, b)
  m <- m[is.finite(beta.a) & is.finite(se.a) & is.finite(beta.b) & is.finite(se.b) &
           is.finite(eaf.a) & is.finite(eaf.b) & se.a > 0 & se.b > 0]
  if (nrow(m) < 50) return(NULL)

  li <- read_bed_ld(m$SNP)
  ld <- li$LD
  m <- merge(m, li$alleles, by = "SNP")
  m <- m[match(rownames(ld), m$SNP)]
  m <- m[!is.na(SNP)]

  # palindromic SNPs are sign-ambiguous against the panel -> drop
  pal <- (m$ea.a == "A" & m$nea.a == "T") | (m$ea.a == "T" & m$nea.a == "A") |
         (m$ea.a == "C" & m$nea.a == "G") | (m$ea.a == "G" & m$nea.a == "C")
  m <- m[!pal]
  ld <- ld[m$SNP, m$SNP]

  # align both traits' beta to the panel dosage allele (A2)
  sgn <- ifelse((m$ea.a == m$A2 & m$nea.a == m$A1) |
                  (m$ea.a == comp[m$A2] & m$nea.a == comp[m$A1]), 1,
         ifelse((m$ea.a == m$A1 & m$nea.a == m$A2) |
                  (m$ea.a == comp[m$A1] & m$nea.a == comp[m$A2]), -1, NA_real_))
  ok <- !is.na(sgn)
  m <- m[ok]; sgn <- sgn[ok]
  ld <- ld[m$SNP, m$SNP]
  m$beta.a <- m$beta.a * sgn
  m$beta.b <- m$beta.b * sgn
  if (nrow(m) < 50) return(NULL)

  d1 <- list(snp = m$SNP, beta = m$beta.a, varbeta = m$se.a^2,
             MAF = pmin(m$eaf.a, 1 - m$eaf.a), type = "quant", sdY = 1,
             N = 428860, LD = ld)
  d2 <- list(snp = m$SNP, beta = m$beta.b, varbeta = m$se.b^2,
             MAF = pmin(m$eaf.b, 1 - m$eaf.b), type = "cc",
             s = if (af == "Nielsen") 60620 / (60620 + 970216) else 67783 / (67783 + 241269),
             N = if (af == "Nielsen") 60620 + 970216 else 67783 + 241269, LD = ld)

  abf  <- tryCatch(coloc.abf(d1, d2, p12 = 1e-5), error = function(e) NULL)
  abf6 <- tryCatch(coloc.abf(d1, d2, p12 = 1e-6), error = function(e) NULL)

  # credible sets: use the exact routine coloc.susie calls internally
  cs1 <- tryCatch(coloc:::runsusie(d1, suffix = 1)$sets$cs, error = function(e) NULL)
  cs2 <- tryCatch(coloc:::runsusie(d2, suffix = 2)$sets$cs, error = function(e) NULL)
  nsig1 <- length(cs1); nsig2 <- length(cs2)

  sus <- tryCatch(coloc.susie(d1, d2), error = function(e) {
    message("susie failed: ", region, " ", af, ": ", conditionMessage(e)); NULL })

  h4s <- NA_real_; h3s <- NA_real_; status <- "error"
  if (!is.null(sus)) {
    sm <- if (is.data.frame(sus)) sus else if (is.list(sus) && "summary" %in% names(sus)) sus$summary else NULL
    if (!is.null(sm) && "nsnps" %in% names(sm) && !is.na(sm$nsnps[1])) {
      h4s <- sm$PP.H4.abf[1]; h3s <- sm$PP.H3.abf[1]; status <- "ok"
    } else {
      status <- if (nsig2 == 0 && nsig1 == 0) "no_cs_both" else
                if (nsig2 == 0) "no_cs_af" else if (nsig1 == 0) "no_cs_coffee" else "no_cs"
    }
  }
  data.table(region = region, lead = regions[[region]]$lead, af = af, nsnp = nrow(m),
             minP_coffee = min(pnorm(-abs(m$beta.a / m$se.a)) * 2),
             minP_af     = min(pnorm(-abs(m$beta.b / m$se.b)) * 2),
             H4_abf_default = if (is.null(abf)) NA_real_ else abf$summary["PP.H4.abf"],
             H3_abf_default = if (is.null(abf)) NA_real_ else abf$summary["PP.H3.abf"],
             H4_abf_p12_1e6 = if (is.null(abf6)) NA_real_ else abf6$summary["PP.H4.abf"],
             H3_abf_p12_1e6 = if (is.null(abf6)) NA_real_ else abf6$summary["PP.H3.abf"],
             H4_susie = h4s, H3_susie = h3s,
             nsig_coffee = nsig1, nsig_af = nsig2, susie_status = status)
}

res <- list()
for (rn in c("FTO", "CYP1A1_CYP1A2", "AHR")) {
  res[[length(res) + 1]] <- run_one(rn, "Nielsen")
  if (rn == "FTO") res[[length(res) + 1]] <- run_one(rn, "FinnGenR13")
}
out <- rbindlist(res[!vapply(res, is.null, logical(1))], fill = TRUE)
fwrite(out, OUT, sep = "\t")
print(out)
cat("wrote", OUT, "\n")
