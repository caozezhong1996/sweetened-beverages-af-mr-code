#!/usr/bin/env Rscript
# P1-2: colocalization of coffee intake with the Yuan 2025 AF outcome
# (GCST90624413, European arm, UK Biobank-free) at the three loci.
# Reuses the readers, harmonisation and LD lookup of x1_coloc_local.R.
#
# Genome build: the coffee exposure and Nielsen 2018 files are GRCh37; the Yuan
# file is GRCh38. Pairing and LD lookup are by rs_id, so variant identity is
# unaffected, but the nominal 500-kb window is offset between panels and this is
# reported.

src <- readLines("C:/a3work/x1_final/x1_coloc_local.R")
eval(parse(text = src[1:(grep("^res <- list\\(\\)", src) - 1L)]), envir = globalenv())

YUAN_DIR <- "C:/a3work/rev1206"
YUAN_FILE <- c(FTO = "FTO_Yuan.tsv",
               CYP1A1_CYP1A2 = "CYP1A1-CYP1A2_Yuan.tsv",
               AHR = "AHR_Yuan.tsv")

read_af_yuan <- function(region) {
  d <- fread(file.path(YUAN_DIR, YUAN_FILE[[region]]))
  out <- d[, .(SNP = rsid, ea = toupper(ea), nea = toupper(nea),
               eaf = as.numeric(eaf), beta = as.numeric(beta), se = as.numeric(se))]
  out[!is.na(SNP) & SNP != "" & !duplicated(SNP)]
}

# Yuan 2025 European arm: 192,851 cases / 1,239,541 controls
YUAN_N <- 192851 + 1239541
YUAN_S <- 192851 / YUAN_N

build <- function(region) {
  a <- read_coffee(region)
  b <- read_af_yuan(region)
  m <- harmonise(a, b)
  m <- m[is.finite(beta.a) & is.finite(se.a) & is.finite(beta.b) & is.finite(se.b) &
           is.finite(eaf.a) & is.finite(eaf.b) & se.a > 0 & se.b > 0]
  list(m = m, a = a, b = b)
}

