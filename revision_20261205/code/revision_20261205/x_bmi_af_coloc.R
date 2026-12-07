#!/usr/bin/env Rscript
# BMI-AF colocalization at the three coffee-instrument loci.
#
# Purpose: the manuscript calls the FTO coffee-AF colocalization "compatible with
# adiposity-linked pleiotropy" but BMI was never in the colocalization model. This
# test asks directly whether the BMI variant at FTO shares a causal variant with AF.
#
# Inputs
#   BMI : Yengo et al. 2018 (GCST006900), GRCh37, ~700,000 European individuals.
#         Effect sizes are on the inverse-normal SD scale (sdY = 1).
#   AF  : Nielsen 2018 (GRCh37), FinnGen R13 (GRCh38), Yuan 2025 (GRCh38).
#         Pairing and LD lookup are by rs_id with strand-aware allele alignment,
#         because the builds differ.
#   LD  : 1000 Genomes EUR plink panel, looked up by rs_id.

suppressPackageStartupMessages({
  library(data.table)
  library(coloc)
  library(susieR)
  library(Matrix)
})

BMI_FILE <- "C:/a3work/bmi_af/yengo2018_bmi.txt.gz"
X1 <- "C:/a3work/x1_final"
REV <- "C:/a3work/rev1206"
BIM <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.bim"
BED <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.bed"
FAM <- "C:/Users/64915/Documents/kimi/workspace/phase3_mr/refpanel/EUR.fam"
OUT <- file.path(REV, "x_bmi_af_coloc.tsv")

comp <- c(A = "T", T = "A", C = "G", G = "C")

# ------------------------------------------------------------------ readers
read_bmi_window <- function(locus) {
  d <- fread(file.path("C:/a3work/bmi_af", paste0("bmi_", locus, ".tsv")))
  # actual header order: CHR POS SNP Tested_Allele Other_Allele
  #                      Freq_Tested_Allele_in_HRS BETA SE P N
  setnames(d, c("CHR", "POS", "SNP", "ea", "nea", "eaf", "beta", "se", "p", "N")
           [seq_len(ncol(d))])
  d[, .(SNP = SNP, ea = toupper(ea), nea = toupper(nea),
        eaf = as.numeric(eaf), beta = as.numeric(beta), se = as.numeric(se))]
}

read_af_nielsen <- function(region) {
  d <- fread(file.path(X1, region))
  if ("variant_id" %in% names(d)) {
    out <- d[, .(SNP = variant_id, ea = toupper(effect_allele),
                 nea = toupper(other_allele), eaf = as.numeric(effect_allele_frequency),
                 beta = as.numeric(beta), se = as.numeric(standard_error))]
  } else {
    out <- d[, .(SNP = rsid, ea = toupper(ea), nea = toupper(nea),
                 eaf = as.numeric(eaf), beta = as.numeric(beta), se = as.numeric(se))]
  }
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

read_af_r13 <- function() {
  d <- fread(file.path(X1, "coloc_FTO_R13_raw_v42.tsv"))
  d[, SNP := sub(",.*$", "", rsids)]
  out <- d[, .(SNP = SNP, ea = toupper(alt), nea = toupper(ref),
               eaf = as.numeric(af_alt), beta = as.numeric(beta), se = as.numeric(sebeta))]
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

read_af_yuan <- function(region) {
  d <- fread(file.path(REV, region))
  out <- d[, .(SNP = rsid, ea = toupper(ea), nea = toupper(nea),
               eaf = as.numeric(eaf), beta = as.numeric(beta), se = as.numeric(se))]
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

harmonise <- function(a, b) {
  m <- merge(a, b, by = "SNP", suffixes = c(".a", ".b"))
  m <- m[m$ea.a %in% names(comp) & m$nea.a %in% names(comp) &
           m$ea.b %in% names(comp) & m$nea.b %in% names(comp)]
  same   <- m$ea.a == m$ea.b  & m$nea.a == m$nea.b
  swap   <- m$ea.a == m$nea.b & m$nea.a == m$ea.b
  same_c <- m$ea.a == comp[m$ea.b]  & m$nea.a == comp[m$nea.b]
  swap_c <- m$ea.a == comp[m$nea.b] & m$nea.a == comp[m$nea.b]
  keep <- same | swap | same_c | swap_c
  m <- m[keep]
  flip <- (swap | swap_c)[keep]
  m$beta.b[flip] <- -m$beta.b[flip]
  m$eaf.b[flip] <- 1 - m$eaf.b[flip]
  m
}

read_bim <- fread(BIM, select = c(1, 2, 4, 5, 6),
                  col.names = c("chr", "SNP", "pos", "A1", "A2"))
read_bim[, bed_idx := .I]
read_bim[, `:=`(A1 = toupper(A1), A2 = toupper(A2))]
setkey(read_bim, SNP)
n_fam <- length(readLines(FAM))
bytes_per_snp <- ceiling(n_fam / 4)

read_bed_ld <- function(snps) {
  b <- read_bim[unique(snps), on = "SNP", nomatch = 0]
  b <- b[!is.na(pos) & !duplicated(SNP)]
  if (nrow(b) < 50) stop("too few SNPs in EUR panel: ", nrow(b))
  con <- file(BED, "rb"); on.exit(close(con), add = TRUE)
  readBin(con, "raw", 3L)
  G <- matrix(NA_integer_, nrow = n_fam, ncol = nrow(b))
  for (j in seq_len(nrow(b))) {
    seek(con, where = 3 + (b$bed_idx[j] - 1) * bytes_per_snp, origin = "start")
    raw <- readBin(con, "raw", bytes_per_snp)
    for (i in seq_len(n_fam)) {
      code <- bitwAnd(bitwShiftR(as.integer(raw[(i - 1) %/% 4 + 1]), 2 * ((i - 1) %% 4)), 3L)
      G[i, j] <- if (code == 0L) 0L else if (code == 1L) NA_integer_ else if (code == 2L) 1L else 2L
    }
  }
  colnames(G) <- b$SNP
  LD <- suppressWarnings(cor(G, use = "pairwise.complete.obs"))
  LD[is.na(LD)] <- 0; diag(LD) <- 1
  if (min(eigen(LD, symmetric = TRUE, only.values = TRUE)$values) < 1e-6)
    LD <- as.matrix(nearPD(LD, corr = TRUE, keepDiag = TRUE)$mat)
  rownames(LD) <- colnames(LD) <- b$SNP
  list(LD = LD, alleles = b[, .(SNP, A1, A2)])
}

# ------------------------------------------------------------------ loci
LOCI <- list(
  FTO = list(chr = 16, centre = 53800954, lead = "rs1421085",
             nielsen = "coloc_FTO_Nielsen_region_v45.tsv", r13 = TRUE,
             yuan = "FTO_Yuan.tsv"),
  CYP1A1_CYP1A2 = list(chr = 15, centre = 75027880, lead = "rs2472297",
                       nielsen = "CYP1A1-CYP1A2_Nielsen.tsv", r13 = FALSE,
                       yuan = NA),
  AHR = list(chr = 7, centre = 17284577, lead = "rs4410790",
             nielsen = "AHR_Nielsen.tsv", r13 = FALSE, yuan = NA)
)

# AF outcome sample sizes
AF <- list(
  "Nielsen 2018" = list(s = 60620 / (60620 + 970216), N = 60620 + 970216),
  "FinnGen R13"  = list(s = 67783 / (67783 + 241269), N = 67783 + 241269),
  "Yuan 2025"    = list(s = 192851 / (192851 + 1239541), N = 192851 + 1239541)
)

SKIP_SUSIE <- TRUE   # coloc.susie did not converge on the BMI-AF data (FTO has multiple
                     # independent adiposity signals); coloc.abf results are reported instead.

res <- list()
for (locus in names(LOCI)) {
  L <- LOCI[[locus]]
  lo <- L$centre - 500000; hi <- L$centre + 500000
  bmi <- read_bmi_window(locus)
  cat(sprintf("\n## %s  BMI variants in window: %d\n", locus, nrow(bmi)))
  if (nrow(bmi) < 50) { cat("  too few BMI variants\n"); next }
  cat(sprintf("   lead %s BMI beta = %.4f (SE %.4f)\n", L$lead,
              bmi[SNP == L$lead, beta][1], bmi[SNP == L$lead, se][1]))

  panels <- list("Nielsen 2018" = read_af_nielsen(L$nielsen))
  if (isTRUE(L$r13)) panels[["FinnGen R13"]] <- read_af_r13()
  if (!is.na(L$yuan)) panels[["Yuan 2025"]] <- read_af_yuan(L$yuan)

  for (pn in names(panels)) {
    m <- harmonise(bmi, panels[[pn]])
    m <- m[is.finite(beta.a) & is.finite(se.a) & is.finite(beta.b) & is.finite(se.b) &
             is.finite(eaf.a) & is.finite(eaf.b) & se.a > 0 & se.b > 0]
    cat(sprintf("   %s: harmonised %d variants\n", pn, nrow(m)))
    if (nrow(m) < 50) next
    d1 <- list(snp = m$SNP, beta = m$beta.a, varbeta = m$se.a^2,
               MAF = pmin(m$eaf.a, 1 - m$eaf.a), type = "quant", sdY = 1, N = 700000)
    d2 <- list(snp = m$SNP, beta = m$beta.b, varbeta = m$se.b^2,
               MAF = pmin(m$eaf.b, 1 - m$eaf.b), type = "cc",
               s = AF[[pn]]$s, N = AF[[pn]]$N)
    for (p12 in c(1e-5, 5e-6, 1e-6)) {
      s <- coloc.abf(d1, d2, p12 = p12); sm <- s$summary
      g <- function(k) as.numeric(sm[[k]])
      cat(sprintf("     abf p12=%-8g H1=%.4f H3=%.4f H4=%.4f\n",
                  p12, g("PP.H1.abf"), g("PP.H3.abf"), g("PP.H4.abf")))
      res[[length(res) + 1]] <- data.table(
        locus = locus, outcome = pn, method = "coloc.abf", p12 = p12,
        nsnp = g("nsnps"), PP.H0 = g("PP.H0.abf"), PP.H1 = g("PP.H1.abf"),
        PP.H2 = g("PP.H2.abf"), PP.H3 = g("PP.H3.abf"), PP.H4 = g("PP.H4.abf"),
        hit1 = NA_character_, hit2 = NA_character_)
    }
    if (locus == "FTO" && !SKIP_SUSIE) {
      li <- read_bed_ld(m$SNP); ld <- li$LD
      m2 <- merge(m, li$alleles, by = "SNP")
      m2 <- m2[match(rownames(ld), m2$SNP)][!is.na(SNP)]
      pal <- (m2$ea.a == "A" & m2$nea.a == "T") | (m2$ea.a == "T" & m2$nea.a == "A") |
             (m2$ea.a == "C" & m2$nea.a == "G") | (m2$ea.a == "G" & m2$nea.a == "C")
      m2 <- m2[!pal]; ld <- ld[m2$SNP, m2$SNP]
      sgn <- ifelse((m2$ea.a == m2$A2 & m2$nea.a == m2$A1) |
                      (m2$ea.a == comp[m2$A2] & m2$nea.a == comp[m2$A1]), 1,
                    ifelse((m2$ea.a == m2$A1 & m2$nea.a == m2$A2) |
                             (m2$ea.a == comp[m2$A1] & m2$nea.a == comp[m2$A2]), -1, NA_real_))
      ok <- !is.na(sgn); m2 <- m2[ok]; sgn <- sgn[ok]; ld <- ld[m2$SNP, m2$SNP]
      m2$beta.a <- m2$beta.a * sgn; m2$beta.b <- m2$beta.b * sgn
      d1s <- list(snp = m2$SNP, beta = m2$beta.a, varbeta = m2$se.a^2,
                  MAF = pmin(m2$eaf.a, 1 - m2$eaf.a), type = "quant", sdY = 1,
                  N = 700000, LD = ld)
      d2s <- list(snp = m2$SNP, beta = m2$beta.b, varbeta = m2$se.b^2,
                  MAF = pmin(m2$eaf.b, 1 - m2$eaf.b), type = "cc",
                  s = AF[[pn]]$s, N = AF[[pn]]$N, LD = ld)
      ss <- coloc.susie(d1s, d2s)
      r <- as.data.frame(ss$summary)
      for (i in seq_len(nrow(r))) {
        cat(sprintf("     susie H4=%.4f  hit1=%s hit2=%s\n",
                    r$PP.H4.abf[i], r$hit1[i], r$hit2[i]))
        res[[length(res) + 1]] <- data.table(
          locus = locus, outcome = pn, method = "coloc.susie", p12 = NA_real_,
          nsnp = r$nsnps[i], PP.H0 = r$PP.H0.abf[i], PP.H1 = r$PP.H1.abf[i],
          PP.H2 = r$PP.H2.abf[i], PP.H3 = r$PP.H3.abf[i], PP.H4 = r$PP.H4.abf[i],
          hit1 = r$hit1[i], hit2 = r$hit2[i])
      }
    }
  }
}

out <- rbindlist(res, fill = TRUE)
fwrite(out, OUT, sep = "\t")
cat("\nwrote", OUT, "\n")
print(out[, .(locus, outcome, method, p12, nsnp,
              PP.H1 = round(PP.H1, 4), PP.H3 = round(PP.H3, 4), PP.H4 = round(PP.H4, 4))])