cat("=== Yuan 2025 colocalization, coffee intake vs AF ===\n")
res <- list()
for (region in c("FTO", "CYP1A1_CYP1A2", "AHR")) {
  o <- build(region)
  m <- o$m
  cat(sprintf("\n## %s  harmonised variants %d\n", region, nrow(m)))
  if (nrow(m) < 50) { cat("  too few variants\n"); next }

  d1 <- list(snp = m$SNP, beta = m$beta.a, varbeta = m$se.a^2,
             MAF = pmin(m$eaf.a, 1 - m$eaf.a), type = "quant", sdY = 1, N = 428860)
  d2 <- list(snp = m$SNP, beta = m$beta.b, varbeta = m$se.b^2,
             MAF = pmin(m$eaf.b, 1 - m$eaf.b), type = "cc", s = YUAN_S, N = YUAN_N)

  for (p12 in c(1e-5, 5e-6, 1e-6)) {
    s <- coloc.abf(d1, d2, p12 = p12)
    sm <- s$summary
    g <- function(k) as.numeric(sm[[k]])
    cat(sprintf("  coloc.abf p12=%-8g nsnp=%d  H1=%.4f H3=%.4f H4=%.4f\n",
                p12, g("nsnps"), g("PP.H1.abf"), g("PP.H3.abf"), g("PP.H4.abf")))
    res[[length(res) + 1]] <- data.table(
      locus = region, outcome = "Yuan 2025", method = "coloc.abf", p12 = p12,
      nsnp = g("nsnps"), PP.H0 = g("PP.H0.abf"), PP.H1 = g("PP.H1.abf"),
      PP.H2 = g("PP.H2.abf"), PP.H3 = g("PP.H3.abf"), PP.H4 = g("PP.H4.abf"),
      hit1 = NA_character_, hit2 = NA_character_)
  }

  if (region == "FTO") {
    li <- read_bed_ld(m$SNP)
    ld <- li$LD
    m2 <- merge(m, li$alleles, by = "SNP")
    m2 <- m2[match(rownames(ld), m2$SNP)]
    m2 <- m2[!is.na(SNP)]
    pal <- (m2$ea.a == "A" & m2$nea.a == "T") | (m2$ea.a == "T" & m2$nea.a == "A") |
           (m2$ea.a == "C" & m2$nea.a == "G") | (m2$ea.a == "G" & m2$nea.a == "C")
    m2 <- m2[!pal]
    ld <- ld[m2$SNP, m2$SNP]
    sgn <- ifelse((m2$ea.a == m2$A2 & m2$nea.a == m2$A1) |
                    (m2$ea.a == comp[m2$A2] & m2$nea.a == comp[m2$A1]), 1,
                  ifelse((m2$ea.a == m2$A1 & m2$nea.a == m2$A2) |
                           (m2$ea.a == comp[m2$A1] & m2$nea.a == comp[m2$A2]), -1, NA_real_))
    ok <- !is.na(sgn)
    m2 <- m2[ok]; sgn <- sgn[ok]; ld <- ld[m2$SNP, m2$SNP]
    m2$beta.a <- m2$beta.a * sgn; m2$beta.b <- m2$beta.b * sgn
    d1s <- list(snp = m2$SNP, beta = m2$beta.a, varbeta = m2$se.a^2,
                MAF = pmin(m2$eaf.a, 1 - m2$eaf.a), type = "quant", sdY = 1,
                N = 428860, LD = ld)
    d2s <- list(snp = m2$SNP, beta = m2$beta.b, varbeta = m2$se.b^2,
                MAF = pmin(m2$eaf.b, 1 - m2$eaf.b), type = "cc", s = YUAN_S,
                N = YUAN_N, LD = ld)
    ss <- coloc.susie(d1s, d2s)
    r <- as.data.frame(ss$summary)
    cat(sprintf("  coloc.susie  nsnp=%d  H1=%.4f H3=%.4f H4=%.4f  hit1=%s hit2=%s\n",
                r$nsnps, r$PP.H1.abf, r$PP.H3.abf, r$PP.H4.abf, r$hit1, r$hit2))
    res[[length(res) + 1]] <- data.table(
      locus = region, outcome = "Yuan 2025", method = "coloc.susie", p12 = NA_real_,
      nsnp = r$nsnps, PP.H0 = r$PP.H0.abf, PP.H1 = r$PP.H1.abf, PP.H2 = r$PP.H2.abf,
      PP.H3 = r$PP.H3.abf, PP.H4 = r$PP.H4.abf, hit1 = r$hit1, hit2 = r$hit2)
    # same variant subset with coloc.abf, for a like-for-like comparison
    s2 <- coloc.abf(d1s, d2s, p12 = 1e-5)
    sm2 <- s2$summary
    g2 <- function(k) as.numeric(sm2[[k]])
    cat(sprintf("  coloc.abf on the susie subset  nsnp=%d  H4=%.4f\n",
                g2("nsnps"), g2("PP.H4.abf")))
    res[[length(res) + 1]] <- data.table(
      locus = region, outcome = "Yuan 2025", method = "coloc.abf (susie subset)",
      p12 = 1e-5, nsnp = g2("nsnps"), PP.H0 = g2("PP.H0.abf"), PP.H1 = g2("PP.H1.abf"),
      PP.H2 = g2("PP.H2.abf"), PP.H3 = g2("PP.H3.abf"), PP.H4 = g2("PP.H4.abf"),
      hit1 = NA_character_, hit2 = NA_character_)
  }
}

out <- rbindlist(res, fill = TRUE)
fwrite(out, file.path(YUAN_DIR, "x_yuan_coloc.tsv"), sep = "\t")
cat("\nwrote", file.path(YUAN_DIR, "x_yuan_coloc.tsv"), "\n")
print(out[, .(locus, method, p12, nsnp, PP.H1 = round(PP.H1, 4),
              PP.H3 = round(PP.H3, 4), PP.H4 = round(PP.H4, 4))])
